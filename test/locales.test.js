'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');
const { Matcher, compileTemplate } = require('../src/shared/matcher.js');

const DIR = path.join(__dirname, '..', 'locales');
const codes = fs.readdirSync(DIR).filter((n) => n.endsWith('.json')).map((n) => n.replace(/\.json$/, ''));
const ph = (s) => (s.match(/\{[a-z]\d?\}/g) || []).sort().join(',');

test('提供 9 种界面语言', () => {
  assert.deepStrictEqual(codes.sort(), ['de', 'es', 'fr', 'ja', 'ko', 'pt-BR', 'ru', 'zh-CN', 'zh-TW']);
});

for (const code of codes) {
  test(`${code}：元数据、词条、模板完整有效`, () => {
    const d = JSON.parse(fs.readFileSync(path.join(DIR, `${code}.json`), 'utf8'));
    const m = d.meta;
    assert.strictEqual(m.code, code);
    for (const k of ['name', 'htmlLang', 'pickerTitle', 'pickerDescription', 'systemOption']) assert.ok(m[k], `缺少 meta.${k}`);
    for (const k of ['s', 'm', 'h', 'd']) assert.ok(m.units && m.units[k], `缺少时长单位 ${k}`);
    const keys = Object.keys(d.strings);
    assert.ok(keys.length > 4000, `${code} 只有 ${keys.length} 条`);
    for (const [k, v] of Object.entries(d.strings)) {
      assert.ok(typeof v === 'string' && v.trim(), `空译文: ${k}`);
      assert.notStrictEqual(v, k, `译文与原文相同: ${k}`);
      assert.strictEqual((v.match(/\n/g) || []).length, (k.match(/\n/g) || []).length, `换行数不一致: ${k}`);
    }
    assert.ok(!('Swarm' in d.strings), 'Swarm 插件名不应翻译');
    assert.strictEqual(d.templates.length, 127);
    for (const t of d.templates) {
      compileTemplate(t.en);
      assert.strictEqual(ph(t.tr), ph(t.en.replace(/\[[a-z]+\]/g, '')), `占位符不一致: ${t.en}`);
    }
    const mm = new Matcher(d);
    assert.ok(mm.translate('Settings'));
    assert.ok(mm.translate('Prevent sleep'), '大小写变体应能命中');
    assert.match(mm.translate('3 agents running'), /3/);
    assert.strictEqual(mm.translate('Read the README and fix the bug'), null);
  });
}
