"""Roupas de outros povos: cota de malha, gibao de couro, tunica longa e manto do deserto. Corre dentro de dress.py."""
rel = lambda c, s: axis_t(c, J("LoArm" + s), J("Hand" + s)); ele = lambda c: np.where(c[:, 0] > 0, rel(c, "L"), rel(c, "R"))
braco = lambda w: w[:, [BI[k + s] for k in ("UpArm", "LoArm", "UpTw", "LoTw", "Hand") for s in "LR"]].sum(1)
perna_ = lambda w: w[:, [BI[k + s] for k in ("UpLeg", "LoLeg", "Foot") for s in "LR"] + [BI["Hips"]]].sum(1)
carrega = lambda p: pickle.load(open(SIM + "/%s_%s.pkl" % (who, p), "rb"))


def blusa(name, corta=1.015, so_manga=False, punho=False):
    """parte de cima que saiu da simulacao: sem o que fica escondido debaixo da cintura"""
    P, F = carrega("kosode"); c = P[F].mean(1); k = (c[:, 1] > corta) | (np.abs(c[:, 0]) > .20)
    if so_manga: k = np.abs(c[:, 0]) > .150
    F = F[k]; u, F = np.unique(F, return_inverse=True); F = F.reshape(-1, 3); P = smooth(P[u], F, 1, k=.4); P = borda(P, F, 16, (P[:, 1] > 1.10) & (np.abs(P[:, 0]) < .16))
    for s, sg in (("L", 1), ("R", -1)):  # punho franzido
        t = rel(P, s); k = punho * sst(.35, .80, t) * (P[:, 0] * sg > .2); a, h = J("LoArm" + s), J("Hand" + s); o = a + (h - a) * t[:, None]; r = P - o; l = np.linalg.norm(r, axis=1); P = np.where((k > 0)[:, None], o + r / l[:, None] * (l + (np.minimum(l, .040 + .10 * (l - .040)) - l) * k)[:, None], P)
    triplano(name, P, F, near(P, F, 14)); return P, F


def por_fora(P, n):
    """a saia passa por cima da calca larga"""
    HP, HF = carrega("hakama"); hc_ = caster([(HP, HF)]); G = P.reshape(n, 80, 3); c = np.array([0, 0, .005]); D = G - c; D[..., 1] = 0; r = np.linalg.norm(D, axis=2); D /= r[..., None]; m = r.copy()
    for j in range(n):
        for i in range(80): h = hit(hc_, [*(D[j, i] * .7 + c * [1, 0, 1] + [0, G[j, i, 1], 0])], -D[j, i], .69); m[j, i] = max(r[j, i], (np.linalg.norm((h - c)[[0, 2]]) + .012) if h is not None else 0)
    m = np.maximum.accumulate(m, 0)
    for _ in range(4): m = np.maximum((np.roll(m, 1, 1) + np.roll(m, -1, 1) + 2 * m) / 4, m - .004)
    m += (.010 * np.linspace(0, 1, n)[:, None] * np.sin(9 * np.arctan2(D[..., 0], D[..., 2]) + 1.1 * np.sin(3 * np.arange(80) / 80 * 6.283))); G = G + D * (m - r)[..., None]; return G.reshape(-1, 3)


def saiote(name):
    """pano em volta das duas pernas: cada lado segue a sua coxa, o meio fica entre as duas"""
    P, F = carrega("saia"); P = smooth(P, F, 1, k=.35).reshape(60, 160, 3)[np.r_[0:59:2, 59], ::2]; n_ = len(P); P = P.reshape(-1, 3); P = por_fora(P, n_) if kit == "manto" else P; np.save(OUT + ".saia.npy", P.reshape(n_, 80, 3)); F = np.array([t for j in range(n_ - 1) for i in range(80) for a, b_, c, d in [(j * 80 + i, (j + 1) * 80 + i, (j + 1) * 80 + (i + 1) % 80, j * 80 + (i + 1) % 80)] for t in ((a, b_, c), (a, c, d))]); y = P[:, 1]; W = np.zeros((len(P), 64)); k = sst(.99, .78, y); e = sst(-.11, .11, P[:, 0]); lo = sst(.56, .34, y) * .55; W[:, BI["Hips"]] = 1 - k
    for s, q in (("L", e), ("R", 1 - e)): W[:, BI["UpLeg" + s]] = k * q * (1 - lo); W[:, BI["LoLeg" + s]] = k * q * lo
    N = norms(P, F); th = np.arctan2(P[:, 0], P[:, 2]); u = np.stack([th * .19, -y], 1); u2 = np.stack([np.where(th < 0, th + 2 * np.pi, th) * .19, -y], 1); q = th[F]; v, F2, uv = charts(P, F, [u, u2], (q.max(1) - q.min(1) > 3).astype(int)); parts.append([name, P[v], F2, uv, W[v], N[v]]); return P, F


