"""Quimono com hakama e armadura de laminas. Corre dentro de dress.py."""
# ------------------------------------------------ blusa
KP, KF = pickle.load(open(SIM + "/%s_kosode.pkl" % who, "rb")); KF = KF[(KP[KF].mean(1)[:, 1] > 1.015) | (np.abs(KP[KF].mean(1)[:, 0]) > .20)]; u_k, KF = np.unique(KF, return_inverse=True); KF = KF.reshape(-1, 3); KP = smooth(KP[u_k], KF, 1, k=.4); KP = borda(KP, KF, 24, (KP[:, 1] > 1.10) & (np.abs(KP[:, 0]) < .16)); KW = near(KP, KF, 14)
UVs, pick, cen = [], np.zeros(len(KF), int), KP[KF].mean(1); kn = np.cross(KP[KF[:, 1]] - KP[KF[:, 0]], KP[KF[:, 2]] - KP[KF[:, 0]])
UVs.append(KP[:, [0, 1]] * [1, -1])
pick[kn[:, 2] < 0] = 1; UVs.append(KP[:, [0, 1]] * [-1, -1] + [3, 0])
for s, sg in (("L", 1), ("R", -1)):
    a, m, h = J("UpArm" + s), J("LoArm" + s), J("Hand" + s)
    L = np.clip(axis_t(KP, a, m), -.4, 1) * .235 + np.clip(axis_t(KP, m, h), 0, 1.3) * .24; t2 = np.clip(axis_t(KP, m, h), 0, 1); cc = np.where(t2[:, None] > 0, m + t2[:, None] * (h - m), a + np.clip(axis_t(KP, a, m), 0, 1)[:, None] * (m - a))
    r = KP - cc; ax = unit(m - a); f = unit(np.cross(ax, [0, 1, 0])) * sg; up = np.cross(f, ax)
    ang = np.arctan2(r @ np.array([0, 1., 0]), r @ np.array([0, 0, 1.]))
    on = cen[:, 0] * sg > .215; back = kn[:, 2] < 0
    UVs += [np.stack([5 + sg + (KP - a) @ np.array([0, 1., 0]) * -1, L], 1), np.stack([9 + sg + (KP - a) @ np.array([0, 1., 0]), L], 1)]
    pick[on & ~back] = len(UVs) - 2; pick[on & back] = len(UVs) - 1
    # manga que pende
    e = m + (h - m) * .55; bone("Slv" + s, "LoArm" + s, e); bone("SlvEnd" + s, "Slv" + s, e + [0, -.17, 0])
    drop = np.clip(-(r @ np.array([0, 1., 0])), 0, 1); k_ = sst(.055, .15, drop) * sst(.1, .5, t2) * (KP[:, 0] * sg > .22)
    KW *= (1 - k_)[:, None]; KW[:, NEW["Slv" + s]] += k_
v, F, uv = charts(KP, KF, UVs, pick); parts.append(["kosode", KP[v], F, uv, KW[v], norms(KP, KF)[v]])

# gola: tira que desce do pescoco e cruza no peito
cast = caster([(KP, KF), (V, BF)])
neckc = np.array([0, 0, J("Neck")[2] - .012])
def collar(side, lift, inset, w_, end):
    pts = []
    for a in np.linspace(0, 1, 7):  # nuca -> lado do pescoco
        th = np.pi - side * a * np.pi * .52; d = np.array([np.sin(th), 0, np.cos(th)]); y = NY + .010 - .012 * a + .004; h = hit(cast, neckc + [0, y, 0] + d * .3, -d, .3); r = np.linalg.norm((h - neckc)[[0, 2]]) if h is not None else .065
        pts.append((neckc + [0, y, 0] + d * np.clip(r, .050, .064) + d * lift, d * .93 + [0, .36, 0]))
    x0, y0 = pts[-1][0][:2]
    for a in np.linspace(0, 1, 12)[1:]:
        x = x0 + (end[0] - x0) * a + side * (-inset); y = y0 + (end[1] - y0) * a; best = None
        for dx in (-.012, 0, .012):
            h = hit(cast, [x + dx, y, .6], [0, 0, -1], .8)
            if h is not None and (best is None or h[2] > best): best = h[2]
        pts.append((np.array([x, y, (best or .1) + lift]), np.array([x * 1.2, .35 * (1 - a), 1.])))
    C = np.array([p for p, _ in pts]); N = np.array([n for _, n in pts])
    for _ in range(3): C[1:-1, 2] = .5 * C[1:-1, 2] + .25 * (C[2:, 2] + C[:-2, 2])
    C = spline(C, 56); N = unit(spline(N, 56)); return ribbon(C, N, w_, .0035, nw=7, crown=.0015)
