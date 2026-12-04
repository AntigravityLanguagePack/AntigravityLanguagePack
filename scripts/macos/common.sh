#!/usr/bin/env bash
# agy-i18n macOS 公共函数（bash 3.2 兼容，macOS 自带 bash 即可）
# 设计：不重新签名、不注册 LaunchAgent、不常驻进程、不强制结束 Antigravity。

AGY_DATA_DIR="${AGY_DATA_DIR:-$HOME/Library/Application Support/agy-i18n}"

info() { printf '%s\n' "$*"; }
ok()   { printf '\033[32m%s\033[0m\n' "$*"; }
warn() { printf '\033[33m%s\033[0m\n' "$*"; }
err()  { printf '\033[31m%s\033[0m\n' "$*" >&2; }

# ---------- 多语言提示 ----------
AGY_MSG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/messages"
AGY_LANG_CODES=(en zh-CN zh-TW ja ko es fr de pt-BR ru)
AGY_LANG_NAMES=("English" "简体中文" "繁體中文" "日本語" "한국어" "Español" "Français" "Deutsch" "Português (Brasil)" "Русский")
AGY_UI_LANG="${AGY_UI_LANG:-}"

is_lang() { local c; for c in "${AGY_LANG_CODES[@]}"; do [ "$c" = "$1" ] && return 0; done; return 1; }

load_messages() {
  [ -f "$AGY_MSG_DIR/en.sh" ] && . "$AGY_MSG_DIR/en.sh"
  [ -n "$AGY_UI_LANG" ] && [ "$AGY_UI_LANG" != "en" ] && [ -f "$AGY_MSG_DIR/$AGY_UI_LANG.sh" ] && . "$AGY_MSG_DIR/$AGY_UI_LANG.sh"
  return 0
}

# t <key> [arg]：当前语言的提示文字（{0} 替换为 arg）
t() { local v="M_$1"; local s="${!v:-$1}"; s="${s//\{0\}/${2:-}}"; printf '%s' "$s"; }

# 把系统语言标识映射到支持的语言
map_lang() {
  case "$1" in
    zh-Hant*|zh_TW*|zh-TW*|zh_HK*|zh-HK*|zh_MO*|zh-MO*) echo zh-TW ;;
    zh*) echo zh-CN ;;
    pt*) echo pt-BR ;;
    ja*) echo ja ;; ko*) echo ko ;; es*) echo es ;; fr*) echo fr ;; de*) echo de ;; ru*) echo ru ;;
    *) echo en ;;
  esac
}