def calca(folga=.012, de=.09, ate=1.06):
    rg = lambda P: folga * .35 * np.sin(P[:, 1] * 74 + 2.2 * np.sin(P[:, 2] * 31) + P[:, 0] * 20) * np.maximum(np.exp(-((P[:, 1] - .50) / .07) ** 2), np.exp(-((P[:, 1] - .86) / .06) ** 2)) + .0015 * np.sin(P[:, 1] * 39 + P[:, 2] * 27)
    casca("hakama", lambda c, w: (perna_(w) > .5) & (c[:, 1] < ate) & (c[:, 1] > de) & (np.abs(c[:, 0]) < .30), folga, 5, rg)


def pe_liso(P, F):
    """a bota nao mostra os dedos: o pe' vira uma forma so', medida em volta do eixo do pe'"""
    from scipy.ndimage import gaussian_filter, maximum_filter
    P = P.copy()
    for s, sg in (("L", 1), ("R", -1)):
        c = P[F].mean(1); b1 = caster([(P, F[c[:, 0] * sg > 0])]); q = P[(P[:, 0] * sg > 0) & (P[:, 1] < .06)]; z0, z1 = q[:, 2].min(), q[:, 2].max(); nz, na = 36, 32; zs = np.linspace(z0, z1, nz); ex = np.array([(lambda a: (a.min() + a.max()) / 2)(q[np.abs(q[:, 2] - z) < .02][:, 0]) for z in zs]); ex = gaussian_filter(ex, 4); R = np.zeros((nz, na)); th = np.linspace(0, 2 * np.pi, na, endpoint=False)
        for j, z in enumerate(zs):
            for i, a in enumerate(th): d = np.array([np.cos(a), np.sin(a), 0]); o = np.array([ex[j], .034, min(max(z, z0 + .006), z1 - .006)]); h = hit(b1, o + d * .12, -d, .12); R[j, i] = np.linalg.norm(h - o) if h is not None else 0
        R = gaussian_filter(maximum_filter(R, (9, 5), mode=("nearest", "wrap")), (2.2, 1.2), mode=("nearest", "wrap")); on = (P[:, 0] * sg > 0) & (P[:, 1] < .11); Q = P[on]; cx = np.interp(Q[:, 2], zs, ex); dx, dy = Q[:, 0] - cx, Q[:, 1] - .034; r = np.hypot(dx, dy); from scipy.ndimage import map_coordinates
        f = map_coordinates(R, [np.clip((Q[:, 2] - z0) / (z1 - z0), 0, 1) * (nz - 1), np.arctan2(dy, dx) % (2 * np.pi) / (2 * np.pi) * na], order=1, mode="grid-wrap"); k = sst(.105, .075, Q[:, 1]) * sst(z0 + .06, z0 + .11, Q[:, 2]); n_ = np.where(k > 0, r + (np.maximum(r, f * np.sqrt(np.clip((z1 + .004 - Q[:, 2]) / .035, .05, 1))) - r) * k, r); Q[:, 0] = cx + dx * n_ / np.maximum(r, 1e-4); Q[:, 1] = np.maximum(.034 + dy * n_ / np.maximum(r, 1e-4), .004); P[on] = Q
    return smooth(P, F, 3, P[:, 1] < .10, .5)


