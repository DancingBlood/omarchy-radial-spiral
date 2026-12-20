#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
config=$HOME/.config
qsdir=$config/quickshell/omarchy-radial
tpl=radial-spiral-theme.json.tpl
[[ $(readlink "$qsdir" || :) == "$PWD" ]] || { echo "No installation linked to this checkout"; exit 0; }
qs -c omarchy-radial kill || true
for button in "SUPER + ALT + mouse:273" "mouse:276"; do
  line="o.bind_hold(\"$button\", \"Open radial\", \"qs -c omarchy-radial ipc call radial open fastpull\", \"Release radial\", \"qs -c omarchy-radial ipc call radial release\")"
  sed -i --follow-symlinks "\\|^$line$|d" "$config/hypr/bindings.lua"
done
sed -i --follow-symlinks '/^o\.launch_on_start("qs -c omarchy-radial -d -n")$/d' "$config/hypr/autostart.lua"
unlink "$qsdir"
if [[ $(readlink "$config/omarchy/themed/$tpl" || :) == "$PWD/$tpl" ]]; then
  unlink "$config/omarchy/themed/$tpl"
fi
hyprctl reload
