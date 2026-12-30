"""Mapa do terreno (terreno.png): R = mato/palha, G = tom da terra, B = altura (0.5 = nivel da luta, 1 unidade = 1 m), A = umidade.
Cobre x de -24 a 24 e z de -30 a 6. Tambem recorta a copa que faz sombra (copa.png)."""
import numpy as np, sys
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, zoom
R = "/home/user/jogo1v1/assets/real/"
W, H = 1536, 1152
x = np.linspace(-24, 24, W)[None, :].repeat(H, 0); z = np.linspace(-30, 6, H)[:, None].repeat(W, 1)
rg = np.random.default_rng(12)
def noise(m, seed=0):  # m = tamanho da mancha em metros
    a = gf(rg.standard_normal((H, W)), m * 32 / 2.2, mode="wrap"); return (a - a.mean()) / a.std()
ss = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
big, mid, small, fine = noise(5), noise(1.6), noise(.5), noise(.14)
# trilha: sai do portal e chega na clareira da luta
px = -2.9 + (-10.5 - z) * .12; px = np.where(z > -10.5, -2.9 + (z + 10.5) * .20 + .35 * np.sin((z + 10.5) * .55), px)
path = 1 - ss(.55, 1.15, np.abs(x - px) + small * .10); path *= 1 - ss(-2.2, -1.3, z)
lane = (1 - ss(5.2, 7.2, np.abs(x) + mid * .8)) * ss(-2.4, -1.35, z + mid * .30 + small * .10) * (1 - ss(1.25, 2.3, z + mid * .28))
bare = np.clip(np.maximum(path, lane), 0, 1)
k = np.clip(1 - bare + .10 * small + .10 * fine, 0, 1)
h = (1 - bare) * np.where(z > 1, .25, 1.) * (.10 + .10 * mid + .16 * big * ss(-3, -9, z)) + (1 - bare) * .05 * small
h += .20 * ss(-3.2, -9, z) + .05 * ss(2.0, 4.6, z) * (1 + .5 * mid)            # sobe para o fundo e um pouco na frente
rut = np.exp(-((np.abs(x - px) - .42) / .13) ** 2) * path * .06; h -= rut
flat = ss(.25, .85, lane); h = h * (1 - flat) + flat * (-.011 + .0045 * small + .003 * fine)  # clareira: quase plana e nunca acima do pe
h = np.where(flat > .9, np.minimum(h, 0), h)
tone = np.clip(.52 + .13 * mid + .10 * small + .07 * fine - .22 * np.exp(-((z + .2) / .75) ** 2) * lane * .5 - .6 * rut / .06 * .25, 0, 1)
wet = np.clip(ss(.7, 1.7, mid * .6 + small * .6) * lane * .8 + rut / .06 * .6, 0, 1)
im = np.dstack([k, tone, np.clip(h + .5, 0, 1), wet]); Image.fromarray((im * 255 + .5).astype(np.uint8), "RGBA").save(R + "tex/terreno.png")
h16 = zoom(h, .25, order=1).astype(np.float32); h16.tofile(R + "terreno.bin"); print("altura", h16.shape, h.min().round(3), h.max().round(3), "clareira", h[(flat > .95)].min().round(3), h[(flat > .95)].max().round(3))
a = np.array(Image.open(R + "scene/perto.webp"))[2:501, 1538:2004, 3]; a = np.array(Image.fromarray(a).resize((256, 256), Image.LANCZOS)); a[-1] = a[0] = 0; a[:, 0] = a[:, -1] = 0
Image.fromarray(np.dstack([a] * 4), "RGBA").save(R + "tex/copa.png")
# as duas normais do chao num arquivo so': RG = terra, BA = palha (uma leitura a menos por ponto)
a, b = (np.array(Image.open(R + f"tex/{n}_n.png").convert("RGB")) for n in ("mud", "dry"))
Image.fromarray(np.dstack([a[..., 0], a[..., 1], b[..., 0], b[..., 1]]), "RGBA").save(R + "tex/chao_nn.png")
