#!/usr/bin/env bash
# check_todos.sh - list every %TODO left, grouped by file, with a total.
cd "$(dirname "$0")/.."
DIR="${1:-.}"
grep -rn --exclude-dir=.git --exclude=check_todos.sh '%TODO' "$DIR" | sort
echo "----"
echo "$(grep -rn --exclude-dir=.git --exclude=check_todos.sh '%TODO' "$DIR" | wc -l) TODOs left in $DIR"
