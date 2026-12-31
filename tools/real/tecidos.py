"""Tramas do pano e do couro (fotos do Poly Haven, CC0) e o amassado. python tecidos.py pasta_das_fotos amassado.png assets/real/tex"""
import cv2, numpy as np, sys
I, AM, O = sys.argv[1:4]; rd = lambda n, k: cv2.imread("%s/%s_%s.jpg" % (I, n, k)).astype(np.float32); R = 1024
def fecha(a, m=160):  # emenda as bordas de um recorte
    for _ in range(2):
        w = np.linspace(0, 1, m)[:, None, None]; a = np.vstack([a[:m] * w + a[-m:] * (1 - w), a[m:-m]]); a = a.transpose(1, 0, 2)
    return a
def faz(nome, src, corte=None, var=1., sig=90, fosco=1.3):
    n, r, d = (rd(src, k) for k in ("nor_gl", "arm", "diffuse")); h = n.shape[0]
    if corte: n, r, d = (fecha(x[corte[1]:corte[1] + corte[2], corte[0]:corte[0] + corte[2]]) for x in (n, r, d))
    n, r, d = (cv2.resize(x, (R, R), interpolation=cv2.INTER_AREA) for x in (n, r, d)); g = d.mean(2); g = g / g.mean(); lg = cv2.GaussianBlur(np.tile(g, (3, 3)), (0, 0), sig)[R:2 * R, R:2 * R]; g = g / lg ** (1 - var * .5)
    cv2.imwrite("%s/%s_n.png" % (O, nome), n.astype(np.uint8)); cv2.imwrite("%s/%s_m.png" % (O, nome), np.dstack([r[..., 2], np.clip(r[..., 1] * fosco, 0, 255), np.clip(128 + (g - 1) * 128 * 1.5, 0, 255)]).astype(np.uint8)); print(nome, "rugosidade", r[..., 1].mean() / 255, "variacao", g.std())
faz("linen", "rough_linen"); faz("wool", "poly_wool_herringbone"); faz("hessian", "hessian_380"); faz("leather", "fabric_leather_02", (900, 100, 1140), 1.6, fosco=1.15)
import shutil; shutil.copy(AM, O + "/dobra.png")
