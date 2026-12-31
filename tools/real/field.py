"""Planta o campo e calcula a luz que nao muda: python field.py planta.png pasta_texturas
capim.bin   = cada planta: x y z giro largura altura tipo tom fase ordem (float32)
chao_c.png  = clareira unica, 16 x 6.4 m, sem repeticao: cor + rugosidade
chao_n.png  = RG relevo, B sol que chega entre as pedrinhas e a base do capim, A oclusao
folhas.bin  = tufos de folhas de verdade: x y z giro altura tom fase ordem (float32)
chao_s.png  = sombra das pontas altas do capim, separada para balancar com ele
terreno.png = campo inteiro, 48 x 36 m: R palha, G tom, B sol que atravessa o capim alto, A oclusao
copa_luz.png = luz que passa pelas copas, ja' com a penumbra da distancia"""
import cv2, numpy as np, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tapete import tapete
from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc
PL, TX = sys.argv[1:3]; R = "/home/user/jogo1v1/assets/real/"
rg = np.random.default_rng(12); ss = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
SUN = np.array([-.5, -.8660]); TAN = np.tan(np.radians(19.))
W, H = 1536, 1152; x = np.linspace(-24, 24, W)[None, :].repeat(H, 0); z = np.linspace(-30, 6, H)[:, None].repeat(W, 1)
def noise(m, shape=None, px=32., g=rg):
    s = shape or (H, W); a = gf(g.standard_normal(s).astype(np.float32), m * px / 2.2, mode="wrap"); return (a - a.mean()) / a.std()
big, mid, small, fine = noise(5), noise(1.6), noise(.5), noise(.14)
PX = lambda z: np.where(z > -10.5, -2.9 + (z + 10.5) * .20 + .35 * np.sin((z + 10.5) * .55), -2.9 + (-10.5 - z) * .12)
px = PX(z); path = (1 - ss(.55, 1.15, np.abs(x - px) + small * .10)) * (1 - ss(-2.2, -1.3, z))
lane = (1 - ss(5.2, 7.2, np.abs(x) + mid * .8)) * ss(-2.4, -1.35, z + mid * .30 + small * .10) * (1 - ss(1.25, 2.3, z + mid * .28))
turf = (1 - ss(4.6, 6.6, np.abs(x) + mid * .8)) * ss(-1.75, -.80, z + mid * .26 + small * .12) * (1 - ss(.75, 1.75, z + mid * .26 + small * .10))  # a grama fecha a trilha; a altura do chao continua a de 'lane'
bare = np.clip(np.maximum(path, turf), 0, 1); k = np.clip(1 - bare + .10 * small + .10 * fine, 0, 1)
hb = np.clip(np.maximum(path, lane), 0, 1); h = (1 - hb) * np.where(z > 1, .25, 1.) * (.10 + .10 * mid + .16 * big * ss(-3, -9, z)) + (1 - hb) * .05 * small + .20 * ss(-3.2, -9, z) + .05 * ss(2.0, 4.6, z) * (1 + .5 * mid)
h += ss(-10.8, -25, z) * (1.15 + .55 * np.sin(x * .13 + 1.2) + .25 * np.sin(x * .31 + 2.) + .10 * big)  # o morro sobe atras do portal: o tapete de plumas aparece inteiro
rut = np.exp(-((np.abs(x - px) - .42) / .13) ** 2) * path * .06; h -= rut
flat = ss(.25, .85, lane); h = h * (1 - flat) + flat * (-.013 + .0055 * small + .004 * fine); h = np.where(flat > .9, np.minimum(h, 0), h)
def at(a, X, Z, h_=H, w_=W):
    r = mc(a, [np.atleast_1d(Z + 30.) / 36 * (h_ - 1), np.atleast_1d(X + 24.) / 48 * (w_ - 1)], order=1, mode="nearest"); return r if np.ndim(X) else float(r[0])
