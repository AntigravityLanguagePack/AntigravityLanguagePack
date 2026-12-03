'use strict';
/**
 * 把翻译工作目录中的结果合并进 locales/<code>.json。
 *   node tools/merge-l10n.js <工作目录>
 * 工作目录结构：<code>-1/out.json、<code>-2/out.json、<code>-1/templates.json、supp-X/<code>.json（X 为 a/b/c）
 * 已有的 locales（zh-CN / zh-TW）只合并补充词条。
 */
const fs = require('fs');
const path = require('path');
const { META } = require('./make-locale.js');
const { compileTemplate } = require('../src/shared/matcher.js');

const W = process.argv[2];
const ROOT = path.join(__dirname, '..');
const readJson = (p) => (fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')) : null);

function placeholders(s) {
  return (s.match(/\{[a-z]\d?\}/g) || []).sort().join(',');
}

for (const code of Object.keys(META)) {
  const file = path.join(ROOT, 'locales', `${code}.json`);
  const existing = readJson(file);
  const strings = existing ? Object.assign({}, existing.strings) : {};
  for (const part of [`${code}-1/out.json`, `${code}-2/out.json`]) {
    const d = readJson(path.join(W, part));
    if (d) for (const [k, v] of Object.entries(d)) if (typeof v === 'string' && v && v !== k) strings[k] = v;
  }
  for (const dir of fs.readdirSync(W).filter((n) => n.startsWith('supp-'))) {
    const d = readJson(path.join(W, dir, `${code}.json`));
    if (d) for (const [k, v] of Object.entries(d)) if (typeof v === 'string' && v && v !== k) strings[k] = v;
  }
  delete strings.Swarm;
  let templates = existing ? existing.templates : [];
  const t = readJson(path.join(W, `${code}-1/templates.json`));
  if (t) {
    templates = t.filter((x) => x && x.en && x.tr && placeholders(x.en.replace(/\[[a-z]+\]/g, '')) === placeholders(x.tr));
    for (const x of templates) compileTemplate(x.en);
  }
  if (!Object.keys(strings).length) continue;
  const sorted = {};
  for (const k of Object.keys(strings).sort((a, b) => a.localeCompare(b, 'en'))) sorted[k] = strings[k];
  const meta = Object.assign({}, META[code]);
  fs.writeFileSync(file, `${JSON.stringify({ meta, strings: sorted, templates }, null, 1)}\n`);
  process.stdout.write(`${code}: ${Object.keys(sorted).length} strings, ${templates.length} templates\n`);
}
