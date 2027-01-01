"""Terreno, plantas e chao dos lugares novos: python lugar.py mata|sakura|neve|chuva|deserto|savana|fiorde|castelo|porto|coliseu|queimada|milharal atlas.png pasta_texturas
Os mesmos arquivos de field.py (que faz o campo), com o nome do lugar na frente, em assets/real/lugar/."""
import cv2, numpy as np, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tapete import tapete
from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc
ID, PL, TX = sys.argv[1:4]; R = "/home/user/jogo1v1/assets/real/lugar/" + ID + "_"; SEED = {"mata": 31, "sakura": 47, "neve": 63, "chuva": 79, "deserto": 91, "savana": 103, "fiorde": 117, "castelo": 131, "porto": 149, "coliseu": 163, "queimada": 179, "milharal": 191}[ID]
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
k_ = {"mata": (.34, .10, .16), "sakura": (.16, .07, .12), "neve": (.34, .16, .24), "chuva": (.30, .09, .16), "deserto": (.30, .10, .26), "savana": (.22, .08, .14), "fiorde": (.36, .12, .20), "castelo": (.20, .06, .12), "porto": (0., .0, .0), "coliseu": (.0, .02, .03), "queimada": (.30, .10, .20), "milharal": (.05, .05, .08)}[ID]
h = (1 - lane) * (k_[1] * .9 + k_[1] * mid * .8 + k_[2] * big * ss(-3, -9, z)) * np.where(z > 1, .5, 1) + (1 - lane) * {"neve": .008, "porto": .006, "coliseu": .012}.get(ID, .03) * small + k_[0] * ss(-3.0, -11, z)
rise_ = {"mata": (1.0, .5), "sakura": (1.25, .6), "neve": (1.0, .6), "chuva": (.9, .4), "deserto": (.8, .45), "savana": (.7, .35), "fiorde": (.35, .25), "castelo": (.40, .22), "porto": (0., 0.), "coliseu": (0., 0.), "queimada": (.9, .45), "milharal": (.35, .15)}[ID]; PLANO = ID in ("porto", "coliseu"); h += ss(-10.8, -25, z) * (rise_[0] + rise_[1] * np.sin(x * .13 + SEED) + (.25 * np.sin(x * .31 + 2.) + .10 * big) * (not PLANO))  # o morro sobe: o que cresce nele aparece inteiro
flat = ss(.25, .85, lane); h = h * (1 - flat) + flat * (-.013 + (.0055 * small + .004 * fine if ID != "neve" else .004 * mid)); h = np.where(flat > .9, np.minimum(h, 0), h)
if ID == "porto": h = h - 4. * ss(-13.0, -13.3, z)  # acaba o cais: dali em diante e' a agua da foto
if ID == "coliseu": h = h - 4. * ss(.985, 1.02, np.hypot(x / 28.75, (z + 2) / 23.))  # a areia para no podio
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
    # campina: um capim so', comprido e cheio, que passa por dentro da luta. Na frente da camera e' mais baixo: tapa so' ate' o joelho
    ALTAS, ESPIGA, CURTO, FLORZ, FETO = range(5), (3, 5, 6, 7), range(8, 13), (13, 14, 15), range(16, 20)
    gold, few = noise(2.6, g=g), noise(1.2, g=g); mixk = lambda X, Z: ESPIGA if g.random() < .10 + .62 * sig(at(gold, X, Z), .1, 1.3) else ALTAS
    def campina(n, zf, size, wide, lim=99, keep=lambda X, Z, c, s: 1.):
        i = t = 0
        while i < n and t < n * 60:
            t += 1; Z = zf(); X = g.uniform(-min(HALF(Z), lim), min(HALF(Z), lim)); c, s2 = at(clump, X, Z), at(spread, X, Z)
            if g.random() > keep(X, Z, c, s2): continue
            k = mixk(X, Z); s = size(X, Z, c, s2); put(X, Z, s * g.uniform(*wide), s * 2, int(k[g.integers(len(k))]), tone_(X, Z, .10)); i += 1
    campina(2650, lambda: -1.25 - 24.2 * g.random() ** 1.40, lambda X, Z, c, s: (U(.50, .62) + .040 * c + .02 * s) * (.80 + .20 * sig(-Z, 1.2, 3.6)) * (1 + .30 * sig(-Z, 7, 21)), (1.10, 1.50))
    campina(330, lambda: U(-1.25, .55), lambda X, Z, c, s: U(.36, .46) + .025 * c, (1.25, 1.70), 8.6, lambda X, Z, c, s: sig(c + .8 * s, -1.9, .1))
    campina(300, lambda: U(.55, 2.35), lambda X, Z, c, s: (U(.29, .37) + .02 * c) * (1 - .10 * sig(Z, 1.4, 2.3)), (1.30, 1.75), 8.6, lambda X, Z, c, s: sig(c + .8 * s, -1.6, .3))
    sow(420, lambda: U(-3.2, 2.6), lambda X, Z, c, s: sig(-s, -.9, .9), lambda X, Z, c, s: U(.55, .90) * (.8 if Z > .6 else 1.), CURTO, (1.1, 1.5), lim=10)
    sow(130, lambda: -4. + 6.4 * g.random(), lambda X, Z, c, s: sig(at(few, X, Z), .5, 1.4), lambda X, Z, c, s: U(.75, 1.10) * (.8 if Z > .6 else 1.), FLORZ, (1.05, 1.3), lim=10)
    sow(46, lambda: -3.2 - 9. * g.random(), lambda X, Z, c, s: sig(at(few, X, Z), -.2, .8), lambda X, Z, c, s: U(.85, 1.25), FETO, lim=14)
    leaves(5600, lambda X, Z, c, s: 1., lambda X, Z, c, s: float(np.clip((.43 + .05 * c + .03 * s) * U(.70, 1.25) * (1 + .25 * sig(-Z, 1.2, 3.)) * (1 - .28 * sig(Z, .4, 1.6)), .14, .78)))
