#!/usr/bin/env bash
# check_todos.sh - list every %TODO left, grouped by file, with a total.
#   scripts/check_todos.sh                  # whole repo
#   scripts/check_todos.sh scripts/ windows/  # only some folders
cd "$(dirname "$0")/.." || exit 1
[ $# -gt 0 ] || set -- .
grep -rn --exclude-dir=.git --exclude=check_todos.sh '%TODO' "$@" | sort
echo "----"
echo "$(grep -rn --exclude-dir=.git --exclude=check_todos.sh '%TODO' "$@" | wc -l) TODOs left in $*"
