"""Letreiro da abertura (assets/real/menu/nome.bin): Bebas Neue (OFL), gasta como tinta velha, numa linha so'. python logo.py bebas.ttf saida.bin"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter as g, zoom
F, O = sys.argv[1:3]; K = 2; W, H = 1940, 330; r = np.random.default_rng(8)
im = Image.new("L", (W * K, H * K)); d = ImageDraw.Draw(im); f = ImageFont.truetype(F, 372 * K)
x = 24 * K
for t in "ONE HIT FINISH":  # letra a letra, com folga entre elas
    b = d.textbbox((0, 0), t, font=f, stroke_width=3 * K)
    if t != " ": d.text((x - b[0], 20 * K - d.textbbox((0, 0), "H", font=f)[1]), t, 255, font=f, stroke_width=3 * K, stroke_fill=255); x += b[2] - b[0] + 15 * K
    else: x += 62 * K
print("largura", x // K)
a = np.asarray(im, "f4") / 255; n = lambda s: (lambda x: x / x.std())(g(r.normal(size=a.shape), s))
a = np.clip((g(a, 2.4) - .5 + .035 * n(3) + .02 * n(9)) * 5 + .5, 0, 1)      # borda levemente comida
gasto = np.clip((n(1.6) * .7 + n(14) * .9 - 2.35) * 1.3, 0, 1); risca = np.clip((n((1.0, 26)) - 2.9) * 1.1, 0, 1)
a *= 1 - .62 * np.maximum(gasto, risca)
y = np.linspace(0, 1, a.shape[0])[:, None]; tom = np.clip(.90 - .10 * y + .035 * n(22) + .018 * n(1.2), 0, 1)
o = np.dstack([tom * 255, tom * 250, tom * 238, a * 255]).clip(0, 255).astype("u1")
Image.fromarray(o, "RGBA").resize((W, H), Image.LANCZOS).save(O, "WEBP", quality=92, method=6)
