#!/usr/bin/env bash
# ROG Mech pipes (Debian package pipes-sh, installed as /usr/games/pipes). Like
# tty-clock it has no config file, only flags, and it only accepts ANSI colours
# 0-7, which come from kitty: 2 plumage green #8cb88f, 5 wing plum #b0627a, 4 sky #8eaec5.
# -t 0 is the plain box-drawing pipe set. Extra flags are passed through.
exec pipes -t 0 -c 2 -c 5 -c 4 -p 2 -f 75 -r 4000 -R "$@"
