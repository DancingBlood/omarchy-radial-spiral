#!/usr/bin/env bash
set -eu
mode=$1
pid=$2
[[ $pid =~ ^[1-9][0-9]*$ ]] || exit 1
case $mode in
  shell) dir=$(omarchy-cmd-terminal-cwd "$pid") ;;
  process) dir=$(readlink "/proc/$pid/cwd") ;;
  *) exit 1 ;;
esac
[[ -d $dir ]] || exit 1
if [[ $3 == Editor ]]; then
  root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) && dir=$root
fi
printf '%s\n' "$dir"
