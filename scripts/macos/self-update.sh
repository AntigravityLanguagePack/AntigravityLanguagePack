#!/usr/bin/env bash
# 自动更新（macOS，由 auto-heal.sh 调用；需先 . common.sh）
# 每 12 小时最多查一次 GitHub 最新版本；有新版本就下载、按 Release 公布的 SHA-256 校验、解压到 updates/，
# 等 Antigravity 退出后用新版本的安装脚本安装。settings.json 中 "autoUpdate":false 可关闭。

AGY_UPDATE_API="${AGY_I18N_UPDATE_API:-https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest}"
AGY_UPDATE_HOURS="${AGY_I18N_UPDATE_HOURS:-12}"
AGY_UPDATES_DIR="$AGY_DATA_DIR/updates"

ulog() { log_to self-update.log "$@"; }

# a 是否比 b 新（x.y.z）
ver_gt() {
  local IFS=. i a b
  read -r -a a <<< "$1"; read -r -a b <<< "$2"
  for i in 0 1 2; do
    case "${a[$i]:-}${b[$i]:-}" in *[!0-9]*) return 1 ;; esac
    [ "${a[$i]:-0}" -gt "${b[$i]:-0}" ] 2>/dev/null && return 0
    [ "${a[$i]:-0}" -lt "${b[$i]:-0}" ] 2>/dev/null && return 1
  done
  return 1
}

pkg_version() { sed -nE 's/^[[:space:]]*"version":[[:space:]]*"([^"]*)".*/\1/p' "$1/package.json" 2>/dev/null | head -n 1; }

# curl 只读环境变量里的代理；这里补上"系统设置 > 网络"中配置的代理
AGY_CURL_PROXY=()
load_system_proxy() {
  AGY_CURL_PROXY=()
  [ -n "${https_proxy:-}${HTTPS_PROXY:-}${all_proxy:-}${ALL_PROXY:-}" ] && return 0
  command -v scutil >/dev/null 2>&1 || return 0
  local p host port
  p="$(scutil --proxy 2>/dev/null)" || return 0
  if [ "$(printf '%s\n' "$p" | awk '$1=="HTTPSEnable"{print $3}')" = "1" ]; then
    host="$(printf '%s\n' "$p" | awk '$1=="HTTPSProxy"{print $3}')"; port="$(printf '%s\n' "$p" | awk '$1=="HTTPSPort"{print $3}')"
    [ -n "$host" ] && AGY_CURL_PROXY=(-x "http://$host:${port:-80}") && return 0
  fi
  if [ "$(printf '%s\n' "$p" | awk '$1=="SOCKSEnable"{print $3}')" = "1" ]; then
    host="$(printf '%s\n' "$p" | awk '$1=="SOCKSProxy"{print $3}')"; port="$(printf '%s\n' "$p" | awk '$1=="SOCKSPort"{print $3}')"
    [ -n "$host" ] && AGY_CURL_PROXY=(--socks5-hostname "$host:${port:-1080}")
  fi
  return 0
}

fetch() { # $1=url $2=输出文件 $3=最长秒数 其余=curl 参数
  local url="$1" out="$2" max="$3"; shift 3
  curl -fsSL --connect-timeout 30 --max-time "$max" -A agy-i18n-updater ${AGY_CURL_PROXY[@]+"${AGY_CURL_PROXY[@]}"} "$@" -o "$out" "$url"
}

sha256_of() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1; else sha256sum "$1" | cut -d' ' -f1; fi; }