def bota(alto, folga=.010, punho=True):
    d = lambda P: .0032 * np.sin(P[:, 1] * 150 + 3 * np.sin(P[:, 2] * 40)) * np.exp(-((P[:, 1] - .135) / .045) ** 2) + .006 * sst(alto - .16, alto, P[:, 1]) * (alto > .2)
    P, F = casca("bota", lambda c, w: (c[:, 1] < alto) & (perna_(w) > .5), folga, 14, d, pe_liso); M = []
    for s, sg in (("L", 1), ("R", -1)):
        M.append(sola(P, sg)[0])
        if punho:
            k = P[F].mean(1)[:, 0] * sg > 0; b1 = caster([(P, F[k])]); y_ = P[P[:, 0] * sg > 0][:, 1]; y = min(alto, np.percentile(y_[y_ > y_.max() - .03], 50)) - (.022 if alto > .2 else .014); q = P[(np.abs(P[:, 1] - y) < .03) & (P[:, 0] * sg > 0)].mean(0); C, N = ringpath(b1, y, .0025, 44, (q[0], q[2]), 0, 4); r = ribbon(C, N + [0, .10 if alto > .2 else 0, 0], .070 if alto > .2 else .022, .004, True, 7, .003); add("bota", r, near(r[0], None, 0, ("LoLeg" + s,)))
    r = join(*M); add("bota", r, near(r[0], None, 0, ("FootL", "FootR")))


def fivela(p, n, t=.030):
    """fivela de ferro com a ponta do cinto pendurada"""
    n = unit(np.asarray(n, float)); x = unit(np.cross([0, 1, 0], n)); y = np.cross(n, x); q = np.linspace(0, 2 * np.pi, 20, endpoint=False); C = p + n * .007 + x * (np.sign(np.cos(q)) * np.abs(np.cos(q)) ** .5 * t * .75)[:, None] + y * (np.sign(np.sin(q)) * np.abs(np.sin(q)) ** .5 * t)[:, None]; m = join(tube(C, .0034, 6, True), tube(np.array([p + n * .010 - x * t * .7, p + n * .011, p + n * .009 + x * t * .8]), .0026, 5)); add("iron", m, near(m[0], None, 0, ("Hips", "Spine")))
    C = spline([p + x * t + n * .004, p + x * (t + .035) + n * .010 - y * .012, p + x * (t + .045) + n * .012 - y * .09, p + x * (t + .040) + n * .010 - y * .17], 18); m = ribbon(C, np.tile(n, (18, 1)), .024, .003, nw=5, crown=.001); add("obi", m, near(m[0], None, 0, ("Hips",)))


def cinto(y, w_, off=.006, th=.005, tilt=0., fold=.0004):
    C, N = ringpath(cast, y, off, 110, (0, .02), tilt, 6); m = ribbon(C, N, w_, th, True, 7, .0015, fold=fold); add("obi", m, near(m[0], None, 0, ("Hips", "Spine"))); return C


def tiracolo(name, w_=.040, lado=1, off=.004):
    """correia que passa no ombro e cruza o tronco"""
    o = np.array([lado * -.004, 1.205, .0]); u = unit(np.array([-lado * .135, .185, 0])); q = np.linspace(0, 2 * np.pi, 90, endpoint=False); C = []; N = []
    for a in q: d = u * np.cos(a) + np.array([0, 0, 1.]) * np.sin(a); h = hit(cast, o + d * .6, -d, .6); C.append(np.linalg.norm(h - o) if h is not None else np.nan); N.append(d)
    R = np.array(C); g = np.isnan(R); R[g] = np.interp(q[g], q[~g], R[~g], period=2 * np.pi)
    for _ in range(8): R = np.maximum((np.roll(R, 1) + np.roll(R, -1) + R) / 3, R - .003)
    N = np.array(N); m = ribbon(o + N * (R + off)[:, None], N, w_, .0045, True, 5, .001); add(name, m, near(m[0], None, 3, TORSO))


def gola(name, lo, hi, off, it=6, desl=None):
    casca(name, lambda c, w: (c[:, 1] > NY + lo) & (c[:, 1] < NY + hi + .10 * np.clip(-c[:, 2], 0, .08)) & (np.abs(c[:, 0]) < .105), off, it, desl)


