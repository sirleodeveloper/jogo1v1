"""Pano usado: dobras largas, soltas e desiguais numa folha periodica de 1 m. python amassado.py saida.png
RG normal, B vao/quina (0,5 = plano), A altura"""
import numpy as np, sys, cv2
from scipy.ndimage import gaussian_filter as gf
R = 1024; rg = np.random.default_rng(7); y, x = np.mgrid[0:R, 0:R] / R; H = np.zeros((R, R)); st = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
def ondula(s, k): q = gf(rg.normal(size=(R, R)), s, mode="wrap"); return q / q.std() * k
ux, uy = ondula(70, .022) + ondula(26, .004), ondula(70, .022) + ondula(26, .004)
for i in range(120):
    cx, cy = rg.random(2); a = rg.normal(0, .55) + (0 if i % 3 else np.pi / 2 * rg.choice([.5, -.5, 1])); L = rg.uniform(.05, .20); w = rg.uniform(.007, .020); k = rg.uniform(.25, 1.) * w * .42; cur = rg.uniform(-2.2, 2.2)
    dx, dy = (x + ux - cx + .5) % 1 - .5, (y + uy - cy + .5) % 1 - .5; u, v = dx * np.cos(a) + dy * np.sin(a), -dx * np.sin(a) + dy * np.cos(a); v = v - cur * u * u; t = np.clip(1 - np.abs(u) / L, 0, 1); ww = w * (.45 + .9 * t); m = st(0, .7, t)
    H += k * m * (np.exp(-(v / ww) ** 2) - .55 * np.exp(-((v - 1.7 * ww) / (1.15 * ww)) ** 2))  # quina de um lado, vale do outro
H += ondula(34, .0011) + ondula(9, .00010); g = lambda a, e: (np.roll(a, -1, e) - np.roll(a, 1, e)) * R / 2
N = np.dstack([-g(H, 1), g(H, 0), np.ones_like(H)]); N /= np.linalg.norm(N, axis=2, keepdims=True); c = H - gf(H, 28, mode="wrap"); print("inclinacao media", np.degrees(np.arccos(N[..., 2])).mean())
im = np.clip(np.dstack([c / c.std() * .16 + .5, N[..., 1] * .5 + .5, N[..., 0] * .5 + .5, H / H.std() * .2 + .5]), 0, 1); im = (im * 255 + .5).astype(np.uint8); cv2.imwrite(sys.argv[1], im)
