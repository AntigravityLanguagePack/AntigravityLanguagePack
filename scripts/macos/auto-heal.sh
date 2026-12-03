#!/usr/bin/env bash
# 自动修复（macOS）：由 LaunchAgent 在 app.asar 被替换时及每 5 分钟运行，完成即退出。
#   补丁还在 → 立即退出；补丁没了且 Antigravity 未运行 → 重新安装；
#   正在运行 → 发通知并等它退出后再装（绝不结束进程）。
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/common.sh"
MAX_WAIT_MIN="${AGY_HEAL_MAX_WAIT_MIN:-240}"; POLL="${AGY_HEAL_POLL:-10}"

SETTINGS="$AGY_DATA_DIR/settings.json"
[ -f "$SETTINGS" ] || exit 0
APP="$(sed -nE 's/.*"appDir":"([^"]*)".*/\1/p' "$SETTINGS")"
LOCALE="$(sed -nE 's/.*"locale":"([^"]*)".*/\1/p' "$SETTINGS")"; [ -n "$LOCALE" ] || LOCALE=zh-CN
is_app "$APP" || exit 0
ASAR="$APP/Contents/Resources/app.asar"

asar_patched "$ASAR" && exit 0

# 同一时间只运行一份
LOCK="$AGY_DATA_DIR/.heal.lock"
if ! mkdir "$LOCK" 2>/dev/null; then
  # 残留锁（超过 5 小时）则清理
  if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +300 2>/dev/null)" ]; then rm -rf "$LOCK"; mkdir "$LOCK" 2>/dev/null || exit 0; else exit 0; fi
fi
trap 'rm -rf "$LOCK"' EXIT

log_to heal.log 'language pack missing (Antigravity updated or reinstalled)'
deadline=$(( $(date +%s) + MAX_WAIT_MIN * 60 )); notified=0
while [ -n "$(app_pids "$APP")" ]; do
  if [ "$notified" = "0" ]; then
    notify "Antigravity 语言包" "Antigravity 已更新。退出 Antigravity 后将自动恢复中文界面。"
    log_to heal.log 'waiting for Antigravity to exit'; notified=1
  fi
  [ "$(date +%s)" -gt "$deadline" ] && { log_to heal.log 'gave up waiting; will retry next run'; exit 0; }
  sleep "$POLL"
done
sleep 3
asar_patched "$ASAR" && exit 0

R="$(run_cli "$AGY_DATA_DIR" "$APP" apply --locale "$LOCALE")"
log_to heal.log "repatch: ok=$(json_get "$R" ok) status=$(json_get "$R" status) $(json_get "$R" message)"
if [ "$(json_get "$R" ok)" = "true" ]; then
  [ "$notified" = "1" ] && notify "Antigravity 语言包" "中文界面已恢复，重新打开 Antigravity 即可。"
else
  notify "Antigravity 语言包" "自动恢复失败：请双击 ~/Library/Application Support/agy-i18n/install.command 手动安装。"
fi
exit 0
