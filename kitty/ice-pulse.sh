#!/usr/bin/env bash
# Breathes kitty's cursor, active border and active tab through the ice and steel blues.
# Run from inside kitty (uses $KITTY_LISTEN_ON):  ~/.config/kitty/ice-pulse.sh &
colors=(3a4754 8fa5b8 c4d6e4 ecf6fc ffffff ecf6fc c4d6e4 8fa5b8)
delay=${1:-0.15}
i=0
while :; do
  c=${colors[i % ${#colors[@]}]}
  kitten @ set-colors -a \
    cursor="#$c" active_border_color="#$c" active_tab_background="#$c" 2>/dev/null || exit 0
  i=$((i + 1))
  sleep "$delay"
done
