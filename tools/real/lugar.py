"""Terreno, plantas e chao dos lugares novos: python lugar.py mata|sakura|neve atlas.png pasta_texturas
Os mesmos arquivos de field.py (que faz o campo), com o nome do lugar na frente, em assets/real/lugar/."""
import cv2, numpy as np, sys
from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc
ID, PL, TX = sys.argv[1:4]; R = "/home/user/jogo1v1/assets/real/lugar/" + ID + "_"; SEED = {"mata": 31, "sakura": 47, "neve": 63}[ID]
rg = np.random.default_rng(SEED); ss = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
SUN = np.array([-.5, -.8660]); TAN = np.tan(np.radians(19.))
W, H = 1536, 1152; x = np.linspace(-24, 24, W)[None, :].repeat(H, 0); z = np.linspace(-30, 6, H)[:, None].repeat(W, 1)
def noise(m, shape=None, px=32., g=rg):
    s = shape or (H, W); a = gf(g.standard_normal(s).astype(np.float32), m * px / 2.2, mode="wrap"); return (a - a.mean()) / a.std()
big, mid, small, fine = noise(5), noise(1.6), noise(.5), noise(.14)
def at(a, X, Z, h_=H, w_=W):
    r = mc(a, [np.atleast_1d(Z + 30.) / 36 * (h_ - 1), np.atleast_1d(X + 24.) / 48 * (w_ - 1)], order=1, mode="nearest"); return r if np.ndim(X) else float(r[0])
# relevo: a clareira e' plana e nunca passa de zero; em volta o chao sobe e ondula
lane = (1 - ss(6.0, 8.0, np.abs(x) + mid * .6)) * ss(-2.6, -1.5, z + mid * .25) * (1 - ss(1.6, 2.7, z + mid * .25))
k_ = {"mata": (.34, .10, .16), "sakura": (.16, .07, .12), "neve": (.30, .09, .20)}[ID]
h = (1 - lane) * (k_[1] * .9 + k_[1] * mid * .8 + k_[2] * big * ss(-3, -9, z)) * np.where(z > 1, .5, 1) + (1 - lane) * (.03 if ID != "neve" else .008) * small + k_[0] * ss(-3.0, -11, z)
flat = ss(.25, .85, lane); h = h * (1 - flat) + flat * (-.013 + (.0055 * small + .004 * fine if ID != "neve" else .004 * mid)); h = np.where(flat > .9, np.minimum(h, 0), h)
h4 = cv2.resize(h.astype(np.float32), (384, 288), interpolation=cv2.INTER_AREA); h4.tofile(R + "terreno.bin"); hy = lambda X, Z: at(h4, X, Z, 288, 384)

# ---------- plantas ----------
g = np.random.default_rng(SEED + 1); P, F = [], []
clump, spread, wild = noise(2.2, g=g), noise(.8, g=g), noise(6., g=g); HALF = lambda z: 1.12 * (8.6 - z) + 1.2
tone_ = lambda X, Z, s=.16: float(np.clip(.45 + .22 * at(wild, X, Z) + g.normal(0, s), 0, 1))
def put(X, Z, w_, h_, kind, tone): P.append((X, hy(X, Z) - .035 * h_, Z, g.uniform(-.42, .42), w_, h_, kind, tone, g.random(), g.random()))
def sow(n, zf, keep, size, kinds, wide=(.95, 1.25), hh=1., lim=99):
    """semeia n plantas: zf sorteia a profundidade, keep decide se nasce ali, size da' o tamanho"""
    i = t = 0
    while i < n and t < n * 60:
        t += 1; Z = zf(); X = g.uniform(-min(HALF(Z), lim), min(HALF(Z), lim)); c, s2 = at(clump, X, Z), at(spread, X, Z)
        if g.random() > keep(X, Z, c, s2): continue
        s = size(X, Z, c, s2); kd = int(kinds[g.integers(len(kinds))]); put(X, Z, s * g.uniform(*wide), s * hh, kd, tone_(X, Z)); i += 1
def leaves(n, keep, size):
    while len(F) < n:
        Z = g.uniform(-4.3, 3.0); X = g.uniform(-min(HALF(Z), 9.5), min(HALF(Z), 9.5)); c, s2 = at(clump, X, Z), at(spread, X, Z)
        if g.random() > keep(X, Z, c, s2): continue
        F.append((X, hy(X, Z) - .008, Z, g.uniform(0, 6.283), size(X, Z, c, s2), tone_(X, Z), g.random(), g.random()))