elif ID == "sakura":
    # tapete de flores em manchas de cor; a grama continua rala por onde se luta
    thin, hue, tall_ = noise(1.1, g=g), noise(2.4, g=g), noise(1.6, g=g); PAL = ((8, 9, 8, 11), (9, 10, 12), (12, 13, 10), (8, 9, 15), (14, 12, 9))
    def tap(n, zf, keep, size, lim=99, ralo=0.):
        i = t = 0
        while i < n and t < n * 60:
            t += 1; Z = zf(); X = g.uniform(-min(HALF(Z), lim), min(HALF(Z), lim)); c, s2 = at(clump, X, Z), at(spread, X, Z)
            if g.random() > keep(X, Z, c, s2): continue
            q = at(hue, X, Z) + g.normal(0, .25); f = PAL[4 if q < -1.45 else 2 if q < -.65 else 1 if q < .1 else 0 if q < 1.15 else 3]; kd = f[g.integers(len(f))]
            if g.random() < ralo: kd = 20 + (kd % 4)
            s = size(X, Z, c, s2); put(X, Z, s * g.uniform(1.0, 1.45), s, kd, tone_(X, Z, .12)); i += 1
    tap(4300, lambda: -1.75 - 24.6 * g.random() ** 1.32, lambda X, Z, c, s: sig(c + .6 * s + 1.1 * sig(-Z, 3, 8), -1.5, .2), lambda X, Z, c, s: U(.50, .72) * (.72 + .28 * sig(-Z, 1.6, 3.4)) * (1 + .75 * sig(-Z, 6, 19)) * U(.82, 1.18), 99, .24)
    tap(330, lambda: U(-2.2, -.95) if g.random() < .6 else U(1.15, 2.0), lambda X, Z, c, s: sig(at(thin, X, Z), -.1, .9), lambda X, Z, c, s: U(.30, .46), 11, .6)
    tap(300, lambda: U(1.75, 3.4), lambda X, Z, c, s: sig(c + .5 * s, -.5, .8), lambda X, Z, c, s: U(.42, .60), 9, .25)
    tap(400, lambda: U(-1.55, .55), lambda X, Z, c, s: .25 + .75 * sig(c + .7 * s + .4 * at(thin, X, Z), -1.1, .4), lambda X, Z, c, s: U(.34, .48) + .02 * c, 8.6, .16)
    tap(260, lambda: U(.55, 1.85), lambda X, Z, c, s: .15 + .85 * sig(c + .7 * s, -.9, .6), lambda X, Z, c, s: U(.30, .40), 8.6, .16)
    sow(60, lambda: U(-1.4, 1.3), lambda X, Z, c, s: sig(at(tall_, X, Z), .3, 1.2), lambda X, Z, c, s: U(.27, .36), (0, 1, 2, 3, 4), (1.1, 1.3), 2., lim=8)
    sow(300, lambda: -1.9 - 12. * g.random() ** 1.6 if g.random() < .72 else U(1.8, 3.3), lambda X, Z, c, s: sig(at(tall_, X, Z), .2, 1.1), lambda X, Z, c, s: U(.40, .54) * (.80 if Z > 1 else 1.), (0, 1, 2, 3, 4), (1., 1.2), 2.)
    sow(170, lambda: -2.6 - 14. * g.random() ** 1.4, lambda X, Z, c, s: sig(-at(tall_, X, Z), .7, 1.4), lambda X, Z, c, s: U(.44, .60), (5, 6, 7), (1., 1.25), 2.)
    sow(420, lambda: U(-3.0, -.8) if g.random() < .75 else U(1.0, 2.6), lambda X, Z, c, s: sig(at(thin, X, Z), -.2, 1.), lambda X, Z, c, s: U(.28, .52), (16, 17, 18, 19), (1., 1.6), lim=12)
    leaves(5000, lambda X, Z, c, s: .22 + .78 * sig(at(thin, X, Z) + .35 * s, -.9, .4), lambda X, Z, c, s: float(np.clip((.135 + .018 * at(thin, X, Z) + .06 * sig(-Z, 1.2, 3.)) * U(.6, 1.4), .04, .26)))
