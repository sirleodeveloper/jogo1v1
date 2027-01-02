"""Cartoes da personalizacao: poe as fotos de estudio (real/dev_cartoes.gd) sobre um fundo escuro e guarda em WebP. python cartoes.py pasta [saida]"""
import glob, os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as g
P, O = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "assets/real/cartao"; os.makedirs(O, exist_ok=True)
r = np.random.default_rng(4)
for f in sorted(glob.glob(P + "/*.png")):
    i = np.asarray(Image.open(f).convert("RGBA"), "f4") / 255; h, w = i.shape[:2]; a = i[..., 3:]
    y, x = np.mgrid[0:h, 0:w]; y = y / h; x = x / w
    k = np.exp(-(((x - .42) / .55) ** 2 + ((y - .34) / .50) ** 2)); n = g(r.normal(size=(h, w)), 40); n /= n.std()
    b = (np.array([.052, .060, .070]) + k[..., None] * np.array([.135, .148, .160])) * (1 + .06 * n[..., None])
    o = i[..., :3] * a + b * (1 - a)
    Image.fromarray((o * 255 + r.uniform(-.5, .5, o.shape)).clip(0, 255).astype("u1")).save("%s/%s.bin" % (O, os.path.basename(f)[:-4]), "WEBP", quality=86, method=6)