sig = lambda v, a, b: float(ss(a, b, v)); U = g.uniform
if ID == "mata":
    ALTAS, BAIXAS, FETO, FOLHA = range(8), range(8, 16), range(16, 20), (20, 21, 22, 23)
    trail = noise(1.8, g=g)
    walk = lambda X, Z: sig(1 - abs(Z + .15 + .35 * np.sin(X * .7)) / .95, 0, .8)  # por onde se luta o mato e' mais baixo
    sow(1500, lambda: -.95 - 23. * g.random() ** 1.55, lambda X, Z, c, s: sig(c + .6 * s, -1.3, .1), lambda X, Z, c, s: (U(.62, .90) + .07 * c) * (.62 + .38 * sig(-Z, .9, 4.)), ALTAS, hh=2.)
    sow(250, lambda: U(.58, 2.20), lambda X, Z, c, s: sig(at(trail, X, Z), -.5, .5), lambda X, Z, c, s: (U(.52, .80) + .05 * c) * (1. - .16 * sig(Z, 1.5, 2.3)), ALTAS, hh=2., lim=9)
    sow(230, lambda: U(-1.2, 1.2), lambda X, Z, c, s: 1 - .5 * walk(X, Z), lambda X, Z, c, s: U(.60, 1.05) * (1 - .30 * walk(X, Z)), BAIXAS, lim=9)
    sow(70, lambda: U(-.9, .75), lambda X, Z, c, s: sig(at(trail, X, Z), -.2, .9), lambda X, Z, c, s: U(.34, .48), ALTAS, hh=2., lim=9)
    sow(560, lambda: U(-7., -.7) if g.random() < .80 else U(.7, 2.9), lambda X, Z, c, s: sig(s, -.9, .7), lambda X, Z, c, s: U(.55, 1.05), BAIXAS, lim=13)
    sow(270, lambda: -.6 - 7. * g.random() ** 1.6 if g.random() < .74 else U(.6, 2.7), lambda X, Z, c, s: sig(-c + .4 * s, -.5, .8), lambda X, Z, c, s: U(.75, 1.25) * (.85 if Z > .5 else 1.), FETO, lim=12)
    sow(130, lambda: U(-6.5, -.9) if g.random() < .8 else U(.9, 2.8), lambda X, Z, c, s: sig(s, .1, 1.1), lambda X, Z, c, s: U(.8, 1.3), FOLHA, lim=12)
    leaves(5000, lambda X, Z, c, s: 1 - .35 * walk(X, Z), lambda X, Z, c, s: float(np.clip((.24 + .05 * c + .04 * s) * U(.6, 1.45) * (1 - .30 * walk(X, Z)), .08, .50)))
elif ID == "sakura":
    CURTA, MEIA = (8, 11, 13), (8, 9, 11, 12, 13, 15)
    thin = noise(1.1, g=g)
    sow(1750, lambda: -2.6 - 23. * g.random() ** 1.35, lambda X, Z, c, s: sig(c + .5 * s, -1.6, .2), lambda X, Z, c, s: U(.42, .78) * (1 + .35 * sig(-Z, 6, 18)), MEIA, (1.1, 1.7))
    sow(300, lambda: U(-3.4, -.9) if g.random() < .8 else U(1.3, 3.2), lambda X, Z, c, s: sig(at(thin, X, Z), -.1, 1.1), lambda X, Z, c, s: U(.28, .50), CURTA, (1., 1.6), lim=12)
    leaves(4600, lambda X, Z, c, s: .10 + .90 * sig(at(thin, X, Z) + .35 * s, -.5, .75) * (1 - .35 * sig(1 - abs(Z) / 1.1, 0, .7)), lambda X, Z, c, s: float(np.clip((.105 + .018 * at(thin, X, Z) + .05 * sig(-Z, 1.5, 4.)) * U(.6, 1.4), .04, .24)))
else:
    HASTE, TOUCA = range(8), (9, 11, 14, 15, 19)
    sow(46, lambda: -1.9 - 17. * g.random() ** 1.3, lambda X, Z, c, s: sig(c, .5, 1.4), lambda X, Z, c, s: U(.34, .60), HASTE, (.75, 1.), 2.)
    sow(150, lambda: -1.3 - 14. * g.random() ** 1.4 if g.random() < .84 else U(1.7, 3.2), lambda X, Z, c, s: sig(c + .5 * s, .4, 1.3), lambda X, Z, c, s: U(.40, .75), TOUCA)
