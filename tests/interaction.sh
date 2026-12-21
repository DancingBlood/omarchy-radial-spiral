#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export XDG_RUNTIME_DIR=$work
export QT_QPA_PLATFORM=offscreen
export QSG_RHI_BACKEND=software
unset WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE
cp *.qml *.js "$XDG_RUNTIME_DIR/"
cp tests/InteractionTest.qml "$XDG_RUNTIME_DIR/shell.qml"
timeout 5 qs -p "$XDG_RUNTIME_DIR" 2>&1 | tee "$XDG_RUNTIME_DIR/test.log"
grep -q "interaction checks passed" "$XDG_RUNTIME_DIR/test.log"
