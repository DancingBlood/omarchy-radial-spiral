#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
export HOME=$(mktemp -d)
export PATH=$HOME:$PATH
for tool in qs hyprctl; do ln -s /usr/bin/true "$HOME/$tool"; done
mkdir -p "$HOME/.config/hypr"
for file in bindings autostart; do echo '-- untouched' >"$HOME/.config/hypr/$file.lua"; done
./install.sh --thumb
./install.sh --thumb
[[ $(grep -c 'Open radial' "$HOME/.config/hypr/bindings.lua") == 2 ]]
./uninstall.sh
for file in bindings autostart; do
  [[ $(cat "$HOME/.config/hypr/$file.lua") == '-- untouched' ]]
done
