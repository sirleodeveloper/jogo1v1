"""Simbolos dos cartoes do menu: mascara branca de 1200 px -> osso gasto em relevo, 320 px. python simbolos.py pasta [saida]
Desenhos: game-icons.net (Lorc, Delapouite e outros, CC BY 3.0), ver assets/real/menu/CREDITOS.md"""
import glob, os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as g, distance_transform_edt as dist
P, O = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "assets/real/menu"; r = np.random.default_rng(3)
for f in sorted(glob.glob(P + "/*.png")):
    a = np.asarray(Image.open(f).convert("L"), "f4") / 255; n = a.shape[0]; no = lambda s: (lambda x: x / x.std())(g(r.normal(size=(n, n)), s))
    a = np.clip((g(a, 2.2) - .5 + .03 * no(4)) * 4 + .5, 0, 1); d = dist(a > .5); h = np.minimum(d, 11) / 11
    gy, gx = np.gradient(g(h, 2.0) * 13 + .22 * no(3)); nz = 1 / np.sqrt(1 + gx ** 2 + gy ** 2); luz = np.clip((gx * .40 + gy * .66 + .62) * nz, 0, 1.4)
    gasto = np.clip((no(2.2) * .7 + no(20) * .9 - 2.2) * 1.2, 0, 1); y = np.linspace(0, 1, n)[:, None]
    t = (.40 + .68 * luz) * (.98 - .20 * y + .05 * no(30)) * (1 - .45 * gasto)
    c = np.clip(np.dstack([t * .86, t * .82, t * .735]), 0, 1); som = np.roll(g(a, 13), 12, 0) * .8  # sombra embaixo
    al = a + som * (1 - a); o = np.dstack([c * a[..., None], al]); k = n // 320 if n % 320 == 0 else 0
    im = [np.asarray(Image.fromarray(o[..., i].astype("f4")).resize((320, 320), Image.BOX)) for i in range(4)]; al = np.maximum(im[3], 1e-4)
    Image.fromarray((np.dstack([im[0] / al, im[1] / al, im[2] / al, im[3]]).clip(0, 1) * 255).round().astype("u1"), "RGBA").save("%s/s_%s.bin" % (O, os.path.basename(f)[:-4]), "WEBP", quality=92, method=6)
