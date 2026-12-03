#!/usr/bin/env bash
# 用 PowerShell 7 在 Linux 上跑一遍安装 / 重装 / 运行中拒绝 / 更新衔接 / 卸载 全流程。
# 用法：PWSH=/path/to/pwsh bash test/e2e/ps-test.sh
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PWSH="${PWSH:-pwsh}"
W="$(mktemp -d)"
export LOCALAPPDATA="$W/LocalAppData"
APP="$LOCALAPPDATA/Programs/antigravity"
DATA="$LOCALAPPDATA/agy-i18n"
# 测试中绝不访问真实的 GitHub：自动更新指向一个不存在的本地地址，需要时再换成本地测试服务器
export AGY_I18N_UPDATE_API="http://127.0.0.1:9/latest.json"
export NO_PROXY="127.0.0.1,localhost${NO_PROXY:+,$NO_PROXY}" no_proxy="127.0.0.1,localhost${no_proxy:+,$no_proxy}"
mkdir -p "$APP/resources"
pass=0; fail=0
ok() { echo "✔ $1"; pass=$((pass+1)); }
bad() { echo "✘ $1"; fail=$((fail+1)); }
sha() { sha256sum "$1" | cut -d' ' -f1; }
pkg_v() { node -p "require('$1/package.json').version"; }

make_asar() { # $1 = version
  local s="$W/src-$1"; mkdir -p "$s/dist"
  echo "{\"name\":\"antigravity\",\"version\":\"$1\",\"main\":\"dist/main.js\"}" > "$s/package.json"
  printf '"use strict";\nconsole.log("app %s");\n' "$1" > "$s/dist/main.js"
  node -e "require('$ROOT/node_modules/@electron/asar').createPackage('$s','$APP/resources/app.asar').then(()=>{})"
}

# 假 Antigravity.exe：ELECTRON_RUN_AS_NODE=1 时当 node 用；否则记录"被启动"。内含真实格式的 fuse 区块（RunAsNode=1）
cat > "$APP/Antigravity.exe" <<EOF
#!/usr/bin/env bash
# fuse: $(printf 'dL7pKGdnNz796PbbjQWNKmHXBZaB9tsX\x01\x09100r00001')
if [ "\${ELECTRON_RUN_AS_NODE:-}" = "1" ]; then exec node "\$@"; fi
echo launched >> "$W/launched.txt"
EOF
chmod +x "$APP/Antigravity.exe"

make_asar 2.31.2
ORIG=$(sha "$APP/resources/app.asar")

# 1) 安装
"$PWSH" -NoProfile -File "${PKG:-$ROOT}/scripts/install.ps1" -NonInteractive -Locale zh-CN > "$W/i1.txt" 2>&1; c=$?
[ $c -eq 0 ] && grep -q '安装完成' "$W/i1.txt" && ok "install.ps1 安装成功" || { bad "install.ps1 安装 (exit $c)"; cat "$W/i1.txt"; }
[ -f "$LOCALAPPDATA/agy-i18n/cli.js" ] && [ -f "$LOCALAPPDATA/agy-i18n/dist/payload/preload.bundle.js" ] && ok "语言包已复制到 %LOCALAPPDATA%\\agy-i18n" || bad "数据目录缺文件"
[ "$(sha "$APP/resources/app.asar")" != "$ORIG" ] && ok "app.asar 已打补丁" || bad "app.asar 未变化"
node "$ROOT/cli.js" status --app-dir "$APP" --json | grep -q '"patched":true' && ok "status 显示已安装" || bad "status"

# 2) 重复安装：幂等
"$PWSH" -NoProfile -File "${PKG:-$ROOT}/scripts/install.ps1" -NonInteractive > "$W/i2.txt" 2>&1
grep -q '无需改动' "$W/i2.txt" && ok "重复安装幂等" || { bad "重复安装"; cat "$W/i2.txt"; }

