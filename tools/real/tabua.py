"""Tabuas da ponte: python tabua.py pasta_de_texturas. Cada oitavo da largura e' uma tabua; repete ao comprido.
ponte_tabua.png = cor; ponte_tabua_n.png RG = inclinacao, B = fresta (escuro = racha)."""
import sys, numpy as np, cv2
from scipy.ndimage import gaussian_filter as gf
I = sys.argv[1]; O = "assets/real/lugar/"
c = cv2.imread(I + "/rough_wood_Diffuse.jpg").astype(float) / 255; n = cv2.imread(I + "/rough_wood_nor_gl.jpg")[..., ::-1].astype(float) / 255
wr = lambda a, s: gf(a, (s, s) + (0,) * (a.ndim - 2), mode="wrap"); l = c.mean(-1); d = l - wr(l, 14); crack = np.clip(1 + np.minimum(d, 0) * 5.5, 0, 1)
g = c.mean(-1, keepdims=True); c = g + (c - g) * .85; c = c * np.array([.90, .98, 1.05]) * .92  # cinza lavado, so um fio de calor
c = c / np.maximum(wr(c.mean(-1), 90)[..., None], .05) * c.mean() * .5 + c * .5
cv2.imwrite(O + "ponte_tabua.png", (np.clip(c, 0, 1) * 255).astype(np.uint8))
cv2.imwrite(O + "ponte_tabua_n.png", (np.clip(np.dstack([crack, 1 - n[..., 1], n[..., 0]]), 0, 1) * 255).astype(np.uint8))
