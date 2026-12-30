#!/bin/bash
# retratos dos lugares para as telas de Campanha e Treino, tirados do próprio jogo: tools/dev/vistas.sh <pasta temporária>
cd "$(dirname "$0")/../.."
printf '%s\n' colina sakura torii neve nuvens lirios capim ruinas | xargs -P 4 -I{} tools/dev/snap.sh res://tools/dev/arena_prev.tscn --resolution 1280x436 -- "$1/v_{}.png" {} x vazio >/dev/null
python3 - "$1" <<'P'
import sys
from PIL import Image
for n in "colina sakura torii neve nuvens lirios capim ruinas".split():
    Image.open(f"{sys.argv[1]}/v_{n}.png").convert("RGB").resize((640, 218), 3).save(f"assets/scenes/{n}_vista.webp", quality=86, method=6)
P
