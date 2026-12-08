#!/usr/bin/env bash
# Applies the ROG Mech palette to the motherboard's Aura RGB, then saves it
# as the OpenRGB profile "rog-mech" so hyprland can load it with `openrgb -p rog-mech`.
#   rog-mech.sh [static|accent|breathe|off]
# Colours: plain white for the ice accent (#ecf6fc in waybar/colors.css), with a
# dim white and the steel blue volt #a9cbe8 in accent mode. LEDs show the faint
# blue of #ecf6fc far stronger than a screen, so the accent is driven as pure white.
set -euo pipefail

white=FFFFFF
white_dim=404040
volt=A9CBE8
dev=0 # ASUS ROG STRIX Z390-F GAMING Addressable (see `openrgb -l`)

case ${1:-static} in
  static)  args=(-m static -c "$white") ;;
  # Direct mode takes one colour per LED, in `openrgb -l` order:
  # Addressable 1 (x3), Addressable 2, Addressable 3.
  accent)  args=(-m direct -c "$white,$white_dim,$white,$volt,$white") ;;
  breathe) args=(-m breathing -c "$white") ;;
  off)     args=(-m off) ;;
  *) echo "usage: $0 [static|accent|breathe|off]" >&2; exit 1 ;;
esac

openrgb --noautoconnect -d "$dev" "${args[@]}" --save-profile rog-mech
