"""O que se poe na cabeca, igual para todas as roupas. Corre dentro de dress.py (kit cabeca)."""
# elmo
hd = V[W0[:, BI["Head"]] > .9]; topy = hd[:, 1].max(); hc = np.array([0, topy - .118, (hd[hd[:, 1] > topy - .12][:, 2].min() + hd[hd[:, 1] > topy - .12][:, 2].max()) / 2]); R = np.array([.098, .140, .122])
nu, nv = 192, 22; th = np.linspace(0, 2 * np.pi, nu, endpoint=False); G = np.zeros((nv, nu, 3))
for j in range(nv):
    a = j / (nv - 1) * np.pi / 2 * .985; rib = 1 + .020 * np.maximum(0, np.cos(th * 32)) ** 10 * min(1, np.cos(a) * 1.8); G[j] = hc + np.stack([np.sin(th) * np.cos(a) ** .82 * R[0] * rib, np.full(nu, np.sin(a) * R[1]), np.cos(th) * np.cos(a) ** .82 * R[2] * rib], 1)
F = np.array([t for j in range(nv - 1) for i in range(nu) for t in ((j * nu + i, j * nu + (i + 1) % nu, (j + 1) * nu + (i + 1) % nu), (j * nu + i, (j + 1) * nu + (i + 1) % nu, (j + 1) * nu + i))]); P = G.reshape(-1, 3); uv = np.stack([np.tile(th, nv) * .1, np.repeat(np.arange(nv), nu) * .008], 1); add("iron_elmo", (P, F, uv), rigid(len(P), "Head"))
tp = P[-1] * [0, 1, 0] + [0, 0, hc[2]]; lath = lambda pr, c_, n_=24: (np.array([[c_[0] + np.cos(a) * r, c_[1] + y_, c_[2] + np.sin(a) * r] for r, y_ in pr for a in np.linspace(0, 2 * np.pi, n_, endpoint=False)]), np.array([t for j in range(len(pr) - 1) for i in range(n_) for t in ((j * n_ + i, (j + 1) * n_ + i, (j + 1) * n_ + (i + 1) % n_), (j * n_ + i, (j + 1) * n_ + (i + 1) % n_, j * n_ + (i + 1) % n_))]))
A, F = lath([(.026, -.002), (.027, .003), (.018, .006), (.016, .011), (.011, .012), (.009, .006), (.002, .004)], tp); add("gold_elmo", (A, F, A[:, [0, 2]]), rigid(len(A), "Head"))
aa = np.linspace(-1.12, 1.12, 40); rm = lambda off, y_, a_=aa: hc + np.stack([np.sin(a_) * (R[0] + off), np.full(len(a_), y_), np.cos(a_) * (R[2] + off)], 1)
C = rm(.030 - .010 * (aa / 1.1) ** 2, -.006); add("lacquer_elmo", ribbon(C, np.tile([0, 1., 0], (40, 1)) + (C - hc) * 4.2, .062, .003, nw=9, crown=.003), rigid(40 * 18, "Head") if False else None); parts[-1][4] = rigid(len(parts[-1][1]), "Head")
C = resample(rm(.004, .010, np.linspace(0, 2 * np.pi, 80, endpoint=False)), 80, True); r = ribbon(C, C - hc - [0, .01, 0], .020, .0035, True, nw=5, crown=.002); add("gold_elmo", r, rigid(len(r[0]), "Head"))
M = []
for j in range(4):
    a_ = np.linspace(1.18 - j * .02, 2 * np.pi - 1.18 + j * .02, 60); C = rm(.012 + .016 * j, -.014 - .034 * j, a_); C[:, 1] -= .006 * np.cos(a_ - np.pi) * j; M.append(ribbon(C, (C - hc) * [1, 0, 1] + [0, .075, 0], .044, .003, nw=5, crown=.0025)); M[-1][2][:, 0] /= .056; vfix(M[-1], .044)
r = join(*M); add("lames_elmo", r, rigid(len(r[0]), "Head")); M = []
for sg in (1, -1):  # abas viradas ao lado do rosto
    C = np.stack([hc + np.array([sg * (.108 + .030 * np.sin(t * 1.4)), -.018, .058 + .030 * np.cos(t * 1.4) - .022]) for t in np.linspace(0, 1, 10)]); M.append(ribbon(C, np.cross(np.gradient(C, axis=0), [0, 1, 0]) * -sg, .046, .003, nw=5, crown=.001))
