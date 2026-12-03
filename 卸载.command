#!/bin/bash
# 双击运行：卸载 Antigravity 原生语言包（macOS）
cd "$(dirname "$0")" || exit 1
. scripts/macos/common.sh
bash scripts/macos/uninstall.sh "$@"; rc=$?
[ $rc -eq 0 ] && close_prompt 0 || close_prompt 1
exit $rc
