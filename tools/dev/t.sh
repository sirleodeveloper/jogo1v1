#!/bin/sh
# roda um script de teste com limite de tempo; erro de script encerra na hora
s=$1; shift
timeout ${T:-60} stdbuf -oL godot --headless --fixed-fps 60 -s "$s" -- "$@" </dev/null 2>&1 | awk '/SCRIPT ERROR/{e=1} {print} e&&++n>12{exit 1}'
