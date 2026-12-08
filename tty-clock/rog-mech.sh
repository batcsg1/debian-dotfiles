#!/usr/bin/env bash
# ROG Mech tty-clock. tty-clock has no config file, only flags, so they live here.
# It can only pick from the 8 ANSI colours: -C 7 is kitty's color7, ice white #ecf6fc.
# No -x: its box is drawn in the terminal foreground, a white frame. Skip -b: it sets blink.
# Extra flags are passed through:  ~/.config/tty-clock/rog-mech.sh -S
exec tty-clock -c -s -C 7 -f '%a %d %b %Y' "$@"