# 3) Antigravity 运行中：拒绝修改，绝不结束进程
cp "$(command -v node)" "$APP/Antigravity-helper"; "$APP/Antigravity-helper" -e "setTimeout(()=>{},30000)" & SP=$!; sleep 1
before=$(sha "$APP/resources/app.asar")
"$PWSH" -NoProfile -File "$LOCALAPPDATA/agy-i18n/scripts/uninstall.ps1" -NonInteractive > "$W/u0.txt" 2>&1; c=$?
[ $c -eq 3 ] && [ "$(sha "$APP/resources/app.asar")" = "$before" ] && kill -0 $SP 2>/dev/null && ok "Antigravity 运行中：拒绝修改且未结束其进程" || { bad "运行中处理 (exit $c)"; cat "$W/u0.txt"; }
kill $SP 2>/dev/null; wait $SP 2>/dev/null; rm -f "$APP/Antigravity-helper"

# 4) 模拟自动更新：安装器换上新版 app.asar 后，衔接脚本重新打补丁并重启
PATCHED=$(sha "$APP/resources/app.asar")
make_asar 2.32.0
NEWORIG=$(sha "$APP/resources/app.asar")
"$PWSH" -NoProfile -File "$LOCALAPPDATA/agy-i18n/scripts/repatch-after-update.ps1" -AppDir "$APP" -DataDir "$LOCALAPPDATA/agy-i18n" -OldHash "$PATCHED" -ParentPid 0 -Relaunch 1 -TimeoutMinutes 1 > "$W/r.txt" 2>&1
node "$ROOT/cli.js" status --app-dir "$APP" --json > "$W/s.json"
grep -q '"patched":true' "$W/s.json" && grep -q '"appVersion":"2.32.0"' "$W/s.json" && ok "更新后自动重新打补丁（新版本 2.32.0）" || { bad "更新衔接"; cat "$W/r.txt" "$W/s.json"; cat "$LOCALAPPDATA/agy-i18n/logs/update.log" 2>/dev/null; }
[ -f "$W/launched.txt" ] && ok "更新完成后重新启动了 Antigravity" || bad "未重启"
grep -q 'repatch: ok=True' "$LOCALAPPDATA/agy-i18n/logs/update.log" && ok "update.log 记录了衔接过程" || { bad "update.log"; cat "$LOCALAPPDATA/agy-i18n/logs/update.log"; }

