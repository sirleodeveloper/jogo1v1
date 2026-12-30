"""Recorta os fundos do Blender no que aparece na tela: python cortes.py pasta (perto.webp e mata.webp, qualquer tamanho)"""
import sys, os
from PIL import Image
I, R = sys.argv[1], "/home/user/jogo1v1/assets/real/scene/"
def cut(src, out, x0, y0, x1, y1, q=88):
    if os.path.exists(f"{I}/{src}.webp"): a = Image.open(f"{I}/{src}.webp"); a.crop(tuple(round(v) for v in (x0 * a.width, y0 * a.height, x1 * a.width, y1 * a.height))).save(R + out + ".webp", quality=q, exact=True); print(out, Image.open(R + out + ".webp").size)
cut("perto", "portal", 546 / 2560, 0, 1274 / 2560, 503 / 799); cut("perto", "arvore", 1536 / 2560, 0, 2006 / 2560, 503 / 799); cut("mata", "mata", 0, .04, 1, .62)
import numpy as np  # madeira velha: um pouco mais quente que o cinza da foto
a = np.array(Image.open(R + "portal.webp")).astype(float); w = np.clip((np.arange(a.shape[1]) / a.shape[1] - .52) / .02, 0, 1)[None, :, None] * np.clip((.985 - np.arange(a.shape[0]) / a.shape[0]) / .02, 0, 1)[:, None, None]
a[..., :3] *= 1 + w * (np.array([1.07, .955, .84]) - 1); Image.fromarray(a.clip(0, 255).astype(np.uint8), "RGBA").save(R + "portal.webp", quality=90, exact=True)
for n in ("portal", "arvore", "mata", "fundo"):  # o formato de textura do celular trabalha em blocos de 4
    i = Image.open(R + n + ".webp"); w, h = [(v + 3) // 4 * 4 for v in i.size]
    if (w, h) != i.size: i.resize((w, h), Image.LANCZOS).save(R + n + ".webp", quality=92, exact=True)
