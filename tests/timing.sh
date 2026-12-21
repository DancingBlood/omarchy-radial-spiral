#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dir=$(mktemp -d)
cp *.qml *.js *.sh "$dir/"
sed -i -f tests/timing.sed "$dir/shell.qml"
qs -p "$dir" -d -n
trap 'qs -p "$dir" kill' EXIT
sleep 1
for i in {1..5}; do
  qs -p "$dir" ipc call radial open pinned
  sleep "${RADIAL_TEST_SECONDS:-.75}"
  qs -p "$dir" ipc call radial dismiss
  sleep .2
done
qs -p "$dir" log | grep -E 'qml: (swap|frames)' | tee "$dir/timings"
[[ $(grep -c 'qml: swap' "$dir/timings") == 5 ]]
