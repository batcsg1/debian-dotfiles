#!/usr/bin/env bash
# Applies the ROG Mech palette to the motherboard's Aura RGB, then saves it
# as the OpenRGB profile "rog-mech" so hyprland can load it with `openrgb -p rog-mech`.
#   rog-mech.sh [static|accent|breathe|off]
# Colours: the mint accent (#71dfb6 in waybar/colors.css), with a dim mint and the
# venom green (#48b351) in accent mode. LEDs wash pastels out towards white, so both
# are driven as more saturated versions of the same hues.
set -euo pipefail

mint=28FFA0
mint_dim=0A4028
venom=14FF28
dev=0 # ASUS ROG STRIX Z390-F GAMING Addressable (see `openrgb -l`)

case ${1:-static} in
  static)  args=(-m static -c "$mint") ;;
  # Direct mode takes one colour per LED, in `openrgb -l` order:
  # Addressable 1 (x3), Addressable 2, Addressable 3.
  accent)  args=(-m direct -c "$mint,$mint_dim,$mint,$venom,$mint") ;;
  breathe) args=(-m breathing -c "$mint") ;;
  off)     args=(-m off) ;;
  *) echo "usage: $0 [static|accent|breathe|off]" >&2; exit 1 ;;
esac

openrgb --noautoconnect -d "$dev" "${args[@]}" --save-profile rog-mech