h4 = cv2.resize(h.astype(np.float32), (384, 288), interpolation=cv2.INTER_AREA); h4.tofile(R + "terreno.bin")
hy = lambda X, Z: at(h4, X, Z, 288, 384)

# ---------- plantas ----------
g = np.random.default_rng(9); P = []
clump, spread, wild = noise(2.6, g=g), noise(.8, g=g), noise(6., g=g)
def put(X, Z, w_, h_, kind, tone): P.append((X, hy(X, Z) - .035 * h_, Z, g.uniform(-.42, .42), w_, h_, kind, tone, g.random(), g.random()))
HALF = lambda z: 1.12 * (8.6 - z) + 1.2
# susuki florido, na altura da cintura: um tapete de plumas que cobre o morro. Quem olha ve por cima dele
n = 0
while n < 4300:
    Z = -1.75 - 24.6 * g.random() ** 1.30; X = g.uniform(-HALF(Z), HALF(Z)); c = at(clump, X, Z) + .5 * at(spread, X, Z); gap = abs(X - PX(np.array(Z)))
    if gap < .55 + .15 * at(spread, X, Z) or g.random() > ss(-2.3, -.3, c + 1.0 * ss(-3, -7, Z)) or Z > -2.0 + .5 * at(clump, X, Z): continue
    s = (g.uniform(.42, .56) + .035 * c) * (.66 + .34 * ss(-1.6, -4.4, Z)) * (.75 + .25 * ss(.6, 1.6, gap)) * (1 + .28 * ss(-9, -22, Z)); s = max(s, .27)
    put(X, Z, s * g.uniform(1.0, 1.35), s * 2, g.integers(8), np.clip(.5 + .22 * at(wild, X, Z) + g.normal(0, .14), 0, 1)); n += 1
# moldura na frente da camera: plumas baixas, em grupos
n = 0
while n < 170:
    Z = g.uniform(1.75, 3.4); X = g.uniform(-9, 9); c = at(clump, X, Z) + .6 * at(spread, X, Z)
    if g.random() > ss(-.2, 1.1, c): continue
    s = g.uniform(.19, .27) + .015 * c; put(X, Z, s * g.uniform(1.05, 1.4), s * 2, g.integers(8), np.clip(.5 + .22 * at(wild, X, Z) + g.normal(0, .14), 0, 1)); n += 1
# capim baixo: fecha a borda da clareira e o pe' das plumas
n = 0
while n < 1500:
    Z = g.uniform(-6.0, -1.0) if g.random() < .80 else g.uniform(1.6, 3.5); X = g.uniform(-min(HALF(Z), 13), min(HALF(Z), 13)); b = at(bare, X, Z); c = at(spread, X, Z)
    if b > .55 and g.random() > .10 or c + .4 * at(clump, X, Z) < g.normal(-.9, .5): continue
    s = g.uniform(.45, .95) * (1 - .55 * b) * (1 + .20 * c) * (.62 if Z > 1 else 1.); kind = 8 + (g.integers(8) if g.random() < .72 else 8 + g.integers(4)); put(X, Z, s * g.uniform(.95, 1.35), s, kind, np.clip(.45 + .2 * at(wild, X, Z) + g.normal(0, .18), 0, 1)); n += 1
# por dentro da luta: plumas baixas, capim seco e palha ate' o joelho; a trilha aparece so' em falhas
n = 0
while n < 260:
    Z = g.uniform(-1.9, 1.7); X = g.uniform(-8.6, 8.6); c = at(clump, X, Z) + .7 * at(spread, X, Z)
    if g.random() > ss(-.9, .7, c): continue
    s = (g.uniform(.23, .33) + .02 * c) * (1 - .22 * ss(.4, 1.6, Z)); put(X, Z, s * g.uniform(1.1, 1.5), s * 2, g.integers(8), np.clip(.5 + .22 * at(wild, X, Z) + g.normal(0, .14), 0, 1)); n += 1