def bracadeira(t0=.40, t1=1.0, off=.012):
    for s, sg in (("L", 1), ("R", -1)):
        a, h = J("LoArm" + s), J("Hand" + s); ax = unit(h - a); P, F = casca("tekko", lambda c, w: (axis_t(c, a, h) > t0) & (axis_t(c, a, h) < t1) & (c[:, 0] * sg > .3), off, 5); x_ = unit(np.cross(ax, [0, 1, 0])); y_ = np.cross(x_, ax); cb = caster([(P, F)]); M = []
        for t in np.linspace(t0 + .08, t1 - .08, 4):
            o = a + (h - a) * t; C = []
            for q in np.linspace(0, 2 * np.pi, 24, endpoint=False): d = x_ * np.cos(q) + y_ * np.sin(q); g = hit(cb, o + d * .2, -d, .2); C.append((g if g is not None else o + d * .04) + d * .0035)
            M.append(ribbon(np.array(C), np.array(C) - o, .011, .0028, True, 5, .001))
        m = join(*M); add("obi", m, near(m[0], None, 0, ("LoArm" + s, "LoTw" + s)))


def forro(name="kosode", x_=.125, off=.0065):
    """fecha o vao entre a gola e o peito: aparece pano, nunca pele"""
    casca(name, lambda c, w: (c[:, 1] > NY - .13) & (c[:, 1] < NY + .012) & (np.abs(c[:, 0]) < x_), off, 3)


if kit == "cota":
    A_, AF = blusa("malha", 1.03); B_, BF_ = saiote("malha"); cast = caster([body_only(A_, AF), body_only(B_, BF_), body_only(V, BF)])
    forro(x_=.075, off=.004); gola("kosode", -.045, .022, .015, 6, lambda P: .0016 * np.abs(np.sin(np.arctan2(P[:, 0], P[:, 2]) * 14)))
    casca("kosode", lambda c, w: (braco(w) > .6) & (ele(c) > -.06) & (ele(c) < .97), .013, 5, lambda P: .0028 * np.abs(np.sin(ele(P) * 26)) - .011 * sst(.30, .12, ele(P)))  # gambesao acolchoado sob a malha
    C = cinto(1.035, .040); f = C[np.argmax(C[:, 2])]; fivela(np.array([.012, 1.035, f[2]]), [.05, 0, 1]); tiracolo("couro", .036, 1)
    calca(.009, .33, .80); casca("kyahan", lambda c, w: (c[:, 1] < .46) & (c[:, 1] > .085) & (perna_(w) > .5), .0165, 6, lambda P: .0030 * ((P[:, 1] * 26 + np.arctan2(P[:, 0] - np.sign(P[:, 0]) * .14, P[:, 2]) / 6.283) % 1.)); bota(.150, .0125); bracadeira(); M = []
    for s, sg in (("L", 1), ("R", -1)): k = [p for p in parts if p[0] == "kyahan"][0]; f_ = k[2][k[1][k[2]].mean(1)[:, 0] * sg > 0]; q = J("LoLeg" + s) * .8 + J("Foot" + s) * .2; C, N = ringpath(caster([(k[1], f_)]), .418, .002, 40, (q[0], q[2]), 0, 4); M.append(ribbon(C, N, .026, .004, True, 5, .002))
    m = join(*M); add("obi", m, near(m[0], None, 0, ("LoLegL", "LoLegR")))
