'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { hookBaseUpdater, findBaseUpdater, installUpdaterHook } = require('../src/main/updater.js');
const { installDialogHooks } = require('../src/main/dialog.js');
const { Matcher } = require('../src/shared/matcher.js');
const zh = new Matcher(require('../locales/zh-CN.json'));

function fakeUpdaterClass() {
  const calls = [];
  class BaseUpdater {
    install(isSilent, isForceRunAfter) {
      calls.push([isSilent, isForceRunAfter]);
      return true;
    }
  }
  class NsisUpdater extends BaseUpdater {}
  return { BaseUpdater, NsisUpdater, calls };
}

test('更新钩子：启动衔接脚本，并让安装器静默且不自行启动', () => {
  const { NsisUpdater, BaseUpdater, calls } = fakeUpdaterClass();
  const spawned = [];
  assert.strictEqual(findBaseUpdater({ NsisUpdater }), BaseUpdater);
  hookBaseUpdater(BaseUpdater, { spawnBridge: (o) => (spawned.push(o), true) });
  const u = new NsisUpdater();
  assert.strictEqual(u.install(false, true), true);
  assert.deepStrictEqual(spawned, [{ relaunch: true }]);
  assert.deepStrictEqual(calls, [[true, false]]);
});

test('更新钩子：非静默安装（安装器本会自动启动应用）→ 由衔接脚本负责重启', () => {
  const { BaseUpdater, calls } = fakeUpdaterClass();
  const spawned = [];
  hookBaseUpdater(BaseUpdater, { spawnBridge: (o) => (spawned.push(o), true) });
  new BaseUpdater().install(false, false);
  assert.deepStrictEqual(spawned, [{ relaunch: true }]);
  assert.deepStrictEqual(calls, [[true, false]]);
});

test('更新钩子：退出时静默安装不重启', () => {
  const { BaseUpdater } = fakeUpdaterClass();
  const spawned = [];
  hookBaseUpdater(BaseUpdater, { spawnBridge: (o) => (spawned.push(o), true) });
  new BaseUpdater().install(true, false);
  assert.deepStrictEqual(spawned, [{ relaunch: false }]);
});

test('更新钩子：衔接脚本启动失败时完全按原参数安装（不影响官方更新）', () => {
  const { BaseUpdater, calls } = fakeUpdaterClass();
  hookBaseUpdater(BaseUpdater, { spawnBridge: () => false });
  new BaseUpdater().install(false, true);
  assert.deepStrictEqual(calls, [[false, true]]);
});

test('更新钩子：只挂一次', () => {
  const { BaseUpdater } = fakeUpdaterClass();
  hookBaseUpdater(BaseUpdater, { spawnBridge: () => true });
  const first = BaseUpdater.prototype.install;
  hookBaseUpdater(BaseUpdater, { spawnBridge: () => true });
  assert.strictEqual(BaseUpdater.prototype.install, first);
});

test('detachedCommand：带空格的路径正确加引号', () => {
  const { detachedCommand } = require('../src/main/updater.js');
  const c = detachedCommand('powershell.exe', ['-File', 'C:\\a b\\x.ps1', '-N', '1']);
  assert.strictEqual(c.args[3], '"start "" /b powershell.exe -File "C:\\a b\\x.ps1" -N 1"');
});