r = join(*M); add("lacquer_elmo", r, rigid(len(r[0]), "Head"))
t = np.linspace(-1, 1, 41); C = hc + np.stack([.108 * np.sin(t * 2.05), .118 - .100 * np.cos(t * 2.05), np.full(41, R[2] + .012)], 1) + np.stack([0 * t, 0 * t, .020 * np.abs(t)], 1); r = ribbon(C, np.tile([0, .15, 1.], (41, 1)), .030 * np.cos(t * 1.5) ** .7 + .001, .0022, nw=5, crown=.0010); add("gold_elmo", r, rigid(len(r[0]), "Head"))
# mascara de meia face
ey = mhclo(V, os.path.join(MH, "sys/eyes/high-poly"))[0]; ec = (ey.min(0) + ey.max(0)) / 2; fz = V[W0[:, BI["Head"]] > .9][:, 2].max()
P, F, u_ = bodypart(lambda c, w: (w[:, BI["Head"]] > .6) & (c[:, 2] > ec[2] - .070) & (c[:, 1] < ec[1] - .021 - .25 * np.abs(c[:, 0]) + .10 * np.clip(.012 - np.abs(c[:, 0]), 0, 1)) & (c[:, 1] > b["chinY"] - .012) & (BN[np.array(BQ)].mean(1)[:, 2] > -.35) & (c[:, 2] > ec[2] - .07 + .0), .0, 0)
P = rim_smooth(P, F, 10); 
for _ in range(26): P = np.where((np.abs(P[:, 1] - (ec[1] - .068)) < .040)[:, None] & (P[:, 2:3] > ec[2] - .02), .5 * P + .5 * (lap(len(P), F) @ P), P)
N = norms(P, F); gr = np.sin((P[:, 1] - ec[1]) * 150 + np.abs(P[:, 0]) * 95) * .0020 * sst(.012, .030, np.abs(P[:, 0])); P = P + N * (.0085 + gr)[:, None]; add("mask_menpo", (P, F, P[:, :2]), rigid(len(P), "Head"))
M = []
for j in range(3): a_ = np.linspace(-1.15, 1.15, 24); C = np.array([0, b["q"] - .034 - .024 * j, J("Neck")[2] + .004]) + np.stack([np.sin(a_) * (.076 + .008 * j), 0 * a_, np.cos(a_) * (.086 + .012 * j)], 1); M.append(ribbon(C, (C - [0, C[0, 1], 0]) + [0, .02, 0], .036, .003, nw=5, crown=.002)); M[-1][2][:, 0] /= .056; vfix(M[-1], .036)
r = join(*M); add("lames_menpo", r, .5 * rigid(len(r[0]), "Neck") + .5 * rigid(len(r[0]), "Head")); M = []
for sg in (1, -1):
    C = spline([hc + [sg * .098, -.02, .030], np.array([sg * .070, ec[1] - .055, ec[2] - .045]), np.array([sg * .040, b["q"] + .006, ec[2] - .040]), np.array([sg * .003, b["q"] - .010, ec[2] - .020])], 24); M.append(tube(C, .0040, 7, lobes=3, twist=220))
r = join(*M); add("cord_menpo", r, rigid(len(r[0]), "Head"))
# chapeus conicos: palha trancada e laca; a copa apoia na cabeca
def cone(r, h, y0, n_=48, sag=.0, th_=.004, waves=0):
    pr = [(r * t, h * (1 - t ** (1 + sag))) for t in np.linspace(.004, 1, 12)]; pr = pr + [(r * .995, -th_)] + [(a * .985, y_ - th_) for a, y_ in pr[::-1]]
    P_ = np.array([[hc[0] + np.cos(a) * q, y0 + y_, hc[2] + np.sin(a) * q] for q, y_ in pr for a in np.linspace(0, 2 * np.pi, n_, endpoint=False)]); k_ = len(pr)
    F_ = np.array([t for j in range(k_ - 1) for i in range(n_) for t in ((j * n_ + i, (j + 1) * n_ + (i + 1) % n_, (j + 1) * n_ + i), (j * n_ + i, j * n_ + (i + 1) % n_, (j + 1) * n_ + (i + 1) % n_))])
    an = np.tile(np.linspace(0, 1, n_, endpoint=False), k_); rr = np.repeat([q for q, _ in pr], n_)
    return P_, F_, np.stack([(P_[:, 0] - hc[0]), (P_[:, 2] - hc[2])], 1)