# 默认语言：上次的选择 > 系统语言 > English
default_lang() {
  local saved=""
  [ -f "$AGY_DATA_DIR/settings.json" ] && saved="$(sed -nE 's/.*"uiLang":"([^"]*)".*/\1/p' "$AGY_DATA_DIR/settings.json")"
  if [ -n "$saved" ] && is_lang "$saved"; then echo "$saved"; return; fi
  local sys=""
  command -v defaults >/dev/null 2>&1 && sys="$(defaults read -g AppleLanguages 2>/dev/null | sed -n '2p' | tr -d ' ",')"
  [ -n "$sys" ] || sys="${LC_ALL:-${LANG:-en}}"
  map_lang "$sys"
}

# 上下键选择语言、回车确认；结果放在 AGY_SELECTED（非终端时直接用默认值）
select_language() { # $1=default
  local n=${#AGY_LANG_CODES[@]} i=0 k key rest first=1
  for k in "${!AGY_LANG_CODES[@]}"; do [ "${AGY_LANG_CODES[$k]}" = "$1" ] && i=$k; done
  if [ ! -t 0 ] || [ ! -t 1 ]; then AGY_SELECTED="$1"; return 0; fi
  AGY_UI_LANG="$1"; load_messages; printf '%s\n' "$(t selectLanguage)"
  if [ "$1" != "en" ]; then AGY_UI_LANG=en; load_messages; printf '\033[2m%s\033[0m\n' "$(t selectLanguage)"; fi
  tput civis 2>/dev/null || true
  while true; do
    [ $first -eq 0 ] && printf '\033[%dA' "$n"
    first=0
    for k in "${!AGY_LANG_CODES[@]}"; do
      if [ "$k" -eq "$i" ]; then printf '\r\033[K  \033[30;46m> %s \033[0m\n' "${AGY_LANG_NAMES[$k]}"
      else printf '\r\033[K    %s\n' "${AGY_LANG_NAMES[$k]}"; fi
    done
    IFS= read -rsn1 key
    if [ "$key" = $'\x1b' ]; then
      read -rsn2 -t 1 rest || rest=""
      case "$rest" in '[A') i=$(( (i - 1 + n) % n )) ;; '[B') i=$(( (i + 1) % n )) ;; esac
    elif [ -z "$key" ]; then break
    fi
  done
  tput cnorm 2>/dev/null || true
  printf '\n'
  AGY_SELECTED="${AGY_LANG_CODES[$i]}"
}

# 补丁程序返回的错误码 → 当前语言的说明
err_text() { # $1=json
  case "$(json_get "$1" error)" in
    APP_RUNNING) t errAppRunning ;;
    ASAR_INTEGRITY_ON) t errIntegrity ;;
    RESTORE_FAILED) t errRestore ;;
    ORIGINAL_MISMATCH) t errMismatch ;;
    MAC_PERMISSION) t errMacPermission ;;
    NO_RUNTIME) t errNoRuntime ;;
    *) json_get "$1" message ;;
  esac
}

is_app() { [ -f "$1/Contents/Resources/app.asar" ]; }

# 查找 Antigravity 桌面端（Antigravity IDE 使用 Resources/app 目录，不含 app.asar，会被排除）
find_app() {
  if [ -n "${1:-}" ]; then
    if is_app "$1"; then (cd "$1" && pwd); return 0; fi
    err "$(t badDir "$1")"; return 1
  fi
  local c
  for c in "/Applications/Antigravity.app" "$HOME/Applications/Antigravity.app"; do
    if is_app "$c"; then printf '%s\n' "$c"; return 0; fi
  done
  if command -v mdfind >/dev/null 2>&1; then
    while IFS= read -r c; do
      if is_app "$c"; then printf '%s\n' "$c"; return 0; fi
    done < <(mdfind "kMDItemFSName == 'Antigravity*.app'c" 2>/dev/null)
  fi
  err "$(t notFoundMac)"
  return 1
}

app_exe() {
  local exe="$1/Contents/MacOS/Antigravity"
  if [ -x "$exe" ]; then printf '%s\n' "$exe"; return; fi
  ls -1 "$1/Contents/MacOS/" 2>/dev/null | head -n 1 | sed "s#^#$1/Contents/MacOS/#"
}

# 来自该 .app 的进程 PID
# 以 Node 模式运行脚本的辅助进程（Antigravity 的 sidecar、本语言包的 cli.js）和崩溃上报进程：
# 不加载 app.asar，Antigravity 退出后也可能残留，不算"Antigravity 正在运行"
is_helper_cmd() { printf '%s\n' "$1" | grep -Eq -- '[[:space:]]--(import|require|loader|experimental-loader)[=[:space:]]|--type=crashpad-handler|\.(mjs|cjs|js)"?([[:space:]]|$)'; }

app_pids() {
  local pid cmd
  for pid in $(pgrep -f "$1/Contents/MacOS/" 2>/dev/null); do
    cmd="$(ps -o command= -p "$pid" 2>/dev/null)" || continue
    [ -n "$cmd" ] || continue
    is_helper_cmd "$cmd" && continue
    printf '%s\n' "$pid"
  done
  return 0
}

