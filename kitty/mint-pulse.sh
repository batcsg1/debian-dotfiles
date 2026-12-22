#!/usr/bin/env bash
# Breathes kitty's cursor, active border and active tab through jade and mint.
# Run from inside kitty (uses $KITTY_LISTEN_ON):  ~/.config/kitty/mint-pulse.sh &
colors=(328568 49af8d 5cc7a2 71dfb6 bdf7e9 71dfb6 5cc7a2 49af8d)
delay=${1:-0.15}
i=0
while :; do
  c=${colors[i % ${#colors[@]}]}
  kitten @ set-colors -a \
    cursor="#$c" active_border_color="#$c" active_tab_background="#$c" 2>/dev/null || exit 0
  i=$((i + 1))
  sleep "$delay"
done
