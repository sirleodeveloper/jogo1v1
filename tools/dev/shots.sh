#!/bin/bash
# fotos dos cinco cenários, duas por vez: tools/dev/shots.sh <pasta> [leve]
cd "$(dirname "$0")/../.."
printf '%s\n' ${ARENAS:-vila floresta castelo ruinas campo} | xargs -P 3 -I{} tools/dev/snap.sh res://tools/dev/arena_prev.tscn --resolution ${RES:-1280x640} -- "$1/a_{}.png" {} $2 | grep -v V-Sync