# 查询并下载新版本；成功时输出解压后、已校验的目录
download_update() { # $1=app
  local upd="$AGY_UPDATES_DIR" r latest asset url sum zip tmp dest f
  load_system_proxy
  if ! fetch "$AGY_UPDATE_API" "$upd/latest.json" 60 -H 'Accept: application/vnd.github+json'; then ulog 'check failed: could not reach GitHub'; return 1; fi
  r="$(run_cli "$AGY_DATA_DIR" "$1" release-info --file "$upd/latest.json" --platform macos)"
  rm -f "$upd/latest.json"
  if [ "$(json_get "$r" ok)" != "true" ]; then ulog "check failed: $(json_get "$r" message)"; return 1; fi
  if [ "$(json_get "$r" update)" != "true" ]; then ulog "up to date (installed v$(json_get "$r" version), latest v$(json_get "$r" latest)) $(json_get "$r" reason)"; return 1; fi
  latest="$(json_get "$r" latest)"; asset="$(json_get "$r" asset)"; url="$(json_get "$r" url)"; sum="$(json_get "$r" sha256)"
  zip="$upd/$asset"; tmp="$upd/extract"; dest="$upd/agy-i18n-$latest"
  ulog "downloading v$latest"
  rm -rf "$tmp" "$dest" "$zip.part"
  if ! fetch "$url" "$zip.part" 900; then ulog "download failed: $url"; rm -f "$zip.part"; return 1; fi
  if [ "$(sha256_of "$zip.part")" != "$sum" ]; then ulog "download failed: SHA-256 mismatch for $asset"; rm -f "$zip.part"; return 1; fi
  mkdir -p "$tmp"
  if command -v ditto >/dev/null 2>&1; then ditto -x -k "$zip.part" "$tmp"; else unzip -q "$zip.part" -d "$tmp"; fi
  rm -f "$zip.part"
  mv "$tmp/agy-i18n-$latest" "$dest" 2>/dev/null
  rm -rf "$tmp"
  for f in cli.js scripts/macos/install.sh dist/payload/boot.js; do
    if [ ! -f "$dest/$f" ]; then ulog "download failed: the package is missing $f"; rm -rf "$dest"; return 1; fi
  done
  if [ "$(pkg_version "$dest")" != "$latest" ]; then ulog "download failed: the package is not v$latest"; rm -rf "$dest"; return 1; fi
  printf '%s\n' "$sum" > "$dest/.verified"
  ulog "v$latest downloaded and verified"
  printf '%s' "$dest"
}

# 是否需要做点什么（不联网、不加锁的快速判断）
update_pending() {
  local d
  [ "$(sed -nE 's/.*"autoUpdate":(true|false).*/\1/p' "$AGY_DATA_DIR/settings.json" 2>/dev/null)" = "false" ] && return 1
  for d in "$AGY_UPDATES_DIR"/agy-i18n-*; do [ -d "$d" ] && return 0; done
  [ -f "$AGY_UPDATES_DIR/last-check" ] || return 0
  [ -n "$(find "$AGY_UPDATES_DIR/last-check" -mmin "+$((AGY_UPDATE_HOURS * 60))" 2>/dev/null)" ]
}

# 返回 0 表示刚刚装好了新版本
self_update() { # $1=app $2=locale
  local app="$1" locale="$2" current staged="" d v out
  current="$(pkg_version "$AGY_DATA_DIR")"
  for d in "$AGY_UPDATES_DIR"/agy-i18n-*; do
    [ -d "$d" ] || continue
    if [ -f "$d/.verified" ] && ver_gt "$(pkg_version "$d")" "$current"; then staged="$d"; else rm -rf "$d"; fi
  done
  if [ -z "$staged" ]; then
    if [ -f "$AGY_UPDATES_DIR/last-check" ] && [ -z "$(find "$AGY_UPDATES_DIR/last-check" -mmin "+$((AGY_UPDATE_HOURS * 60))" 2>/dev/null)" ]; then return 1; fi
    mkdir -p "$AGY_UPDATES_DIR" && touch "$AGY_UPDATES_DIR/last-check"
    staged="$(download_update "$app")" || return 1
    [ -n "$staged" ] || return 1
  fi
  # Antigravity 运行中：下次（5 分钟后）再试，绝不结束进程
  [ -n "$(app_pids "$app")" ] && return 1
  v="$(pkg_version "$staged")"
  ulog "installing v$v"
  out="$(bash "$staged/scripts/macos/install.sh" --app "$app" --locale "$locale" --non-interactive --from-updater 2>&1)"
  local rc=$?
  rm -rf "$staged"
  if [ $rc -eq 0 ]; then
    ulog "updated to v$v"
    notify "$(t toastTitle)" "$(t updatedTo "$v")"
    return 0
  fi
  ulog "install of v$v failed (exit $rc): $out"
  return 1
}
