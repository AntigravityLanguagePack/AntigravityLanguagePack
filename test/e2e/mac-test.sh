#!/usr/bin/env bash
# macOS 脚本全流程测试（可在 Linux 上用 bash 运行；模拟 Antigravity.app 目录结构）
# 用法：bash test/e2e/mac-test.sh   （可设 PKG=解压后的发布包目录）
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PKG="${PKG:-$ROOT}"
W="$(mktemp -d)"
export HOME="$W/home"; mkdir -p "$HOME"
export AGY_DATA_DIR="$HOME/Library/Application Support/agy-i18n"
# 测试中绝不访问真实的 GitHub：自动更新指向一个不存在的本地地址，需要时再换成本地测试服务器
export AGY_I18N_UPDATE_API="http://127.0.0.1:9/latest.json"
export NO_PROXY="127.0.0.1,localhost${NO_PROXY:+,$NO_PROXY}" no_proxy="127.0.0.1,localhost${no_proxy:+,$no_proxy}"
APP="$W/Applications/Antigravity.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Frameworks/Electron Framework.framework"
pass=0; fail=0
ok() { echo "✔ $1"; pass=$((pass+1)); }
bad() { echo "✘ $1"; fail=$((fail+1)); }
sha() { sha256sum "$1" | cut -d' ' -f1; }
pkg_v() { node -p "require('$1/package.json').version"; }
make_asar() {
  local s="$W/src-$1"; mkdir -p "$s/dist"
  echo "{\"name\":\"antigravity\",\"version\":\"$1\",\"main\":\"dist/main.js\"}" > "$s/package.json"
  printf '"use strict";\nconsole.log("app %s");\n' "$1" > "$s/dist/main.js"
  node -e "require('$ROOT/node_modules/@electron/asar').createPackage('$s','$APP/Contents/Resources/app.asar')"
}
cat > "$APP/Contents/MacOS/Antigravity" <<EOF
#!/usr/bin/env bash
if [ "\${ELECTRON_RUN_AS_NODE:-}" = "1" ]; then exec node "\$@"; fi
echo launched >> "$W/launched.txt"
EOF
chmod +x "$APP/Contents/MacOS/Antigravity"
printf 'framework... dL7pKGdnNz796PbbjQWNKmHXBZaB9tsX\x01\x09100r00001 ...' > "$APP/Contents/Frameworks/Electron Framework.framework/Electron Framework"
make_asar 2.35.2
ORIG=$(sha "$APP/Contents/Resources/app.asar")

bash "$PKG/scripts/macos/install.sh" --app "$APP" --locale zh-CN --non-interactive > "$W/i1.txt" 2>&1; c=$?
[ $c -eq 0 ] && grep -q '安装完成' "$W/i1.txt" && ok "install.sh 安装成功" || { bad "install.sh (exit $c)"; cat "$W/i1.txt"; }
[ -f "$AGY_DATA_DIR/cli.js" ] && [ -x "$AGY_DATA_DIR/scripts/macos/repatch-after-update.sh" ] && ok "语言包已复制到 ~/Library/Application Support/agy-i18n" || bad "数据目录"
[ "$(sha "$APP/Contents/Resources/app.asar")" != "$ORIG" ] && ok "app.asar 已打补丁" || bad "未打补丁"
S=$(node "$ROOT/cli.js" status --app-dir "$APP" --json)
echo "$S" | grep -q '"patched":true' && echo "$S" | grep -q '"RunAsNode":true' && ok "status：已安装，并从 Electron Framework 读到 Fuse" || { bad "status"; echo "$S"; }
node "$ROOT/cli.js" status --app-dir "$APP" --json | grep -q '"platform":"darwin"' && ok "install.json 记录 platform=darwin" || bad "platform 记录"
[ ! -e "$APP/Contents/_CodeSignature.tmp" ] && ! ls "$APP/Contents/Resources/" | grep -q 'agy-i18n.tmp' && ok "没有残留临时文件" || bad "残留临时文件"

bash "$PKG/scripts/macos/install.sh" --app "$APP" --non-interactive > "$W/i2.txt" 2>&1
grep -q '无需改动' "$W/i2.txt" && ok "重复安装幂等" || { bad "重复安装"; cat "$W/i2.txt"; }

