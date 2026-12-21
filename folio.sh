#!/usr/bin/env bash
set -eu
address=$1
pid=$2
[[ $address =~ ^0x[0-9a-f]+$ && $pid =~ ^[1-9][0-9]*$ ]] || exit 1
scope=folio
case $3 in
  editCopy) mods=CTRL; key=C; scope=app ;;
  termCopy) mods="CTRL SHIFT"; key=C; scope=app ;;
  termPaste|plainPaste) mods="CTRL SHIFT"; key=V; scope=app ;;
  undo) mods=CTRL; key=Z; scope=app ;;
  redo) mods="CTRL SHIFT"; key=Z; scope=app ;;
  find) mods=CTRL; key=F; scope=app ;;
  all) mods=CTRL; key=A; scope=app ;;
  native) mods=SHIFT; key=F10; scope=app ;;
  save) mods=CTRL; key=S; scope=app ;;
  back) mods=ALT; key=Left; scope=app ;;
  forward) mods=ALT; key=Right; scope=app ;;
  reload) mods=CTRL; key=R; scope=app ;;
  filePath) mods="CTRL SHIFT"; key=C ;;
  sort) mods=CTRL; key=S ;;
  duplicate) mods="CTRL SHIFT"; key=D ;;
  trash) zenity --question --title="Move to Trash" --text="Move the current Files selection to Trash?" || exit 0; mods=""; key=Delete ;;
  fileCopy) mods=CTRL; key=C ;;
  cut) mods=CTRL; key=X; scope=app ;;
  paste) mods=CTRL; key=V; scope=app ;;
  rename) mods=''; key=F2 ;;
  preview) mods=''; key=space ;;
  openWith) mods=ALT; key=Return ;;
  newFolder) mods='CTRL SHIFT'; key=N ;;
  *) exit 1 ;;
esac
# Wait for layer-shell to release keyboard focus before dispatch.
sleep .055
hyprctl eval "
local w=hl.get_window('address:$address')
if not w or w.pid~=$pid or ('$scope'=='folio' and w.class~='folio') or not w.active then
    error('Original window is no longer active')
end
local function send(state)
    hl.dispatch(hl.dsp.send_key_state({window=w,mods='$mods',key='$key',state=state}))
end
send('down')
hl.timer(function() send('up') end, {timeout=45,type='oneshot'})
" || notify-send 'Radial menu' 'Return to the original window and retry.'
