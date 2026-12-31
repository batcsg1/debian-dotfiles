#!/usr/bin/env bash
# Applies the ROG Mech palette to the motherboard's Aura RGB, then saves it
# as the OpenRGB profile "rog-mech" so hyprland can load it with `openrgb -p rog-mech`.
#   rog-mech.sh [static|accent|breathe|off]
# Colours: the kererū's plumage green (#8cb88f in waybar/colors.css), with its wing
# plum and the sky in accent mode. LEDs wash soft colours out towards white, so all
# three are driven as more saturated versions of the same hues.
set -euo pipefail

green=30FF40
plum=90103C
sky=40A0FF
dev=0 # ASUS ROG STRIX Z390-F GAMING Addressable (see `openrgb -l`)

case ${1:-static} in
  static)  args=(-m static -c "$green") ;;
  # Direct mode takes one colour per LED, in `openrgb -l` order:
  # Addressable 1 (x3), Addressable 2, Addressable 3.
  accent)  args=(-m direct -c "$green,$plum,$green,$sky,$green") ;;
  breathe) args=(-m breathing -c "$green") ;;
  off)     args=(-m off) ;;
  *) echo "usage: $0 [static|accent|breathe|off]" >&2; exit 1 ;;
esac

openrgb --noautoconnect -d "$dev" "${args[@]}" --save-profile rog-mech
