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
[[ $(grep -c "radial.lua" "$HOME/.config/hypr/bindings.lua") == 1 ]]
./uninstall.sh
for file in bindings autostart; do
  [[ $(cat "$HOME/.config/hypr/$file.lua") == '-- untouched' ]]
done
binding='o.bind_hold("mouse:276", "Open radial", "qs -c omarchy-radial ipc call radial open fastpull", "Release radial", "qs -c omarchy-radial ipc call radial release")'
echo "$binding" >>"$HOME/.config/hypr/bindings.lua"
./install.sh --thumb
./uninstall.sh
grep -Fxq "$binding" "$HOME/.config/hypr/bindings.lua"
./install.sh --thumb --adopt
./uninstall.sh
if grep -Fq "$binding" "$HOME/.config/hypr/bindings.lua"; then exit 1; fi
touch "$HOME/.config/omarchy/themed/radial-spiral-theme.json.tpl"
if ./install.sh 2>/dev/null; then exit 1; fi
[[ ! -L $HOME/.config/quickshell/omarchy-radial ]]