elif ID == "chuva":
    # chao de cedro: samambaia, hortensia e capim fino em volta de uma trilha de terra molhada
    ALTAS, CURTO, TREVO, FETO, HORT, FUKI, SASA = range(5), range(8, 13), (13, 14, 15), range(16, 20), (20,), (21, 22), (23,); trail = noise(1.4, g=g); lama = noise(1.0, g=g)
    seco = lambda X, Z: sig(at(lama, X, Z) - 1.1 * sig(abs(Z + .1), .8, 1.9), -.05, .75)  # clareiras de barro e poca no caminho
    sow(1500, lambda: -1.3 - 25. * g.random() ** 1.25, lambda X, Z, c, s: sig(c + .5 * s, -1.5, .1), lambda X, Z, c, s: U(.60, 1.20) * (.70 + .30 * sig(-Z, 1.5, 4.5)) * (1 + .35 * sig(-Z, 8, 20)), FETO, (1., 1.3))
    sow(620, lambda: -1.5 - 22. * g.random() ** 1.2, lambda X, Z, c, s: sig(-c + .4 * s, -.6, .8), lambda X, Z, c, s: U(.75, 1.25) * (1 + .3 * sig(-Z, 8, 20)), SASA, (1., 1.3))
    sow(700, lambda: -1.4 - 24. * g.random() ** 1.35, lambda X, Z, c, s: sig(-c + .4 * s, -.6, .8), lambda X, Z, c, s: U(.34, .50) * (1 + .4 * sig(-Z, 8, 20)), ALTAS, (1.2, 1.6), 2.)
    sow(110, lambda: -2.2 - 15. * g.random() ** 1.1 if g.random() < .93 else U(2.0, 3.0), lambda X, Z, c, s: sig(at(trail, X, Z), .3, 1.1), lambda X, Z, c, s: U(.95, 1.45) * (.48 if Z > 1 else 1.), HORT, (1., 1.2))
    sow(150, lambda: -1.5 + 0. - 7. * g.random() if g.random() < .7 else U(.9, 2.7), lambda X, Z, c, s: sig(at(trail, X, Z) - .3 * c, .0, .9), lambda X, Z, c, s: U(.75, 1.15) * (.72 if Z > .5 else 1.), FUKI, (1., 1.2), lim=11)
    # por dentro da luta: capim molhado ate' a canela, samambaia e folha larga espalhadas
    sow(520, lambda: U(-1.45, 2.4), lambda X, Z, c, s: (1 - seco(X, Z)) * sig(c + .8 * s, -1.4, .3), lambda X, Z, c, s: U(.62, 1.05) * (.82 if Z > .6 else 1.), CURTO, (1.15, 1.5), lim=8.6)
    sow(130, lambda: U(-1.4, .9), lambda X, Z, c, s: (1 - seco(X, Z)) * sig(-c + .5 * s, -.3, .8), lambda X, Z, c, s: U(.24, .34), ALTAS, (1.3, 1.7), 2., lim=8.6)
    sow(70, lambda: U(-1.3, 2.2), lambda X, Z, c, s: (1 - seco(X, Z)) * sig(s, .0, 1.), lambda X, Z, c, s: U(.42, .66) * (.85 if Z > .6 else 1.), FETO, lim=8.6)
    sow(60, lambda: U(-1.3, 1.6), lambda X, Z, c, s: (1 - seco(X, Z)) * sig(-s, .1, 1.), lambda X, Z, c, s: U(.45, .70), FUKI, lim=8.6)
    sow(700, lambda: U(-4.2, 2.8), lambda X, Z, c, s: (1 - seco(X, Z)) * sig(at(trail, X, Z) + .4 * s, -.5, .7), lambda X, Z, c, s: U(.45, .80), TREVO + (8, 10), (1., 1.5), lim=12)
    leaves(4800, lambda X, Z, c, s: 1 - .94 * seco(X, Z), lambda X, Z, c, s: float(np.clip((.19 + .03 * s + .03 * c + .07 * sig(-Z, .7, 2.)) * U(.6, 1.4), .05, .42)))
elif ID == "deserto":
    # areia aberta: moitas secas juntas onde ha' alguma agua, arbusto rasteiro, quase nada no caminho
    SECO, RAMA = (8, 9, 10, 11, 12, 13, 14, 15), (16, 17, 18, 19, 20, 21); oasis = noise(3.0, g=g)
    sow(520, lambda: -2.0 - 24. * g.random() ** 1.15, lambda X, Z, c, s: sig(at(oasis, X, Z) + .8 * c, .7, 2.1), lambda X, Z, c, s: U(.55, 1.05) * (1 + .3 * sig(-Z, 8, 20)), SECO, (1., 1.3))
    sow(170, lambda: -2.4 - 22. * g.random() ** 1.1, lambda X, Z, c, s: sig(-at(oasis, X, Z) + .6 * s, .3, 1.6), lambda X, Z, c, s: U(.75, 1.30), RAMA, (1., 1.3))
    sow(46, lambda: U(-1.6, 2.4), lambda X, Z, c, s: sig(c + .9 * s, .4, 1.7), lambda X, Z, c, s: U(.34, .62) * (.8 if Z > .8 else 1.), SECO + (18, 19), (1., 1.3), lim=8.6)
    sow(16, lambda: U(2.0, 3.1), lambda X, Z, c, s: 1., lambda X, Z, c, s: U(.55, .80), SECO, lim=7.)
