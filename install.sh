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
for path in "$config/quickshell/omarchy-radial" "$config/omarchy/themed/$tpl"; do
  expected=$PWD
  [[ $path != */"$tpl" ]] || expected=$PWD/$tpl
  if [[ -e $path || -L $path ]] && [[ $(readlink "$path" || :) != "$expected" ]]; then
    echo "Existing path conflicts with radial installation: $path" >&2
    exit 1
  fi
done
link "$PWD" "$config/quickshell/omarchy-radial"
link "$PWD/$tpl" "$config/omarchy/themed/$tpl"
adopt=false
thumb=false
for option in "$@"; do
  case $option in
    --adopt) adopt=true ;;
    --thumb) thumb=true ;;
    *) echo "Unknown option $option" >&2; exit 2 ;;
  esac
done
append() {
  local marker="-- omarchy-radial-spiral managed" line
  line=$(grep -Fnx "$2" "$1" | head -1 | cut -d: -f1 || :)
  if [[ -z $line ]]; then
    printf "\n%s\n%s\n" "$marker" "$2" >> "$1"
  elif [[ $line == 1 || $(sed -n "$((line-1))p" "$1") != "$marker" ]]; then
    if $adopt; then
      sed -i --follow-symlinks "${line}i $marker" "$1"
    else
      echo "Leaving existing line in $1 unmanaged. Use --adopt to include it in uninstall." >&2
    fi
  fi
}
append "$bindings" 'o.bind_hold("SUPER + ALT + mouse:273", "Open radial", "qs -c omarchy-radial ipc call radial open fastpull", "Release radial", "qs -c omarchy-radial ipc call radial release")'
if $thumb; then
  append "$bindings" 'o.bind_hold("mouse:276", "Open radial", "qs -c omarchy-radial ipc call radial open fastpull", "Release radial", "qs -c omarchy-radial ipc call radial release")'
fi
append "$bindings" 'dofile(os.getenv("HOME") .. "/.config/quickshell/omarchy-radial/radial.lua")'
append "$start" 'o.launch_on_start("qs -c omarchy-radial -d -n")'
hyprctl reload
qs -c omarchy-radial ipc show >/dev/null 2>&1 || qs -c omarchy-radial -d -n
