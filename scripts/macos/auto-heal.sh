#!/usr/bin/env bash
# 自动修复（macOS）：由 LaunchAgent 在 app.asar 被替换时及每 5 分钟运行，完成即退出。
#   补丁还在 → 立即退出；补丁没了且 Antigravity 未运行 → 重新安装；
#   正在运行 → 发通知并等它退出后再装（绝不结束进程）。
# 顺带检查语言包本身的新版本（见 self-update.sh）。
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/common.sh"
[ -f "$HERE/self-update.sh" ] && . "$HERE/self-update.sh"
MAX_WAIT_MIN="${AGY_HEAL_MAX_WAIT_MIN:-240}"; POLL="${AGY_HEAL_POLL:-10}"

SETTINGS="$AGY_DATA_DIR/settings.json"
[ -f "$SETTINGS" ] || exit 0
APP="$(sed -nE 's/.*"appDir":"([^"]*)".*/\1/p' "$SETTINGS")"
LOCALE="$(sed -nE 's/.*"locale":"([^"]*)".*/\1/p' "$SETTINGS")"; [ -n "$LOCALE" ] || LOCALE=zh-CN
is_app "$APP" || exit 0
AGY_UI_LANG="$(default_lang)"; load_messages
ASAR="$APP/Contents/Resources/app.asar"

# 同一时间只运行一份
LOCK="$AGY_DATA_DIR/.heal.lock"
acquire_lock() {
  if ! mkdir "$LOCK" 2>/dev/null; then
    # 残留锁（超过 5 小时）则清理
    if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +300 2>/dev/null)" ]; then rm -rf "$LOCK"; mkdir "$LOCK" 2>/dev/null || return 1; else return 1; fi
  fi
  trap 'rm -rf "$LOCK"' EXIT
}
release_lock() { rm -rf "$LOCK"; trap - EXIT; }

# 自动更新：GitHub 发布新版本后，在 Antigravity 退出时安装（每 12 小时最多联网检查一次）
if command -v update_pending >/dev/null 2>&1 && update_pending && acquire_lock; then
  self_update "$APP" "$LOCALE" || true
  release_lock
fi

asar_patched "$ASAR" && exit 0
acquire_lock || exit 0

log_to heal.log 'language pack missing (Antigravity updated or reinstalled)'
deadline=$(( $(date +%s) + MAX_WAIT_MIN * 60 )); notified=0
while [ -n "$(app_pids "$APP")" ]; do
  if [ "$notified" = "0" ]; then
    notify "$(t toastTitle)" "$(t healWaitingMac)"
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
  [ "$notified" = "1" ] && notify "$(t toastTitle)" "$(t healDone)"
else
  notify "$(t toastTitle)" "$(t healManualMac)"
fi
exit 0
