'use strict';
/**
 * 更新衔接：Antigravity 自动更新（electron-updater / NSIS）会整包替换 app.asar，
 * 汉化随之消失。这里在"安装更新"那一刻启动一个一次性的 PowerShell 脚本：
 *   等安装器换完文件 → 重新打补丁 → （若原本要重启）再启动 Antigravity。
 *
 * - 不注册计划任务、不开机自启、不常驻进程；脚本完成即退出。
 * - 绝不强制结束任何进程。
 * - 任何一步失败都不影响 Antigravity 自身的更新（只是新版本会是英文，重新运行安装脚本即可）。
 */
const path = require('path');
const fs = require('fs');
const crypto = require('crypto');
const Module = require('module');
const childProcess = require('child_process');
const util = require('util');

function rawFs() {
  try {
    return require('original-fs');
  } catch (_) {
    return fs;
  }
}

function sha256(file) {
  try {
    const h = crypto.createHash('sha256');
    const f = rawFs();
    const fd = f.openSync(file, 'r');
    try {
      const buf = Buffer.allocUnsafe(1 << 20);
      let n;
      while ((n = f.readSync(fd, buf, 0, buf.length, null)) > 0) h.update(buf.subarray(0, n));
    } finally {
      f.closeSync(fd);
    }
    return h.digest('hex');
  } catch (_) {
    return '';
  }
}

function hookBaseUpdater(BaseUpdater, ctx) {
  if (!BaseUpdater || !BaseUpdater.prototype || typeof BaseUpdater.prototype.install !== 'function') return false;
  if (BaseUpdater.prototype.install.__agyI18n) return true;
  const origInstall = BaseUpdater.prototype.install;
  const wrapped = function install(isSilent, isForceRunAfter) {
    // electron-updater 语义：非静默安装时安装器结束会自动启动应用（autoRunAppAfterInstall 默认 true）；
    // 静默安装时只有 isForceRunAfter 才会启动。
    const relaunch = !!isForceRunAfter || (!isSilent && this.autoRunAppAfterInstall !== false);
    let spawned = false;
    if (!this.__agyI18nBridge) {
      this.__agyI18nBridge = true;
      spawned = ctx.spawnBridge({ relaunch });
    }
    // 由衔接脚本负责"先打补丁、再启动"，因此让安装器静默运行且不自行启动应用
    if (spawned) return origInstall.call(this, true, false);
    return origInstall.call(this, isSilent, isForceRunAfter);
  };
  wrapped.__agyI18n = true;
  BaseUpdater.prototype.install = wrapped;
  return true;
}

function findBaseUpdater(exp) {
  if (!exp || typeof exp !== 'object') return null;
  if (exp.BaseUpdater) return exp.BaseUpdater;
  // electron-updater 的 NsisUpdater 继承自 BaseUpdater
  if (exp.NsisUpdater) return Object.getPrototypeOf(exp.NsisUpdater) || null;
  return null;
}