n = 0
while n < 640:
    Z = g.uniform(-1.8, 1.9); X = g.uniform(-8.6, 8.6); c = at(clump, X, Z) - .8 * at(spread, X, Z)
    if g.random() > ss(-1.3, .5, c): continue
    s = g.uniform(.48, .80) * (.80 if Z > .6 else 1.); put(X, Z, s * g.uniform(1.0, 1.4), s, 8 + g.integers(8) if g.random() < .8 else 16 + g.integers(4), np.clip(.45 + .2 * at(wild, X, Z) + g.normal(0, .18), 0, 1)); n += 1
n = 0; rd2 = noise(1.0, g=g)
while n < 46:
    Z = g.uniform(-1.5, 1.6); X = g.uniform(-8, 8)
    if g.random() > ss(.5, 1.3, at(rd2, X, Z)): continue
    s = g.uniform(.42, .56); put(X, Z, s * g.uniform(.95, 1.2), s, 22 + g.integers(2), g.uniform(.4, .8)); n += 1
# lirio-aranha: manchas vermelhas na beira do caminho, como no outono de verdade
red = noise(1.3, g=g); n = 0
while n < 105:
    Z = g.uniform(-4.2, -.95) if g.random() < .74 else g.uniform(1.5, 3.1); X = g.uniform(-min(HALF(Z), 11), min(HALF(Z), 11))
    if g.random() > ss(.75, 1.5, at(red, X, Z)): continue
    s = g.uniform(.46, .62) * (.85 if Z > 1 else 1.); put(X, Z, s * g.uniform(.95, 1.2), s, 22 + g.integers(2), g.uniform(.4, .8)); n += 1
# arbustos: poucos, em grupo de dois ou tres
for cx, cz in ((-6.6, -4.4), (3.9, -4.6), (7.6, -3.9), (-10.5, -7.5), (1.0, -8.2), (11.5, -8.6), (-1.0, -5.6)):
    for i in range(g.integers(2, 4)): s = g.uniform(1.0, 1.75); put(cx + g.normal(0, .55), cz + g.normal(0, .35), s, s * g.uniform(.85, 1.1), 20 + g.integers(2), g.random())
# folhas de verdade: fecham o chao na borda e entre os tufos; na trilha sobra so' grama curta e falhada
F = []; n = 0
while len(F) < 6200:
    Z = g.uniform(-4.3, 3.0); X = g.uniform(-min(HALF(Z), 9.5), min(HALF(Z), 9.5)); b = at(bare, X, Z); c = at(spread, X, Z); far_ = np.clip((-Z - .8) / 2.6, 0, 1)
    if g.random() < b * (.80 - .75 * ss(-.9, .5, c + .35 * at(clump, X, Z))): continue  # na trilha, touceiras com terra no meio
    h_ = (.15 + .16 * far_ + .035 * c + .03 * at(clump, X, Z)) * g.uniform(.75, 1.3) * (1 - .05 * b) * (.85 if Z > .8 else 1.)
    F.append((X, hy(X, Z) - .008, Z, g.uniform(0, 6.283), np.clip(h_, .055, .50), np.clip(.48 + .22 * at(wild, X, Z) + g.normal(0, .17), 0, 1), g.random(), g.random()))
F = np.array(F, np.float32); F = F[np.argsort(-F[:, 2])]; F.tofile(R + "folhas.bin"); print("tufos de folhas", len(F))
P = np.array(P, np.float32); P = P[np.argsort(-P[:, 2])]; P.tofile(R + "capim.bin"); tapete(P, PL, R + "lugar/campo_tapete.png"); print("plantas", len(P))

# ---------- capim alto tapa sol e ceu do terreno ----------
den = np.zeros((H, W), np.float32); top = np.zeros((H, W), np.float32)
for X, Y, Z, a, w_, h_, kd, *_ in P:
    i, j = int((Z + 30) / 36 * H), int((X + 24) / 48 * W)
    if 0 <= i < H and 0 <= j < W: den[i, j] += w_ * min(h_, 1.6) * .62