test('installUpdaterHook：生成正确的 PowerShell 参数（仅 Windows）', () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'agy-up-'));
  fs.mkdirSync(path.join(dir, 'scripts'));
  fs.writeFileSync(path.join(dir, 'scripts', 'repatch-after-update.ps1'), '');
  const appDir = path.join(dir, 'app');
  fs.mkdirSync(path.join(appDir, 'resources'), { recursive: true });
  fs.writeFileSync(path.join(appDir, 'resources', 'app.asar'), 'x');
  const spawns = [];
  const ctx = installUpdaterHook({
    install: { dataDir: dir, appDir },
    log() {},
    platform: 'win32',
    spawn: (cmd, args, opts) => {
      spawns.push({ cmd, args, opts });
      return { on() {}, unref() {} };
    },
  });
  assert.ok(ctx.spawnBridge({ relaunch: true }));
  const s = spawns[0];
  // 用 Antigravity 自带的 Node 跑一次性启动器，由它以 DETACHED_PROCESS 启动 PowerShell（无控制台、脱离进程树）
  assert.strictEqual(s.cmd, process.execPath);
  assert.strictEqual(s.args[0], '-e');
  assert.ok(s.opts.detached && s.opts.windowsHide);
  assert.strictEqual(s.opts.env.ELECTRON_RUN_AS_NODE, '1');
  assert.ok(!/conhost/i.test(s.args.join(' ')));
  const argv = JSON.parse(s.args[2]);
  assert.strictEqual(argv[0], 'powershell.exe');
  assert.strictEqual(argv[argv.indexOf('-AppDir') + 1], appDir);
  assert.strictEqual(argv[argv.indexOf('-Relaunch') + 1], '1');
  assert.match(argv[argv.indexOf('-OldHash') + 1], /^[0-9a-f]{64}$/);
  assert.ok(ctx.spawnBridge({ relaunch: false }), '再次调用直接返回已启动');
  assert.strictEqual(spawns.length, 1);
  assert.strictEqual(installUpdaterHook({ install: { dataDir: dir, appDir }, log() {}, platform: 'darwin' }), null);
});

test('对话框钩子：翻译文字，按钮顺序与返回值不变，两种调用形式都支持', () => {
  const seen = [];
  const dialog = {
    showMessageBoxSync(a, b) {
      seen.push(b === undefined ? a : b);
      return 1;
    },
    showErrorBox(t, c) {
      seen.push({ t, c });
    },
  };
  let active = zh;
  installDialogHooks({ dialog }, () => (active ? (s) => active.translate(s) : null), () => {});
  const ret = dialog.showMessageBoxSync({ title: 'Settings', message: 'Cancel', buttons: ['Cancel', 'Settings', 'Frobnicate'] });
  assert.strictEqual(ret, 1);
  assert.deepStrictEqual(seen[0].buttons, ['取消', '设置', 'Frobnicate']);
  assert.strictEqual(seen[0].title, '设置');
  const win = { isDestroyed: () => false };
  dialog.showMessageBoxSync(win, { message: 'Settings' });
  assert.strictEqual(seen[1].message, '设置');
  dialog.showErrorBox('Settings', 'Cancel');
  assert.deepStrictEqual(seen[2], { t: '设置', c: '取消' });
  active = null; // 英文
  dialog.showMessageBoxSync({ title: 'Settings' });
  assert.strictEqual(seen[3].title, 'Settings');
});

test('macOS 更新钩子：下载完成后，退出时启动一次性 bash 衔接脚本', () => {
  const { EventEmitter } = require('events');
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'agy-mac-'));
  fs.mkdirSync(path.join(dir, 'scripts', 'macos'), { recursive: true });
  fs.writeFileSync(path.join(dir, 'scripts', 'macos', 'repatch-after-update.sh'), '');
  const appDir = path.join(dir, 'Antigravity.app');
  fs.mkdirSync(path.join(appDir, 'Contents', 'Resources'), { recursive: true });
  fs.writeFileSync(path.join(appDir, 'Contents', 'Resources', 'app.asar'), 'x');
  const app = new EventEmitter();
  const autoUpdater = new EventEmitter();
  const spawns = [];
  installUpdaterHook({
    install: { dataDir: dir, appDir },
    log() {},
    platform: 'darwin',
    electron: { app, autoUpdater },
    spawn: (cmd, args, opts) => (spawns.push({ cmd, args, opts }), { on() {}, unref() {} }),
  });
  app.emit('will-quit');
  assert.strictEqual(spawns.length, 0, '没有下载更新时退出不启动任何东西');
  autoUpdater.emit('update-downloaded');
  app.emit('will-quit');
  app.emit('will-quit');
  assert.strictEqual(spawns.length, 1, '只启动一次');
  assert.strictEqual(spawns[0].cmd, '/bin/bash');
  assert.ok(spawns[0].opts.detached);
  const a = spawns[0].args;
  assert.ok(a[0].endsWith(path.join('scripts', 'macos', 'repatch-after-update.sh')));
  assert.strictEqual(a[a.indexOf('--app') + 1], appDir);
  assert.match(a[a.indexOf('--old-hash') + 1], /^[0-9a-f]{64}$/);
});