elif ID == "savana":
    # capim dourado alto ate' o horizonte, com trilhas de terra vermelha gastas pelos bichos
    ALTAS, ESPIGA, CURTO = range(5), (3, 5, 6, 7), range(8, 13); trail = noise(1.7, g=g); gold = noise(2.2, g=g)
    nu = lambda X, Z: sig(at(trail, X, Z) - .9 * sig(abs(Z), 1.0, 2.2), .0, .8)
    alto = lambda X, Z: ESPIGA if g.random() < .30 + .45 * sig(at(gold, X, Z), -.4, 1.) else ALTAS
    def capim(n, zf, size, keep, wide, lim=99):
        i = t = 0
        while i < n and t < n * 60:
            t += 1; Z = zf(); X = g.uniform(-min(HALF(Z), lim), min(HALF(Z), lim)); c, s2 = at(clump, X, Z), at(spread, X, Z)
            if g.random() > keep(X, Z, c, s2): continue
            k = alto(X, Z); s = size(X, Z, c, s2); put(X, Z, s * g.uniform(*wide), s * 2, int(k[g.integers(len(k))]), tone_(X, Z, .14)); i += 1
    capim(2300, lambda: -1.5 - 24. * g.random() ** 1.35, lambda X, Z, c, s: (U(.44, .60) + .05 * c) * (.78 + .22 * sig(-Z, 1.5, 4.)) * (1 + .35 * sig(-Z, 7, 20)), lambda X, Z, c, s: sig(c + .5 * s + .5 * sig(-Z, 3, 8), -1.3, .3), (1.05, 1.45))
    capim(170, lambda: U(-1.5, .6), lambda X, Z, c, s: U(.26, .36) + .02 * c, lambda X, Z, c, s: (1 - nu(X, Z)) * sig(c + .7 * s, -.4, .9), (1.2, 1.6), 8.6)
    capim(110, lambda: U(1.0, 2.6), lambda X, Z, c, s: U(.24, .33), lambda X, Z, c, s: sig(c + .7 * s, -.3, .9), (1.2, 1.6), 8.6)
    sow(520, lambda: U(-3.6, 2.8), lambda X, Z, c, s: (1 - nu(X, Z)) * sig(c + .8 * s, -1., .7), lambda X, Z, c, s: U(.50, .95) * (.8 if Z > .6 else 1.), CURTO, (1.1, 1.5), lim=11)
    leaves(3000, lambda X, Z, c, s: (1 - .93 * nu(X, Z)) * (.25 + .75 * sig(c + s, -1., .8)), lambda X, Z, c, s: float(np.clip((.24 + .04 * c + .03 * s + .10 * sig(-Z, 1.2, 3.)) * U(.6, 1.35), .06, .50)))
elif ID == "fiorde":
    # relva curta de beira-mar, batida de vento: capim baixo, flor miuda, samambaia junto da pedra
    ALTAS, CURTO, FLORZ, FETO = range(5), range(8, 13), (13, 14, 15), range(16, 20); rocha = noise(1.5, g=g); few = noise(1.3, g=g)
    nu = lambda X, Z: sig(at(rocha, X, Z) - .8 * sig(abs(Z), 1.0, 2.2), .45, 1.2)
    sow(1700, lambda: -1.4 - 24. * g.random() ** 1.25, lambda X, Z, c, s: sig(c + .6 * s, -1.6, .1), lambda X, Z, c, s: U(.70, 1.15) * (1 + .45 * sig(-Z, 7, 20)), CURTO, (1.15, 1.55))
    sow(520, lambda: -1.8 - 23. * g.random() ** 1.2, lambda X, Z, c, s: sig(c - .5 * s, .1, 1.4), lambda X, Z, c, s: U(.34, .50) * (1 + .4 * sig(-Z, 8, 20)), ALTAS, (1.2, 1.6), 2.)
    sow(300, lambda: -2.0 - 14. * g.random() ** 1.2, lambda X, Z, c, s: sig(-c + .4 * s, .1, 1.2), lambda X, Z, c, s: U(.70, 1.20), FETO, (1., 1.25))
    sow(420, lambda: U(-1.4, 2.5), lambda X, Z, c, s: (1 - nu(X, Z)) * sig(c + .8 * s, -1.3, .4), lambda X, Z, c, s: U(.50, .85) * (.82 if Z > .6 else 1.), CURTO, (1.2, 1.6), lim=8.6)
    sow(520, lambda: U(-4.5, 2.8), lambda X, Z, c, s: (1 - nu(X, Z)) * sig(at(few, X, Z), -.1, 1.2), lambda X, Z, c, s: U(.55, .95) * (.82 if Z > .6 else 1.), FLORZ, (1.1, 1.4), lim=12)
    leaves(5200, lambda X, Z, c, s: 1 - .95 * nu(X, Z), lambda X, Z, c, s: float(np.clip((.17 + .03 * c + .025 * s + .05 * sig(-Z, 1.2, 3.)) * U(.6, 1.35), .05, .36)))
