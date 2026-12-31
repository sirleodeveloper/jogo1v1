"""Logo ONE HIT FINISH pintado por um pincel de cerdas simulado, e o risco vermelho do menu: python logo.py fonte_com_kanji.ttf"""
import sys, numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
R = np.random.default_rng(11); W, H, K = 1500, 960, 2
ink = np.zeros((H * K, W * K), np.float32)
def spline(P, n=260):
    P = np.array(P, float); P = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); o = []
    for i in range(1, len(P) - 2):
        t = np.linspace(0, 1, n // (len(P) - 3) + 1, endpoint=False)[:, None]; a, b, c, d = P[i - 1:i + 3]
        o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack(o + [P[-2][None]])
def smooth(n, k):
    x = R.standard_normal(n + 6 * k); g = np.exp(-np.linspace(-2, 2, 4 * k + 1) ** 2); x = np.convolve(x, g / np.sqrt((g ** 2).sum()), "same"); return x[3 * k:3 * k + n]
def stroke(P, w, dry=.55, tail=1., head=1., slant=.62):
    """P: caminho; w: largura; dry: onde a tinta comeca a faltar (0..1); a ponta chata do pincel fica inclinada"""
    C = spline(P) * K; n = len(C); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9; s = np.linspace(0, 1, n)
    N = np.stack([-T[:, 1], T[:, 0]], 1); edge = np.array([np.cos(slant), -np.sin(slant)]); N = N * .82 + edge * np.sign((N @ edge))[:, None] * .30
    press = np.minimum(1, .62 + 3.2 * s / head) * np.where(s > .72, 1 - (.62 * tail) * ((s - .72) / .28) ** 1.4, 1) * (1 + .05 * smooth(n, 30))
    m = int(w * K * .95)
    for j in range(m):
        q = (j + R.random()) / m * 2 - 1; rim = abs(q); a0 = max(0, R.normal(0, .012) + .018 * rim); a1 = 1 - max(0, R.exponential(.05) * tail * (1 + rim))
        load = R.normal(1.0, .20) - .20 * rim ** 3; line = q * w * K * .5 * press[:, None] * N + C + N * (smooth(n, 40) * .5 * K)[:, None]
        wet = load - np.maximum(0, s - dry) / (1 - dry + 1e-6) * R.uniform(.25, 1.25) * tail + .22 * smooth(n, 14); on = (wet > .22) & (s >= a0) & (s <= a1); th = R.uniform(1.2, 2.7)
        for i in range(0, n - 2, 2):
            if on[i]: cv2.line(ink, tuple((line[i] * 8).astype(int)), tuple((line[i + 2] * 8).astype(int)), float(min(1, .72 + .4 * wet[i])), max(1, int(round(th))), cv2.LINE_AA, 3)
    for _ in range(int(w * .10)):  # respingos do fim do gesto
        p = C[-1] + T[-1] * R.exponential(w * .30) * K + N[-1] * R.normal(0, w * .28) * K; cv2.circle(ink, tuple((p * 8).astype(int)), int(R.uniform(1, 3.4) * 8), .9, -1, cv2.LINE_AA, 3)
# linha de cima: ONE HIT
stroke([(196, 92), (120, 150), (66, 262), (78, 352), (140, 352), (214, 262), (246, 160), (218, 92), (160, 96)], 46, .55, .7)
stroke([(318, 118), (300, 220), (268, 362)], 44, .6); stroke([(318, 122), (362, 232), (398, 350)], 45, .7, .5); stroke([(488, 64), (456, 200), (400, 356)], 40, .5, 1.1)
stroke([(548, 116), (528, 230), (494, 340)], 46, .7, .5); stroke([(536, 122), (610, 104), (702, 92)], 36, .45); stroke([(524, 226), (588, 210), (656, 206)], 34, .5); stroke([(492, 340), (572, 322), (660, 316)], 38, .5)
stroke([(806, 66), (782, 210), (738, 372)], 47, .55); stroke([(912, 30), (900, 190), (862, 392)], 50, .55, 1.1); stroke([(716, 232), (820, 204), (962, 182)], 35, .5)
stroke([(1024, 106), (1002, 214), (962, 344)], 47, .6)
stroke([(1050, 92), (1160, 72), (1310, 58), (1424, 64)], 42, .35, 1.2); stroke([(1206, 78), (1186, 210), (1128, 372)], 50, .5, 1.1)
# linha de baixo: FINISH
stroke([(146, 470), (116, 640), (48, 868)], 52, .5, 1.1); stroke([(40, 482), (180, 452), (330, 424), (470, 416)], 44, .35, 1.2); stroke([(56, 640), (160, 612), (270, 596)], 38, .45)
stroke([(368, 500), (340, 630), (292, 776)], 48, .6)
stroke([(466, 492), (438, 630), (394, 780)], 46, .6); stroke([(464, 496), (520, 640), (566, 772)], 47, .7, .5); stroke([(676, 424), (636, 600), (566, 778)], 42, .5, 1.1)
stroke([(742, 480), (716, 610), (668, 762)], 48, .6)
stroke([(1010, 452), (916, 452), (838, 508), (846, 572), (930, 622), (936, 694), (850, 752), (716, 794), (640, 806)], 45, .55, 1.2)
stroke([(1092, 440), (1072, 580), (1016, 752)], 48, .55); stroke([(1250, 400), (1226, 600), (1160, 846)], 52, .5, 1.2); stroke([(1006, 612), (1130, 584), (1300, 566)], 36, .45, 1.1)
a = cv2.resize(np.clip(ink, 0, 1), (W, H), interpolation=cv2.INTER_AREA)
im = Image.fromarray((a * 255).astype(np.uint8)); d = ImageDraw.Draw(im); f = ImageFont.truetype(sys.argv[1], 84)
for i, c in enumerate("一撃必殺"): d.text((1322, 452 + i * 88), c, 236, font=f)
a = np.asarray(im); ys, xs = np.nonzero(a > 8); a = a[max(ys.min() - 6, 0):ys.max() + 6, max(xs.min() - 6, 0):xs.max() + 6]
def png(f, a): cv2.imwrite(f, np.dstack([np.full_like(a, 255)] * 3 + [a]))
png("assets/ui/logo.png", cv2.resize(a, (900, round(a.shape[0] * 900 / a.shape[1])), interpolation=cv2.INTER_AREA))
W, H = 620, 40; ink = np.zeros((H * K, W * K), np.float32); stroke([(12, 22), (200, 19), (420, 18), (606, 15)], 11, .35, 1.1, .2)
png("assets/ui/risco.png", cv2.resize((np.clip(ink, 0, 1) * 255).astype(np.uint8), (W, H), interpolation=cv2.INTER_AREA))
