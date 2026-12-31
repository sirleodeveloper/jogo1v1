"""Ceu em camadas: python ceu.py pasta_com_kloo.npy_e_over.npy [fundo.webp antigo]
nuvens.png = faixa de 180 x 22 graus que emenda nas pontas: R nuvem solta (quanto cobre), G luz da nuvem solta, B ceu encoberto
serra.png  = so' a serra, recortada do fundo antigo, com transparencia; so' o relevo (0,5 = medio), a cor vem do ar da hora. Fotos do ceu: Poly Haven, CC0 (kloofendal_48d, overcast_soil)."""
import sys, numpy as np, cv2
I, R = sys.argv[1], "/home/user/jogo1v1/assets/real/scene/"
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def strip(n, x0, w=4096, seam=360):
    a = np.load(f"{I}/{n}.npy")[-532:-20]  # 0 a 22,5 graus
    a = np.roll(a, -x0, 1)[:, : w + seam].astype(np.float32); k = ss(0, 1, np.linspace(0, 1, seam))[None, :, None]
    o = a[:, :w].copy(); o[:, :seam] = a[:, w : w + seam] * (1 - k) + a[:, :seam] * k; return o
a = strip("kloo", 5500); l = a.mean(2); rb = a[..., 2] / np.maximum(a[..., 0], 1e-4)  # vermelho sobre azul: ceu limpo e' azul
base = np.percentile(rb, 6, axis=1)[:, None]; base = cv2.GaussianBlur(base, (1, 61), 0).reshape(-1, 1)
al = ss(.10, .62, (rb - base) / np.maximum(1 - base, .08)); al *= ss(0, 60, np.arange(512)[::-1])[:, None] * .6 + .4
br = l / np.percentile(l[al > .6], 90); b = strip("over", 0); m = b.mean(2); m = m / cv2.GaussianBlur(m, (0, 0), 260) 
cv2.imwrite(R + "nuvens.png", (np.dstack([np.clip(m * .5, 0, 1), np.clip(br * .8, 0, 1), al]) * 255).astype(np.uint8)); print("nuvens", al.mean(), br[al > .5].mean(), m.min(), m.max())
if len(sys.argv) > 2:
    f = cv2.imread(sys.argv[2]).astype(np.float32); y0, y1 = 168, 412; h = f.shape[0]
    g = f.mean(2); sm = cv2.GaussianBlur(g, (3, 3), 0); d = sm[2:] - sm[:-2]; d[:y0] = 0; d[270:] = 0
    # a crista e' a maior queda de luz de cada coluna, sem saltar de uma coluna para a outra
    c = -d[y0:270]; cost = c.max() - c; acc = cost.copy(); fr = np.zeros(cost.shape, int)
    for x in range(1, cost.shape[1]):
        o = np.stack([np.pad(acc[:, x - 1], 3, constant_values=1e9)[3 + s : 3 + s + len(cost)] + abs(s) * 1.0 for s in (-3, -2, -1, 0, 1, 2, 3)]); j = o.argmin(0); fr[:, x] = j - 3; acc[:, x] += o[j, np.arange(len(cost))]
    r = np.zeros(cost.shape[1], int); r[-1] = acc[:, -1].argmin()
    for x in range(cost.shape[1] - 1, 0, -1): r[x - 1] = r[x] + fr[r[x], x]
    r = cv2.GaussianBlur((r + y0 + 1).astype(np.float32)[None], (5, 1), 0)[0]; yy = np.arange(h)[:, None]; al = np.clip(yy - r[None] - .5, 0, 1)
    for x in range(f.shape[1]): k = int(r[x]) + 3; f[:k, x] = f[k, x]
    l = f.mean(2); l = l / cv2.GaussianBlur(l, (0, 0), 34) * 128; o = np.dstack([l, l, l, al * 255])[y0:y1]; cv2.imwrite(R + "serra.png", o.clip(0, 255).astype(np.uint8)); print("serra", o.shape, r.min(), r.max(), "linhas", y0 / h, y1 / h)
