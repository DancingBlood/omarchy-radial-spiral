#!/usr/bin/env bash
set -eu
address=$1
pid=$2
[[ $address =~ ^0x[0-9a-f]+$ && $pid =~ ^[1-9][0-9]*$ ]] || exit 1
case $3 in
  fileCopy) mods=CTRL; key=C ;;
  cut) mods=CTRL; key=X ;;
  paste) mods=CTRL; key=V ;;
  rename) mods=''; key=F2 ;;
  preview) mods=''; key=space ;;
  openWith) mods=ALT; key=Return ;;
  newFolder) mods='CTRL SHIFT'; key=N ;;
  *) exit 1 ;;
esac
# Wait for layer-shell to release keyboard focus before asking Folio.
sleep .055
hyprctl eval "
local w=hl.get_window('address:$address')
if not w or w.pid~=$pid or w.class~='folio' or not w.active then
    error('Folio selection is no longer active')
end
local function send(state)
    hl.dispatch(hl.dsp.send_key_state({window=w,mods='$mods',key='$key',state=state}))
end
send('down')
hl.timer(function() send('up') end, {timeout=45,type='oneshot'})
" || notify-send 'Radial menu' 'Return to the original Files window and retry.'