elif ID == "castelo":
    # patio calcado: o mato entra pelas juntas e toma conta em volta
    ALTAS, ESPIGA, CURTO, FLORZ, FETO, LARGA = range(5), (3, 5, 6, 7), range(8, 13), (13, 14, 15), range(16, 20), (21, 22); falha = noise(1.2, g=g)
    limpo = lambda X, Z: sig(1.9 - abs(Z + .1) - .55 * at(falha, X, Z), -.1, .8)  # onde a pedra ainda aparece
    sow(1500, lambda: -1.7 - 24. * g.random() ** 1.2, lambda X, Z, c, s: (1 - limpo(X, Z)) * sig(c + .6 * s, -1.5, .2), lambda X, Z, c, s: U(.75, 1.20) * (1 + .4 * sig(-Z, 7, 20)), CURTO, (1.1, 1.5))
    sow(560, lambda: -2.2 - 23. * g.random() ** 1.2, lambda X, Z, c, s: sig(c - .4 * s, -.1, 1.2), lambda X, Z, c, s: U(.38, .56) * (1 + .4 * sig(-Z, 8, 20)), (0, 1, 2, 3, 4, 5, 6, 7), (1.2, 1.5), 2.)
    sow(200, lambda: -1.9 - 9. * g.random() ** 1.3 if g.random() < .8 else U(1.8, 2.9), lambda X, Z, c, s: sig(-c + .4 * s, .0, 1.1), lambda X, Z, c, s: U(.65, 1.15) * (.75 if Z > .5 else 1.), tuple(FETO) + LARGA, (1., 1.25))
    sow(330, lambda: U(-3.8, 2.8), lambda X, Z, c, s: (1 - .9 * limpo(X, Z)) * sig(s, -.6, .9), lambda X, Z, c, s: U(.55, .95) * (.8 if Z > .6 else 1.), FLORZ, (1.1, 1.4), lim=12)
    sow(80, lambda: U(-1.4, 1.7), lambda X, Z, c, s: sig(at(falha, X, Z), .1, 1.2), lambda X, Z, c, s: U(.36, .62), CURTO, (1.1, 1.5), lim=8.6)
    leaves(3200, lambda X, Z, c, s: 1 - .93 * limpo(X, Z), lambda X, Z, c, s: float(np.clip((.17 + .03 * c + .03 * s + .06 * sig(-Z, 1.2, 3.)) * U(.6, 1.35), .04, .38)))
elif ID == "porto":
    # pedra gasta pela carga: so' um mato ralo que nasce na junta, longe do caminho
    sow(44, lambda: U(-11.0, -3.2) if g.random() < .85 else U(2.2, 3.1), lambda X, Z, c, s: sig(c + .8 * s, .9, 2.1), lambda X, Z, c, s: U(.18, .34), range(8, 13), (1.1, 1.5))
elif ID == "coliseu":
    # areia batida; capim seco no pe' do podio e em poucas falhas
    SECO = (8, 9, 10, 11, 12, 13)
    sow(190, lambda: -5. - 20. * g.random() ** .8, lambda X, Z, c, s: (np.hypot(X / 28.75, (Z + 2) / 23.) < .97) * sig(np.hypot(X / 28.75, (Z + 2) / 23.) + .18 * c, .62, 1.05), lambda X, Z, c, s: U(.40, .85), SECO + (18, 19), (1., 1.3))
    sow(26, lambda: U(-3.4, 2.9), lambda X, Z, c, s: sig(abs(Z) + .5 * c, 1.5, 2.8), lambda X, Z, c, s: U(.26, .46), SECO, (1., 1.3), lim=10)
elif ID == "queimada":
    # o que sobrou do mato: touceiras carbonizadas e ramos sem folha, com a trilha limpa
    SECO, RAMA = (8, 9, 10, 11, 12, 13, 14, 15), (16, 17, 18, 19, 20, 21); cinzas = noise(2.0, g=g)
    sow(620, lambda: -1.9 - 24. * g.random() ** 1.15, lambda X, Z, c, s: sig(c + .6 * s, -.3, 1.3), lambda X, Z, c, s: U(.38, .78) * (1 + .3 * sig(-Z, 8, 20)), SECO, (1., 1.35))
    sow(150, lambda: -2.3 - 22. * g.random() ** 1.1, lambda X, Z, c, s: sig(-c + .5 * s, .2, 1.5), lambda X, Z, c, s: U(.60, 1.15), RAMA, (1., 1.3))
    sow(60, lambda: U(-1.6, 2.5), lambda X, Z, c, s: sig(c + .9 * s, .2, 1.5), lambda X, Z, c, s: U(.24, .46) * (.8 if Z > .8 else 1.), SECO, (1., 1.3), lim=8.6)
    sow(14, lambda: U(1.9, 3.0), lambda X, Z, c, s: 1., lambda X, Z, c, s: U(.40, .62), SECO, lim=7.)
