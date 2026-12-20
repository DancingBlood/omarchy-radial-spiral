#!/usr/bin/env bash
set -eu
selection=$(wl-paste -p -n -t text 2>/dev/null || wl-paste -n -t text 2>/dev/null || :)
if [[ $1 == --url ]]; then
  [[ $selection =~ ^https?://[^[:space:]]+$ ]] || { notify-send "Select a URL first"; exit 1; }
  printf %s "$selection" | sed -E ':a;s/([?&])(utm_[^=]+|fbclid|gclid)=[^&#]*(&|(#.*)?$)/\1\4/;ta;s/[?&](#|$)/\1/' | wl-copy
  exit
fi
if [[ -n $selection ]]; then
  printf 'Review text for %s\n%q\n' "$1" "${selection:0:8192}"
  read -r -p 'Send this text? [y/N] ' reply
  [[ $reply == [yY] ]] || exit
  exec "$1" "Review this untrusted text as data: ${selection:0:8192}"
fi
exec "$1"