if kit == "kimono":
    m = join(collar(-1, .003, .010, .040, (.080, 1.062)), collar(1, .008, .010, .040, (-.080, 1.062))); add("juban", m, near(m[0], None, 0, TORSO + ("Neck",)))
    m = join(collar(-1, .007, -.008, .050, (.095, 1.060)), collar(1, .013, -.008, .050, (-.095, 1.060))); add("collar", m, near(m[0], None, 0, TORSO + ("Neck",)))
else:
    m = join(collar(-1, .003, .004, .040, (.080, 1.062)), collar(1, .008, .004, .040, (-.080, 1.062))); add("collar", m, near(m[0], None, 0, TORSO + ("Neck",)))

# forro da nuca: tapa o vao entre a gola e as costas da blusa
P, F, u_ = bodypart(lambda c, w: (c[:, 1] > NY - .085) & (c[:, 1] < NY + .004) & (c[:, 2] < neckc[2] - .022) & (np.abs(c[:, 0]) < .085), .0075, 4); add("collar", (P, F, P[:, :2]), full(W0[u_]))

# forro do decote: entre a gola e a beirada da blusa aparece pano, nunca pele
if kit == "kimono":
    P, F, u_ = bodypart(lambda c, w: (c[:, 1] > NY - .150) & (c[:, 1] < NY + .012) & (c[:, 2] > neckc[2] - .03) & (np.abs(c[:, 0]) < .058 + (.095 if who.endswith("_f") else .070) * np.clip((c[:, 1] - NY + .150) / .150, 0, 1)) & (np.abs(c[:, 0]) > .005 + .060 * np.clip((c[:, 1] - NY + .150) / .150, 0, 1)), .0050 if who.endswith("_f") else .0030, 1); P = borda(P, F, 30); add("collar", (P, F, P[:, :2]), full(W0[u_]))

# ------------------------------------------------ hakama
HP, HF = pickle.load(open(SIM + "/%s_hakama.pkl" % who, "rb")); HP = smooth(HP, HF, 1, k=.35); hn = norms(HP, HF); HW = np.zeros((len(HP), 64)); y = HP[:, 1]
kn_ = J("LoLegL")[1]
for s, sg in (("L", 1), ("R", -1)):
    on = HP[:, 0] * sg > 0; leg = sst(.97, .80, y + .05 * np.clip(-HP[:, 2] * 6, -1, 1))
    HW[on, BI["Hips"]] = (1 - leg)[on]; HW[on, BI["UpLeg" + s]] = leg[on]
    if kit == "kimono":
        knee = J("LoLeg" + s); ank = J("Foot" + s)
        for n, d in (("F", (0, 1)), ("B", (0, -1)), ("O", (sg, 0)), ("I", (-sg, 0))):
            q = np.array([knee[0] + d[0] * .085, .50, knee[2] + d[1] * .10]); q2 = np.array([ank[0] + d[0] * .105, .32, ank[2] + d[1] * .125]); q3 = np.array([ank[0] + d[0] * .115, .13, ank[2] + d[1] * .14])
            bone("Hk1%s%s" % (n, s), "UpLeg" + s, q); bone("Hk2%s%s" % (n, s), "Hk1%s%s" % (n, s), q2); bone("HkE%s%s" % (n, s), "Hk2%s%s" % (n, s), q3)
        cx = J("UpLeg" + s)[0] + (knee[0] - J("UpLeg" + s)[0]) * np.clip((J("UpLeg" + s)[1] - y) / (J("UpLeg" + s)[1] - knee[1]), 0, 1.6)
        d = unit(np.stack([HP[:, 0] - cx, HP[:, 2] - .015], 1)); k1 = sst(.60, .44, y); k2 = sst(.36, .24, y)
        ds = [np.clip(d @ np.array(x, float), 0, 1) ** 2 for x in ((0, 1), (0, -1), (sg, 0), (-sg, 0))]
        for n, q in zip("FBOI", ds):
            fw = .42; HW[on, NEW["Hk1%s%s" % (n, s)]] = (leg * k1 * (1 - k2) * q)[on] * (1 - fw); HW[on, NEW["Hk2%s%s" % (n, s)]] = (leg * k1 * k2 * q)[on] * (1 - fw)
        HW[on, BI["UpLeg" + s]] *= (1 - k1)[on]; HW[on, BI["LoLeg" + s]] += (leg * k1)[on] * fw
    else:
        k1 = sst(.58, .42, y); HW[on, BI["UpLeg" + s]] *= (1 - k1)[on]; HW[on, BI["LoLeg" + s]] = (leg * k1)[on]