test('平台布局：Windows 与 macOS 的 app.asar / Fuse 位置', () => {
  const { layout } = require('../src/patcher/platform.js');
  const m = layout('/Applications/Antigravity.app', 'darwin');
  assert.strictEqual(m.asarPath, path.join('/Applications/Antigravity.app', 'Contents', 'Resources', 'app.asar'));
  assert.ok(m.fuseBinary.endsWith(path.join('Electron Framework.framework', 'Electron Framework')));
  assert.strictEqual(layout('/x/Antigravity.app', 'linux').platform, 'darwin', '.app 结尾按 macOS 处理');
  const w = layout('/c/antigravity', 'win32');
  assert.strictEqual(w.asarPath, path.join('/c/antigravity', 'resources', 'app.asar'));
  assert.strictEqual(w.fuseBinary, w.exe);
});

test('识别 NSIS 更新安装器的启动（含 elevate.exe 方式）', () => {
  const { isNsisUpdateLaunch } = require('../src/main/updater.js');
  const inst = 'C:\\Users\\u\\AppData\\Local\\antigravity-updater\\pending\\Antigravity-Setup-2.36.0.exe';
  assert.ok(isNsisUpdateLaunch(inst, ['--updated', '/S', '--force-run']));
  assert.ok(isNsisUpdateLaunch('C:\\app\\resources\\elevate.exe', [inst, '--updated']));
  assert.ok(!isNsisUpdateLaunch(inst, ['/S']), '缺少 --updated 不算');
  assert.ok(!isNsisUpdateLaunch('powershell.exe', ['-File', 'x.ps1']));
  assert.ok(!isNsisUpdateLaunch('C:\\app\\Antigravity.exe', ['--updated']));
});

test('兜底钩子：拦截安装器启动 → 启动衔接脚本，安装器改为静默且不自动启动；只启动一次', () => {
  const { hookInstallerSpawn } = require('../src/main/updater.js');
  const calls = [];
  const cp = {
    spawn: (file, args, opts) => (calls.push({ file, args, opts }), { pid: 1 }),
    execFile: (file, args) => (calls.push({ file, args }), { pid: 2 }),
  };
  const bridges = [];
  let started = false;
  const ctx = {
    get bridgeStarted() { return started; },
    spawnBridge(o) { if (started) return true; bridges.push(o); started = true; return true; },
  };
  hookInstallerSpawn(ctx, () => {}, cp);
  const inst = 'C:\\x\\antigravity-updater\\pending\\setup.exe';
  cp.spawn(inst, ['--updated', '--force-run'], { detached: true });
  assert.deepStrictEqual(bridges, [{ relaunch: true }]);
  assert.deepStrictEqual(calls[0].args, ['--updated', '/S'], '去掉 --force-run 并加上 /S');
  assert.deepStrictEqual(calls[0].opts, { detached: true }, '其它参数原样传递');
  cp.spawn(inst, ['--updated', '/S']);
  assert.strictEqual(bridges.length, 1, '不重复启动');
  // 无关进程不受影响
  cp.execFile('git', ['status']);
  assert.deepStrictEqual(calls[2], { file: 'git', args: ['status'] });
});

