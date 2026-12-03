#!/usr/bin/env node
'use strict';
/**
 * 从本机 Antigravity 的界面代码中提取界面文案，找出词典里还没有的（新版本新增的）。
 * 只读：不修改任何文件。
 *
 *   node src/extract-strings.js [--app-dir <安装目录>] [--user-data <用户数据目录>] [--out <输出文件>]
 *
 * 扫描来源：
 *   1. <用户数据目录>/Cache/Cache_Data/*    —— 主界面（由 language_server 提供）的 JS 缓存
 *   2. app.asar 内的 dist/*.js              —— 菜单、托盘、对话框等原生界面
 * 输出：JSON { generatedAt, sources, total, missing: [ "英文原文", ... ] }
 */
process.noAsar = true;
const fs = (() => {
  try {
    return require('original-fs');
  } catch (_) {
    return require('fs');
  }
})();
const path = require('path');
const os = require('os');
const zlib = require('zlib');

// 界面文案常见的属性名：JSX children / label / title / placeholder / aria-label …
const KEYED = /(?:children|label|title|placeholder|description|tooltip|text|header|heading|subtitle|subheading|message|emptyText|emptyMessage|buttonText|confirmText|cancelText|helperText|hint|caption|summary|"aria-label"|ariaLabel|alt)\s*:\s*"((?:[^"\\\n]|\\.){2,400})"/g;
// 返回字符串字面量的 JSX：(0,x.jsx)("span",{children:"..."}) 已被 KEYED 覆盖；另收集数组/三元中的句子
const SENTENCE = /"([A-Z][a-z]+(?:[ '\-][A-Za-z0-9'’,.()&:\-]+){1,30}[.?!…:]?)"/g;

function unescape(s) {
  try {
    return JSON.parse(`"${s}"`);
  } catch (_) {
    return s;
  }
}