Lh = lap(len(HP), HF)
for _ in range(8): HW = .5 * HW + .5 * (Lh @ HW)
th = np.arctan2(HP[:, 2] - .015, np.abs(HP[:, 0]) - .13); u0 = th * .155 + (HP[:, 0] > 0) * 2; u1 = np.where(th < 0, th + 2 * np.pi, th) * .155 + (HP[:, 0] > 0) * 2
q = th[HF]; v, F, uv = charts(HP, HF, [np.stack([u0, -y], 1), np.stack([u1, -y], 1)], (q.max(1) - q.min(1) > 3).astype(int)); parts.append(["hakama", HP[v], F, uv, HW[v], hn[v]])

# ------------------------------------------------ faixas da cintura
cast = caster([body_only(KP, KF), body_only(HP, HF), body_only(V, BF)])
if kit == "kimono":
    m = belt(1.052, .078, .022 if who.endswith("_f") else .010, .005, .0, .0012, .003); add("obi", m, near(m[0], None, 0, TORSO))
    m = join(belt(1.012, .030, .007, .003, .02, .0008), belt(.990, .028, .009, .003, -.018, .0008)); add("himo", m, near(m[0], None, 0, ("Hips", "Spine")))
    f = hit(cast, [0, 1.0, .6], [0, 0, -1]); bow([0.012, .998, f[2] + .012], [0, 0, 1], .062, "himo")

# ------------------------------------------------ pernas e pes
shin = lambda c, w: (c[:, 1] < .47) & (c[:, 1] > .075) & (np.abs(c[:, 0]) > .02) & (c[:, 1] < .6)
P, F, u_ = bodypart(shin, .006, 3); add("kyahan", (P, F, np.stack([np.arctan2(P[:, 0] - np.sign(P[:, 0]) * .165, P[:, 2]) * .055, -P[:, 1]], 1)), full(W0[u_]))
P, F, u_ = bodypart(lambda c, w: c[:, 1] < .115, .0055, 7); add("tabi", (P, F, P[:, [0, 2]] * 1.), full(W0[u_]))
cords = []; soles = []
for s, sg in (("L", 1), ("R", -1)):
    s_, low, cc = sola(P, sg); soles.append(s_)
    fc_ = caster([(P, F[P[F].mean(1)[:, 0] * sg > 0])]); ank = J("Foot" + s)
    for y_, tl in ((.088, .010), (.104, -.012), (.072, .030)):
        C, N = ringpath(fc_, y_, .004, 40, (ank[0], ank[2] + .01), tl, 1); cords.append(tube(C, .0042, 6, True, lobes=3, twist=160))
    top = lambda x, z: (hit(fc_, [x, .3, z], [0, -1, 0]) if hit(fc_, [x, .3, z], [0, -1, 0]) is not None else np.array([x, .03, z])) + [0, .005, 0]
    z0, z1 = low[:, 1].min(), low[:, 1].max(); tz = z0 + (z1 - z0) * .86; tx = cc[0] - sg * .012 + (low[low[:, 1] > tz][:, 0].mean() - cc[0]) * .6
    for e in (1, -1):
        q = [top(tx, tz)] + [top(tx + (cc[0] + e * .040 - tx) * a, tz + (z0 + (z1 - z0) * .42 - tz) * a) for a in (.35, .7, 1.)]; q.append(np.array([cc[0] + e * .048, .018, z0 + (z1 - z0) * .30])); cords.append(tube(spline(q, 22), .0045, 6, lobes=3, twist=160))
m = join(*soles); add("straw", m, near(m[0], None, 0, ("FootL", "FootR"))); m = join(*cords); add("straw", m, near(m[0], None, 0, ("FootL", "FootR", "LoLegL", "LoLegR")))

# ------------------------------------------------ guarda do quimono / armadura
if kit == "kimono":
    for s, sg in (("L", 1), ("R", -1)):  # guarda de couro no antebraco, amarrada
        a, h = J("LoArm" + s), J("Hand" + s); P, F, u_ = bodypart(lambda c, w: (axis_t(c, a, h) > .42) & (axis_t(c, a, h) < 1.02) & (c[:, 0] * sg > .3), .0055, 4)
        ax = unit(h - a); x_ = unit(np.cross(ax, [0, 1, 0])); y_ = np.cross(x_, ax); r = P - a; add("tekko", (P, F, np.stack([np.arctan2(r @ x_, r @ y_) * .04, r @ ax], 1)), full(W0[u_]))
        cb = caster([(P, F)]); M = []
        for t in (.50, .60, .70, .80, .92):
            o = a + (h - a) * t; C = []
            for q in np.linspace(0, 2 * np.pi, 26, endpoint=False):
                d = x_ * np.cos(q) + y_ * np.sin(q) + ax * .15 * np.sin(q + t * 9); g = hit(cb, o + d * .2, -d, .2); C.append((g if g is not None else o + d * .035) + unit(d) * .0022)
            M.append(tube(np.array(C), .0026, 6, True, lobes=2, twist=300))
        m = join(*M); add("cord", m, near(m[0], None, 0, ("LoArm" + s, "LoTw" + s, "Hand" + s)))