elif kit == "gibao":
    A_, AF = blusa("kosode", so_manga=True, punho=True); r_ = lambda P: np.abs(np.sin(P[:, 0] * np.pi / .034)) ** .6
    P, F = casca("couro", lambda c, w: (c[:, 1] > .985) & (c[:, 1] < NY + .004) & (braco(w) < .62), .017, 9, lambda P: .0042 * r_(P) * sst(NY, NY - .05, P[:, 1]))
    gola("couro", -.030, .030, .0135, 8); cast = caster([body_only(P, F), body_only(V, BF)])
    for y_, h_, o_ in ((.985, .100, .014), (.955, .105, .021)): # abas da cintura
        C, N = ringpath(cast, y_, o_, 120, (0, .02), 0, 9); C[:, 1] -= .010 * np.abs(np.sin(np.arange(120) / 120 * 10 * np.pi)); m = ribbon(C, N + [0, .34, 0], h_, .004, True, 7, .001); add("couro", m, near(m[0], None, 10, ("Hips", "UpLegL", "UpLegR", "Spine")))
    M = []; fr = caster([(P, F)])
    for y_ in np.linspace(1.055, NY - .035, 10):
        h = hit(fr, [0, y_, .6], [0, 0, -1]); q = np.linspace(0, 2 * np.pi, 9)[:-1]; o = h + [0, 0, .001]; A = np.vstack([[o + [0, 0, .0062]]] + [np.stack([o[0] + np.cos(q) * r, o[1] + np.sin(q) * r, 0 * q + o[2] + z_], 1) for r, z_ in ((.0045, .0048), (.0062, .0015), (.0058, -.002))]); M.append((A, np.array([(0, 1 + i, 1 + (i + 1) % 8) for i in range(8)] + [t for j in range(2) for i in range(8) for t in ((1 + j * 8 + i, 9 + j * 8 + i, 9 + j * 8 + (i + 1) % 8), (1 + j * 8 + i, 9 + j * 8 + (i + 1) % 8, 1 + j * 8 + (i + 1) % 8))]), A[:, :2]))
    m = join(*M); add("iron", m, near(m[0], None, 0, TORSO))
    for s, sg in (("L", 1), ("R", -1)): # rolo de couro no ombro, onde a manga nasce
        a, e = J("UpArm" + s), J("LoArm" + s); ax = unit(e - a); o = a + ax * .012; x_ = unit(np.cross(ax, [0, 0, 1])); y_ = np.cross(ax, x_); cb = caster([(P, F), (A_, AF), (V, BF)]); R = []; q = np.linspace(0, 2 * np.pi, 36, endpoint=False); D_ = np.cos(q)[:, None] * x_ + np.sin(q)[:, None] * y_
        for d in D_: g = hit(cb, o + d * .16, -d, .16); R.append(np.linalg.norm(g - o) if g is not None else .07)
        R = np.clip(np.array(R), .04, .095)
        for _ in range(6): R = (np.roll(R, 1) + np.roll(R, -1) + R) / 3
        m = ribbon(o + D_ * (R + .0015)[:, None], D_ - ax * .5, .024, .005, True, 7, .003); add("couro", m, near(m[0], None, 2, ("UpArm" + s, "Clav" + s, "Chest")))
    cast = caster([body_only(p[1], p[2]) for p in parts if p[0] == "couro"] + [body_only(V, BF)]); C = cinto(1.030, .042, .003); f = C[np.argmax(C[:, 2])]; fivela(np.array([.0, 1.030, f[2] + .002]), [0, 0, 1]); tiracolo("obi", .044, 1); calca(.012, .36); bota(.455, .012); bracadeira(.62, 1.02, .015)
elif kit == "tunica":
    A_, AF = blusa("kosode", punho=kit == "manto"); B_, BF_ = saiote("kosode"); forro(x_=.085, off=.003); cast = caster([body_only(A_, AF), body_only(B_, BF_), body_only(V, BF)])
    gola("collar", -.030, .012, .0105, 7); ab = caster([(A_, AF), (V, BF)]) # tira bordada do pescoco ao peito
    C = np.array([(hit(ab, [0, y_, .6], [0, 0, -1])) for y_ in np.linspace(NY - .022, 1.19, 18)]); C[1:-1, 2] = .5 * C[1:-1, 2] + .25 * (C[2:, 2] + C[:-2, 2]); m = ribbon(C + [0, 0, .0025], np.tile([0, .15, 1.], (18, 1)), .050, .003, nw=5, crown=.001); add("collar", m, near(m[0], None, 0, TORSO + ("Neck",)))
    m = join(belt(1.045, .040, .009, .004, .012, .0012, .003), belt(1.012, .044, .008, .004, -.010, .0012, .003), belt(1.028, .036, .012, .004, .0, .0012, .003)); add("obi", m, near(m[0], None, 0, TORSO)); f = hit(cast, [.06, 1.02, .6], [0, 0, -1]); bow([.065, 1.022, f[2] + .012], [.35, 0, 1], .050, "obi", .34); calca(.009, .10, .80); bota(.330, .010)