elif ID == "milharal":
    # fileiras de milho maduro fecham o fundo e os lados; no meio, a faixa ja' colhida: tocos e palha
    PE, TOCO, PALHA_, MATO_ = range(8), range(8, 12), range(12, 16), range(16, 20); beira = noise(1.5, g=g); seco_ = noise(3., g=g)
    zf = -2.95; fila = 0
    while zf > -25.5:
        X = -HALF(zf) + U(0, .4); passo = .40 if fila < 7 else .52 + .02 * (fila - 7)
        while X < HALF(zf):
            Z = zf + g.normal(0, .07); borda = Z + .55 * at(beira, X, Z) if fila < 2 else -9
            if borda < -2.75 and g.random() > .06: s = U(1.06, 1.24) * (1 + .05 * at(clump, X, Z)); sc_ = at(seco_, X, Z) + g.normal(0, .5); put(X, Z, s * U(.92, 1.10), s * 2, int((2, 3, 5, 7)[g.integers(4)] if sc_ > .7 else (0, 1, 4, 6, 2)[g.integers(5)]), tone_(X, Z, .12))
            X += passo * U(.8, 1.25)
        zf -= .72 if fila < 8 else .9; fila += 1
    for lado in (-1, 1):  # os lados da faixa
        for xf in (8.5, 9.2, 9.9, 10.6):
            for Z in np.arange(-2.5, .6, .42): s = U(1.04, 1.2); put(lado * (xf + g.normal(0, .08)), Z + g.normal(0, .06), s * U(.92, 1.08), s * 2, int(PE[g.integers(8)]), tone_(xf, Z, .12))
    sow(420, lambda: U(-3.0, 2.9), lambda X, Z, c, s: .25 + .75 * sig(s + .3 * abs(Z), -.6, 1.), lambda X, Z, c, s: U(.55, .95) * (.8 if Z > 1 else 1.), PALHA_, (1.1, 1.5), lim=9)
    for zf in (-2.35, -1.6, -.85, -.1, .65, 1.4, 2.15, 2.9):
        for X in np.arange(-8.4, 8.4, .62):
            if g.random() < (.42 if abs(zf + .1) < .8 else .62): put(X + g.normal(0, .12), zf + g.normal(0, .06), U(.50, .74), U(.50, .74), int(TOCO[g.integers(4)]), tone_(X, zf))
    sow(150, lambda: U(-3.2, 2.9), lambda X, Z, c, s: sig(c + .8 * s, .3, 1.5), lambda X, Z, c, s: U(.34, .62), MATO_, (1., 1.3), lim=9)
else:
    # poucos capins secos, em moitas de verdade, meio enterrados: o resto e' neve lisa
    HASTE, TOUCA = range(8), (9, 10, 12, 14, 15)
    for cx, cz, m_ in ((-6.2, -3.6, 9), (-3.1, -6.4, 8), (2.4, -4.6, 7), (6.6, -3.3, 8), (4.6, -8.6, 9), (-9.5, -8.5, 10), (10.6, -7.4, 8), (-.6, -11.5, 9), (-5.4, 2.6, 4), (6.1, 2.8, 4), (-14, -14, 9), (15, -13.5, 9), (8, -17, 9), (-6, -18, 9)):
        for i in range(m_): X, Z = cx + g.normal(0, .55), cz + g.normal(0, .26); s = U(.30, .50) if i < m_ * .55 else U(.42, .70); (put(X, Z, s, s * 2, int(g.integers(8)), tone_(X, Z)) if i < m_ * .55 else put(X, Z, s * 1.2, s, int(TOUCA[g.integers(5)]), tone_(X, Z)))
    mound = np.zeros((288, 384), np.float32)
    for q in P: mound[int((q[2] + 30) / 36 * 288), int((q[0] + 24) / 48 * 384)] += 1
    h4 = h4 + np.minimum(gf(mound, 3.2) * 2.2, .12); h4.astype(np.float32).tofile(R + "terreno.bin")  # a neve junta em volta da moita
P = np.array(P, np.float32); P = P[np.argsort(-P[:, 2])]; P.tofile(R + "capim.bin"); (ID != "neve") and tapete(P, PL, R + "tapete.png"); print(ID, "plantas", len(P), "tufos", len(F))
if F: F = np.array(F, np.float32); F = F[np.argsort(-F[:, 2])]; F.tofile(R + "folhas.bin")

# ---------- capim alto tapa sol e ceu do terreno ----------
den = np.zeros((H, W), np.float32)
for X, Y, Z, a, w_, h_, kd, *_ in P:
    i, j = int((Z + 30) / 36 * H), int((X + 24) / 48 * W)
    if 0 <= i < H and 0 <= j < W: den[i, j] += w_ * min(h_, 1.6) * (.50 if ID == "mata" else .7)
den = gf(den, 9.) * 32 * 32; ao_f = np.exp(-.55 * den); up = np.zeros_like(den)
for d in np.linspace(.05, 4.2, 34):
    v = cv2.warpAffine(den, np.float32([[1, 0, -SUN[0] * d * 32], [0, 1, -SUN[1] * d * 32]]), (W, H), borderMode=cv2.BORDER_REPLICATE); up += v * np.clip(1 - d * TAN / 1.15, 0, 1) * 4.2 / 34
sol_f = np.exp(-.62 * up); tone = np.clip(.52 + .13 * mid + .10 * small + .07 * fine, 0, 1)
if ID == "porto": tone = np.clip(tone + .30 * ss(-12.2, -12.3, z) - .5 * np.exp(-((z + 12.25) / .05) ** 2), 0, 1)  # a pedra da beira e' outra, mais clara
k = np.clip({"mata": .75, "sakura": .62, "neve": 1., "chuva": .70, "deserto": .10, "savana": .66, "fiorde": .80, "castelo": .74, "porto": 1.2, "coliseu": 1.2, "queimada": 1.1, "milharal": 1.1}[ID] + .14 * small + .16 * mid * (ID != "neve"), 0, 1)
q8 = lambda a: (np.clip(a, 0, 1) * 255 + np.random.default_rng(1).random(a.shape) * .9).clip(0, 255).astype(np.uint8)
cv2.imwrite(R + "land.png", cv2.resize(q8(np.dstack([sol_f, tone, k, ao_f])), (768, 576), interpolation=cv2.INTER_AREA))