/** 粗筛：像界面文案，而不是 CSS class、标识符、路径、URL、代码 */
function looksLikeUi(s) {
  const t = s.trim();
  if (t.length < 2 || t.length > 400) return false;
  if (!/[A-Za-z]{2}/.test(t)) return false;
  if (/^[a-z0-9_.\-/:@#]+$/.test(t)) return false; // 全小写标识符 / 路径
  if (/[{}<>=;\\$`|]|=>|\bfunction\b|\breturn\b/.test(t)) return false; // 代码
  if (/^https?:|www\.|\.(js|ts|css|json|png|svg|html)\b/i.test(t)) return false;
  if (/^[\w-]+(\s+[\w:\-/[\].%]+)+$/.test(t) && /(^|\s)(flex|grid|text-|bg-|px-|py-|p-|m-|w-|h-|rounded|border|items-|justify-|gap-|hover:|dark:)/.test(t)) return false; // Tailwind
  if (/^[A-Z0-9_]+$/.test(t)) return false; // 常量名
  if (/^[a-z]+[A-Z]\w*$/.test(t)) return false; // camelCase
  if (!/^[A-Z0-9"'“(@+]/.test(t) && !/\s/.test(t)) return false; // 单个小写词
  return true;
}

function decodeMaybe(buf) {
  const out = [buf];
  try {
    if (buf[0] === 0x1f && buf[1] === 0x8b) out.push(zlib.gunzipSync(buf));
  } catch (_) {
    /* ignore */
  }
  // Chromium 简单缓存：正文前有头部，压缩流不一定在开头——查找 gzip 魔数
  const gz = buf.indexOf(Buffer.from([0x1f, 0x8b, 0x08]));
  if (gz > 0) {
    try {
      out.push(zlib.gunzipSync(buf.subarray(gz)));
    } catch (_) {
      /* ignore */
    }
  }
  try {
    out.push(zlib.brotliDecompressSync(buf));
  } catch (_) {
    /* ignore */
  }
  return out;
}

function extractFrom(text, into) {
  for (const re of [KEYED, SENTENCE]) {
    re.lastIndex = 0;
    let m;
    while ((m = re.exec(text))) {
      const s = unescape(m[1]);
      if (looksLikeUi(s)) into.add(s.trim());
    }
  }
}

function defaultUserData() {
  if (process.platform === 'win32') return path.join(process.env.APPDATA || '', 'Antigravity');
  if (process.platform === 'darwin') return path.join(os.homedir(), 'Library', 'Application Support', 'Antigravity');
  return path.join(os.homedir(), '.config', 'Antigravity');
}

function scanCache(dir, found, sources) {
  let names = [];
  try {
    names = fs.readdirSync(dir);
  } catch (_) {
    return;
  }
  for (const n of names) {
    const p = path.join(dir, n);
    let st;
    try {
      st = fs.statSync(p);
    } catch (_) {
      continue;
    }
    if (!st.isFile() || st.size < 64 || st.size > 80 * 1024 * 1024) continue;
    const buf = fs.readFileSync(p);
    let hit = false;
    for (const b of decodeMaybe(buf)) {
      const text = b.toString('utf8');
      // 只看像界面 JS 的内容（React 组件）
      if (!/jsx|createElement|children:/.test(text)) continue;
      const before = found.size;
      extractFrom(text, found);
      if (found.size > before) hit = true;
    }
    if (hit) sources.push(p);
  }
}

function scanAsar(appDir, found, sources) {
  const platform = require('./patcher/platform.js');
  const asar = require('./patcher/asar.js');
  const lay = platform.layout(appDir);
  if (!fs.existsSync(lay.asarPath)) return;
  const info = asar.readHeader(lay.asarPath);
  for (const f of asar.listFiles(info.header)) {
    if (!/^dist\/[^/]+\.js$/.test(f)) continue;
    const buf = asar.readFile(lay.asarPath, info, f);
    if (!buf) continue;
    const before = found.size;
    extractFrom(buf.toString('utf8'), found);
    if (found.size > before) sources.push(`app.asar/${f}`);
  }
}

function main() {
  const args = {};
  const argv = process.argv.slice(2);
  for (let i = 0; i < argv.length; i++) if (argv[i].startsWith('--')) args[argv[i].slice(2)] = argv[i + 1] && !argv[i + 1].startsWith('--') ? argv[++i] : true;
  const platform = require('./patcher/platform.js');
  const appDir = args['app-dir'] || platform.defaultAppDir();
  const userData = args['user-data'] || defaultUserData();
  const out = args.out || path.join(os.homedir(), 'Desktop', 'agy-missing-strings.json');

  const found = new Set();
  const sources = [];
  scanCache(path.join(userData, 'Cache', 'Cache_Data'), found, sources);
  scanCache(path.join(userData, 'Code Cache', 'js'), found, sources);
  if (appDir) scanAsar(appDir, found, sources);

  // 与词典比对（大小写不同的多词短语视为已有）
  const { Matcher } = require('./shared/matcher.js');
  const zh = new Matcher(JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'locales', 'zh-CN.json'), 'utf8')));
  const missing = Array.from(found)
    .filter((s) => zh.translate(s) == null)
    .sort((a, b) => a.localeCompare(b, 'en'));

  const result = { generatedAt: new Date().toISOString(), sources, total: found.size, missing };
  try {
    fs.mkdirSync(path.dirname(out), { recursive: true });
  } catch (_) {
    /* ignore */
  }
  fs.writeFileSync(out, JSON.stringify(result, null, 1));
  process.stdout.write(`扫描到 ${found.size} 条界面文案，其中 ${missing.length} 条词典里还没有。\n已保存到：${out}\n`);
  if (!sources.length) process.stdout.write('提示：没有找到界面缓存。请先打开 Antigravity 并进入设置、智能体面板等页面，再运行一次。\n');
}

if (require.main === module) main();
module.exports = { extractFrom, looksLikeUi };
