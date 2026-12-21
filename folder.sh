#!/usr/bin/env bash
set -euo pipefail
dir=$2
[[ -d $dir ]] || exit 1
case $1 in
  details) stat --printf='Folder: %n\nOwner: %U\nPermissions: %A\nModified: %y\n' -- "$dir" | zenity --text-info --title='Folder Properties' --width=520 --height=260; exit ;;
  createFolder) title='New Folder'; default='Untitled Folder' ;;
  createFile) title='New Text File'; default='Untitled.txt' ;;
  *) exit 1 ;;
esac
name=$(zenity --entry --no-markup --title="$title" --text="$dir" --entry-text="$default") || exit 0
if [[ -z $name || $name == */* || $name == . || $name == .. ]]; then
  zenity --error --text='Enter a single file or folder name.'
  exit 1
fi
path=$dir/$name
if [[ $1 == createFolder ]]; then
  mkdir -- "$path" && exit 0
elif [[ ! -L $path && ! -e $path ]]; then
  (set -C; : > "$path") && exit 0
fi
zenity --error --text='Could not create this item. Check the name and permissions.'
exit 1