den = gf(den, 9.) * 32 * 32
ao_f = np.exp(-.55 * den); up = np.zeros_like(den)
for d in np.linspace(.05, 4.2, 34):  # caminho do sol por dentro do mato
    v = cv2.warpAffine(den, np.float32([[1, 0, -SUN[0] * d * 32], [0, 1, -SUN[1] * d * 32]]), (W, H), borderMode=cv2.BORDER_REPLICATE); up += v * np.clip(1 - d * TAN / 1.15, 0, 1) * 4.2 / 34
sol_f = np.exp(-.62 * up)
tone = np.clip(.52 + .13 * mid + .10 * small + .07 * fine - .6 * rut / .06 * .25, 0, 1)
im = np.dstack([k, tone, sol_f, ao_f]); cv2.imwrite(R + "tex/terreno.png", (np.clip(im[..., [2, 1, 0, 3]], 0, 1) * 255 + .5).astype(np.uint8))

# ---------- chao unico da clareira ----------
CW, CH, D = 2560, 1024, 160.; X, Z = np.meshgrid((np.arange(CW) + .5) / D - 8, (np.arange(CH) + .5) / D - CH / D / 2); X, Z = X.astype(np.float32), Z.astype(np.float32); lin = lambda a: np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4)
def tex(n, m, rot=0., off=(0, 0)):
    """cor linear + altura de uma foto do Poly Haven, m metros por ladrilho"""
    s = int(m * D); c, sn = np.cos(rot), np.sin(rot); u = ((X * c - Z * sn + off[0]) / m * s).astype(np.float32); v = ((X * sn + Z * c + off[1]) / m * s).astype(np.float32); o = []
    for f, fl in (("Diffuse", 1), ("Displacement", 0), ("Rough", 0)):
        a = cv2.resize(cv2.imread(f"{TX}/{n}_{f}.jpg", fl), (s, s), interpolation=cv2.INTER_AREA).astype(np.float32) / 255; a = cv2.remap(a, u % s, v % s, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP); o.append(a)
    hh = o[1]; hh = (hh - hh.mean()) / max(hh.std(), 1e-3); return lin(o[0][..., ::-1]), hh, o[2]