m = cone(.262, .118, topy - .030, sag=.12); add("straw_palha", m, rigid(len(m[0]), "Head"))
C = np.stack([hc[0] + .262 * np.cos(np.linspace(0, 6.2832, 90, endpoint=False)), np.full(90, topy - .032), hc[2] + .262 * np.sin(np.linspace(0, 6.2832, 90, endpoint=False))], 1); m = tube(C, .0045, 6, True, lobes=3, twist=200); add("straw_palha", m, rigid(len(m[0]), "Head"))
m = cone(.190, .105, topy - .036, sag=.55); add("lacquer_jingasa", m, rigid(len(m[0]), "Head"))
A, F = lath([(.030, .096), (.028, .104), (.016, .110), (.002, .112)], np.array([0, topy - .036, hc[2]])); add("gold_jingasa", (A, F, A[:, [0, 2]]), rigid(len(A), "Head"))
for tag in ("palha", "jingasa"):  # cordao que passa atras da orelha e fecha no queixo
    M = []
    for sg in (1, -1):
        C = spline([np.array([sg * .080, topy - .052, hc[2] + .012]), np.array([sg * .083, ec[1] - .012, ec[2] - .078]), np.array([sg * .046, b["q"] + .012, ec[2] - .050]), np.array([sg * .002, b["q"] - .010, ec[2] - .024])], 24); M.append(tube(C, .0030, 6, lobes=3, twist=200))
    m = join(*M); add("cord_" + tag, m, rigid(len(m[0]), "Head"))
# hachimaki: faixa na testa com no' e pontas atras
hcast = caster([(V, BF[W0[BF].mean(1)[:, BI["Head"]] > .6])]); fy = ec[1] + .046
C, N = ringpath(hcast, fy, .0045, 90, (0, hc[2]), .010, 6); m = ribbon(C, N, .034, .0030, True, 7, .0010, fold=.0010); add("obi_faixa", m, rigid(len(m[0]), "Head"))
bk = C[np.argmin(C[:, 2])]; M = [ribbon(spline([bk + [0, .014, -.002], bk + [0, 0, -.014], bk + [0, -.014, -.002]], 9), np.tile([0, 0, -1.], (9, 1)), .020, .005, nw=5, crown=.003)]
for sg in (1, -1):
    C = spline([bk + [sg * .004, 0, -.008], bk + [sg * .018, -.030, -.026], bk + [sg * .026, -.085, -.030], bk + [sg * .040, -.150 - .02 * sg, -.040]], 24); M.append(ribbon(C, np.tile([sg * .3, .2, -1.], (24, 1)), .026, .0018, nw=5, fold=.0010))
m = join(*M); add("obi_faixa", m, rigid(len(m[0]), "Head"))
# tapa-olho: guarda de espada presa por cordao, como a de Yagyu Jubei
ex = ec * [0, 1, 1] + [abs(ey[ey[:, 0] > 0][:, 0].mean()), 0, 0]; g_ = hit(hcast, ex + [0, .004, .2], [0, 0, -1], .4); q = np.linspace(0, 2 * np.pi, 28, endpoint=False); o = g_ + [0, 0, .006]; M = []
A = np.vstack([[o + [0, 0, .004]]] + [np.stack([o[0] + np.cos(q) * r, o[1] + np.sin(q) * r * .92, o[2] + z_ - .30 * np.clip(np.cos(q), 0, 1) * r], 1) for r, z_ in ((.012, .004), (.0225, .002), (.0235, -.001), (.021, -.004))])
F = [(0, 1 + i, 1 + (i + 1) % 28) for i in range(28)] + [t for j in range(3) for i in range(28) for t in ((1 + j * 28 + i, 1 + (j + 1) * 28 + i, 1 + (j + 1) * 28 + (i + 1) % 28), (1 + j * 28 + i, 1 + (j + 1) * 28 + (i + 1) % 28, 1 + j * 28 + (i + 1) % 28))]
add("iron_tapa", (A, np.array(F), A[:, :2]), rigid(len(A), "Head"))
C, N = ringpath(hcast, o[1] + .018, .0035, 80, (0, hc[2]), .006, 4); C[:, 1] += -.20 * (C[:, 0] - 0) * (C[:, 2] > hc[2]) * .5; m = tube(C, .0024, 6, True, lobes=2, twist=300); add("cord_tapa", m, rigid(len(m[0]), "Head"))
if os.path.isdir(os.path.join(MH, "bandana")): fitted("kosode_pano", "bandana", "Head", .001)

