'use strict';
/**
 * 自动更新：解析 GitHub "latest release" API 的返回，判断是否有新版本、该下载哪个文件、校验值是多少。
 * 下载、校验、安装由平台脚本完成（Windows：scripts/common.ps1；macOS：scripts/macos/self-update.sh），
 * 它们会走系统代理；这里只做纯数据处理，便于测试。
 */

function parseVersion(v) {
  const m = /^v?(\d+)\.(\d+)\.(\d+)$/.exec(String(v || '').trim());
  return m ? m.slice(1).map(Number) : null;
}

function compareVersions(a, b) {
  for (let i = 0; i < 3; i++) if (a[i] !== b[i]) return a[i] > b[i] ? 1 : -1;
  return 0;
}

/**
 * @param {object} release  GET /repos/{owner}/{repo}/releases/latest 的 JSON
 * @param {'windows'|'macos'} platform
 * @param {string} current  当前安装的版本
 * @returns {{update:boolean, latest?:string, asset?:string, url?:string, sha256?:string, reason?:string}}
 */
function releaseInfo(release, platform, current) {
  if (platform !== 'windows' && platform !== 'macos') throw new Error(`unknown platform: ${platform}`);
  if (!release || typeof release !== 'object') throw new Error('invalid release data');
  if (release.draft || release.prerelease) return { update: false, reason: 'PRERELEASE' };
  const latest = parseVersion(release.tag_name);
  if (!latest) throw new Error(`invalid release tag: ${release.tag_name}`);
  const version = latest.join('.');
  const cur = parseVersion(current);
  if (cur && compareVersions(latest, cur) <= 0) return { update: false, latest: version };
  const name = `agy-i18n-${version}-${platform}.zip`;
  const asset = (Array.isArray(release.assets) ? release.assets : []).find((a) => a && a.name === name);
  if (!asset) return { update: false, latest: version, reason: 'NO_ASSET' };
  const digest = /^sha256:([0-9a-f]{64})$/i.exec(String(asset.digest || ''));
  // 没有校验值就不更新：宁可不装，也不装来源无法确认的文件
  if (!digest) return { update: false, latest: version, reason: 'NO_DIGEST' };
  const url = String(asset.browser_download_url || '');
  if (!/^https?:\/\//.test(url) || /["\s]/.test(url)) return { update: false, latest: version, reason: 'BAD_URL' };
  return { update: true, latest: version, asset: name, url, sha256: digest[1].toLowerCase() };
}

module.exports = { parseVersion, compareVersions, releaseInfo };
