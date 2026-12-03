#!/bin/bash
cd "$(dirname "$0")" || exit 1
[ -d scripts/macos ] || cd .. || exit 1
. scripts/macos/common.sh
bash scripts/macos/uninstall.sh "$@"; rc=$?
[ $rc -eq 0 ] && close_prompt 0 || close_prompt 1
exit $rc
