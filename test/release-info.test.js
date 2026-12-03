'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');
const { releaseInfo, parseVersion, compareVersions } = require('../src/release-info.js');

const SHA = 'ab'.repeat(32);
function release(tag, extra = {}) {
  const v = tag.replace(/^v/, '');
  return {
    tag_name: tag,
    draft: false,
    prerelease: false,
    assets: ['windows', 'macos'].map((p) => ({
      name: `agy-i18n-${v}-${p}.zip`,
      digest: `sha256:${SHA}`,
      browser_download_url: `https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases/download/${tag}/agy-i18n-${v}-${p}.zip`,
    })),
    ...extra,
  };
}

test('版本号解析与比较', () => {
  assert.deepStrictEqual(parseVersion('v1.4.10'), [1, 4, 10]);
  assert.strictEqual(parseVersion('1.5.0-beta.1'), null);
  assert.strictEqual(compareVersions([1, 4, 10], [1, 4, 9]), 1);
  assert.strictEqual(compareVersions([1, 4, 2], [1, 10, 0]), -1);
});

test('有新版本：返回对应平台的文件、地址和 SHA-256', () => {
  const r = releaseInfo(release('v1.4.10'), 'windows', '1.4.9');
  assert.strictEqual(r.update, true);
  assert.strictEqual(r.latest, '1.4.10');
  assert.strictEqual(r.asset, 'agy-i18n-1.4.10-windows.zip');
  assert.match(r.url, /\/v1\.4\.10\/agy-i18n-1\.4\.10-windows\.zip$/);
  assert.strictEqual(r.sha256, SHA);
  assert.strictEqual(releaseInfo(release('v1.4.10'), 'macos', '1.4.9').asset, 'agy-i18n-1.4.10-macos.zip');
});

test('已是最新或更新：不更新（绝不降级）', () => {
  assert.strictEqual(releaseInfo(release('v1.4.2'), 'windows', '1.4.2').update, false);
  assert.strictEqual(releaseInfo(release('v1.4.1'), 'windows', '1.4.2').update, false);
});

test('预发布、缺文件、缺校验值：不更新', () => {
  assert.strictEqual(releaseInfo(release('v2.0.0', { prerelease: true }), 'windows', '1.4.2').update, false);
  const noAsset = release('v2.0.0');
  noAsset.assets = noAsset.assets.filter((a) => !a.name.endsWith('windows.zip'));
  assert.deepStrictEqual(releaseInfo(noAsset, 'windows', '1.4.2'), { update: false, latest: '2.0.0', reason: 'NO_ASSET' });
  const noDigest = release('v2.0.0');
  noDigest.assets.forEach((a) => delete a.digest);
  assert.strictEqual(releaseInfo(noDigest, 'macos', '1.4.2').reason, 'NO_DIGEST');
  assert.throws(() => releaseInfo(release('nightly'), 'windows', '1.4.2'));
});

test('cli.js release-info 输出单行 JSON，当前版本取自 package.json', () => {
  const root = path.join(__dirname, '..');
  const cur = require('../package.json').version.split('.').map(Number);
  const f = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'agy-rel-')), 'latest.json');
  fs.writeFileSync(f, `﻿${JSON.stringify(release(`v${cur[0]}.${cur[1]}.${cur[2] + 1}`))}`);
  const out = execFileSync(process.execPath, [path.join(root, 'cli.js'), 'release-info', '--file', f, '--platform', 'windows', '--app-dir', '/nonexistent', '--json'], { encoding: 'utf8' });
  const r = JSON.parse(out.trim());
  assert.strictEqual(r.ok, true);
  assert.strictEqual(r.update, true);
  assert.strictEqual(r.version, require('../package.json').version);
  fs.writeFileSync(f, '{broken');
  let failed;
  try {
    execFileSync(process.execPath, [path.join(root, 'cli.js'), 'release-info', '--file', f, '--platform', 'windows', '--json'], { encoding: 'utf8' });
  } catch (e) {
    failed = JSON.parse(e.stdout.trim());
  }
  assert.strictEqual(failed && failed.ok, false);
});
