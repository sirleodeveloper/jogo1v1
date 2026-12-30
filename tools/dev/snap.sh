#!/bin/sh
# roda uma cena de teste com video por software, mostra so erros do jogo e para no primeiro erro de script
timeout ${T:-60} xvfb-run -a stdbuf -oL godot --audio-driver Dummy --rendering-driver opengl3 --fixed-fps 60 "$@" 2>&1 </dev/null | awk '/vsync|V-Sync|^$|Godot Engine|OpenGL API|godot-cpu-note|br != variant|_load_from_cache/{next} /SCRIPT ERROR|Parse Error/{e=1} {print; fflush()} e&&++n>10{exit 1}'