test('兜底钩子：衔接脚本启动失败时安装器参数完全不变', () => {
  const { hookInstallerSpawn } = require('../src/main/updater.js');
  const calls = [];
  const cp = { spawn: (file, args) => (calls.push(args), {}) };
  hookInstallerSpawn({ bridgeStarted: false, spawnBridge: () => false }, () => {}, cp);
  cp.spawn('C:\\x\\pending\\setup.exe', ['--updated', '--force-run']);
  assert.deepStrictEqual(calls[0], ['--updated', '--force-run']);
});

test('兜底钩子：真实 child_process 的所有调用形式照常工作（回调、promisify、省略参数）', async () => {
  const { hookInstallerSpawn } = require('../src/main/updater.js');
  const util = require('util');
  // 用真实模块的副本：不污染本进程的 child_process
  const real = require('child_process');
  const cp = { spawn: real.spawn, execFile: real.execFile };
  hookInstallerSpawn({ bridgeStarted: false, spawnBridge: () => false }, () => {}, cp);
  const node = process.execPath;
  const script = ['-e', 'process.stdout.write("out");process.stderr.write("err")'];

  // execFile(file, args, options, callback)：回调在第 4 个参数
  const r1 = await new Promise((resolve, reject) => {
    cp.execFile(node, script, { encoding: 'utf8' }, (err, stdout, stderr) => (err ? reject(err) : resolve({ stdout, stderr })));
  });
  assert.deepStrictEqual(r1, { stdout: 'out', stderr: 'err' });

  // execFile(file, args, callback)
  const r2 = await new Promise((resolve) => cp.execFile(node, script, (err, stdout) => resolve(stdout)));
  assert.strictEqual(String(r2), 'out');

  // execFile(file, callback)：没有 args
  const r3 = await new Promise((resolve) => cp.execFile(node, (err) => resolve(err)).stdin.end());
  assert.ok(r3 === null || r3 instanceof Error);

  // util.promisify(execFile) 仍然得到 { stdout, stderr }，失败时 reject 并带输出
  const pExec = util.promisify(cp.execFile);
  const r4 = pExec(node, script);
  assert.ok(r4.child && typeof r4.child.pid === 'number', 'promise.child 保留');
  assert.deepStrictEqual(await r4, { stdout: 'out', stderr: 'err' });
  await assert.rejects(pExec(node, ['-e', 'process.stdout.write("x");process.exit(3)']), (e) => e.code === 3 && e.stdout === 'x');

  // spawn(file, options)：省略 args
  const child = cp.spawn(node, { stdio: 'ignore' });
  const code = await new Promise((resolve) => {
    child.on('exit', resolve);
    child.on('error', () => resolve('error'));
    setTimeout(() => child.kill(), 2000);
  });
  assert.notStrictEqual(code, 'error');
});

test('bridgeCommand：启动器真的会以分离方式启动目标程序，然后自己退出', async () => {
  const { bridgeCommand } = require('../src/main/updater.js');
  const { spawn } = require('child_process');
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'agy-br-'));
  const out = path.join(dir, 'out with space.txt');
  const code = "require('fs').writeFileSync(process.argv[1], JSON.stringify({ argv: process.argv.slice(2), runAsNode: process.env.ELECTRON_RUN_AS_NODE || null }))";
  const spec = bridgeCommand(process.execPath, process.execPath, ['-e', code, out, 'a "quoted" arg', 'C:\\x y\\z.ps1']);
  const launcher = spawn(spec.file, spec.args, spec.options);
  const exit = await new Promise((r) => launcher.on('exit', r));
  assert.strictEqual(exit, 0);
  for (let i = 0; i < 50 && !fs.existsSync(out); i++) await new Promise((r) => setTimeout(r, 100));
  const got = JSON.parse(fs.readFileSync(out, 'utf8'));
  assert.deepStrictEqual(got.argv, ['a "quoted" arg', 'C:\\x y\\z.ps1']);
  assert.strictEqual(got.runAsNode, null, '启动器不把 ELECTRON_RUN_AS_NODE 传给 PowerShell');
});