# ---------- chao unico da clareira ----------
D = {"mata": 160., "sakura": 160., "neve": 128., "chuva": 160.}.get(ID, 160.); CW, CH = int(16 * D), int(round(6.40625 * D / 4) * 4); X, Z = np.meshgrid((np.arange(CW) + .5) / D - 8, (np.arange(CH) + .5) / D - CH / D / 2); X, Z = X.astype(np.float32), Z.astype(np.float32); lin = lambda a: np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4)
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
elif ID == "chuva":
    EARTH = np.array((.070, .056, .038)); s = over(tint(tex("brown_mud_leaves_01", 2.3, .5), EARTH, .5), tint(tex("dirt_floor", 2.6, 1.9), EARTH * .8, .4), ss(-.3, .7, n1 + .4 * n4)); s = over(s, tint(tex("forrest_ground_01", 2.2, 2.6), EARTH * 1.1, .55), ss(.3, 1.2, n2 + .4 * n5))
    s = over(s, tint(tex("withered_grass", 1.5, .9), (.040, .066, .018), .08), ss(.10, .85, dens * .8 + .30 * ss(.7, 1.9, np.abs(Z)) + .16 * n4 + .12 * n5), .8); rise = .9  # musgo na beira
elif ID == "deserto":
    EARTH = np.array((.42, .285, .165)); a = tint(tex("sand_01", 2.6, .5), EARTH, .4); s = over((a[0], a[1] * .5), tint(tex("dry_ground_rocks", 2.4, 1.9), EARTH * .86, .45), ss(.1, 1.3, n1 + .35 * n4)); rise = .9
    # ondinhas de areia que o vento desenha: finas, tortas, somem onde o chao e' pedrisco
    fase = (X * .28 + Z) * 2 * np.pi / .115 + nz(1.1) * 2.6 + nz(.35) * .9; onda = (1 - np.abs(np.sin(fase * .5))) ** 1.4; rip = ss(.9, -.6, n1 + .35 * n4) * ss(-1.3, .5, nz(1.2)); s = (s[0] * (1 + (.16 * onda - .07) * rip)[..., None], s[1] * (1 - .5 * rip) + onda * rip * 1.5)
    s = over(s, tint(tex("dry_ground_01", 2.2, 1.1), EARTH * .80, .4), ss(1.0, 1.9, n3 + .3 * n4))
elif ID == "savana":
    EARTH = np.array((.215, .105, .052)); s = over(tint(tex("dry_ground_rocks", 2.6, .5), EARTH, .45), tint(tex("red_laterite_soil_stones", 2.3, 1.9), EARTH * .85, .4), ss(-.3, .8, n1 + .4 * n4)); s = over(s, tint(tex("dry_ground_01", 2.0, 2.6), EARTH * 1.15, .3), ss(.5, 1.4, n2 + .4 * n5))
    s = over(s, tint(tex("withered_grass", 1.9, .9), (.235, .165, .070), .10), ss(.12, .95, dens * .9 + .18 * n4 + .14 * n5), .85); rise = 1.
elif ID == "fiorde":
    EARTH = np.array((.090, .080, .062)); s = over(tint(tex("rocks_ground_02", 2.8, .5), EARTH * 1.25, .5), tint(tex("rocky_trail", 2.3, 1.9), EARTH * 1.5, .3), ss(-.2, .9, n1 + .4 * n4))
    s = over(s, tint(tex("withered_grass", 1.7, .9), (.070, .092, .034), .10), ss(.08, .70, dens * .95 + .16 * n4 + .12 * n5), .85); s = over(s, tint(tex("aerial_grass_rock", 2.2, 2.2), (.095, .105, .045), .35), ss(.9, 1.7, n2 + .4 * n4) * .8); rise = 1.
elif ID == "castelo":
    a, b = tex("cobblestone_floor_04", 2.3, .0), tex("cobblestone_floor_08", 2.3, .06, (.4, .7)); s = over(tint(a, (.150, .136, .112), .55), tint(b, (.165, .152, .130), .4), ss(.3, 1.3, n3)); s = (s[0], s[1] * 1.5)
    falta = ss(.55, 1.25, nz(.9) + .35 * n4 + .5 * ss(1.3, 2.4, np.abs(Z))); s = over(s, tint(tex("brown_mud_leaves_01", 2.2, 1.1), (.095, .078, .052), .45), falta, .9); mu_ = ss(.0, -1.1, s[1]) * ss(-.8, .8, n2 + .5 * n1) * .75; s = over(s, tint(tex("withered_grass", 1.3, .9), (.052, .074, .024), .1), mu_, .3)
    s = over(s, tint(tex("withered_grass", 1.6, .4), (.070, .090, .032), .10), ss(.15, .85, dens * .95 + .16 * n4 + .12 * n5), .85); rise = 1.25
elif ID == "porto":
    # paralelepipedo gasto: umidade escura nas baixadas, areia e palha varridas para as juntas
    a = tint(tex("stone_floor", 3.1, .0), (.150, .142, .128), .25); b = tint(tex("cobblestone_floor_13", 2.9, .3, (.4, .7)), (.155, .142, .120), .45); s = over((a[0], a[1] * 1.5), b, ss(.75, 1.7, n3 + .35 * n4))
    umi = ss(.1, 1.2, nz(1.3) + .5 * nz(.45)); s = (s[0] * (1 - .42 * umi)[..., None], s[1]); junta_ = ss(-.1, -1.2, s[1]) * ss(-.9, .9, n2 + .4 * n1); s = over(s, tint(tex("coast_sand_02", 1.6, .9), (.155, .128, .092), .3), junta_ * .8, .35); s = over(s, tint(tex("dirt_floor", 2.2, 1.7), (.118, .098, .072), .4), ss(1.15, 2.0, n1 + .5 * n4 + .15 * np.abs(Z)) * .8); rise = 1.2
