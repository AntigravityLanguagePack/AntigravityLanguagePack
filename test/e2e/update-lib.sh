# 自动更新 / 清理测试的公共部分（被 mac-test.sh、ps-test.sh 引用）
# make_update_pkg <版本> <平台 windows|macos> <输出目录>：用当前源码做一个"新版本"发布包并生成 latest.json
make_update_pkg() {
  local v="$1" plat="$2" out="$3" d
  d="$out/build/agy-i18n-$v"; rm -rf "$out/build"; mkdir -p "$d/dist"
  cp -R "$ROOT/src" "$ROOT/locales" "$ROOT/scripts" "$ROOT/cli.js" "$d/"
  cp -R "$ROOT/dist/payload" "$d/dist/payload"
  sed -E "s/\"version\": *\"[^\"]*\"/\"version\": \"$v\"/" "$ROOT/package.json" > "$d/package.json"
  (cd "$out/build" && zip -qr "$out/agy-i18n-$v-$plat.zip" "agy-i18n-$v")
  rm -rf "$out/build"
  write_latest "$v" "$plat" "$out" "$(sha256sum "$out/agy-i18n-$v-$plat.zip" | cut -d' ' -f1)"
}
write_latest() { # <版本> <平台> <目录> <sha256>
  local port; port="$(cat "$3/port")"
  printf '{"tag_name":"v%s","draft":false,"prerelease":false,"assets":[{"name":"agy-i18n-%s-%s.zip","digest":"sha256:%s","browser_download_url":"http://127.0.0.1:%s/agy-i18n-%s-%s.zip"}]}\n' \
    "$1" "$1" "$2" "$4" "$port" "$1" "$2" > "$3/latest.json"
}
start_update_server() { # <目录>
  mkdir -p "$1"; rm -f "$1/port"
  node "$ROOT/test/e2e/update-server.js" "$1" & UPDATE_SERVER_PID=$!
  for _ in $(seq 50); do [ -f "$1/port" ] && break; sleep 0.1; done
  export AGY_I18N_UPDATE_API="http://127.0.0.1:$(cat "$1/port")/latest.json"
  export NO_PROXY="127.0.0.1,localhost${NO_PROXY:+,$NO_PROXY}" no_proxy="127.0.0.1,localhost${no_proxy:+,$no_proxy}"
}
# make_download_dir <目录> <平台>：模拟"下载"文件夹：本次解压的安装包 + 旧 zip + 旧版本 + 无关文件
make_download_dir() {
  local dl="$1" plat="$2" p
  rm -rf "$dl"; mkdir -p "$dl"
  p="$dl/agy-i18n-9.0.1"; mkdir -p "$p/dist"
  cp -R "$ROOT/src" "$ROOT/locales" "$ROOT/scripts" "$ROOT/cli.js" "$ROOT/package.json" "$p/"
  cp -R "$ROOT/dist/payload" "$p/dist/payload"
  echo zip > "$dl/agy-i18n-9.0.1-$plat.zip"
  echo zip > "$dl/agy-i18n-9.0.0-$plat (1).zip"
  mkdir -p "$dl/agy-i18n-9.0.0/scripts"; echo x > "$dl/agy-i18n-9.0.0/cli.js"
  mkdir -p "$dl/agy-i18n-8.0.0-$plat/agy-i18n-8.0.0/scripts"; echo x > "$dl/agy-i18n-8.0.0-$plat/agy-i18n-8.0.0/cli.js"
  mkdir -p "$dl/agy-i18n-7.0.0/scripts" "$dl/agy-i18n-7.0.0/.git"; echo x > "$dl/agy-i18n-7.0.0/cli.js"
  echo keep > "$dl/agy-i18n-notes.txt"
  mkdir -p "$dl/other"; echo keep > "$dl/other/a.txt"
}
check_download_dir() { # <目录> <平台>
  local dl="$1" plat="$2" i
  for i in $(seq 100); do [ -e "$dl/agy-i18n-9.0.1" ] || break; sleep 0.1; done
  [ ! -e "$dl/agy-i18n-9.0.1" ] && ok "清理：安装窗口关闭后删除了本次的安装包文件夹" || bad "安装包文件夹未删除"
  [ ! -e "$dl/agy-i18n-9.0.1-$plat.zip" ] && [ ! -e "$dl/agy-i18n-9.0.0-$plat (1).zip" ] && ok "清理：删除了下载的 zip（含浏览器重名的副本）" || bad "zip 未删除"
  [ ! -e "$dl/agy-i18n-9.0.0" ] && [ ! -e "$dl/agy-i18n-8.0.0-$plat" ] && ok "清理：删除了旧版本文件夹（含多套一层的解压文件夹）" || bad "旧版本未删除"
  [ -d "$dl/agy-i18n-7.0.0" ] && [ -f "$dl/agy-i18n-notes.txt" ] && [ -f "$dl/other/a.txt" ] && ok "清理：不碰 git 仓库和无关文件" || bad "误删了无关文件"
}
