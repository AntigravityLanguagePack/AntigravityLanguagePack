'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');
const ROOT = path.join(__dirname, '..');
const msgs = JSON.parse(fs.readFileSync(path.join(ROOT, 'scripts', 'messages.json'), 'utf8'));

test('安装程序提示：10 种语言、键集一致、占位符一致', () => {
  assert.deepStrictEqual(Object.keys(msgs), ['en', 'zh-CN', 'zh-TW', 'ja', 'ko', 'es', 'fr', 'de', 'pt-BR', 'ru']);
  const keys = Object.keys(msgs.en).sort();
  for (const [lang, m] of Object.entries(msgs)) {
    assert.deepStrictEqual(Object.keys(m).sort(), keys, `${lang} 键集不同`);
    for (const k of keys) {
      assert.ok(m[k] && m[k].trim(), `${lang}.${k} 为空`);
      assert.strictEqual(m[k].includes('{0}'), msgs.en[k].includes('{0}'), `${lang}.${k} 占位符不一致`);
    }
  }
});

test('macOS 提示文件与 messages.json 同步（运行 node tools/gen-messages.js）', () => {
  for (const [lang, m] of Object.entries(msgs)) {
    const sh = fs.readFileSync(path.join(ROOT, 'scripts', 'macos', 'messages', `${lang}.sh`), 'utf8');
    for (const k of Object.keys(m)) assert.ok(sh.includes(`M_${k}=`), `${lang}.sh 缺少 ${k}`);
  }
});
