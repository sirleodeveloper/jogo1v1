"""Recorte grosso do portal e da arvore (plano z = -9) para saber quando tapam o sol: assets/real/sol.json"""
import json, numpy as np
from PIL import Image
R = "assets/real/"; k = 17.6; CX, CY = 0., 1.6; T = (-1.12, 1.12, .32, -.38); o = {}
for n, a, b in (("portal", 546, 1274), ("arvore", 1536, 2006)):
    im = Image.open(R + "scene/%s.webp" % n).split()[-1]; w = 56 if n == "portal" else 40; h = 40; v = np.array(im.resize((w, h), Image.BOX)) / 255. * 9
    x = lambda p: T[0] * k + p / 2560 * (T[1] - T[0]) * k
    o[n] = {"x0": x(a), "x1": x(b), "y1": CY + T[2] * k, "y0": CY + T[2] * k - 503 / 799 * (T[2] - T[3]) * k, "w": w, "h": h, "a": v.round().astype(int).ravel().tolist()}
json.dump(o, open(R + "sol.json", "w"), separators=(",", ":"))
