"""Junta os tufos: python atlas.py pasta_exr saida. planta.png RGB = cor somada (sRGB, /1.25), A = recorte; planta_l.png = parte que e' do sol."""
import bpy, numpy as np, sys, os
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, distance_transform_edt as edt
I, O = sys.argv[1:3]; A = np.zeros((2048, 4096, 5), np.float32)
def exr(p):
    im = bpy.data.images.load(p); w, h = im.size; a = np.zeros(w * h * 4, np.float32); im.pixels.foreach_get(a); return a.reshape(h, w, 4)[::-1]
for i in range(24):
    if not os.path.exists(I + "/%02d_ceu.exr" % i): continue
    c, s = exr(I + "/%02d_ceu.exr" % i), exr(I + "/%02d_sol.exr" % i); al = np.clip(c[..., 3], 0, 1); d = np.maximum(al, .02)[..., None]; c, s = c[..., :3] / d, s[..., :3] / d; t = c + s; k = s.sum(-1) / np.maximum(t.sum(-1), 1e-4)
    m = np.minimum(1, np.minimum(np.arange(512), 511 - np.arange(512)) / 10.); al = al * m[None]; al[:4] = 0
    ix = edt(al < .25, return_distances=False, return_indices=True); t = t[ix[0], ix[1]]; k = k[ix[0], ix[1]]  # sangra a cor para fora do recorte
    x, y = (i * 512, 0) if i < 8 else ((i - 8) % 8 * 512, 1024 + (i - 8) // 8 * 512); h = t.shape[0]; A[y:y + h, x:x + 512] = np.dstack([t, al, k])
rgb = np.clip(A[..., :3] / 1.25, 0, 1); rgb = np.where(rgb <= .0031308, rgb * 12.92, 1.055 * rgb ** (1 / 2.4) - .055)
Image.fromarray((np.dstack([rgb, np.clip(A[..., 3] * 1.15, 0, 1)]) * 255 + .5).astype(np.uint8), "RGBA").save(O + "/planta.png")
Image.fromarray((np.clip(A[..., 4], 0, 1) * 255 + .5).astype(np.uint8)).resize((2048, 1024), Image.BOX).save(O + "/planta_l.png")
