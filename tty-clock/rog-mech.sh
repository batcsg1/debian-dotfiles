#!/usr/bin/env bash
# ROG Mech tty-clock. tty-clock has no config file, only flags, so they live here.
# It can only pick from the 8 ANSI colours: -C 6 is kitty's color6, mint #71dfb6.
# No -x: its box is drawn in the terminal foreground, a white frame. Skip -b: it sets blink.
# Extra flags are passed through:  ~/.config/tty-clock/rog-mech.sh -S
exec tty-clock -c -s -C 6 -f '%a %d %b %Y' "$@"
