#!/usr/bin/env bash
# Streams cava's raw 0-7 bar levels to Waybar as block characters, one line per frame.
# uniq drops repeated frames, so the bars stop redrawing during silence.
#
# cava's "auto" input picks a silent device here (the Bluetooth headset's
# microphone), so it's pointed at an output's monitor explicitly: the one the playing
# app uses, which isn't always the default. It's restarted when that changes.
base=$(dirname "$0")/../cava.conf
conf=${XDG_RUNTIME_DIR:-/tmp}/waybar-cava-$$.conf

trap 'kill "$cava" 2>/dev/null; rm -f "$conf"' EXIT
trap 'exit' TERM

# The output to show: the playing app's, else any other active stream's. With no sound
# at all it stays on the current one ($1), so pausing doesn't restart cava.
# (hypr/scripts/rgb-beat.py picks its output the same way.)
pick_sink() {
  local players number name=
  players=$(playerctl -a status -f '{{playerName}} {{status}}' 2>/dev/null | sed -n 's/ Playing$//p')
  number=$(pactl -f json list sink-inputs 2>/dev/null | jq -r --arg players "$players" '
    ($players | ascii_downcase | split("\n") | map(select(. != ""))) as $playing
    | map(select(.corked | not))
    | map(. + {about: ("\(.properties["application.name"]) \(.properties["application.process.binary"])" | ascii_downcase)})
    | (map(select(.about as $a | any($playing[]; . as $p | $a | contains($p)))) + .)[0].sink // empty')
  [ -n "$number" ] && name=$(pactl list sinks short | awk -v n="$number" '$1 == n { print $2 }')
  echo "${name:-${1:-$(pactl get-default-sink)}}"
}

while :; do
  sink=$(pick_sink "$sink")
  { cat "$base"; printf '\n[input]\nmethod = pulse\nsource = %s.monitor\n' "$sink"; } > "$conf"
  cava -p "$conf" > >(sed -u 's/;//g;s/0/▁/g;s/1/▂/g;s/2/▃/g;s/3/▄/g;s/4/▅/g;s/5/▆/g;s/6/▇/g;s/7/█/g' | stdbuf -oL uniq) &
  cava=$!
  # During silence nothing is written to Waybar, so SIGPIPE can't stop cava after
  # the bar exits; the EXIT trap does.
  while kill -0 "$cava" 2>/dev/null && [ "$(pick_sink "$sink")" = "$sink" ]; do
    sleep 2
  done
  kill "$cava" 2>/dev/null
  wait "$cava" 2>/dev/null
  sleep 1 # don't spin if cava keeps failing (e.g. the audio server restarting)
done
