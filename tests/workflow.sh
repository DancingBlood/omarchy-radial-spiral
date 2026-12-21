#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dir=$(mktemp -d)
trap 'rm -rf -- "$dir"' EXIT
git init -q "$dir/project"
mkdir "$dir/project/sub folder"
probe=$PWD/directory.sh
(
  cd "$dir/project/sub folder"
  [[ $("$probe" process "$BASHPID" Editor) == "$dir/project" ]]
  [[ $("$probe" process "$BASHPID" Files) == "$PWD" ]]
)
if ./directory.sh process invalid Editor; then exit 1; fi
notify-send() { echo "$*"; }
hyprctl() { printf '%s' "$2"; }
export -f notify-send hyprctl
for action in fileCopy cut paste rename preview openWith newFolder; do
  lua=$(./folio.sh 0xabcdef 1234 "$action")
  [[ $lua == *"w.class~='folio'"* && $lua == *"not w.active"* && $lua == *"w.pid~=1234"* ]]
done
for action in editCopy undo redo find all plainPaste native termCopy termPaste; do
  lua=$(./folio.sh 0xabc 1234 "$action")
  [[ $lua == *"not w.active"* && $lua == *"w.pid~=1234"* ]]
done
if ./folio.sh invalid 1234 paste; then exit 1; fi
if ./folio.sh 0xabc 1234 delete; then exit 1; fi
if ./launch.sh radial-nonexistent-command >"$dir/missing"; then exit 1; fi
grep -q 'Missing command' "$dir/missing"
zenity() { [[ $* == *--entry* ]] && printf %s "$entry" || :; }
export -f zenity
entry="new folder" ./folder.sh createFolder "$dir"
entry="note.txt" ./folder.sh createFile "$dir/new folder"
printf 'keep' >"$dir/new folder/note.txt"
if entry="note.txt" ./folder.sh createFile "$dir/new folder"; then exit 1; fi
if entry="../escape" ./folder.sh createFile "$dir"; then exit 1; fi
[[ $(cat "$dir/new folder/note.txt") == keep ]]