cp "$(command -v node)" "$APP/Contents/MacOS/helper"; "$APP/Contents/MacOS/helper" -e "setTimeout(()=>{},30000)" & SP=$!; sleep 1
before=$(sha "$APP/Contents/Resources/app.asar")
bash "$AGY_DATA_DIR/scripts/macos/uninstall.sh" --app "$APP" --non-interactive > "$W/u0.txt" 2>&1; c=$?
[ $c -eq 3 ] && [ "$(sha "$APP/Contents/Resources/app.asar")" = "$before" ] && kill -0 $SP 2>/dev/null && ok "Antigravity 运行中：拒绝修改且未结束其进程" || { bad "运行中处理 (exit $c)"; cat "$W/u0.txt"; }
kill $SP 2>/dev/null; wait $SP 2>/dev/null; rm -f "$APP/Contents/MacOS/helper"

PATCHED=$(sha "$APP/Contents/Resources/app.asar")
make_asar 2.36.0
NEWORIG=$(sha "$APP/Contents/Resources/app.asar")
bash "$AGY_DATA_DIR/scripts/macos/repatch-after-update.sh" --app "$APP" --data-dir "$AGY_DATA_DIR" --old-hash "$PATCHED" --parent-pid 0 --timeout-min 1 > "$W/r.txt" 2>&1
S=$(node "$ROOT/cli.js" status --app-dir "$APP" --json)
echo "$S" | grep -q '"patched":true' && echo "$S" | grep -q '"appVersion":"2.36.0"' && ok "Squirrel 更新后自动重新打补丁（2.36.0）" || { bad "更新衔接"; cat "$W/r.txt"; echo "$S"; cat "$AGY_DATA_DIR/logs/update.log"; }
grep -q 'repatch: ok=true status=patched' "$AGY_DATA_DIR/logs/update.log" && ok "update.log 记录了衔接过程" || { bad "update.log"; cat "$AGY_DATA_DIR/logs/update.log"; }
[ ! -f "$W/launched.txt" ] && ok "macOS 上衔接脚本不自行启动应用（由 ShipIt 负责）" || bad "不应自行启动"

# 自动修复（LaunchAgent 触发的 auto-heal.sh）
HEAL="$AGY_DATA_DIR/scripts/macos/auto-heal.sh"
before=$(sha "$APP/Contents/Resources/app.asar")
bash "$HEAL" > "$W/h0.txt" 2>&1
[ "$(sha "$APP/Contents/Resources/app.asar")" = "$before" ] && ! grep -q missing "$AGY_DATA_DIR/logs/heal.log" 2>/dev/null && ok "自动修复：补丁还在时直接退出" || { bad "自动修复快速路径"; cat "$W/h0.txt"; }
make_asar 2.37.0
bash "$HEAL" > "$W/h1.txt" 2>&1
S=$(node "$ROOT/cli.js" status --app-dir "$APP" --json)
echo "$S" | grep -q '"patched":true' && echo "$S" | grep -q '"appVersion":"2.37.0"' && ok "自动修复：覆盖安装新版后自动装回语言包" || { bad "自动修复（未运行）"; cat "$W/h1.txt" "$AGY_DATA_DIR/logs/heal.log"; }
make_asar 2.38.0
cp "$(command -v node)" "$APP/Contents/MacOS/helper"; "$APP/Contents/MacOS/helper" -e "setTimeout(()=>{},30000)" & SP=$!; sleep 1
AGY_HEAL_MAX_WAIT_MIN=1 AGY_HEAL_POLL=1 bash "$HEAL" > "$W/h2.txt" 2>&1 & HP=$!
sleep 5
alive=0; kill -0 $SP 2>/dev/null && alive=1
node "$ROOT/cli.js" status --app-dir "$APP" --json | grep -q '"patched":false' && waited=1 || waited=0
kill $SP 2>/dev/null; wait $SP 2>/dev/null; rm -f "$APP/Contents/MacOS/helper"
wait $HP
S=$(node "$ROOT/cli.js" status --app-dir "$APP" --json)
[ $alive -eq 1 ] && [ $waited -eq 1 ] && echo "$S" | grep -q '"patched":true' && echo "$S" | grep -q '"appVersion":"2.38.0"' && ok "自动修复：运行中等待退出后再装，且不结束进程" || { bad "自动修复（运行中）alive=$alive waited=$waited"; cat "$W/h2.txt" "$AGY_DATA_DIR/logs/heal.log"; }
[ ! -d "$AGY_DATA_DIR/.heal.lock" ] && ok "自动修复：结束后释放锁" || bad "锁未释放"
NEWORIG=$(node -e "const p=require('$ROOT/src/patcher/patch.js');const a=require('$ROOT/src/patcher/asar.js');const f='$APP/Contents/Resources/app.asar';console.log(p.getMarker(f,a.readHeader(f)).originalSha256)")

