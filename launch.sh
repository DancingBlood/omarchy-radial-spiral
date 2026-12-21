#!/usr/bin/env bash
set -eu
require() {
  command -v -- "$1" >/dev/null && return
  notify-send 'Radial menu' "Missing command: $1"
  exit 127
}
require "$1"
if [[ $1 == omarchy-launch-terminal && ${3:-} == -e ]]; then
  require "$4"
fi
exec "$@"
