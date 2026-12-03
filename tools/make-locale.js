'use strict';
/**
 * 组装 locales/<code>.json：
 *   node tools/make-locale.js <code> <strings.json> <templates.json>
 * meta 来自下面的 META 表；strings 中值为 null 的条目会被丢弃。
 */
const fs = require('fs');
const path = require('path');
const { compileTemplate } = require('../src/shared/matcher.js');

const META = {
  'zh-CN': {
    code: 'zh-CN',
    name: '简体中文',
    htmlLang: 'zh-CN',
    fontFallback: ['Microsoft YaHei UI', 'Microsoft YaHei', 'PingFang SC', 'Noto Sans CJK SC', 'Source Han Sans SC'],
    pickerTitle: '显示语言',
    pickerDescription: 'Antigravity 界面使用的语言，切换后立即生效。',
    systemOption: '跟随系统',
    punctuation: { ':': '：', '…': '…', '...': '…' },
    units: { s: '秒', m: '分钟', h: '小时', d: '天', w: '周', mo: '个月', y: '年', less: '不到 {v}', join: ' ' },
  },
  'zh-TW': {
    code: 'zh-TW',
    name: '繁體中文',
    htmlLang: 'zh-TW',
    fontFallback: ['Microsoft JhengHei UI', 'Microsoft JhengHei', 'PingFang TC', 'Noto Sans CJK TC', 'Source Han Sans TC'],
    pickerTitle: '顯示語言',
    pickerDescription: 'Antigravity 介面使用的語言，切換後立即生效。',
    systemOption: '跟隨系統',
    punctuation: { ':': '：', '…': '…', '...': '…' },
    units: { s: '秒', m: '分鐘', h: '小時', d: '天', w: '週', mo: '個月', y: '年', less: '不到 {v}', join: ' ' },
  },
  ja: {
    code: 'ja', name: '日本語', htmlLang: 'ja',
    fontFallback: ['Yu Gothic UI', 'Meiryo UI', 'Hiragino Sans', 'Noto Sans CJK JP'],
    pickerTitle: '表示言語', pickerDescription: 'Antigravity の表示言語を選択します。すぐに反映されます。', systemOption: 'システムの言語',
    punctuation: { ':': '：', '…': '…', '...': '…' },
    units: { s: '秒', m: '分', h: '時間', d: '日', w: '週間', mo: 'か月', y: '年', less: '{v}未満', join: ' ', space: false },
  },
  ko: {
    code: 'ko', name: '한국어', htmlLang: 'ko',
    fontFallback: ['Malgun Gothic', 'Apple SD Gothic Neo', 'Noto Sans CJK KR'],
    pickerTitle: '표시 언어', pickerDescription: 'Antigravity 인터페이스 언어를 선택합니다. 바로 적용됩니다.', systemOption: '시스템 언어 사용',
    punctuation: { ':': ':', '…': '…', '...': '…' },
    units: { s: '초', m: '분', h: '시간', d: '일', w: '주', mo: '개월', y: '년', less: '{v} 미만', join: ' ', space: false },
  },
  es: {
    code: 'es', name: 'Español', htmlLang: 'es',
    pickerTitle: 'Idioma de la interfaz', pickerDescription: 'Elige el idioma de Antigravity. Se aplica al instante.', systemOption: 'Usar el idioma del sistema',
    punctuation: { ':': ':', '…': '…', '...': '…' },
    units: { s: 's', m: 'min', h: 'h', d: 'd', w: 'sem', mo: 'mes', y: 'a', less: 'menos de {v}', join: ' ' },
  },
  fr: {
    code: 'fr', name: 'Français', htmlLang: 'fr',
    pickerTitle: "Langue d'affichage", pickerDescription: "Choisissez la langue de l'interface d'Antigravity. Appliquée immédiatement.", systemOption: 'Utiliser la langue du système',
    punctuation: { ':': ' :', '…': '…', '...': '…' },
    units: { s: 's', m: 'min', h: 'h', d: 'j', w: 'sem.', mo: 'mois', y: 'an', less: 'moins de {v}', join: ' ' },
  },
  de: {
    code: 'de', name: 'Deutsch', htmlLang: 'de',
    pickerTitle: 'Anzeigesprache', pickerDescription: 'Sprache der Antigravity-Oberfläche wählen. Wird sofort übernommen.', systemOption: 'Systemsprache verwenden',
    punctuation: { ':': ':', '…': '…', '...': '…' },
    units: { s: 'Sek.', m: 'Min.', h: 'Std.', d: 'T.', w: 'Wo.', mo: 'Mon.', y: 'J.', less: 'weniger als {v}', join: ' ' },
  },
  'pt-BR': {
    code: 'pt-BR', name: 'Português (Brasil)', htmlLang: 'pt-BR',
    pickerTitle: 'Idioma de exibição', pickerDescription: 'Escolha o idioma da interface do Antigravity. Aplicado na hora.', systemOption: 'Usar o idioma do sistema',
    punctuation: { ':': ':', '…': '…', '...': '…' },
    units: { s: 's', m: 'min', h: 'h', d: 'd', w: 'sem', mo: 'mês', y: 'ano', less: 'menos de {v}', join: ' ' },
  },
  ru: {
    code: 'ru', name: 'Русский', htmlLang: 'ru',
    pickerTitle: 'Язык интерфейса', pickerDescription: 'Выберите язык интерфейса Antigravity. Применяется сразу.', systemOption: 'Язык системы',
    punctuation: { ':': ':', '…': '…', '...': '…' },
    units: { s: 'с', m: 'мин', h: 'ч', d: 'д', w: 'нед.', mo: 'мес.', y: 'г.', less: 'менее {v}', join: ' ' },
  },
};

function make(code, stringsFile, templatesFile) {
  const meta = META[code];
  if (!meta) throw new Error(`未知语言 ${code}`);
  const raw = JSON.parse(fs.readFileSync(stringsFile, 'utf8'));
  const strings = {};
  for (const k of Object.keys(raw).sort((a, b) => a.localeCompare(b, 'en'))) {
    const v = raw[k];
    if (typeof v === 'string' && v && v !== k) strings[k] = v;
  }
  const templates = JSON.parse(fs.readFileSync(templatesFile, 'utf8'));
  for (const t of templates) compileTemplate(t.en); // 校验语法
  const out = { meta, strings, templates };
  const file = path.join(__dirname, '..', 'locales', `${code}.json`);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, `${JSON.stringify(out, null, 1)}\n`);
  return { file, strings: Object.keys(strings).length, templates: templates.length };
}

if (require.main === module) {
  const [code, s, t] = process.argv.slice(2);
  process.stdout.write(`${JSON.stringify(make(code, s, t))}\n`);
}

module.exports = { make, META };