# 安装后清理下载的安装包（从"下载"文件夹里解压出的安装包运行）
. "$ROOT/test/e2e/update-lib.sh"
DL="$W/Downloads"; make_download_dir "$DL" macos
# Antigravity 退出后残留的 Node 模式辅助进程（sidecar）：不算"Antigravity 正在运行"
mkdir -p "$W/sidecar"; echo 'setTimeout(()=>{},30000)' > "$W/sidecar/main.mjs"
cp "$(command -v node)" "$APP/Contents/MacOS/Antigravity-sidecar"; "$APP/Contents/MacOS/Antigravity-sidecar" "$W/sidecar/main.mjs" & SC=$!; sleep 1
bash "$AGY_DATA_DIR/scripts/macos/uninstall.sh" --app "$APP" --non-interactive --keep-files > "$W/sc0.txt" 2>&1; c=$?
[ $c -eq 0 ] && kill -0 $SC 2>/dev/null && ok "残留的 sidecar 辅助进程不算 Antigravity 在运行（可以卸载/安装，且不结束它）" || { bad "sidecar 被当成正在运行 (exit $c)"; cat "$W/sc0.txt"; }
bash -c 'bash "$1/scripts/macos/install.sh" --app "$2" --non-interactive; true' _ "$DL/agy-i18n-9.0.1" "$APP" > "$W/c1.txt" 2>&1
kill $SC 2>/dev/null; wait $SC 2>/dev/null; rm -f "$APP/Contents/MacOS/Antigravity-sidecar"
grep -q '安装完成' "$W/c1.txt" && ok "sidecar 残留时也能安装" || { bad "sidecar 残留时安装"; cat "$W/c1.txt"; }
UNI="$HOME/Applications/卸载 Antigravity 语言包.command"
[ -x "$UNI" ] && grep -q "agy-i18n/uninstall.command" "$UNI" && grep -q '卸载程序' "$W/c1.txt" && ok "在个人“应用程序”文件夹中添加了卸载程序" || { bad "卸载程序快捷方式"; ls -la "$HOME/Applications" 2>&1; }
grep -q '已删除旧的安装包' "$W/c1.txt" && grep -q '自动删除' "$W/c1.txt" && ok "清理：安装程序提示了清理结果" || { bad "清理提示"; cat "$W/c1.txt"; }
check_download_dir "$DL" macos
grep -q '"autoUpdate":true' "$AGY_DATA_DIR/settings.json" && ok "settings.json 默认开启自动更新" || bad "autoUpdate 设置"