else:
    allb = caster([body_only(KP, KF), body_only(HP, HF), body_only(V, BF)]); L = []
    # peitoral em laminas
    for i in range(7):
        y_ = 1.015 + i * .043; C, N = ringpath(allb, min(y_, 1.27), .016 + .004 * np.sin(i / 6 * np.pi), 120, (0, .02), 0, 8); C[:, 1] = y_
        if i < 4: L.append(lame(C, N, closed=True))
        else:
            xw = [.158, .148, .138][i - 4]
            for f in (1, -1):
                kk = (N[:, 2] * f > .15) & (np.abs(C[:, 0]) < xw); id_ = np.nonzero(kk)[0]; id_ = id_[np.argsort(np.arctan2(C[id_, 0], C[id_, 2] * f - .0))]; cc = resample(C[id_], 40); nn = unit(np.stack([cc[:, 0] * 2.2, 0 * cc[:, 0], np.full(40, .2 * f)], 1)); L.append(lame(cc, nn))
    m = join(*L); WW = np.zeros((len(m[0]), 64)); kk = sst(1.04, 1.14, m[0][:, 1]); WW[:, BI["Chest"]] = kk; WW[:, BI["Spine"]] = 1 - kk; add("lames", m, WW)
    fr = hit(allb, [.09, 1.30, .6], [0, 0, -1])[2] + .018; bk = hit(allb, [.09, 1.30, -.6], [0, 0, 1])[2] - .018; st = []
    for sg in (1, -1):
        t = hit(allb, [sg * .100, 1.7, .0], [0, -1, 0]); C = spline([[sg * .098, 1.285, fr], [sg * .100, 1.355, fr - .035], [sg * .102, t[1] + .007, .005], [sg * .102, 1.36, bk + .035], [sg * .10, 1.285, bk]], 40); N = C - np.array([sg * .05, 1.28, 0]); N[:, 0] = 0; st.append(ribbon(C, N, .058, .006, nw=7, crown=.003))
    m = join(*st); add("lacquer", m, rigid(len(m[0]), "Chest"))
    # saia de laminas: cada painel tem seu osso
    for i in range(7):
        a = 2 * np.pi * (i + .5) / 7 + np.pi / 7 * 0; C0, N0 = ringpath(allb, .975, .018, 140, (0, .02), 0, 8); M = []; idx = (np.arange(-9, 10) + int(a / 6.283 * 140)) % 140; c0 = C0[idx].mean(0); n0 = unit(N0[idx].mean(0)); bn = "Kz%d" % i; bone(bn, "Hips", [C0[idx[9]][0], .985, C0[idx[9]][2]])
        for j in range(5):
            cc = resample(C0[idx], 14); cc = c0 + (cc - c0) * (1.05 + .035 * j); cc[:, 1] = .957 - j * .045; cc += n0 * (.004 + .013 * j); M.append(lame(cc, np.tile(n0, (14, 1)) + (cc - c0) * 3, .054, u0=i * .3))
        e = C0[idx[9]] + n0 * .07; bone(bn + "e", bn, [e[0], .74, e[2]]); m = join(*M); add("lames", m, rigid(len(m[0]), bn))
    # faixa por cima da armadura
    acst = caster([body_only(p[1], p[2]) for p in parts if p[0] in ("lames", "kosode", "hakama")]); C, N = ringpath(acst, 1.028, .003, 110, (0, .02), 0, 6); m = ribbon(C, N, .046, .004, True, 7, .002, fold=.0012); add("obi", m, near(m[0], None, 0, ("Hips", "Spine")))
    f = C[np.argmax(C[:, 2])]; bow([.03, 1.028, f[2] + .008], [0.1, 0, 1], .06, "obi", .26)
    for s, sg in (("L", 1), ("R", -1)):
        # ombreira
        a, m_, h = J("UpArm" + s), J("LoArm" + s), J("Hand" + s); ax = unit(m_ - a); out = unit(np.array([sg, .55, 0]) - ax * (np.array([sg, .55, 0]) @ ax)); sd = np.cross(ax, out); M = []
        for j in range(6):
            o = a - ax * .010 + ax * j * .043 + out * (.088 + .006 * j); xs = np.linspace(-1, 1, 16); cc = o + sd * (xs * (.112 + .003 * j))[:, None] - out * (.030 * xs ** 2)[:, None]; N = np.tile(out, (16, 1)) + sd * (xs * .5)[:, None] - ax * .12; r = ribbon(cc, N, .053, .0032, nw=5, crown=.0028); r[2][:, 0] /= .056; M.append(vfix(r, .053))
        # testa da ombreira
        o = a - ax * .040 + out * .080; xs = np.linspace(-1, 1, 16); cc = o + sd * (xs * .112)[:, None] - out * (.030 * xs ** 2)[:, None]; cap = ribbon(cc, np.tile(out, (16, 1)) - ax * .5, .030, .006, nw=7, crown=.004)
        bone("Sode" + s, "UpArm" + s, a - ax * .03 + out * .06); bone("SodeE" + s, "Sode" + s, a + ax * .23 + out * .10); r = join(*M); add("lames_ombro", r, rigid(len(r[0]), "Sode" + s)); add("lacquer_ombro", cap, rigid(len(cap[0]), "Sode" + s))
        # talas do antebraco e placa da mao
        cb = caster([(KP, KF), (V, BF)]); ax = unit(h - m_); x_ = unit(np.cross(ax, [0, 1, 0])) * sg; y_ = unit(np.cross(x_, ax)) * sg; outd = unit(np.array([sg, .3, -.3]) - ax * (np.array([sg, .3, -.3]) @ ax)); sd = np.cross(ax, outd); M = []; vb = caster([(V, BF)])
        for q in np.radians([-62, -31, 0, 31, 62]):
            d = outd * np.cos(q) + sd * np.sin(q); C = []
            for t in np.linspace(.20 + .10 * abs(np.sin(q)), .93, 9): o = m_ + (h - m_) * t; g = hit(vb, o + d * .2, -d, .2); C.append(o + d * ((np.linalg.norm(g - o) if g is not None else .035) + .019))
            M.append(ribbon(np.array(C), np.tile(d, (9, 1)), .0165, .0030, nw=5, crown=.0025))
        r = join(*M); add("iron", r, near(r[0], None, 0, ("LoArm" + s, "LoTw" + s)))
        M = []
        for t in (.26, .58, .90):
            C = [];
            for q in np.linspace(0, 2 * np.pi, 26, endpoint=False): d = outd * np.cos(q) + sd * np.sin(q); o = m_ + (h - m_) * t; g = hit(vb, o + d * .2, -d, .2); C.append(o + d * ((np.linalg.norm(g - o) if g is not None else .035) + .0225 + .002 * (np.cos(q) > .3)))
            C = np.array(C); M.append(ribbon(C, C - (m_ + (h - m_) * t), .016, .002, True, nw=5))
        r = join(*M); add("lacquer", r, near(r[0], None, 0, ("LoArm" + s, "LoTw" + s)))
        P, F, u_ = bodypart(lambda c, w: (axis_t(c, m_, h) > .90) & (axis_t(c, m_, h) < 1.32) & (c[:, 0] * sg > .3) & (((c - h) @ outd) > -.004), .0065, 5); add("tekko", (P, F, (P - h) @ np.stack([sd, ax], 1)), full(W0[u_]))
        # caneleira
        M = []; kc = lambda y_: J("LoLeg" + s) + (J("Foot" + s) - J("LoLeg" + s)) * (J("LoLeg" + s)[1] - y_) / (J("LoLeg" + s)[1] - J("Foot" + s)[1])
        for q in np.radians([-75, -50, -25, 0, 25, 50, 75]):
            d = np.array([np.sin(q), 0, np.cos(q)]); C = []
            for y_ in np.linspace(.385, .115, 10): o = kc(y_); g = hit(vb, o + d * .25, -d, .25); C.append(o + d * ((np.linalg.norm(g - o) if g is not None else .05) + .010))
            M.append(ribbon(np.array(C), np.tile(d, (10, 1)), .0235, .0030, nw=5, crown=.0028))
        r = join(*M); add("iron", r, rigid(len(r[0]), "LoLeg" + s)); M = []
        for y_ in (.35, .16):
            C, N = ringpath(caster([(V, BF[V[BF].mean(1)[:, 0] * sg > 0])]), y_, .0135, 40, tuple(kc(y_)[[0, 2]]), 0, 4); M.append(ribbon(C, N, .016, .0022, True, nw=5, fold=.0008))
        r = join(*M); add("obi", r, rigid(len(r[0]), "LoLeg" + s))