elif ID == "coliseu":
    EARTH = np.array((.335, .262, .178)); s = over(tint(tex("coast_sand_02", 2.5, .5), EARTH, .35), tint(tex("sand_03", 2.2, 1.9), EARTH * 1.08, .3), ss(-.3, .9, n1 + .35 * n4)); s = over(s, tint(tex("dry_ground_rocks", 2.3, 2.6), EARTH * .80, .4), ss(.7, 1.7, n2 + .4 * n5)); rise = .85
    laje = tint(tex("monastery_stone_floor", 2.6, .15), (.27, .225, .168), .10); s = over(s, (laje[0], laje[1] * 1.3), ss(1.0, 1.55, n3 + .35 * n2), .7)  # laje antiga que aflora na areia
elif ID == "queimada":
    a, b = tex("burned_ground_01", 2.6, .4), tex("burned_ground_01", 1.9, 2.1, (.3, .8)); s = over((a[0] * np.array((.50, .46, .44)), a[1]), (b[0] * np.array((.34, .32, .31)), b[1]), ss(-.3, .8, n1 + .4 * n4)); s = over(s, tint(tex("dirt_floor", 2.2, 1.1), (.062, .050, .040), .5), ss(.6, 1.5, n2 + .4 * n4))
    g_ = s[0].mean(-1, keepdims=True); s = (g_ * .5 + s[0] * .5, s[1]); po = ss(-.2, 2.6, nz(1.0) + .6 * nz(.33) + .5 * n5 + .35 * s[1]) * .62; s = (s[0] * (1 - po)[..., None] + np.array((.205, .198, .190)) * (1 + .12 * n5)[..., None] * po[..., None], s[1] * (1 - .6 * po) + .3 * nz(.05) * po); rise = 1.05  # cinza clara que junta nos baixos
elif ID == "milharal":
    EARTH = np.array((.128, .088, .056)); s = over(tint(tex("farm_soil", 2.4, .0), EARTH, .4), tint(tex("brown_mud_dry", 2.2, 1.9), EARTH * 1.12, .4), ss(-.3, .8, n1 + .4 * n4)); fur = .5 + .5 * np.cos((Z + .1) * 2 * np.pi / .75 + .25 * nz(1.2)); s = (s[0] * (.80 + .34 * fur)[..., None], s[1] + 1.9 * (fur - .5))  # sulco do arado
    s = over(s, tint(tex("withered_grass", 1.9, .9), (.185, .142, .088), .45), ss(.2, 2.2, nz(.5) + .5 * n4 + .8 * n5) * .6, .5); rise = 1.3  # palha moida
else:
    base = np.full((CH, CW, 3), (.80, .82, .85), np.float32); lump = nz(.55) * .5 + nz(.22) * .28 + nz(.09) * .14 + nz(.035) * .10; s = (base, lump); rise = 1.1
col, hh = s
if ID != "neve": col = col * (.55 + .75 * tn)[..., None] * (1 + .10 * n1 + .07 * n2)[..., None]
hm = (hh * .0052 * rise + nz(.22) * .0016 + nz(.07) * .0008).astype(np.float32) if ID != "neve" else (nz(1.4) * .012 + gf(hh, 3.) * .0055).astype(np.float32)
gx = cv2.Sobel(hm, cv2.CV_32F, 1, 0, scale=1 / 8) * D; gz = cv2.Sobel(hm, cv2.CV_32F, 0, 1, scale=1 / 8) * D; vis = np.full((CH, CW), 9., np.float32)
for d in list(range(1, 12)) + list(range(12, 46, 3)): v = cv2.warpAffine(hm, np.float32([[1, 0, -SUN[0] * d], [0, 1, -SUN[1] * d]]), (CW, CH), borderMode=cv2.BORDER_REPLICATE); vis = np.minimum(vis, TAN - (v - hm) * D / d)
if ID == "chuva":  # pocas: agua nos baixos da trilha, borda recortada pela terra
    lowl = .95 * at(lama, X, Z).astype(np.float32) + .35 * nz(1.05) + .40 * nz(.42) + .10 * n5; PO = ss(.20, .85, lowl - .06 * hh - .55 * ss(.9, 1.5, np.abs(Z)) - .5 * np.minimum(dens, 1)); hm = hm * (1 - PO); gx = gx * (1 - PO); gz = gz * (1 - PO)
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
cv2.imwrite(R + "chao_s.png", cv2.resize(q8(np.dstack([np.exp(-1.05 * sh2)] * 3)), (CW // 2, CH // 2 // 4 * 4), interpolation=cv2.INTER_AREA)); cv2.imwrite(R + "chao_n.png", q8(np.dstack([PO if ID == "chuva" else sol * np.exp(-1.05 * sh1), .5 - gz * .5 / 1.2, .5 - gx * .5 / 1.2, ao])))