# 等用户自己退出 Antigravity——绝不强制结束
wait_app_closed() { # $1=app $2=noninteractive(0/1)
  while [ -n "$(app_pids "$1")" ]; do
    if [ "${2:-0}" = "1" ]; then return 1; fi
    warn "$(t appRunningMac)"
    local a; read -r a
    [ "$a" = "q" ] && return 1
  done
  return 0
}

sha256() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1; else sha256sum "$1" | cut -d' ' -f1; fi; }

# 读取 RunAsNode fuse（Electron Framework 中）：输出 1 / 0 / 空
run_as_node_fuse() {
  local fw="$1/Contents/Frameworks/Electron Framework.framework/Electron Framework"
  [ -f "$fw" ] || return 0
  LC_ALL=C grep -a -o -m1 'dL7pKGdnNz796PbbjQWNKmHXBZaB9tsX..[01r]' "$fw" 2>/dev/null | head -n1 | tail -c 2 | tr -d '\n'
}

# 运行 cli.js：优先用 Antigravity 自带的 Electron（ELECTRON_RUN_AS_NODE），否则用系统 node
run_cli() { # $1=data $2=app 其余=参数
  local data="$1" app="$2"; shift 2
  local fuse exe
  fuse="$(run_as_node_fuse "$app")"
  exe="$(app_exe "$app")"
  if [ "$fuse" != "0" ] && [ -n "$exe" ] && [ -x "$exe" ]; then
    ELECTRON_RUN_AS_NODE=1 "$exe" "$data/cli.js" "$@" --app-dir "$app" --data-dir "$data" --json
  elif command -v node >/dev/null 2>&1; then
    node "$data/cli.js" "$@" --app-dir "$app" --data-dir "$data" --json
  else
    printf '{"ok":false,"error":"NO_RUNTIME","message":"Node mode is disabled and Node.js was not found."}\n'
  fi
}

# 从 cli 的单行 JSON 输出里取顶层字段（不依赖 jq / python：新版 macOS 的 /usr/bin/python3 只是安装提示桩）
json_get() { # $1=json $2=key
  local line v
  line="$(printf '%s\n' "$1" | grep '^{' | tail -n 1)"
  v="$(printf '%s' "$line" | sed -nE "s/.*\"$2\":\"([^\"]*)\".*/\1/p")"
  [ -z "$v" ] && v="$(printf '%s' "$line" | sed -nE "s/.*\"$2\":(true|false|[0-9]+).*/\1/p")"
  printf '%s' "$v"
}

log_to() { # $1=文件名 其余=内容
  mkdir -p "$AGY_DATA_DIR/logs" 2>/dev/null
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "${*:2}" >> "$AGY_DATA_DIR/logs/$1" 2>/dev/null || true
}

notify() { # 不打扰的系统通知
  command -v osascript >/dev/null 2>&1 && osascript -e "display notification \"$2\" with title \"$1\"" >/dev/null 2>&1 || true
}

# 快速判断 app.asar 是否带有语言包（只读文件头）
asar_patched() { LC_ALL=C head -c 8000000 "$1" 2>/dev/null | grep -a -q '"agy-i18n":{"files"'; }

AGY_AGENT_LABEL="com.agy-i18n.autoheal"
AGY_AGENT_PLIST="$HOME/Library/LaunchAgents/$AGY_AGENT_LABEL.plist"

