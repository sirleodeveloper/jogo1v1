#!/bin/sh
# roda uma cena de teste com video por software e mostra so erros do jogo
xvfb-run -a godot --audio-driver Dummy --rendering-driver opengl3 --fixed-fps 60 "$@" 2>&1 | grep -vE "vsync|use_vsync|^$|Godot Engine|OpenGL API" 
