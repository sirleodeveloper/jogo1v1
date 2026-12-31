"""Marca em fundos.json, para cada foto de perto, quais quadrinhos (32 x 32) estao vazios, cheios ou na borda: python quadrinhos.py
O jogo nao desenha os vazios e pinta os cheios antes do ceu, que ali nem e' calculado. A imagem na tela e' a mesma. Rode depois de refazer uma foto."""
import json, numpy as np
from PIL import Image
from scipy.ndimage import maximum_filter, minimum_filter
F = "assets/real/lugar/fundos.json"; N = 32; d = json.load(open(F))
for k, v in d.items():
    for c in v["near"]:
        a = np.array(Image.open(c["tex"].replace("res://", "")).convert("RGBA"))[..., 3]; H, W = a.shape; m = (2 * int(H * .008) + 1, 2 * int(W * .008) + 1) # folga: os galhos balancam
        hi = maximum_filter(a, m, mode="constant", cval=0); lo = minimum_filter(a, m, mode="nearest"); ys = np.linspace(0, H, N + 1).astype(int); xs = np.linspace(0, W, N + 1).astype(int)
        c["grade"] = "".join("0" if hi[ys[j]:ys[j + 1], xs[i]:xs[i + 1]].max() < 2 else ("2" if lo[ys[j]:ys[j + 1], xs[i]:xs[i + 1]].min() >= 254 else "1") for j in range(N) for i in range(N))
        print(k, W, H, {x: c["grade"].count(x) * 100 // N ** 2 for x in "012"})
json.dump(d, open(F, "w"))