P = np.array(P, np.float32); P = P[np.argsort(-P[:, 2])]; P.tofile(R + "capim.bin"); print(ID, "plantas", len(P), "tufos", len(F))
if F: F = np.array(F, np.float32); F = F[np.argsort(-F[:, 2])]; F.tofile(R + "folhas.bin")

# ---------- capim alto tapa sol e ceu do terreno ----------
den = np.zeros((H, W), np.float32)
for X, Y, Z, a, w_, h_, kd, *_ in P:
    i, j = int((Z + 30) / 36 * H), int((X + 24) / 48 * W)
    if 0 <= i < H and 0 <= j < W: den[i, j] += w_ * min(h_, 1.6) * (.62 if ID == "mata" else 1.)
den = gf(den, 9.) * 32 * 32; ao_f = np.exp(-.55 * den); up = np.zeros_like(den)
for d in np.linspace(.05, 4.2, 34):
    v = cv2.warpAffine(den, np.float32([[1, 0, -SUN[0] * d * 32], [0, 1, -SUN[1] * d * 32]]), (W, H), borderMode=cv2.BORDER_REPLICATE); up += v * np.clip(1 - d * TAN / 1.15, 0, 1) * 4.2 / 34
sol_f = np.exp(-.62 * up); tone = np.clip(.52 + .13 * mid + .10 * small + .07 * fine, 0, 1); k = np.clip({"mata": .75, "sakura": .62, "neve": 1.}[ID] + .14 * small + .16 * mid * (ID != "neve"), 0, 1)
q8 = lambda a: (np.clip(a, 0, 1) * 255 + np.random.default_rng(1).random(a.shape) * .9).clip(0, 255).astype(np.uint8)
cv2.imwrite(R + "land.png", cv2.resize(q8(np.dstack([sol_f, tone, k, ao_f])), (768, 576), interpolation=cv2.INTER_AREA))

# ---------- chao unico da clareira ----------
D = {"mata": 128., "sakura": 160., "neve": 128.}[ID]; CW, CH = int(16 * D), int(round(6.40625 * D / 4) * 4); X, Z = np.meshgrid((np.arange(CW) + .5) / D - 8, (np.arange(CH) + .5) / D - CH / D / 2); X, Z = X.astype(np.float32), Z.astype(np.float32); lin = lambda a: np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4)
def tex(n, m, rot=0., off=(0, 0)):
    s = int(m * D); c, sn = np.cos(rot), np.sin(rot); u = ((X * c - Z * sn + off[0]) / m * s).astype(np.float32); v = ((X * sn + Z * c + off[1]) / m * s).astype(np.float32); o = []
    for f, fl in (("Diffuse", 1), ("Displacement", 0)):
        a = cv2.resize(cv2.imread(f"{TX}/{n}_{f}.jpg", fl), (s, s), interpolation=cv2.INTER_AREA).astype(np.float32) / 255; a = cv2.remap(a, u % s, v % s, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP); o.append(a)
    hh = o[1]; return lin(o[0][..., ::-1]), (hh - hh.mean()) / max(hh.std(), 1e-3)