# 自动更新（LaunchAgent 触发的 auto-heal.sh 检查 GitHub 最新版本）
SRV="$W/server"; start_update_server "$SRV"
make_update_pkg 9.1.0 macos "$SRV"
write_latest 9.1.0 macos "$SRV" "$(printf '0%.0s' $(seq 64))"
rm -f "$AGY_DATA_DIR/updates/last-check"
bash "$HEAL" > "$W/s0.txt" 2>&1
[ "$(pkg_v "$AGY_DATA_DIR")" != "9.1.0" ] && grep -q 'SHA-256 mismatch' "$AGY_DATA_DIR/logs/self-update.log" && [ -z "$(ls "$AGY_DATA_DIR/updates" | grep agy-i18n)" ] && ok "自动更新：校验值不符时不安装并删除下载" || { bad "校验失败处理"; cat "$W/s0.txt" "$AGY_DATA_DIR/logs/self-update.log"; }
n=$(wc -l < "$SRV/requests.log")
bash "$HEAL" > /dev/null 2>&1
[ "$(wc -l < "$SRV/requests.log")" = "$n" ] && ok "自动更新：12 小时内不重复联网检查" || bad "重复检查"
make_update_pkg 9.1.0 macos "$SRV"; rm -f "$AGY_DATA_DIR/updates/last-check"
cp "$(command -v node)" "$APP/Contents/MacOS/helper"; "$APP/Contents/MacOS/helper" -e "setTimeout(()=>{},30000)" & SP=$!; sleep 1
bash "$HEAL" > "$W/s1.txt" 2>&1
alive=0; kill -0 $SP 2>/dev/null && alive=1
[ $alive -eq 1 ] && [ "$(pkg_v "$AGY_DATA_DIR")" != "9.1.0" ] && [ -f "$AGY_DATA_DIR/updates/agy-i18n-9.1.0/.verified" ] && ok "自动更新：Antigravity 运行中只下载，不安装、不结束进程" || { bad "运行中更新 alive=$alive"; cat "$W/s1.txt" "$AGY_DATA_DIR/logs/self-update.log"; }
kill $SP 2>/dev/null; wait $SP 2>/dev/null; rm -f "$APP/Contents/MacOS/helper"
bash "$HEAL" > "$W/s2.txt" 2>&1
S=$(node "$ROOT/cli.js" status --app-dir "$APP" --json)
[ "$(pkg_v "$AGY_DATA_DIR")" = "9.1.0" ] && echo "$S" | grep -q '"payloadVersion":"9.1.0"' && grep -q 'updated to v9.1.0' "$AGY_DATA_DIR/logs/self-update.log" && ok "自动更新：Antigravity 退出后安装了新版本 9.1.0" || { bad "自动更新安装"; cat "$W/s2.txt" "$AGY_DATA_DIR/logs/self-update.log"; echo "$S"; }
[ ! -e "$AGY_DATA_DIR/updates/agy-i18n-9.1.0" ] && [ -z "$(ls "$AGY_DATA_DIR/updates" | grep -v last-check)" ] && ok "自动更新：安装后删除了下载的文件" || { bad "更新残留"; ls -la "$AGY_DATA_DIR/updates"; }
grep -q '"uiLang":"zh-CN"' "$AGY_DATA_DIR/settings.json" && grep -q '"locale":"zh-CN"' "$AGY_DATA_DIR/settings.json" && ok "自动更新：保留语言设置" || { bad "语言设置"; cat "$AGY_DATA_DIR/settings.json"; }
[ ! -d "$AGY_DATA_DIR/.heal.lock" ] && ok "自动更新：结束后释放锁" || bad "锁未释放"
rm -f "$AGY_DATA_DIR/updates/last-check"
bash "$HEAL" > /dev/null 2>&1
grep -q 'up to date (installed v9.1.0, latest v9.1.0)' "$AGY_DATA_DIR/logs/self-update.log" && ok "自动更新：已是最新时不做改动" || { bad "最新版本判断"; cat "$AGY_DATA_DIR/logs/self-update.log"; }
sed -i.bak 's/"autoUpdate":true/"autoUpdate":false/' "$AGY_DATA_DIR/settings.json"; rm -f "$AGY_DATA_DIR/settings.json.bak" "$AGY_DATA_DIR/updates/last-check"
n=$(wc -l < "$SRV/requests.log")
bash "$HEAL" > /dev/null 2>&1
[ "$(wc -l < "$SRV/requests.log")" = "$n" ] && ok "自动更新：autoUpdate=false 时不联网" || bad "关闭自动更新无效"
kill $UPDATE_SERVER_PID 2>/dev/null; wait $UPDATE_SERVER_PID 2>/dev/null

bash "$AGY_DATA_DIR/scripts/macos/uninstall.sh" --app "$APP" --non-interactive > "$W/u1.txt" 2>&1; c=$?
[ $c -eq 0 ] && [ "$(sha "$APP/Contents/Resources/app.asar")" = "$NEWORIG" ] && ok "uninstall.sh 逐字节还原原版（签名随之恢复有效）" || { bad "卸载 (exit $c)"; cat "$W/u1.txt"; }
[ ! -d "$AGY_DATA_DIR" ] && ok "已删除数据目录" || bad "数据目录仍在"
[ -z "$(ls "$HOME/Applications" 2>/dev/null)" ] && ok "卸载时删除了“应用程序”中的卸载程序" || { bad "卸载程序残留"; ls -la "$HOME/Applications"; }

echo; echo "$pass 通过, $fail 失败"
rm -rf "$W"
[ $fail -eq 0 ]
