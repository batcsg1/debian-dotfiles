#!/usr/bin/env bash
# Breathes kitty's cursor, active border and active tab from wing plum to plumage green and breast white.
# Run from inside kitty (uses $KITTY_LISTEN_ON):  ~/.config/kitty/kereru-pulse.sh &
colors=(7a4250 5f8a68 76a27c 8cb88f e3e8e3 8cb88f 76a27c 5f8a68)
delay=${1:-0.15}
i=0
while :; do
  c=${colors[i % ${#colors[@]}]}
  kitten @ set-colors -a \
    cursor="#$c" active_border_color="#$c" active_tab_background="#$c" 2>/dev/null || exit 0
  i=$((i + 1))
  sleep "$delay"
done