# ---- pecas de outros povos
def grade(G, fecha=False):
    """superficie de uma grade de pontos [linha, coluna]"""
    h, w = G.shape[:2]; P = G.reshape(-1, 3); F = np.array([t for j in range(h - 1) for i in range(w if fecha else w - 1) for t in ((j * w + i, (j + 1) * w + (i + 1) % w, (j + 1) * w + i), (j * w + i, j * w + (i + 1) % w, (j + 1) * w + (i + 1) % w))]); n = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
    if np.einsum("ij,ij->i", n, P[F].mean(1) - P.mean(0)).sum() < 0: F = F[:, ::-1]
    u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(G.mean(0) if not fecha else G[-1], axis=0), axis=1))]; v = np.r_[0, np.cumsum(np.linalg.norm(np.diff(G.mean(1), axis=0), axis=1) + .004)]; return P, F, np.stack([np.tile(u, h), np.repeat(v, w)], 1)
def cupula(k, topo, bico, y0=0., nv_=14, nu_=64, ex=.82):
    a = np.linspace(0, .995, nv_) * np.pi / 2; t = np.linspace(0, 2 * np.pi, nu_, endpoint=False); return np.stack([hc + [0, y0, 0] + np.stack([np.sin(t) * np.cos(x) ** ex * R[0] * k, np.full(nu_, np.sin(x) ** bico * topo), np.cos(t) * np.cos(x) ** ex * R[2] * k], 1) for x in a])
# turbante: voltas de pano cruzadas, uma ponta caida do lado
G = cupula(1.03, .128, 1., .012, 9, 40); m = grade(G, True); M = [m]; q = np.linspace(0, 2 * np.pi, 72, endpoint=False)
for k, (y_, r_, tl, fz_, w_) in enumerate(((.028, .002, .16, .0, .042), (.040, .007, -.22, .8, .044), (.056, .006, .30, 1.6, .044), (.072, .001, -.34, 2.5, .044), (.088, -.009, .26, 3.5, .044), (.103, -.026, -.20, 4.4, .042))):
    C = hc + np.stack([np.sin(q) * (R[0] + r_), y_ + tl * .10 * np.cos(q + fz_) + .012 * np.cos(q) + .0015 * np.sin(q * 5 + k), np.cos(q) * (R[2] + r_)], 1); M.append(ribbon(C, (C - hc) * [1, 0, 1] + [0, .10 * (k > 2) + .012, 0], w_, .003, True, 9, .009, fold=.0022))
C = spline([hc + [-.100, .02, -.045], hc + [-.112, -.04, -.050], hc + [-.108, -.115, -.030], hc + [-.112, -.215, .012], hc + [-.112, -.300, .030]], 26); M.append(ribbon(C, np.tile([-1., .1, .2], (26, 1)), np.linspace(.045, .072, 26), .003, nw=9, crown=.004, fold=.0030)); m = join(*M); W_ = rigid(len(m[0]), "Head"); k = sst(.10, .26, hc[1] - m[0][:, 1]); W_ *= (1 - k)[:, None]; W_[:, BI["Chest"]] += k; add("collar_turbante", m, W_)
# capuz de la: arco em volta do rosto, fechado atras, e a gola larga nos ombros
nk = J("Neck"); nt, na = 15, 33; f = np.linspace(-1, 1, na); G = np.zeros((nt, na, 3)); pe = NY - hc[1] + .012
for j in range(nt):
    t = j / (nt - 1); s_ = np.cos(t * np.pi / 2 * .97) ** .55; an = np.clip(f / .60, -1, 1) * np.pi * .52; low = np.clip((np.abs(f) - .60) / .40, 0, 1); x = np.sin(an) * (R[0] + .010) * (s_ * .92 + .08); y = np.cos(an) * (R[1] + .010) * s_ + .010 - .012 * (1 - t) ** 2; yl = y * (1 - low) + pe * low; xl = x * (1 - .16 * low - .10 * np.sin(low * np.pi)); z = .088 - .030 * low - t * (.262 - .070 * low) - .018 * np.abs(np.sin(an)) * (1 - t); G[j] = hc + np.stack([xl, yl, z], 1); G[j] += (.0030 * np.sin(f * 21 + t * 5) * t)[:, None] * unit(np.stack([x, y, 0 * x], 1))