gn = np.random.default_rng(77)
def nz(m): a = cv2.resize(noise(m, (CH // 4, CW // 4), D / 4, gn), (CW, CH), interpolation=cv2.INTER_CUBIC); return a
def tint(t, col, keep=.35):
    """puxa a foto para a mesma terra, guardando parte da cor de cada pedra"""
    c, hh, r = t; m = c.reshape(-1, 3).mean(0); g_ = c.mean(-1, keepdims=True) / m.mean(); return (g_ * (1 - keep) + c / m * keep) * np.array(col, np.float32), hh, r
def over(a, b, m, soft=.35):
    """mistura por altura: o que e' mais alto aparece primeiro, sem costura borrada"""
    w = ss(.5 - soft / 2, .5 + soft / 2, m + (b[1] - a[1]) * .13 * (1 - np.abs(m * 2 - 1))); return a[0] * (1 - w[..., None]) + b[0] * w[..., None], a[1] * (1 - w) + b[1] * w, a[2] * (1 - w) + b[2] * w
EARTH = (.205, .148, .100); n1, n2, n3, n4 = nz(1.7), nz(.7), nz(2.6), nz(.32)
s = over(tint(tex("dirt_floor", 2.7, .4), EARTH), tint(tex("dirt_floor", 3.1, 2.1, (1.3, .4)), np.array(EARTH) * .9), ss(-.4, .4, n3)); s = (s[0], s[1] * .55, s[2])
s = over(s, tint(tex("dry_ground_rocks", 2.4, 1.1), np.array(EARTH) * .92, .5), ss(-.35, .55, n1 + .35 * n2))
s = over(s, tint(tex("dry_ground_rocks", 2.9, 3.9, (.7, 1.9)), np.array(EARTH) * 1.05, .5), ss(.1, .9, nz(1.3)))
s = over(s, tint(tex("forest_ground_04", 2.6, 1.9), np.array(EARTH) * .88, .7), ss(.75, 1.5, nz(1.1) + .3 * n4))
ed = np.clip(1 - at(bare, X, Z), 0, 1).astype(np.float32)
n5 = nz(.12); LIT = np.array(EARTH) * .80
lf = tint(tex("stony_dirt_path", 1.9, .8), LIT, .55); lf2 = tint(tex("stony_dirt_path", 2.3, 2.7, (.5, 1.1)), LIT * .95, .55)
s = over(s, (lf[0], lf[1] * .7, lf[2]), ss(.15, 1.15, ed * 1.3 + .20 * n1 + .22 * n4 + .14 * n5 - .10), 1.); s = over(s, (lf2[0], lf2[1] * .7, lf2[2]), ss(1.3, 2.9, n2 + .6 * n4 + .4 * n5) * .8, 1.)
kt = at(k, X, Z).astype(np.float32); tn = at(tone, X, Z).astype(np.float32)
wg = tex("withered_grass", 2.5); STRAW = np.array([.56, .52, .43], np.float32); far = (wg[0] * STRAW, wg[1] * .7, wg[2]); s = over(s, far, ss(.35, 1.20, kt + .16 * n4 + .12 * n5 + .10 * n2), .9)
edge = np.maximum(ss(6.9, 7.9, np.abs(X)), ss(2.3, 3.1, np.abs(Z))); fk = ss(.30, .70, kt); farc = far[0] * fk[..., None] + np.array(EARTH, np.float32) * (1 - fk[..., None]); s = (s[0] * (1 - edge[..., None]) + farc * edge[..., None], s[1] * (1 - edge * .6), s[2])
col, hh, rough = s; col = col * (.55 + .75 * tn)[..., None]; col *= (1 + .10 * n1 + .07 * n2)[..., None]; col = col * (1 + np.dstack([n3 * .035, n3 * .005, -n3 * .05]))
wet = ss(.9, 1.9, nz(1.5) * .6 + nz(.5) * .5) * (1 - ed) * .7; col *= (1 - .35 * wet)[..., None]; rough = np.clip(rough * .35 + .62 - .28 * wet, .3, 1)
hm = hh * .0052 + nz(.22) * .0016 + nz(.07) * .0008  # metros
gx = cv2.Sobel(hm.astype(np.float32), cv2.CV_32F, 1, 0, scale=1 / 8) * D; gz = cv2.Sobel(hm.astype(np.float32), cv2.CV_32F, 0, 1, scale=1 / 8) * D
f = hm.astype(np.float32); vis = np.full((CH, CW), 9., np.float32)
for d in list(range(1, 12)) + list(range(12, 46, 3)):  # a pedrinha tapa o sol baixo da de tras
    v = cv2.warpAffine(f, np.float32([[1, 0, -SUN[0] * d], [0, 1, -SUN[1] * d]]), (CW, CH), borderMode=cv2.BORDER_REPLICATE); vis = np.minimum(vis, TAN - (v - f) * D / d)
sol = ss(-.10, .16, vis); ao = np.clip(1 - np.maximum(0, gf(f, 5) - f) * 95 - np.maximum(0, gf(f, 22) - f) * 45, .25, 1)
# sombra de cada planta, deitada no chao pelo sol; a ponta, mais longe, sai mais macia
at_a = cv2.resize(cv2.imread(PL, -1)[..., 3], (4096, 2048), interpolation=cv2.INTER_LINEAR).astype(np.float32) / 255; dep = [np.zeros((CH, CW), np.float32) for _ in range(3)]; cnt = 0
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
        M[:, 2] -= (x0, z0); dep[b][z0:z1, x0:x1] += cv2.warpAffine(B, M, (x1 - x0, z1 - z0), flags=cv2.INTER_AREA); cnt += 1
sr = np.random.default_rng(5)
for Xp, Yp, Zp, a, h_, *_ in F:  # cada folha deixa um risco fino que abre para a ponta
    c0 = np.array([(Xp + 8) * D, Zp * D + CH / 2])
    for j in range(9):
        o = c0 + sr.normal(0, .055, 2) * D; e = o + (-SUN / TAN * h_ * sr.uniform(.6, 1.05) + sr.normal(0, .35, 2) * h_) * D
        mid_ = o * .55 + e * .45; cv2.line(dep[0], tuple(int(v) for v in o), tuple(int(v) for v in mid_), .75, 1, cv2.LINE_AA); cv2.line(dep[1], tuple(int(v) for v in mid_), tuple(int(v) for v in e), .85, 1, cv2.LINE_AA)
sh1 = gf(np.minimum(dep[0], 2.5), 1.2) + .75 * gf(np.minimum(dep[1], 2.5), 3.5); sh2 = .25 * gf(np.minimum(dep[1], 2.5), 9.) + gf(np.minimum(dep[2], 2.5), 14.); foot = np.exp(-.5 * gf(np.minimum(dep[0], 3), 9)); ao = ao * foot; print("sombras", cnt)
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 0) ** (1 / 2.4) - .055); q8 = lambda a: (np.clip(a, 0, 1) * 255 + gn.random(a.shape) * .9).clip(0, 255).astype(np.uint8)
print("cor media", col.reshape(-1, 3).mean(0).round(3), "sol", sol.mean().round(3), "ao", ao.mean().round(3))
cv2.imwrite(R + "tex/chao_c.png", q8(np.dstack([srgb(col)[..., ::-1], rough]))); cv2.imwrite(R + "tex/chao_s.png", cv2.resize(q8(np.dstack([np.exp(-1.05 * sh2)] * 3)), (1280, 512), interpolation=cv2.INTER_AREA)); cv2.imwrite(R + "tex/chao_n.png", q8(np.dstack([sol * np.exp(-1.05 * sh1), .5 - gz * .5 / 1.2, .5 - gx * .5 / 1.2, ao])))

# ---------- luz pelas copas ----------
N = 512; gc = np.random.default_rng(3); T = np.zeros((N, N), np.float32); per = 13.  # metros por ladrilho
def disc(x_, y_, r_, v_):
    for ox in (-N, 0, N):
        for oy in (-N, 0, N): cv2.ellipse(T, (int(x_ + ox), int(y_ + oy)), (max(1, int(r_)), max(1, int(r_ * gc.uniform(.4, .9)))), gc.uniform(0, 180), 0, 360, v_, -1)
for cx, cy, rr, nn in ((90, 120, 95, 330), (300, 60, 70, 210), (420, 300, 105, 380), (180, 370, 80, 240), (330, 220, 48, 90)):  # copas: folhas soltas em volta de galhos
    for i in range(9):
        a = gc.uniform(0, 6.28); e = (cx + np.cos(a) * rr, cy + np.sin(a) * rr)
        for j in range(nn // 9):
            t = gc.random() ** .6; disc(cx + (e[0] - cx) * t + gc.normal(0, 9 + 10 * t), cy + (e[1] - cy) * t + gc.normal(0, 9 + 10 * t), gc.uniform(2, 6.5), 1.)
L1 = 1 - gf(T, 2.6, mode="wrap"); L2 = 1 - gf(T, 7., mode="wrap"); L3 = 1 - gf(T, 26., mode="wrap"); print("copa: luz media", L1.mean().round(3))
cv2.imwrite(R + "tex/copa_luz.png", (np.dstack([L3, L2, L1]).clip(0, 1) * 255).astype(np.uint8))
