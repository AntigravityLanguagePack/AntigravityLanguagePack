#!/usr/bin/env bash
# Install or update the Antigravity Language Pack (macOS)
#   bash install.sh [--app /Applications/Antigravity.app] [--locale <code>|system] [--no-auto-heal] [--no-auto-update] [--keep-downloads] [--non-interactive]
# Without --locale, an arrow-key menu asks for the language (used for these messages and as Antigravity's display language).
# After a successful install from a downloaded package, the package folder and old downloads next to it are deleted (--keep-downloads keeps them).
# --from-updater is used by the background auto-update: it keeps the LaunchAgent and the message language as they are.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
PKG="$(cd "$HERE/../.." && pwd)"
. "$HERE/common.sh"

APP_ARG=""; LOCALE=""; NONINT=0; NOHEAL=0; NOUPDATE=0; KEEPDL=0; FROMUPD=0
while [ $# -gt 0 ]; do
  case "$1" in
    --app) APP_ARG="$2"; shift 2 ;;
    --locale) LOCALE="$2"; shift 2 ;;
    --no-auto-heal) NOHEAL=1; shift ;;
    --non-interactive) NONINT=1; shift ;;
    --no-auto-update) NOUPDATE=1; shift ;;
    --keep-downloads) KEEPDL=1; shift ;;
    --from-updater) FROMUPD=1; NONINT=1; shift ;;
    *) err "Unknown option: $1"; exit 2 ;;
  esac
done

# 0) Language: --locale > menu > last choice / system language
DEFAULT="$(default_lang)"
if [ -n "$LOCALE" ]; then
  if [ "$LOCALE" != "system" ] && ! is_lang "$LOCALE"; then err "Unknown --locale: $LOCALE"; exit 2; fi
  if [ "$LOCALE" = "system" ] || [ "$FROMUPD" = "1" ]; then AGY_UI_LANG="$DEFAULT"; else AGY_UI_LANG="$LOCALE"; fi
elif [ "$NONINT" = "1" ]; then
  AGY_UI_LANG="$DEFAULT"; LOCALE="$DEFAULT"
else
  select_language "$DEFAULT"; AGY_UI_LANG="$AGY_SELECTED"; LOCALE="$AGY_SELECTED"
fi
load_messages

info "$(t installTitle)"
APP="$(find_app "$APP_ARG")" || exit 1
info "$(t appDir "$APP")"
if [ ! -f "$PKG/dist/payload/boot.js" ]; then err "$(t incomplete)"; exit 1; fi

# 1) Copy the pack to ~/Library/Application Support/agy-i18n (needed by the update bridge; backups and logs live here)
if [ "$PKG" != "$AGY_DATA_DIR" ]; then
  mkdir -p "$AGY_DATA_DIR"
  for d in src dist locales scripts; do rm -rf "${AGY_DATA_DIR:?}/$d"; cp -R "$PKG/$d" "$AGY_DATA_DIR/$d"; done
  rm -f "$AGY_DATA_DIR/安装.command" "$AGY_DATA_DIR/卸载.command"
  for f in cli.js package.json README.md LICENSE install.command uninstall.command; do
    if [ -f "$PKG/$f" ]; then cp "$PKG/$f" "$AGY_DATA_DIR/$f"; elif [ -f "$PKG/launchers/$f" ]; then cp "$PKG/launchers/$f" "$AGY_DATA_DIR/$f"; fi
  done
fi
chmod +x "$AGY_DATA_DIR"/scripts/macos/*.sh "$AGY_DATA_DIR"/*.command 2>/dev/null || true
AUTOUPD=true; [ "$NOUPDATE" = "1" ] && AUTOUPD=false
printf '{"locale":"%s","uiLang":"%s","appDir":"%s","autoUpdate":%s}\n' "$LOCALE" "$AGY_UI_LANG" "$APP" "$AUTOUPD" > "$AGY_DATA_DIR/settings.json"

# 2) Antigravity must be closed (it is never killed)
if ! wait_app_closed "$APP" "$NONINT"; then warn "$(t cancelled)"; exit 3; fi

# 3) Patch (no re-signing: Google's signature is left as is and is fully valid again after uninstalling)
R="$(run_cli "$AGY_DATA_DIR" "$APP" apply --locale "$LOCALE")"
if [ "$(json_get "$R" ok)" != "true" ]; then
  err "$(t installFailed "$(err_text "$R")")"
  info "$(t noChange)"
  exit 1
fi
if [ "$(json_get "$R" status)" = "already" ]; then ok "$(t already "$(json_get "$R" version)")"; else ok "$(t installed "$(json_get "$R" version)")"; fi
log_to install.log "installed v$(json_get "$R" version) locale=$LOCALE ui=$AGY_UI_LANG app=$APP"
info ''
info "$(t howToSwitch)"
info "$(t howToUninstall "$AGY_DATA_DIR/uninstall.command")"
if SC="$(add_uninstaller_shortcut)"; then info "$(t uninstallShortcutMac "$SC")"; fi
# Auto-heal (the same LaunchAgent also runs the auto-update). When started by it, leave it alone: re-registering would stop it.
HEALON=0
if [ "$FROMUPD" = "1" ]; then
  :
elif [ "$NOHEAL" = "1" ]; then
  unregister_auto_heal; info "$(t healOff)"
elif register_auto_heal "$APP"; then
  ok "$(t healOn)"; HEALON=1
fi
if [ "$FROMUPD" != "1" ]; then
  if [ "$HEALON" = "1" ] && [ "$NOUPDATE" != "1" ]; then ok "$(t autoUpdateOn)"; else info "$(t autoUpdateOff)"; fi
fi

# Delete the downloaded package: this folder once the window closes, plus old zips and versions next to it
if [ "$PKG" != "$AGY_DATA_DIR" ] && [ "$FROMUPD" != "1" ] && [ "$KEEPDL" != "1" ]; then
  if cleanup_downloads "$PKG" "$PPID"; then
    [ -n "$AGY_CLEANED" ] && info "$(t cleanedOld "$AGY_CLEANED")"
    info "$(t cleanupSelf "$AGY_DATA_DIR")"
  fi
fi

if [ "$NONINT" != "1" ]; then
  star_prompt
  printf '%s ' "$(t launchPrompt)"; read -r a
  if [ "$a" != "n" ] && [ "$a" != "N" ]; then open "$APP" 2>/dev/null || true; fi
fi
exit 0