gn = np.random.default_rng(SEED + 2)
def nz(m): return cv2.resize(noise(m, (CH // 4, CW // 4), D / 4, gn), (CW, CH), interpolation=cv2.INTER_CUBIC)
def tint(t, col, keep=.35): c, hh = t; m = c.reshape(-1, 3).mean(0); g_ = c.mean(-1, keepdims=True) / m.mean(); return (g_ * (1 - keep) + c / m * keep) * np.array(col, np.float32), hh
def over(a, b, m, soft=.35): w = ss(.5 - soft / 2, .5 + soft / 2, m + (b[1] - a[1]) * .13 * (1 - np.abs(m * 2 - 1))); return a[0] * (1 - w[..., None]) + b[0] * w[..., None], a[1] * (1 - w) + b[1] * w
n1, n2, n3, n4, n5 = nz(1.7), nz(.7), nz(2.6), nz(.32), nz(.12); tn = at(tone, X, Z).astype(np.float32); dens = np.zeros((CH, CW), np.float32)
for f_ in F: cv2.circle(dens, (int((f_[0] + 8) * D), int(f_[2] * D + CH / 2)), int(.11 * D), 1., -1)
dens = gf(dens, .09 * D); PET = np.zeros((CH, CW), np.float32)
if ID == "mata":
    EARTH = np.array((.098, .078, .046)); s = over(tint(tex("brown_mud_leaves_01", 2.4, .5), EARTH, .5), tint(tex("forest_ground_04", 2.6, 1.9), EARTH * .9, .6), ss(-.5, .6, n1 + .4 * n4)); s = over(s, tint(tex("forrest_ground_01", 2.2, 2.6), EARTH * 1.12, .5), ss(.2, 1.1, n2 + .4 * n5))
    s = over(s, tint(tex("withered_grass", 2.1, .9), (.060, .088, .030), .08), ss(.05, .85, dens * .9 + .18 * n4 + .12 * n5), .8); rise = 1.
elif ID == "sakura":
    EARTH = np.array((.128, .098, .070)); s = over(tint(tex("dirt_floor", 2.7, .4), EARTH), tint(tex("forrest_ground_01", 2.3, 2.1, (1.3, .4)), EARTH * .92, .45), ss(-.4, .6, n1 + .3 * n4)); s = over(s, tint(tex("brown_mud_leaves_01", 2.2, 1.1), EARTH * .85, .45), ss(.5, 1.4, n2 + .4 * n4))
    s = over(s, tint(tex("withered_grass", 2.1, .9), (.078, .110, .040), .08), ss(.10, .95, dens * .95 + .16 * n4 + .14 * n5), .9); rise = .8
    # petalas caidas: juntam nas baixadas e contra o capim, em rastros do vento
    pr = np.random.default_rng(8); drift = ss(-.9, 1.6, nz(.9) + .7 * nz(.35) + .5 * nz(.15)); acc = drift / drift.max(); col_ = s[0].astype(np.float32).copy(); hp = s[1].astype(np.float32).copy(); n_ = 0
    while n_ < 30000:
        i, j = int(pr.integers(CH)), int(pr.integers(CW))
        if pr.random() > acc[i, j] ** 1.7: continue
        c = (np.array((.63, .40, .41)) * (1 - (q := pr.random())) + np.array((.76, .60, .59)) * q) * pr.uniform(.55, 1.05); r = pr.uniform(.0085, .0140) * D; an = pr.uniform(0, 180)
        ax = (int(r * 16), int(r * pr.uniform(.45, .75) * 16)); cv2.ellipse(col_, (int(j * 16), int(i * 16)), ax, an, 0, 360, [float(v) for v in c], -1, cv2.LINE_AA, 4); cv2.ellipse(PET, (int(j * 16), int(i * 16)), ax, an, 0, 360, 1., -1, cv2.LINE_AA, 4); n_ += 1
    s = (col_, hp + PET * .5)
else:
    base = np.full((CH, CW, 3), (.80, .82, .85), np.float32); lump = nz(.55) * .5 + nz(.22) * .28 + nz(.09) * .14 + nz(.035) * .10; s = (base, lump); rise = 1.1
col, hh = s
if ID != "neve": col = col * (.55 + .75 * tn)[..., None] * (1 + .10 * n1 + .07 * n2)[..., None]
hm = (hh * .0052 * rise + nz(.22) * .0016 + nz(.07) * .0008).astype(np.float32) if ID != "neve" else (nz(1.4) * .010 + hh * .0060).astype(np.float32)
gx = cv2.Sobel(hm, cv2.CV_32F, 1, 0, scale=1 / 8) * D; gz = cv2.Sobel(hm, cv2.CV_32F, 0, 1, scale=1 / 8) * D; vis = np.full((CH, CW), 9., np.float32)
for d in list(range(1, 12)) + list(range(12, 46, 3)): v = cv2.warpAffine(hm, np.float32([[1, 0, -SUN[0] * d], [0, 1, -SUN[1] * d]]), (CW, CH), borderMode=cv2.BORDER_REPLICATE); vis = np.minimum(vis, TAN - (v - hm) * D / d)
sol = ss(-.10, .16, vis); ao = np.clip(1 - np.maximum(0, gf(hm, 5) - hm) * 95 - np.maximum(0, gf(hm, 22) - hm) * 45, .25, 1) if ID != "neve" else np.clip(1 - np.maximum(0, gf(hm, 20) - hm) * 14, .6, 1)
at_a = cv2.imread(PL, -1)[..., 3].astype(np.float32) / 255
if at_a.shape[0] < 2048: at_a = cv2.resize(at_a, (4096, 2048), interpolation=cv2.INTER_LINEAR)
dep = [np.zeros((CH, CW), np.float32) for _ in range(3)]
for Xp, Yp, Zp, a, w_, h_, kd, *_ in P:
    if Zp < -9 or abs(Xp) > 13: continue
    kd = int(kd); A = at_a[0:1024, kd * 512:(kd + 1) * 512] if kd < 8 else at_a[1024 + (kd - 8) // 8 * 512:1536 + (kd - 8) // 8 * 512, (kd - 8) % 8 * 512:(kd - 8) % 8 * 512 + 512]
    n_ = A.shape[0]; ax = np.array([np.cos(a), -np.sin(a)]) * w_ / 512 * D; up_ = -SUN / TAN * h_ / n_ * D; c0 = np.array([(Xp + 8) * D, Zp * D + CH / 2])
    for b, (t0, t1) in enumerate(((0, .14), (.14, .40), (.40, 9.))):
        y0, y1 = (int(np.clip(t / h_, 0, 1) * n_) for t in (t0, t1))
        if y1 - y0 < 2: continue
        B = cv2.GaussianBlur(A[n_ - y1:n_ - y0], (0, 0), 2.); o = c0 + up_ * y1 - ax * 256; M = np.float32([[ax[0], -up_[0], o[0]], [ax[1], -up_[1], o[1]]]); q = M @ np.float32([[0, 512, 0, 512], [0, 0, y1 - y0, y1 - y0], [1, 1, 1, 1]])
        x0, x1, z0, z1 = int(max(0, q[0].min())), int(min(CW, q[0].max() + 1)), int(max(0, q[1].min())), int(min(CH, q[1].max() + 1))
        if x1 - x0 < 2 or z1 - z0 < 2: continue
        M[:, 2] -= (x0, z0); dep[b][z0:z1, x0:x1] += cv2.warpAffine(B, M, (x1 - x0, z1 - z0), flags=cv2.INTER_AREA)
sr = np.random.default_rng(5); th = max(1, round(2 * D / 256))
for f_ in F:
    c0 = np.array([(f_[0] + 8) * D, f_[2] * D + CH / 2]); h_ = f_[4]
    for j in range(9):
        o = c0 + sr.normal(0, .055, 2) * D; e = o + (-SUN / TAN * h_ * sr.uniform(.6, 1.05) + sr.normal(0, .35, 2) * h_) * D; mid_ = o * .55 + e * .45
        cv2.line(dep[0], tuple(int(v) for v in o), tuple(int(v) for v in mid_), .75, th, cv2.LINE_AA); cv2.line(dep[1], tuple(int(v) for v in mid_), tuple(int(v) for v in e), .85, th, cv2.LINE_AA)
u_ = D / 256; w3 = .55 if ID == "mata" else 1.
sh1 = gf(np.minimum(dep[0], 2.5), 1.2 * u_) + .75 * gf(np.minimum(dep[1], 2.5), 3.5 * u_); sh2 = .25 * gf(np.minimum(dep[1], 2.5), 9. * u_) + w3 * gf(np.minimum(dep[2], 2.5), 14. * u_); ao = ao * np.exp(-.5 * gf(np.minimum(dep[0], 3), 9 * u_))
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 0) ** (1 / 2.4) - .055); print("cor media", col.reshape(-1, 3).mean(0).round(3), "sol", sol.mean().round(3), "ao", ao.mean().round(3))
if ID != "neve": cv2.imwrite(R + "chao_c.png", q8(srgb(col)[..., ::-1]))
cv2.imwrite(R + "chao_s.png", cv2.resize(q8(np.dstack([np.exp(-1.05 * sh2)] * 3)), (CW // 2, CH // 2 // 4 * 4), interpolation=cv2.INTER_AREA)); cv2.imwrite(R + "chao_n.png", q8(np.dstack([sol * np.exp(-1.05 * sh1), .5 - gz * .5 / 1.2, .5 - gx * .5 / 1.2, ao])))
