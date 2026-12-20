#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
config=$HOME/.config
bindings=$config/hypr/bindings.lua
start=$config/hypr/autostart.lua
tpl=radial-spiral-theme.json.tpl
[[ -f $bindings && -f $start ]] || { echo "Requires Omarchy Lua bindings" >&2; exit 1; }
link() {
  [[ $(readlink "$2" || :) == "$1" ]] || ln -sT "$1" "$2"
}
mkdir -p "$config"/{quickshell,omarchy/themed}
mkdir -p "$HOME/.local/state/omarchy-radial"
link "$PWD" "$config/quickshell/omarchy-radial"
link "$PWD/$tpl" "$config/omarchy/themed/$tpl"
append() {
  grep -Fxq "$2" "$1" || printf '\n%s\n' "$2" >> "$1"
}
append "$bindings" 'o.bind_hold("SUPER + ALT + mouse:273", "Open radial", "qs -c omarchy-radial ipc call radial open fastpull", "Release radial", "qs -c omarchy-radial ipc call radial release")'
if [[ ${1:-} == --thumb ]]; then
  append "$bindings" 'o.bind_hold("mouse:276", "Open radial", "qs -c omarchy-radial ipc call radial open fastpull", "Release radial", "qs -c omarchy-radial ipc call radial release")'
fi
append "$start" 'o.launch_on_start("qs -c omarchy-radial -d -n")'
hyprctl reload
qs -c omarchy-radial ipc show >/dev/null 2>&1 || qs -c omarchy-radial -d -n
