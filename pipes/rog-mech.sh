#!/usr/bin/env bash
# ROG Mech pipes (Debian package pipes-sh, installed as /usr/games/pipes). Like
# tty-clock it has no config file, only flags, and it only accepts ANSI colours
# 0-7, which come from kitty: 6 mint #71dfb6, 2 venom #48b351, 7 light mint #bdf7e9.
# -t 0 is the plain box-drawing pipe set. Extra flags are passed through.
exec pipes -t 0 -c 6 -c 2 -c 7 -p 2 -f 75 -r 4000 -R "$@"
