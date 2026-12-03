'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const zlib = require('zlib');
const { execFileSync } = require('child_process');
const { extractFrom, looksLikeUi } = require('../src/extract-strings.js');

const BUNDLE = 'function A(){return(0,r.jsx)("div",{className:"flex items-center gap-2 px-3",children:[(0,r.jsx)("h2",{children:"Agent Manager"}),(0,r.jsx)(B,{label:"Open Agent Manager",placeholder:"Search agents…","aria-label":"Close"}),(0,r.jsx)("p",{children:"No agents are running right now."}),x?"Inbox":"Archived",(0,r.jsx)("span",{children:"isOpen"}),(0,r.jsx)("a",{href:"https://example.com/x.js",title:"Settings"})]})}';

test('从压缩后的 React 代码中提取界面文案，过滤 class、标识符、URL', () => {
  const s = new Set();
  extractFrom(BUNDLE, s);
  for (const t of ['Agent Manager', 'Open Agent Manager', 'Search agents…', 'Close', 'No agents are running right now.', 'Settings']) assert.ok(s.has(t), `缺少 ${t}`);
  assert.ok(![...s].some((t) => /flex items-center|isOpen|https:/.test(t)), [...s].join(' | '));
  assert.ok(!looksLikeUi('bg-secondary text-foreground'));
  assert.ok(!looksLikeUi('someIdentifier'));
});

test('扫描缓存目录（含 gzip 压缩缓存）并只输出词典里没有的文案', () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'agy-ex-'));
  const cache = path.join(dir, 'ud', 'Cache', 'Cache_Data');
  fs.mkdirSync(cache, { recursive: true });
  fs.writeFileSync(path.join(cache, 'f_000001'), Buffer.concat([Buffer.alloc(64, 1), zlib.gzipSync(BUNDLE.repeat(20))]));
  const out = path.join(dir, 'missing.json');
  execFileSync(process.execPath, [path.join(__dirname, '..', 'src', 'extract-strings.js'), '--user-data', path.join(dir, 'ud'), '--app-dir', path.join(dir, 'none'), '--out', out]);
  const r = JSON.parse(fs.readFileSync(out, 'utf8'));
  assert.ok(r.missing.includes('Agent Manager'));
  assert.ok(r.missing.includes('Open Agent Manager'));
  assert.ok(!r.missing.includes('Settings'), '词典已有的不输出');
  assert.ok(!r.missing.includes('Close'));
  assert.strictEqual(r.sources.length, 1);
});