# 注册"自动修复"LaunchAgent：app.asar 被替换时立即运行，另每 5 分钟兜底检查一次；运行完即退出
register_auto_heal() { # $1=app
  command -v launchctl >/dev/null 2>&1 || return 1
  mkdir -p "$HOME/Library/LaunchAgents" "$AGY_DATA_DIR/logs"
  cat > "$AGY_AGENT_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$AGY_AGENT_LABEL</string>
  <key>ProgramArguments</key>
  <array><string>/bin/bash</string><string>$AGY_DATA_DIR/scripts/macos/auto-heal.sh</string></array>
  <key>WatchPaths</key><array><string>$1/Contents/Resources/app.asar</string></array>
  <key>StartInterval</key><integer>300</integer>
  <key>RunAtLoad</key><true/>
  <key>ProcessType</key><string>Background</string>
  <key>LowPriorityIO</key><true/>
  <key>StandardOutPath</key><string>/dev/null</string>
  <key>StandardErrorPath</key><string>$AGY_DATA_DIR/logs/heal.err.log</string>
</dict>
</plist>
PLIST
  launchctl bootout "gui/$(id -u)/$AGY_AGENT_LABEL" >/dev/null 2>&1 || true
  launchctl bootstrap "gui/$(id -u)" "$AGY_AGENT_PLIST" >/dev/null 2>&1 || launchctl load -w "$AGY_AGENT_PLIST" >/dev/null 2>&1
}

unregister_auto_heal() {
  if command -v launchctl >/dev/null 2>&1; then
    launchctl bootout "gui/$(id -u)/$AGY_AGENT_LABEL" >/dev/null 2>&1 || launchctl unload "$AGY_AGENT_PLIST" >/dev/null 2>&1 || true
  fi
  rm -f "$AGY_AGENT_PLIST"
}

# 结束时询问是否关闭终端窗口（.command 双击打开的窗口）；出错时总是停下来
# 安装结束时问一次要不要给项目点 Star（默认点，按 n 取消）。已登录 gh 时直接用用户的账号点，否则打开 GitHub 页面。
# 只问一次（数据目录里留标记）；不是在终端里运行（无人值守）时不问。
AGY_REPO="AntigravityLanguagePack/AntigravityLanguagePack"
star_prompt() {
  local mark="$AGY_DATA_DIR/star-asked" url="https://github.com/$AGY_REPO" gh="" a
  [ -f "$mark" ] && return 0
  [ -t 0 ] && [ -t 1 ] || return 0
  for c in "$(command -v gh 2>/dev/null)" /opt/homebrew/bin/gh /usr/local/bin/gh; do
    if [ -n "$c" ] && [ -x "$c" ]; then
      if "$c" auth status >/dev/null 2>&1; then gh="$c"; fi
      break
    fi
  done
  echo
  if [ -n "$gh" ]; then printf '%s ' "$(t starAskGh)"; else printf '%s ' "$(t starAskWeb)"; fi
  read -r a
  date -u +%Y-%m-%dT%H:%M:%SZ > "$mark" 2>/dev/null || true
  if [ "$a" = "n" ] || [ "$a" = "N" ]; then return 0; fi
  if [ -n "$gh" ]; then
    if "$gh" api -X PUT "/user/starred/$AGY_REPO" --silent >/dev/null 2>&1; then ok "$(t starDone)"; else info "$(t starFailed "$url")"; fi
  else
    open "$url" 2>/dev/null || info "$(t starFailed "$url")"
  fi
  return 0
}

close_prompt() { # $1=failed(0/1)
  [ -n "$AGY_UI_LANG" ] || AGY_UI_LANG="$(default_lang)"
  load_messages
  printf '\n'
  if [ "${1:-0}" = "1" ]; then printf '%s ' "$(t pressEnterClose)"; read -r _; fi
  if [ "${1:-0}" != "1" ]; then
    printf '%s ' "$(t closePrompt)"; read -r a
    if [ "$a" = "n" ] || [ "$a" = "N" ]; then return 0; fi
  fi
  # 进程结束后再关闭本窗口（避免"是否终止进程"的确认框）
  if command -v osascript >/dev/null 2>&1 && [ -t 0 ]; then
    local t; t="$(tty)"
    (sleep 0.5; osascript -e "tell application \"Terminal\" to close (every window whose tty of selected tab is \"$t\")" >/dev/null 2>&1) &
    disown 2>/dev/null || true
  fi
}