elif kit == "manto":
    A_, AF = blusa("kosode", punho=kit == "manto"); B_, BF_ = saiote("kosode"); forro(x_=.085, off=.003); cast = caster([body_only(A_, AF), body_only(B_, BF_), body_only(V, BF)])
    HP, HF = carrega("hakama"); HP = smooth(HP, HF, 1, k=.35); hn = norms(HP, HF); y = HP[:, 1]; HW = np.zeros((len(HP), 64))
    for s, sg in (("L", 1), ("R", -1)): on = HP[:, 0] * sg > 0; leg = sst(.97, .80, y); k1 = sst(.60, .42, y); HW[on, BI["Hips"]] = (1 - leg)[on]; HW[on, BI["UpLeg" + s]] = (leg * (1 - k1))[on]; HW[on, BI["LoLeg" + s]] = (leg * k1)[on]
    Lh = lap(len(HP), HF)
    for _ in range(8): HW = .5 * HW + .5 * (Lh @ HW)
    th = np.arctan2(HP[:, 2] - .015, np.abs(HP[:, 0]) - .13); u0 = th * .155 + (HP[:, 0] > 0) * 2; u1 = np.where(th < 0, th + 2 * np.pi, th) * .155 + (HP[:, 0] > 0) * 2; q = th[HF]; v, F, uv = charts(HP, HF, [np.stack([u0, -y], 1), np.stack([u1, -y], 1)], (q.max(1) - q.min(1) > 3).astype(int)); parts.append(["hakama", HP[v], F, uv, HW[v], hn[v]])
    ab = caster([(A_, AF), (V, BF[W0[BF].mean(1)[:, BI["Head"]] < .5])]); M = [] # lenco em voltas nos ombros
    for y0, off, w_, tl, fz in ((NY - .058, .010, .080, .10, 1.), (NY - .030, .014, .070, -.05, 2.), (NY - .008, .012, .060, .14, 3.)):
        n = 90; q = np.linspace(0, 2 * np.pi, n, endpoint=False); C = []; nn = []
        for a in q:
            d = np.array([np.sin(a), 0, np.cos(a)]); o = np.array([0, y0 + .014 * np.sin(a * 2 + fz) - tl * .16 * np.cos(a) - .012 * np.cos(a), J("Neck")[2] - .004]); R = .070 + .036 * abs(np.sin(a)) ** 1.5 + (.014 if np.cos(a) > 0 else .0) + (NY - y0) * .30; p = o + d * R; h = hit(ab, p + [0, .25, 0], [0, -1, 0], .6); p[1] = max(p[1], (h[1] if h is not None else p[1]) + off); C.append(p); nn.append(d + [0, .75, 0])
        C = np.array(C)
        for _ in range(3): C[:, 1] = .5 * C[:, 1] + .25 * (np.roll(C[:, 1], 1) + np.roll(C[:, 1], -1))
        M.append(ribbon(C, np.array(nn), w_, .006, True, 9, .012, fold=.0030))
    m = join(*M); add("collar", m, near(m[0], None, 4, ("Chest", "Neck", "ClavL", "ClavR")))
    m = join(belt(1.045, .042, .010, .004, .015, .0014, .003), belt(1.010, .046, .009, .004, -.012, .0014, .003), belt(1.029, .038, .015, .004, .0, .0012, .003)); add("obi", m, near(m[0], None, 0, TORSO)); f = hit(cast, [-.06, 1.02, .6], [0, 0, -1]); bow([-.065, 1.018, f[2] + .012], [-.35, 0, 1], .045, "obi", .28); tiracolo("couro", .034, 1, .006); casca("kyahan", lambda c, w: (c[:, 1] < .32) & (c[:, 1] > .085) & (perna_(w) > .5), .008, 5); bota(.200, .0105); bracadeira(.66, 1.0, .013)
