#!/usr/bin/env bash
# Uninstall (macOS): restore the original app.asar byte for byte (Google's signature becomes fully valid again) and delete the data folder
#   bash uninstall.sh [--app /Applications/Antigravity.app] [--keep-files] [--non-interactive]
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
PKG="$(cd "$HERE/../.." && pwd)"
. "$HERE/common.sh"

APP_ARG=""; KEEP=0; NONINT=0
while [ $# -gt 0 ]; do
  case "$1" in
    --app) APP_ARG="$2"; shift 2 ;;
    --keep-files) KEEP=1; shift ;;
    --non-interactive) NONINT=1; shift ;;
    *) err "Unknown option: $1"; exit 2 ;;
  esac
done
DATA="$AGY_DATA_DIR"; [ -f "$DATA/cli.js" ] || DATA="$PKG"
AGY_UI_LANG="$(default_lang)"; load_messages

info "$(t uninstallTitle)"
if [ -z "$APP_ARG" ] && [ -f "$DATA/settings.json" ]; then
  APP_ARG="$(sed -nE 's/.*"appDir":"([^"]*)".*/\1/p' "$DATA/settings.json")"
  is_app "$APP_ARG" || APP_ARG=""
fi
APP="$(find_app "$APP_ARG")" || exit 1
info "$(t appDir "$APP")"

if ! wait_app_closed "$APP" "$NONINT"; then warn "$(t cancelled)"; exit 3; fi

R="$(run_cli "$DATA" "$APP" remove)"
if [ "$(json_get "$R" ok)" != "true" ]; then
  err "$(t uninstallFailed "$(err_text "$R")")"
  info "$(t fallback)"
  exit 1
fi
case "$(json_get "$R" status)" in
  not-patched) ok "$(t notPatched)" ;;
  *) ok "$(t restoredMac)" ;;
esac

unregister_auto_heal
remove_uninstaller_shortcut
if [ "$KEEP" != "1" ] && [ -d "$AGY_DATA_DIR" ]; then
  cd / && rm -rf "${AGY_DATA_DIR:?}" && ok "$(t deleted "$AGY_DATA_DIR")"
fi
info "$(t configNote)"
exit 0
