#!/usr/bin/env python3
"""Pinceladas repetiveis (R: tracos largos, G: tracos finos, B: manchas) e icone. Tudo gerado aqui."""
import numpy as np, sys, math
from PIL import Image, ImageDraw, ImageFilter
OUT = sys.argv[1]
rng = np.random.default_rng(3)
S = 512


def strokes(n, ln, wd, ang, spread):
    im = Image.new("L", (S * 3, S * 3), 128)
    d = ImageDraw.Draw(im)
    for _ in range(n):
        x, y = rng.random(2) * S
        a = ang + rng.normal(0, spread)
        l, w, v = ln * rng.uniform(.5, 1.4), max(1, wd * rng.uniform(.4, 1.3)), int(np.clip(rng.normal(128, 44), 10, 245))
        c, s = math.cos(a), math.sin(a)
        poly = [(-l / 2, -w * .3), (-l * .3, -w / 2), (l * .35, -w * .45), (l / 2, 0), (l * .3, w * .5), (-l * .35, w * .4)]
        for ox in range(3):
            for oy in range(3):
                d.polygon([(x + ox * S + px * c - py * s, y + oy * S + px * s + py * c) for px, py in poly], fill=v)
    return im.filter(ImageFilter.GaussianBlur(.8)).crop((S, S, 2 * S, 2 * S))


def blobs():
    a = np.zeros((S, S))
    for o, k in ((4, 1.), (8, .5), (16, .25), (32, .12)):
        n = Image.fromarray(np.tile(rng.random((o, o)), (3, 3)).astype(np.float32)).resize((S * 3, S * 3), Image.BICUBIC)
        a += k * np.asarray(n)[S:2 * S, S:2 * S]
    a = (a - a.min()) / (a.max() - a.min())
    return Image.fromarray((a * 255).astype(np.uint8))


Image.merge("RGB", (strokes(2600, 70, 20, .5, .5), strokes(9000, 34, 5, 1.2, .35), blobs())).save(OUT + "/textures/brush.png")

# icone: lua de fim de tarde cortada por uma lamina
N = 512
yy, xx = np.mgrid[0:N, 0:N] / N
c0, c1, c2 = (np.array(c, float) for c in ((52, 40, 66), (214, 104, 74), (250, 196, 120)))
t = np.clip(yy + (xx - .5) * .15, 0, 1)[..., None]
bg = np.where(t < .55, c0 + (c1 - c0) * t / .55, c1 + (c2 - c1) * (t - .55) / .45)
br = np.asarray(Image.open(OUT + "/textures/brush.png"))[..., 0:1] / 255. - .5
bg = np.clip(bg + br * 40, 0, 255).astype(np.uint8)
im = Image.fromarray(bg).resize((N * 2, N * 2), 3)
d = ImageDraw.Draw(im)
d.ellipse((300, 330, 724, 754), fill=(255, 226, 170))
d.polygon([(0, 800), (260, 690), (470, 770), (720, 670), (1024, 780), (1024, 1024), (0, 1024)], fill=(58, 38, 52))
def bar(a, b, w0, w1, col):
    a, b = np.array(a, float), np.array(b, float)
    u = (b - a) / np.linalg.norm(b - a); n = np.array([-u[1], u[0]])
    d.polygon([tuple(a + n * w0), tuple(b + n * w1), tuple(b - n * w1), tuple(a - n * w0)], fill=col)
bar((250, 830), (800, 190), 26, 20, (236, 238, 240)); bar((262, 838), (806, 200), 9, 7, (150, 160, 176))
d.polygon([(780, 175), (815, 207), (850, 130)], fill=(236, 238, 240))
bar((180, 912), (262, 816), 22, 22, (44, 30, 38)); bar((196, 752), (330, 868), 16, 16, (196, 140, 70))
d.ellipse((150, 890, 206, 946), fill=(196, 140, 70))
im = im.resize((N, N), Image.LANCZOS)
im.save(OUT + "/icon/icon.png")
im.resize((192, 192), Image.LANCZOS).save(OUT + "/icon/icon_192.png")
Image.new("RGB", (432, 432), (150, 74, 70)).save(OUT + "/icon/bg_432.png")
bgim = im.resize((432, 432), Image.LANCZOS); bgim.save(OUT + "/icon/fg_432.png")


def leaf(n, S=256, tuft=False):
    """recorte de folhagem: RGB = tom, A = forma"""
    im = Image.new("LA", (S * 2, S * 2), (128, 0))
    d = ImageDraw.Draw(im)
    for i in range(n):
        v = int(np.clip(70 + 150 * i / n + rng.normal(0, 22), 20, 250))
        if tuft:
            x = S + rng.normal(0, S * .22); h = S * rng.uniform(.7, 1.75) * (1 - abs(x - S) / S * .7)
            lean = (x - S) * rng.uniform(.3, 1.1) + rng.normal(0, 22); w = rng.uniform(5, 11)
            p = [(x - w, 2 * S), (x + lean * .4 - w * .6, 2 * S - h * .55), (x + lean, 2 * S - h), (x + lean * .4 + w * .6, 2 * S - h * .55), (x + w, 2 * S)]
        else:
            r = S * .86 * math.sqrt(rng.random()); a = rng.random() * 6.28
            x, y = S + r * math.cos(a), S + r * math.sin(a) * .86
            l, w, t = rng.uniform(20, 46), rng.uniform(9, 19), rng.random() * 6.28
            c, s = math.cos(t), math.sin(t)
            p = [(x + px * c - py * s, y + px * s + py * c) for px, py in ((-l / 2, 0), (-l * .1, -w / 2), (l / 2, 0), (-l * .1, w / 2))]
        d.polygon(p, fill=(v, 255))
    im = im.resize((S, S), Image.LANCZOS)
    L, A = im.split()
    # tom medio sob o transparente para nao criar borda escura
    L = Image.composite(L, Image.new("L", L.size, 128), A.point(lambda q: 255 if q > 8 else 0))
    return Image.merge("RGBA", (L, L, L, A))


leaf(330).save(OUT + "/textures/leaves.png")
leaf(46, tuft=True).save(OUT + "/textures/tuft.png")