function quoteWin(a) {
  const s = String(a);
  return /[\s"&|<>^()]/.test(s) || s === '' ? `"${s.replace(/"/g, '""')}"` : s;
}

/** 生成"经 cmd /c start 二次分离"启动命令（Windows） */
function detachedCommand(file, args) {
  const line = ['start', '""', '/b', quoteWin(file), ...args.map(quoteWin)].join(' ');
  return {
    file: process.env.ComSpec || 'cmd.exe',
    args: ['/d', '/s', '/c', `"${line}"`],
    options: { detached: true, stdio: 'ignore', windowsHide: true, windowsVerbatimArguments: true },
  };
}

/**
 * 启动衔接脚本的命令（Windows）。
 *
 * 用 Antigravity 自带的 Node（ELECTRON_RUN_AS_NODE）跑一个一次性的小启动器，由它以 DETACHED_PROCESS 启动 PowerShell 后立即退出：
 *   - PowerShell 没有控制台，不会弹出任何窗口（Windows Terminal 是默认终端时也不会）；
 *   - 启动器退出后 PowerShell 不再属于 Antigravity 的进程树，NSIS 安装器 taskkill /F /T 杀不到它。
 * v1.4.3–1.4.5 用的是 "cmd /c start /b conhost.exe --headless powershell.exe"：实测 Antigravity 2.38.0 更新时
 * 衔接脚本一行日志都没写，更新后语言包没有重新装上。（推测是 conhost 从继承来的空标准输入读到 EOF 就关闭了控制台。）
 */
const BRIDGE_LAUNCHER = [
  "const cp=require('child_process');",
  'delete process.env.ELECTRON_RUN_AS_NODE;',
  'const a=JSON.parse(process.argv[process.argv.length-1]);',
  "cp.spawn(a[0],a.slice(1),{detached:true,stdio:'ignore',windowsHide:true}).unref();",
].join('');

function bridgeCommand(execPath, file, args, env = process.env) {
  return {
    file: execPath,
    args: ['-e', BRIDGE_LAUNCHER, JSON.stringify([file, ...args])],
    options: { detached: true, stdio: 'ignore', windowsHide: true, env: { ...env, ELECTRON_RUN_AS_NODE: '1' } },
  };
}

function sleepSync(ms) {
  try {
    Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);
  } catch (_) {
    /* 不支持时跳过 */
  }
}

/** electron-updater（NSIS）启动的更新安装器：位于 *-updater\\pending\\ 下，带 --updated 参数 */
function isNsisUpdateLaunch(file, args) {
  const list = [String(file || '')].concat(Array.isArray(args) ? args.map(String) : []);
  const hasInstaller = list.some((a) => /[\\/]pending[\\/][^\\/]+\.exe$/i.test(a));
  return hasInstaller && list.includes('--updated');
}

/**
 * 兜底钩子：不管 electron-updater 是否被打包进 main.js，安装器总要通过 child_process 启动。
 * 识别到后启动衔接脚本，并把安装器改为静默、不自动启动应用（由衔接脚本先补丁再启动）。
 */
function hookInstallerSpawn(ctx, log, cp) {
  if (!cp || cp.__agyI18nSpawnHooked) return;
  cp.__agyI18nSpawnHooked = true;
  for (const name of ['spawn', 'execFile']) {
    const orig = cp[name];
    if (typeof orig !== 'function') continue;
    // 必须原样转发全部参数：execFile(file, args, options, callback) 的回调在第 4 个参数，
    // 丢掉它会让 Antigravity 主进程里所有等待 execFile 结果的代码永远挂起（语言服务器连不上、更新装不了）。
    const hooked = function hooked(...callArgs) {
      try {
        const [file, args] = callArgs;
        if (Array.isArray(args) && isNsisUpdateLaunch(file, args)) {
          const list = args.map(String);
          const silent = list.includes('/S');
          const relaunch = list.includes('--force-run') || !silent;
          const wasStarted = ctx.bridgeStarted;
          if (ctx.spawnBridge({ relaunch })) {
            if (!wasStarted) log(`updater hook: installer spawn (${name}) intercepted`);
            const next = list.filter((a) => a !== '--force-run');
            if (!next.includes('/S')) next.push('/S');
            callArgs[1] = next;
          }
        }
      } catch (e) {
        log('installer spawn hook failed', e);
      }
      return orig.apply(this, callArgs);
    };
    // execFile 有自定义的 util.promisify 实现（resolve 为 { stdout, stderr }，并带 .child），保持相同行为
    if (typeof orig[util.promisify.custom] === 'function') {
      Object.defineProperty(hooked, util.promisify.custom, {
        configurable: true,
        value: function promisified(...callArgs) {
          let child;
          const promise = new Promise((resolve, reject) => {
            child = hooked.apply(this, callArgs.concat((err, stdout, stderr) => {
              if (err) {
                err.stdout = stdout;
                err.stderr = stderr;
                reject(err);
              } else {
                resolve({ stdout, stderr });
              }
            }));
          });
          promise.child = child;
          return promise;
        },
      });
    }
    cp[name] = hooked;
  }
}

/**
 * macOS：electron-updater 的 MacUpdater 走 Squirrel.Mac，下载完成后在应用退出时由 ShipIt 替换整个 .app。
 * 记录"已下载更新"，在 will-quit 时启动一次性衔接脚本（bash，完成即退出）。
 */
function installMacUpdaterHook(opts) {
  const { install, log, electron, spawn = childProcess.spawn } = opts;
  if (!electron || !electron.app) return null;
  const script = path.join(install.dataDir, 'scripts', 'macos', 'repatch-after-update.sh');
  const asarPath = path.join(install.appDir, 'Contents', 'Resources', 'app.asar');
  let pending = false;
  let spawned = false;
  const ctx = {
    markDownloaded() {
      pending = true;
    },
    spawnBridge() {
      if (spawned) return true;
      try {
        if (!fs.existsSync(script)) {
          log('mac repatch script missing, skip bridge');
          return false;
        }
        const args = [script, '--app', install.appDir, '--data-dir', install.dataDir, '--old-hash', sha256(asarPath) || 'unknown', '--parent-pid', String(process.pid)];
        const child = spawn('/bin/bash', args, { detached: true, stdio: 'ignore' });
        if (child && child.on) child.on('error', (e) => log('mac bridge spawn error', e));
        if (child && child.unref) child.unref();
        spawned = true;
        log('mac update bridge started');
        return true;
      } catch (e) {
        log('mac bridge spawn failed', e);
        return false;
      }
    },
  };
  try {
    // 原生 Squirrel.Mac 事件：electron-updater 的 MacUpdater 也依赖它
    const au = electron.autoUpdater;
    if (au && typeof au.on === 'function') au.on('update-downloaded', () => ctx.markDownloaded());
  } catch (e) {
    log('mac autoUpdater listen failed', e);
  }
  electron.app.on('will-quit', () => {
    if (pending) ctx.spawnBridge();
  });
  return ctx;
}

function installUpdaterHook(opts) {
  const { install, log, platform = process.platform, spawn = childProcess.spawn } = opts;
  if (!install || !install.dataDir || !install.appDir) return null;
  if (platform === 'darwin') return installMacUpdaterHook(opts);
  if (platform !== 'win32') return null;

  const script = path.join(install.dataDir, 'scripts', 'repatch-after-update.ps1');
  const asarPath = path.join(install.appDir, 'resources', 'app.asar');

  let bridgeStarted = false;
  const ctx = {
    get bridgeStarted() {
      return bridgeStarted;
    },
    spawnBridge({ relaunch }) {
      if (bridgeStarted) return true;
      try {
        if (!fs.existsSync(script)) {
          log('repatch script missing, skip bridge');
          return false;
        }
        const args = [
          '-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden',
          '-File', script,
          '-AppDir', install.appDir,
          '-DataDir', install.dataDir,
          '-OldHash', sha256(asarPath) || 'unknown',
          '-ParentPid', String(process.pid),
          '-Relaunch', relaunch ? '1' : '0',
        ];
        // 实测：NSIS 安装器会 taskkill /F /T 结束 Antigravity 整个进程树，直接作为子进程启动的脚本会被一起杀掉；
        // 经一次性启动器二次分离，且 PowerShell 不带控制台（见 bridgeCommand）。
        const spec = bridgeCommand(opts.execPath || process.execPath, 'powershell.exe', args);
        const child = spawn(spec.file, spec.args, spec.options);
        if (child && child.on) child.on('error', (e) => log('bridge spawn error', e));
        if (child && child.unref) child.unref();
        bridgeStarted = true;
        log(`update bridge started (relaunch=${relaunch})`);
        // 给 cmd 一点时间完成分离，再让安装器开始（安装器一启动就会结束进程树）
        sleepSync(1000);
        return true;
      } catch (e) {
        log('bridge spawn failed', e);
        return false;
      }
    },
  };

  log('updater hooks armed (win32)');
  // 0) 与打包方式无关的兜底：拦截"启动 NSIS 更新安装器"这一动作
  hookInstallerSpawn(ctx, log, opts.childProcess || childProcess);

  // 1) 已加载过的 electron-updater
  for (const id of Object.keys(require.cache)) {
    if (/[\\/]electron-updater[\\/]out[\\/](main|BaseUpdater)\.js$/.test(id)) {
      const BU = findBaseUpdater(require.cache[id].exports);
      if (BU && hookBaseUpdater(BU, ctx)) log('updater hook: BaseUpdater (cached)');
    }
  }

  // 2) 之后才加载的：拦截 Module._load
  const origLoad = Module._load;
  let done = false;
  Module._load = function load(request, parent, isMain) {
    const exp = origLoad.apply(this, arguments);
    if (!done && typeof request === 'string' && (request === 'electron-updater' || /electron-updater[\\/]out[\\/]BaseUpdater(\.js)?$/.test(request))) {
      try {
        const BU = findBaseUpdater(exp);
        if (BU && hookBaseUpdater(BU, ctx)) {
          done = true;
          log('updater hook: BaseUpdater (on load)');
        }
      } catch (e) {
        log('updater hook failed', e);
      }
    }
    return exp;
  };
  return ctx;
}

module.exports = { installUpdaterHook, installMacUpdaterHook, hookBaseUpdater, findBaseUpdater, hookInstallerSpawn, isNsisUpdateLaunch, detachedCommand, bridgeCommand, BRIDGE_LAUNCHER };
