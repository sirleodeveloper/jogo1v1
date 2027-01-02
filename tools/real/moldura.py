"""Moldura dos cartoes (assets/ui/moldura.png apagada, moldura_on.png escolhida) e as joias do meio. python moldura.py pasta
Textura 2x: canto de 48 unidades + miolo que estica. Aro de ferro velho, canto curvo com cravo, fio de ouro gasto."""
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as g, zoom
O = sys.argv[1]
n = 256 * 4; y, x = np.mgrid[0:n, 0:n].astype("f4"); un = n / 128.0  # a textura inteira tem 128 x 128 unidades
px, py = (x + .5) / un, (y + .5) / un; dx, dy = np.minimum(px, 128 - px), np.minimum(py, 128 - py)
r = np.random.default_rng(5); R = np.hypot(dx, dy); reto = np.minimum(dx, dy)
def smin(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)
d = smin(reto - 6.0, R - 25.0, 5.0)  # < 0 = ferro
cravo = np.abs(dx - 11.5) + np.abs(dy - 11.5) - 5.2; anel = np.abs(R - 20.5) - .55  # losango e risco gravado
h = np.clip(-d / 2.2, 0, 1) ** .6 * 2.0 * (1 - .0 * d) - np.clip(1 - np.abs(anel + .55) / .8, 0, 1) * (R > 15) * (reto > 2.0) * 1.1
h = np.minimum(h, np.clip(reto / 1.4, 0, 1) * 2.0); h += np.clip(-cravo / 2.6, 0, 1) * 2.6 - np.clip(1 - np.abs(cravo - .8) / .9, 0, 1) * 1.0
fio = np.clip(1 - np.abs(d - 3.0) / .75, 0, 1); hf = fio ** .5 * 1.0; H = h + hf
ru = g(r.normal(size=(n, n)), 3); ru /= ru.std(); ru2 = g(r.normal(size=(n, n)), 26); ru2 /= ru2.std(); H = H + .05 * ru
gy, gx = np.gradient(g(H, 1.2) * un * .55); nz = 1 / np.sqrt(1 + gx ** 2 + gy ** 2); L = np.array([-.45, -.72, .53]); luz = np.clip((-gx * L[0] * 1 - gy * L[1] * 1 + L[2]) * nz, 0, 1.4)
def faz(ferro, ouro, cr, k, gl):
    m = np.clip(.5 - d * un / 4, 0, 1); f = np.clip(.5 + (np.clip(fio, 0, 1) - .35) * 3, 0, 1) * (1 - m); c = np.clip(.5 - cravo * un / 4, 0, 1)
    cor = np.array(ferro)[None, None] * (1 + .10 * ru2 + .05 * ru)[..., None]; cor = cor * (1 - c[..., None]) + np.array(cr) * c[..., None]; cor = cor * (1 - f[..., None]) + np.array(ouro) * (1 + .12 * ru2)[..., None] * f[..., None]
    o = cor * (.28 + 1.25 * luz)[..., None] * k + (luz ** 9)[..., None] * np.array(ouro) * .35 * k
    som = np.clip(1 - np.abs(d) / 9.0, 0, 1) ** 2 * .75 * (d > 0); a = np.maximum(m, np.maximum(f * .96, som)); o = o * np.maximum(m, f)[..., None]
    if gl: q = np.clip(1 - np.maximum(d - 3, 0) / 14.0, 0, 1) ** 2 * .30 * (d > 3) * (1 - f); a2 = np.maximum(a, q); o += np.array([.75, .44, .20]) * (q * .9)[..., None]; a = a2
    o = np.dstack([o.clip(0, 1), a.clip(0, 1)])
    p = o.copy(); p[..., :3] *= p[..., 3:]; s = p.reshape(256, 4, 256, 4, 4).mean((1, 3)); s[..., :3] /= np.maximum(s[..., 3:], 1e-4)
    return Image.fromarray((s.clip(0, 1) * 255).round().astype("u1"), "RGBA")
faz([.235, .222, .205], [.60, .50, .35], [.42, .36, .27], 1.0, 0).save(O + "/moldura.png", optimize=True)
faz([.50, .415, .285], [.95, .80, .55], [.62, .13, .09], 1.12, 1).save(O + "/moldura_on.png", optimize=True)
