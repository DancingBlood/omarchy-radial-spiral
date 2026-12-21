#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
config=$HOME/.config
qsdir=$config/quickshell/omarchy-radial
tpl=radial-spiral-theme.json.tpl
[[ $(readlink "$qsdir" || :) == "$PWD" ]] || { echo "No installation linked to this checkout"; exit 0; }
qs -c omarchy-radial kill || true
remove_owned() {
  local line escaped
  line=$2
  escaped=${line//./\\.}
  sed -i --follow-symlinks '/^-- omarchy-radial-spiral managed$/{
    N
    \|^-- omarchy-radial-spiral managed\n'"$escaped"'$|d
  }' "$1"
}
for button in "SUPER + ALT + mouse:273" "mouse:276"; do
  line="o.bind_hold(\"$button\", \"Open radial\", \"qs -c omarchy-radial ipc call radial open fastpull\", \"Release radial\", \"qs -c omarchy-radial ipc call radial release\")"
  remove_owned "$config/hypr/bindings.lua" "$line"
done
remove_owned "$config/hypr/bindings.lua" 'dofile(os.getenv("HOME") .. "/.config/quickshell/omarchy-radial/radial.lua")'
remove_owned "$config/hypr/autostart.lua" 'o.launch_on_start("qs -c omarchy-radial -d -n")'
unlink "$qsdir"
if [[ $(readlink "$config/omarchy/themed/$tpl" || :) == "$PWD/$tpl" ]]; then
  unlink "$config/omarchy/themed/$tpl"
fi
hyprctl reload
