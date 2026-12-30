#!/usr/bin/env python3
"""Recorta cada camada ao que ela tem desenhado e grava em assets/scenes com as medidas.

Uso: python3 tools/pack_scenes.py <pasta dos cenarios gerados>
"""
import json, os, sys
import numpy as np
from PIL import Image, ImageFilter

SRC, OUT = sys.argv[1], os.path.join(os.path.dirname(__file__), "..", "assets", "scenes")
os.makedirs(OUT, exist_ok=True)
J = os.path.join(OUT, "scenes.json")
info = json.load(open(J)) if os.path.exists(J) else {}
for s in ("lirios", "colina", "torii", "capim", "ruinas", "sakura", "neve", "nuvens", "menu"):
    for n in ("fundo", "meio", "campo", "chao", "frente", "perto"):
        p = f"{SRC}/{s}_{n}.webp"
        if not os.path.exists(p):
            continue
        im = Image.open(p)
        W, H = im.size
        if n == "perto":  # primeiro plano fora de foco, sem borda dura
            a = np.asarray(im).astype(np.float32); a[..., :3] *= a[..., 3:] / 255
            b = np.stack([np.asarray(Image.fromarray(a[..., c].astype(np.uint8)).filter(ImageFilter.GaussianBlur(W / 170))) for c in range(4)], 2).astype(np.float32)
            b[..., :3] *= 255 / np.maximum(b[..., 3:], 1); im = Image.fromarray(np.clip(b, 0, 255).astype(np.uint8))
        if (s, n) == ("nuvens", "campo"):  # o piso e' da camada da frente
            a = np.asarray(im).copy(); a[int(H * .6385):, :, 3] = 0; im = Image.fromarray(a)
        box = (0, 0, W, H)
        if im.mode == "RGBA":
            a = np.asarray(im)[..., 3] > 3
            ys, xs = np.nonzero(a.any(1))[0], np.nonzero(a.any(0))[0]
            box = (int(max(0, xs[0] - 2)), int(max(0, ys[0] - 2)), int(min(W, xs[-1] + 3)), int(min(H, ys[-1] + 3))) if len(ys) else (0, H - 4, W, H)
            im = im.crop(box)
        info.setdefault(s, {})[n] = [round(box[0] / W, 6), round(box[1] / H, 6), round(box[2] / W, 6), round(box[3] / H, 6)]
        im.save(f"{OUT}/{s}_{n}.webp", quality=92 if n == "fundo" else 88, method=6, exact=True)
json.dump(info, open(J, "w"), indent=1)
print({k: list(v) for k, v in info.items()}, sum(os.path.getsize(f"{OUT}/{f}") for f in os.listdir(OUT) if f.endswith(".webp")) // 1024, "KB")