# 4b) 自动修复（任务计划触发的 auto-heal.ps1）
HEAL="$LOCALAPPDATA/agy-i18n/scripts/auto-heal.ps1"
before=$(sha "$APP/resources/app.asar")
"$PWSH" -NoProfile -File "$HEAL" > "$W/h0.txt" 2>&1
[ "$(sha "$APP/resources/app.asar")" = "$before" ] && ! grep -q missing "$LOCALAPPDATA/agy-i18n/logs/heal.log" 2>/dev/null && ok "自动修复：补丁还在时直接退出，不做任何改动" || { bad "自动修复快速路径"; cat "$W/h0.txt"; }
make_asar 2.33.0
"$PWSH" -NoProfile -File "$HEAL" > "$W/h1.txt" 2>&1
S=$(node "$ROOT/cli.js" status --app-dir "$APP" --json)
echo "$S" | grep -q '"patched":true' && echo "$S" | grep -q '"appVersion":"2.33.0"' && ok "自动修复：手动覆盖安装新版后自动装回语言包" || { bad "自动修复（未运行）"; cat "$W/h1.txt"; cat "$LOCALAPPDATA/agy-i18n/logs/heal.log"; }
make_asar 2.34.0
cp "$(command -v node)" "$APP/Antigravity-helper"; "$APP/Antigravity-helper" -e "setTimeout(()=>{},30000)" & SP=$!; sleep 1
"$PWSH" -NoProfile -File "$HEAL" -MaxWaitMinutes 1 -PollSeconds 1 > "$W/h2.txt" 2>&1 & HP=$!
sleep 6
alive=0; kill -0 $SP 2>/dev/null && alive=1
node "$ROOT/cli.js" status --app-dir "$APP" --json | grep -q '"patched":false' && waited=1 || waited=0
kill $SP 2>/dev/null; wait $SP 2>/dev/null; rm -f "$APP/Antigravity-helper"
wait $HP
S=$(node "$ROOT/cli.js" status --app-dir "$APP" --json)
[ $alive -eq 1 ] && [ $waited -eq 1 ] && echo "$S" | grep -q '"patched":true' && echo "$S" | grep -q '"appVersion":"2.34.0"' && grep -q 'waiting for Antigravity to exit' "$LOCALAPPDATA/agy-i18n/logs/heal.log" && ok "自动修复：Antigravity 运行中时等待其退出后再装，且不结束进程" || { bad "自动修复（运行中）alive=$alive waited=$waited"; cat "$W/h2.txt"; cat "$LOCALAPPDATA/agy-i18n/logs/heal.log"; }
NEWORIG=$(node -e "
const p=require('$ROOT/src/patcher/patch.js');const a=require('$ROOT/src/patcher/asar.js');
const f='$APP/resources/app.asar';const i=a.readHeader(f);console.log(p.getMarker(f,i).originalSha256)")

# 安装后清理下载的安装包（从"下载"文件夹里解压出的安装包运行）
. "$ROOT/test/e2e/update-lib.sh"
DL="$W/Downloads"; make_download_dir "$DL" windows
# Antigravity 退出后残留的 Node 模式辅助进程（sidecar）：不算"Antigravity 正在运行"
mkdir -p "$W/sidecar"; echo 'setTimeout(()=>{},30000)' > "$W/sidecar/main.mjs"
cp "$(command -v node)" "$APP/Antigravity-sidecar"; "$APP/Antigravity-sidecar" "$W/sidecar/main.mjs" & SC=$!; sleep 1
"$PWSH" -NoProfile -File "$DATA/scripts/uninstall.ps1" -NonInteractive -KeepFiles > "$W/sc0.txt" 2>&1; c=$?
[ $c -eq 0 ] && kill -0 $SC 2>/dev/null && ok "残留的 sidecar 辅助进程不算 Antigravity 在运行（可以卸载/安装，且不结束它）" || { bad "sidecar 被当成正在运行 (exit $c)"; cat "$W/sc0.txt"; }
"$PWSH" -NoProfile -File "$DL/agy-i18n-9.0.1/scripts/install.ps1" -NonInteractive -Locale zh-CN > "$W/c1.txt" 2>&1
kill $SC 2>/dev/null; wait $SC 2>/dev/null; rm -f "$APP/Antigravity-sidecar"
grep -q '安装完成' "$W/c1.txt" && ok "sidecar 残留时也能安装" || { bad "sidecar 残留时安装"; cat "$W/c1.txt"; }
grep -q '已删除旧的安装包' "$W/c1.txt" && grep -q '自动删除' "$W/c1.txt" && ok "清理：安装程序提示了清理结果" || { bad "清理提示"; cat "$W/c1.txt"; }
check_download_dir "$DL" windows
grep -Eq '"autoUpdate": *true' "$DATA/settings.json" && ok "settings.json 默认开启自动更新" || { bad "autoUpdate 设置"; cat "$DATA/settings.json"; }

# 自动更新（任务计划触发的 auto-heal.ps1 检查 GitHub 最新版本）
SRV="$W/server"; start_update_server "$SRV"
make_update_pkg 9.1.0 windows "$SRV"
write_latest 9.1.0 windows "$SRV" "$(printf '0%.0s' $(seq 64))"
rm -f "$DATA/updates/last-check"
"$PWSH" -NoProfile -File "$HEAL" > "$W/s0.txt" 2>&1
[ "$(pkg_v "$DATA")" != "9.1.0" ] && grep -q 'SHA-256 mismatch' "$DATA/logs/self-update.log" && [ -z "$(ls "$DATA/updates" | grep agy-i18n)" ] && ok "自动更新：校验值不符时不安装并删除下载" || { bad "校验失败处理"; cat "$W/s0.txt" "$DATA/logs/self-update.log"; ls -la "$DATA/updates"; }
n=$(wc -l < "$SRV/requests.log")
"$PWSH" -NoProfile -File "$HEAL" > /dev/null 2>&1
[ "$(wc -l < "$SRV/requests.log")" = "$n" ] && ok "自动更新：12 小时内不重复联网检查" || bad "重复检查"
make_update_pkg 9.1.0 windows "$SRV"; rm -f "$DATA/updates/last-check"
cp "$(command -v node)" "$APP/Antigravity-helper"; "$APP/Antigravity-helper" -e "setTimeout(()=>{},30000)" & SP=$!; sleep 1
"$PWSH" -NoProfile -File "$HEAL" > "$W/s1.txt" 2>&1
alive=0; kill -0 $SP 2>/dev/null && alive=1
[ $alive -eq 1 ] && [ "$(pkg_v "$DATA")" != "9.1.0" ] && [ -f "$DATA/updates/agy-i18n-9.1.0/.verified" ] && ok "自动更新：Antigravity 运行中只下载，不安装、不结束进程" || { bad "运行中更新 alive=$alive"; cat "$W/s1.txt" "$DATA/logs/self-update.log"; }
kill $SP 2>/dev/null; wait $SP 2>/dev/null; rm -f "$APP/Antigravity-helper"
"$PWSH" -NoProfile -File "$HEAL" > "$W/s2.txt" 2>&1
S=$(node "$ROOT/cli.js" status --app-dir "$APP" --json)
[ "$(pkg_v "$DATA")" = "9.1.0" ] && echo "$S" | grep -q '"payloadVersion":"9.1.0"' && grep -q 'updated to v9.1.0' "$DATA/logs/self-update.log" && ok "自动更新：Antigravity 退出后安装了新版本 9.1.0" || { bad "自动更新安装"; cat "$W/s2.txt" "$DATA/logs/self-update.log"; echo "$S"; }
[ -z "$(ls "$DATA/updates" | grep -v last-check)" ] && ok "自动更新：安装后删除了下载的文件" || { bad "更新残留"; ls -la "$DATA/updates"; }
grep -Eq '"uiLang": *"zh-CN"' "$DATA/settings.json" && grep -Eq '"locale": *"zh-CN"' "$DATA/settings.json" && ok "自动更新：保留语言设置" || { bad "语言设置"; cat "$DATA/settings.json"; }
rm -f "$DATA/updates/last-check"
"$PWSH" -NoProfile -File "$HEAL" > /dev/null 2>&1
grep -q 'up to date (installed v9.1.0, latest v9.1.0)' "$DATA/logs/self-update.log" && ok "自动更新：已是最新时不做改动" || { bad "最新版本判断"; cat "$DATA/logs/self-update.log"; }
node -e "const f=process.argv[1],fs=require('fs');const s=JSON.parse(fs.readFileSync(f,'utf8').replace(/^﻿/,''));s.autoUpdate=false;fs.writeFileSync(f,JSON.stringify(s))" "$DATA/settings.json"
rm -f "$DATA/updates/last-check"
n=$(wc -l < "$SRV/requests.log")
"$PWSH" -NoProfile -File "$HEAL" > /dev/null 2>&1
[ "$(wc -l < "$SRV/requests.log")" = "$n" ] && ok "自动更新：autoUpdate=false 时不联网" || bad "关闭自动更新无效"
kill $UPDATE_SERVER_PID 2>/dev/null; wait $UPDATE_SERVER_PID 2>/dev/null

# 5) 卸载：逐字节还原（新版本的原版）并删除数据目录
"$PWSH" -NoProfile -File "$LOCALAPPDATA/agy-i18n/scripts/uninstall.ps1" -NonInteractive > "$W/u1.txt" 2>&1; c=$?
[ $c -eq 0 ] && [ "$(sha "$APP/resources/app.asar")" = "$NEWORIG" ] && ok "uninstall.ps1 逐字节还原原版" || { bad "卸载 (exit $c)"; cat "$W/u1.txt"; }
[ ! -d "$LOCALAPPDATA/agy-i18n" ] && ok "已删除数据目录" || bad "数据目录仍在"

echo; echo "$pass 通过, $fail 失败"
rm -rf "$W"
[ $fail -eq 0 ]