# ---------- 安装后清理下载的安装包 ----------
AGY_PKG_RE='^agy-i18n-[0-9]+\.[0-9]+\.[0-9]+'

# 是否是本项目解压出来的安装包文件夹（$2=1 时不认外面多套的一层文件夹）
is_pkg_dir() { # $1=dir $2=depth
  local kid n
  [ -e "$1/.git" ] && return 1
  [ -f "$1/cli.js" ] && [ -d "$1/scripts" ] && return 0
  [ "${2:-0}" = "0" ] || return 1
  n="$(ls -A "$1" 2>/dev/null | wc -l | tr -d ' ')"
  [ "$n" = "1" ] || return 1
  kid="$1/$(ls -A "$1")"
  [ -d "$kid" ] && basename "$kid" | grep -Eq "$AGY_PKG_RE" && is_pkg_dir "$kid" 1
}

# 删除旧的 zip 和旧版本文件夹（立即），以及本安装包文件夹（$2 进程结束、即安装窗口关闭后）。
# 结果：AGY_CLEANED=已删除的名称，AGY_CLEAN_SELF=稍后删除的文件夹
cleanup_downloads() { # $1=安装包目录 $2=要等待结束的进程
  local pkg="$1" self parent item name
  AGY_CLEANED=""; AGY_CLEAN_SELF=""
  basename "$pkg" | grep -Eq "$AGY_PKG_RE" || return 1   # 源码目录等：不动
  is_pkg_dir "$pkg" 1 || return 1
  self="$pkg"; parent="$(dirname "$pkg")"
  if basename "$parent" | grep -Eq "$AGY_PKG_RE-(windows|macos)( \([0-9]+\))?\$" && [ "$(ls -A "$parent" | wc -l | tr -d ' ')" = "1" ]; then
    self="$parent"; parent="$(dirname "$parent")"
  fi
  for item in "$parent"/agy-i18n-*; do
    [ -e "$item" ] || continue
    [ "$item" = "$self" ] && continue
    name="$(basename "$item")"
    if [ -d "$item" ]; then
      is_pkg_dir "$item" 0 || continue
    else
      printf '%s' "$name" | grep -Eq "$AGY_PKG_RE-(windows|macos)( \([0-9]+\))?\.zip\$" || continue
    fi
    rm -rf "$item" && AGY_CLEANED="${AGY_CLEANED:+$AGY_CLEANED, }$name"
  done
  nohup /bin/bash -c 'i=0; while kill -0 "$1" 2>/dev/null && [ $i -lt 3600 ]; do sleep 1; i=$((i+1)); done; sleep 1; rm -rf "$2"' \
    _ "$2" "$self" >/dev/null 2>&1 &
  AGY_CLEAN_SELF="$self"
  return 0
}

# ---------- 个人"应用程序"文件夹中的卸载程序（安装包会被清理，这是方便找到的卸载入口） ----------
AGY_UNINSTALLER_MARK='# agy-i18n-uninstaller'

remove_uninstaller_shortcut() {
  local f
  for f in "$HOME/Applications"/*.command; do
    [ -f "$f" ] && grep -q "^$AGY_UNINSTALLER_MARK" "$f" 2>/dev/null && rm -f "$f"
  done
  return 0
}

add_uninstaller_shortcut() { # 成功时输出文件路径
  local name f
  name="$(t uninstallShortcutName | tr '/:' '--')"
  [ -n "$name" ] || return 1
  f="$HOME/Applications/$name.command"
  remove_uninstaller_shortcut
  mkdir -p "$HOME/Applications" 2>/dev/null || return 1
  printf '#!/bin/bash\n%s\n# Removed automatically when the language pack is uninstalled.\nexec /bin/bash %q\n' \
    "$AGY_UNINSTALLER_MARK" "$AGY_DATA_DIR/uninstall.command" > "$f" 2>/dev/null || return 1
  chmod +x "$f" && printf '%s' "$f"
}