m = grade(G); B_ = [m]; C = G[0]; B_.append(tube(C, .0065, 7)); bt = caster([(V, BF[W0[BF].mean(1)[:, BI["Head"]] < .4])]); K = []
for r_, w_ in ((.0, 0), (.022, .3), (.048, .7), (.074, 1.)):
    ang = np.linspace(0, 2 * np.pi, 60, endpoint=False); L_ = []
    for a in ang:
        rr = np.array([.084 + r_ * 1.15, .088 + r_ * .85]); p = np.array([np.sin(a) * rr[0], 0, nk[2] - .004 + np.cos(a) * rr[1]]); h = hit(bt, p + [0, 1.75, 0], [0, -1, 0]); L_.append([p[0], max((h[1] if h is not None else 1.36) + .034 + .004 * np.sin(a * 7) * w_, NY + .016 - r_ * 1.25 if r_ < .03 else NY - .012 - r_ * 1.05), p[2]])
    K.append(L_)
K = np.array(K); 
for _ in range(3): K[1:, :, 1] = .5 * K[1:, :, 1] + .25 * (np.roll(K[1:, :, 1], 1, 1) + np.roll(K[1:, :, 1], -1, 1))
B_.append(grade(K, True)); m = join(*B_); W_ = rigid(len(m[0]), "Head"); k = sst(NY + .055, NY + .012, m[0][:, 1]); W_ *= (1 - k)[:, None]; W_[:, BI["Chest"]] += k; add("kosode_capuz", m, W_)
# elmo de ferro com protecao do nariz e malha na nuca
m = grade(cupula(1.035, .168, .86, .004, 16, 72, .95), True); add("iron_nasal", m, rigid(len(m[0]), "Head")); t = np.linspace(0, 2 * np.pi, 80, endpoint=False); M = []
C = hc + np.stack([np.sin(t) * (R[0] * 1.035 + .001), np.full(80, .012), np.cos(t) * (R[2] * 1.035 + .001)], 1); M.append(ribbon(C, (C - hc) * [1, 0, 1], .030, .004, True, 5, .001))
for a0 in (0, np.pi / 2): a = np.linspace(.02, np.pi - .02, 40); d = np.array([np.sin(a0), 0, np.cos(a0)]); C = hc + [0, .004, 0] + np.outer(np.cos(a) * np.abs(np.cos(a)) ** -.05, d * (R * 1.045)) + np.outer(np.abs(np.sin(a)) ** .86 * .170, [0, 1., 0]); M.append(ribbon(C, C - hc, .022, .0035, nw=5, crown=.001))
zf = lambda y: (lambda h: h[2] if h is not None else ec[2])(hit(caster([(V, BF)]), [0, y, .6], [0, 0, -1])); zs = hc[2] + R[2] * 1.035; C = spline([[0, hc[1] + .016, zs + .003], [0, ec[1] + .016, max(zs, zf(ec[1] + .016)) + .006], [0, ec[1] - .012, zf(ec[1] - .012) + .016], [0, ec[1] - .040, fz + .020]], 16); M.append(ribbon(C, np.tile([0, .2, 1.], (16, 1)), np.linspace(.026, .019, 16), .0035, nw=5, crown=.002)); m = join(*M); add("gold_nasal", m, rigid(len(m[0]), "Head"))
G = np.zeros((9, 48, 3)); a = np.linspace(1.30, 2 * np.pi - 1.30, 48)
for j in range(9): t = j / 8; G[j] = hc + np.stack([np.sin(a) * (R[0] + .006 + .010 * t), np.full(48, .004 - .150 * t), np.cos(a) * (R[2] + .006 + .004 * t) + .003 * np.sin(a * 9) * t], 1)
m = grade(G); add("malha_nasal", m, rigid(len(m[0]), "Head"))
