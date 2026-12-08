#!/usr/bin/env bash
# ROG Mech pipes (Debian package pipes-sh, installed as /usr/games/pipes). Like
# tty-clock it has no config file, only flags, and it only accepts ANSI colours
# 0-7, which come from kitty: 7 ice white #ecf6fc, 4 volt_dim #7ca1c2, 6 cyan #7fb4c9.
# -t 0 is the plain box-drawing pipe set. Extra flags are passed through.
exec pipes -t 0 -c 7 -c 4 -c 6 -p 2 -f 75 -r 4000 -R "$@"
