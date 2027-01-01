"""Fundos do porto, do coliseu, da floresta queimada e do milharal. Roda de dentro de backdrop.py, com as ferramentas de la'.
Medidas em metros, x para a direita, y para cima, z para a camera (ela fica em z = 8.6)."""
LUG, far = layer.split("_")[0], layer.endswith("longe")
sst = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))


def tinta(m, cor):
    """multiplica a cor do material"""
    n = m.node_tree; b = [x for x in n.nodes if x.type == "BSDF_PRINCIPLED"][0]; src = b.inputs["Base Color"].links[0].from_socket; mm = n.nodes.new("ShaderNodeVectorMath"); mm.operation = "MULTIPLY"; mm.inputs[1].default_value = cor; n.links.new(src, mm.inputs[0]); n.links.new(mm.outputs[0], b.inputs["Base Color"]); return m


def agua_(nome, y, x0, x1, z0, z1, k, cor=(.030, .040, .046), rug=.13, onda=.30, esc=.55):
    ag = plain(nome, cor, rug, .1, .2, k); terrain(nome, x0, x1, z0, z1, lambda X, Z, n: X * 0 + y, 3, 3, ag); n = ag.node_tree; b = [x for x in n.nodes if x.type == "BSDF_PRINCIPLED"][0]; no = n.nodes.new("ShaderNodeTexNoise"); no.inputs["Scale"].default_value = esc; no.inputs["Detail"].default_value = 7
    ge = n.nodes.new("ShaderNodeNewGeometry"); mp = n.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (.55, 1.6, 1); n.links.new(ge.outputs["Position"], mp.inputs[0]); n.links.new(mp.outputs[0], no.inputs["Vector"]); bp = n.nodes.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = onda; n.links.new(no.outputs[0], bp.inputs["Height"]); n.links.new(bp.outputs[0], b.inputs["Normal"])


def pau(B, a, b, r=.12, r2=None):
    """vara de a ate' b, em tubo de oito lados, acumulada na lista B = (P, Q)"""
    a, b = np.array(a, float), np.array(b, float); d = b - a; d /= max(np.linalg.norm(d), 1e-6); u = np.cross(d, [.13, .2, 1.]); u /= np.linalg.norm(u); w = np.cross(d, u); k = len(B[0]); r2 = r if r2 is None else r2
    for p, q in ((a, r), (b, r2)):
        for j in range(8): t = 6.2832 * j / 8; B[0].append(p + (u * math.cos(t) + w * math.sin(t)) * q)
    B[1].extend([(k + j, k + 8 + j, k + 8 + (j + 1) % 8, k + (j + 1) % 8) for j in range(8)] + [tuple(range(k + 7, k - 1, -1)), tuple(range(k + 8, k + 16))])


def corda(B, a, b, cai=.3, r=.02, n=14):
    a, b = np.array(a, float), np.array(b, float); p = [a + (b - a) * t - np.array([0, cai * 4 * t * (1 - t), 0]) for t in np.linspace(0, 1, n)]
    for i in range(n - 1): pau(B, p[i], p[i + 1], r)


def junta(nome, B, mat):
    o = obj(nome, np.array(B[0]), B[1]); o.data.materials.append(mat); return o


def alto(o): return float(np.ptp(np.array(o.bound_box), 0)[2])


if LUG == "porto":
    # cais de pedra de um porto de veleiros: armazens de um lado, mastros contra o sol, cidade e farol do outro lado da baia
    haze.__defaults__ = ((.82, .74, .62), (.54, .61, .66)); kh = .0016 if far else .006
    esc = plain("vao", (.016, .014, .013), k=kh); mad = scan("viga", "weathered_brown_planks", 1.5, kh); cinza = scan("tabua", "wood_planks_grey", 1.8, kh); corda_ = plain("corda", (.20, .155, .095), var=.3, sc_=9, k=kh); ped = skin("cais", "large_sandstone_blocks_01", 3., kh, (.040, .050, .028), up=(.6, .98), val=.55)
    reb = [tinta(skin("reboco%d" % i, t, 3.2, kh, (.06, .06, .045), low=.7, val=v), c) for i, (t, v, c) in enumerate((("white_rough_plaster", .62, (1., .90, .74)), ("plastered_stone_wall", .80, (1., .92, .80)), ("red_brick_03", .62, (.95, .85, .78)), ("plastered_wall_02", .62, (.95, .84, .66))))]
    tel = tinta(skin("telha", "clay_roof_tiles_02", 2.6, kh, (.060, .065, .035), up=(.9, 1.3), val=.60), (.50, .66, .72))

    def sobrado(x, z, y, w, d, h, a, m, seed, andares=3, guincho=False):
        """casa de cais: empena para a agua, janelas com folha de madeira, telhado de barro que passa da parede"""
        q = np.random.default_rng(seed); c, s_ = math.cos(a), math.sin(a); loc = lambda u, v, t: (x + u * c + v * s_, y + t, z - u * s_ + v * c); T = w * .46
        caixas("corpo%d" % seed, [(x, y, z, w, h, d, a, 0)], m, seed); P = [loc(-w / 2, d / 2, h), loc(w / 2, d / 2, h), loc(0, d / 2, h + T), loc(-w / 2, -d / 2, h), loc(w / 2, -d / 2, h), loc(0, -d / 2, h + T)]; o = obj("empena%d" % seed, np.array(P), [(0, 1, 2), (5, 4, 3)]); o.data.materials.append(m)
        e = .45; P, Q = [], []
        for sg in (-1, 1):  # duas aguas, com ondulado leve
            k = len(P); nu = 20
            for i in range(nu + 1):
                for t in np.linspace(0, 1, 7): v = (i / nu - .5) * (d + 2 * e); P.append(loc(sg * (w / 2 + e) * (1 - t), v, h - e * T / (w / 2) + (T + e * T / (w / 2)) * t + .12 + .05 * math.sin(i * 1.1 + t * 3 + seed)))
            Q += [(k + i * 7 + j, k + i * 7 + j + 1, k + i * 7 + j + 8, k + i * 7 + j + 7) for i in range(nu) for j in range(6)]
        o = obj("telhado%d" % seed, np.array(P), Q); o.data.materials.append(tel); o.modifiers.new("e", "SOLIDIFY").thickness = .16
        J, F_, M = [], [], []; hh = h / andares
        for lado in ("frente", "fundo", "dir", "esq"):
            L = w if lado in ("frente", "fundo") else d; n_ = max(2, int(L / 2.1)); sg = 1 if lado in ("frente", "dir") else -1
            for f in range(andares + (1 if lado == "frente" else 0)):
                for i in range(n_ if f < andares else 1):
                    u = (i + .5) / n_ * L - L / 2 if f < andares else 0.; porta = f == 0 and i % 3 == 1; lw, lh = (1.25, 2.3) if porta else (.82, 1.25); b0 = 0 if porta else f * hh + hh * .34
                    p = loc(u, sg * d / 2, b0) if lado in ("frente", "fundo") else loc(sg * w / 2, u, b0); ang = a if lado in ("frente", "fundo") else a + math.pi / 2; g_ = .06
                    J.append((p[0], p[1], p[2], lw, lh, .12, ang, 0)); M += [(p[0], p[1] + lh, p[2], lw + .3, .16, .26, ang, 0), (p[0], p[1] - .12, p[2], lw + .3, .12, .30, ang, 0)]
                    if not porta and q.random() < .8:
                        for k_ in (-1, 1): du = k_ * (lw * .5 + lw * .24); r_ = (p[0] + du * math.cos(ang), p[1], p[2] - du * math.sin(ang)); F_.append((*r_, lw * .46, lh, .20, ang, 0))
        for f in range(1, andares): M += [(loc(0, d / 2, f * hh)[0], y + f * hh, loc(0, d / 2, 0)[2], w + .12, .14, .18, a, 0)]
        caixas("janelas%d" % seed, J, esc); caixas("folhas%d" % seed, F_, cinza, 3, 0, 0); caixas("vergas%d" % seed, M, mad, 3, 0, .01)
        if guincho: B = ([], []); pau(B, loc(0, d / 2 - .5, h + T * .62), loc(0, d / 2 + 1.7, h + T * .62), .11); pau(B, loc(0, d / 2 + 1.5, h + T * .62), loc(0, d / 2 + 1.5, h * .35), .02); junta("guincho%d" % seed, B, mad)

    if far:
        agua_("baia", -1.5, -900, 900, -11.5, -2600, kh * 1.1)
        # molhe que fecha a doca e vai ate' os navios
        caixas("molhe", [(x, -2.4, -46 - .10 * abs(x - 10), 3.05, 2.1 + .08 * math.sin(x * 2.1), 5.5, .02 * math.sin(x), .04) for x in np.arange(15, 62, 3.)], ped, 4, .02); B = ([], [])
        for x in np.r_[np.arange(-62, -13, 4.2), np.arange(6, 15, 4.2)]: pau(B, (x + g.uniform(-.3, .3), -3, -29 + g.uniform(-3, 3)), (x + g.uniform(-.4, .4), g.uniform(-.3, .9), -29 + g.uniform(-3, 3)), .19, .17)
        for x in np.arange(-60, -20, 2.6): pau(B, (x, -3, -37.), (x, .05, -37.), .17); pau(B, (x, -3, -40.), (x, .05, -40.), .17)
        junta("estacas", B, mad); caixas("pier", [(x, -.10, -38.5, .30, .12, 4.0 + g.uniform(-.1, .1), g.normal(0, .01), 0) for x in np.arange(-62, -19, .33)], cinza, 2, .008)
        nav = [model(n_, None, kh) for n_ in ("dutch_ship_large_01", "dutch_ship_medium", "ship_pinnace")]
        for src, x, z, s_, a in ((nav[0], -21, -86, 1.0, .22), (nav[1], -66, -128, 1.05, 2.75), (nav[2], 41, -92, .95, 1.15), (nav[1], 15, -205, 1.1, .2), (nav[0], -96, -190, 1., 2.9), (nav[2], 84, -230, 1., .7)): put(src, x, z, s_, a, -1.5)
        [hide(s_) for s_ in nav]
        for i, (x, z, w, d, h, a, m, n_, gu) in enumerate(((31, -33, 8.5, 12, 8.4, -.95, 0, 3, True), (39.5, -40, 9., 12, 10.2, -.95, 2, 3, True), (50, -47, 8.5, 12, 7.8, -.95, 1, 2, False), (60, -56, 9.5, 13, 10.6, -.95, 3, 3, True), (72, -66, 9, 13, 8.6, -.95, 0, 3, False), (-62, -48, 9., 12., 8.2, .85, 1, 3, True), (-74, -58, 9.5, 12., 9.6, .85, 0, 3, False))): sobrado(x, z, -.4, w, d, h, a, reb[m], 20 + i, n_, gu)
        caixas("terra_dir", [(x, -3., -32 - (x - 24) * .72 + 3, 9, 2.75, 26, -.62, 0) for x in np.arange(30, 96, 7.)], ped, 6); caixas("terra_esq", [(x, -3., -42 + (x + 56) * .62, 9, 2.75, 24, .55, 0) for x in np.arange(-100, -54, 7.)], ped, 6)
        # do outro lado da baia: morro com casario, torre de igreja e um forte com farol
        morro = lambda X, Z, n=None: 34. * np.exp(-((X - 120) / 150) ** 2 - ((Z + 560) / 110) ** 2) + 20. * np.exp(-((X + 250) / 90) ** 2 - ((Z + 610) / 90) ** 2) - 3.4
        terrain("morro", -700, 700, -400, -760, lambda X, Z, n: morro(X, Z) + .8 * noise(n, ((5, 1.), (2, .4)), 3) * (morro(X, Z) > -2), 620, 180, plain("morro", (.085, .088, .050), var=.45, sc_=.06, k=kh)); cs, tl, jj = [], [], []; my = lambda x, z: float(morro(np.array(float(x)), np.array(float(z))))
        for i in range(340):
            x, z = g.normal(110, 85), -g.uniform(445, 560); y = my(x, z)
            if y < -.5: continue
            w, d, h, a = g.uniform(7, 12), g.uniform(7, 12), g.uniform(5, 10), g.normal(0, .3); cs.append((x, y - 2, z, w, h + 2, d, a, 0)); tl.append((x, y + h, z, w * 1.08, w * .30, d * 1.08, a, .55)); jj += [(x + (j - 1) * w * .27, y + h * f, z + d * .5, .9, 1.5, .5, a, 0) for j in range(3) for f in (.2, .6)]
        caixas("casario", cs, plain("cal", (.34, .30, .24), var=.35, sc_=.05, k=kh), 1, 0, 0); caixas("telhas", tl, plain("barro", (.17, .085, .052), var=.35, sc_=.06, k=kh), 2, 0, 0); caixas("vidros", jj, esc, 3, 0, 0); x, z = 128., -520.; y = my(x, z); pc = bpy.data.materials["cal"]
        caixas("igreja", [(x, y - 2, z, 11, 34, 11, .2, .06), (x + 14, y - 2, z - 4, 30, 17, 14, .2, 0)], pc, 3, 0, .1); caixas("agulha", [(x, y + 32, z, 11.4, 17, 11.4, .2, .97)], bpy.data.materials["barro"], 3, 0, 0)
        for sx in (-1, 1): caixas("forte%d" % sx, [(-250 + sx * 34, my(-250, -560) - 14, -540, 15, 26, 15, .3 * sx, .14)], pc, 4, 0, .1)
        caixas("cortina", [(-250, my(-250, -560) - 14, -540, 66, 20, 8, 0, .05)] + [(-250 + i * 5., my(-250, -560) + 6, -536, 2.6, 2.4, 2, 0, 0) for i in range(-6, 7)], pc, 5, 0, .1)
        fx, fz = -236., -560.; fy = my(fx, fz); torre_r("farol", fx, fz, 3.9, fy - 3, lambda t: 34., pc, 2, 26, 1.); torre_r("galeria", fx, fz, 5.1, fy + 30, lambda t: 1.3, pc, 2, 26, .8); torre_r("lanterna", fx, fz, 2.6, fy + 31, lambda t: 5.2, esc, 2, 12, .5); caixas("cupula", [(fx, fy + 36, fz, 7, 3.6, 7, .4, .9)], bpy.data.materials["barro"], 3, 0, 0)
        for zz, hh, sd in ((-1900, 190, 3), (-1300, 92, 8)):
            def fn(X, Z, n, zz=zz, hh=hh, sd=sd): r = 1 - np.abs(noise(n, ((44, 1.), (17, .4), (6, .15)), sd)) * .75; t = np.clip((zz * .80 - Z) / (-zz * .2), 0, 1); return hh * (.20 + .75 * r) * np.sin(t * math.pi / 2) * (.25 + .75 * sst(.0, 500., np.abs(X + 260))) - 8
            terrain("costa%d" % sd, zz * 1.5, -zz * 1.5, zz * .80, zz * 1.05, fn, 460, 120, plain("costa%d" % sd, (.075, .082, .072), var=.4, sc_=.02, k=kh * .55))
    else:
        # guindaste de madeira do cais, com carga pendurada
        B = ([], []); gx, gz = -11.2, -12.4; topo = np.array([gx + .1, 6.3, gz]); bico = np.array([gx + 4.3, 7.5, gz + .6])
        pau(B, (gx, -.4, gz), topo, .24, .19); pau(B, (gx + .2, 1.5, gz), bico, .17, .11); pau(B, topo, bico, .05)
        for dx, dz in ((-2.1, .9), (-1.6, -1.1), (1.5, 1.3)): pau(B, (gx + dx, -.2, gz + dz), (gx, 3.5, gz), .13, .10)
        pau(B, (gx - 2.3, .05, gz + 1.), (gx + 1.8, .05, gz + 1.4), .14); pau(B, (gx - .75, 1.25, gz + .5), (gx + .75, 1.25, gz + .5), .30)  # tambor da corda
        for i in range(8): t = 6.2832 * i / 8; pau(B, (gx - .82, 1.25, gz + .5), (gx - .82, 1.25 + .85 * math.sin(t), gz + .5 + .85 * math.cos(t)), .035)
        junta("guindaste", B, mad); R = ([], []); carga = bico + [0, -4.9, 0]; pau(R, bico, carga + [0, 1.35, 0], .030)
        for sx in (-1, 1):
            for sz in (-1, 1): pau(R, carga + [0, 1.35, 0], carga + [sx * .5, .78, sz * .35], .020)
        corda(R, topo + [0, 0, .2], (gx - .2, 1.55, gz + .5), .0, .025); corda(R, (gx + .2, 6.2, gz), (gx - 6.4, 3.0, gz - .5), .5, .025)
        bar, bar2, cx1, cx2, ces = (model(n_, None, kh) for n_ in ("wine_barrel_01", "wooden_barrels_01", "wooden_crate_01", "wooden_crate_02", "wicker_basket_01"))
        caixas("fardo", [(carga[0], carga[1] - .1, carga[2], 1.05, .85, .8, .3, .03)], cinza, 4, .01)
        def barril(x, z, y=0., a=0., s_=1.25, deita=0.): put(bar, x, z, s_, a, y, deita)
        for x, z, y in ((-6.6, -10.4, -.05), (-7.5, -10.9, -.05), (-5.9, -11.2, -.05), (-8.3, -10.3, -.05), (-7.0, -10.9, 1.02), (-14.6, -10.6, -.05), (-15.5, -11.1, -.05), (-15.0, -10.8, 1.02), (-16.6, -10.5, -.05), (7.6, -10.4, -.05), (8.5, -10.9, -.05), (8.1, -10.5, 1.02), (9.3, -10.2, -.05)): barril(x, z, y, g.uniform(0, 6.28))
        def caixote(x, y, z, w, h, d, a):
            """caixote de tabuas com ripas na quina"""
            c, s_ = math.cos(a), math.sin(a); T_ = [(x, y, z, w * .96, h, d * .96, a, 0)]; r_ = []
            for sx in (-1, 1):
                for sz in (-1, 1): r_.append((x + sx * w * .46 * c + sz * d * .46 * s_, y - .005, z - sx * w * .46 * s_ + sz * d * .46 * c, .12, h + .02, .12, a, 0))
            for sz in (-1, 1):
                for v in (.0, h - .11): r_.append((x + sz * d * .49 * s_, y + v, z + sz * d * .49 * c, w, .11, .05, a, 0))
            caixas("caixote", T_, cinza if g.random() < .5 else mad, 3, 0, .01); caixas("ripas", r_, mad, 3, 0, .01)
        for q in ((-9.9, 0, -10.5, 1.2, 1.0, 1., .2), (-10.1, 1.0, -10.6, .95, .8, .8, -.1), (-12.6, 0, -10.3, 1.4, 1.1, 1.1, .5), (-17.9, 0, -11.2, 1.5, 1.3, 1.2, .1), (-18.0, 1.3, -11.2, 1.1, .9, .9, .5), (10.8, 0, -10.8, 1.3, 1.05, 1.1, -.3), (11.0, 1.05, -10.9, .95, .8, .8, .1)): caixote(*q)
        sac = plain("estopa", (.25, .195, .125), var=.35, sc_=7, k=kh); Ps, Qs = [], []
        for x, z, y, a in ((-13.9, -10.0, .0, .2), (-14.3, -10.2, .33, .7), (9.9, -9.9, .0, .5), (12.1, -10.1, .0, 1.2), (12.5, -10.2, .34, .9), (-5.4, -10.3, .0, 1.9)):  # sacas
            k, n_, m_ = len(Ps), 16, 20; th, ph = np.linspace(0, 6.2832, m_, endpoint=False), np.linspace(-1.5, 1.5, n_)
            for p_ in ph:
                for t in th: u, v, w = .62 * np.sign(math.sin(p_)) * abs(math.sin(p_)) ** .8, .38 * abs(math.cos(p_)) ** .55 * math.cos(t), .24 * abs(math.cos(p_)) ** .5 * math.sin(t); w *= 1 + .08 * math.sin(u * 9 + t * 2); Ps.append((x + u * math.cos(a) + v * math.sin(a), y + .20 + w, z - u * math.sin(a) + v * math.cos(a)))
            Qs += [(k + i * m_ + j, k + (i + 1) * m_ + j, k + (i + 1) * m_ + (j + 1) % m_, k + i * m_ + (j + 1) % m_) for i in range(n_ - 1) for j in range(m_)]
        o = obj("sacas", np.array(Ps), Qs); o.data.materials.append(sac); o.data.polygons.foreach_set("use_smooth", [True] * len(Qs))
        for x in (-4.9, -19.6, 6.5, 13.4):  # cabecos de amarrar e a corda entre eles
            pau(R if 0 else B, (0, -9, 0), (0, -8.9, 0)); cb = ([], []); pau(cb, (x, -.2, -11.9), (x, .62, -11.9), .17, .15); pau(cb, (x, .62, -11.9), (x, .80, -11.9), .24, .20); junta("cabeco", cb, plain("ferro", (.030, .027, .025), .6, .4, 6, kh))
        corda(R, (-4.9, .45, -11.9), (-6.9, -.05, -12.3), .2); junta("cordas", R, corda_)
        for cx, cz in ((-9.0, -9.9), (13.6, -9.9)):  # corda enrolada no chao
            C = ([], [])
            for v in range(5): r_ = .42 - .02 * v; [pau(C, (cx + r_ * math.cos(t), .05 + .075 * v, cz + r_ * math.sin(t)), (cx + r_ * math.cos(t + .262), .05 + .075 * v, cz + r_ * math.sin(t + .262)), .045) for t in np.arange(0, 6.28, .2618)]
            junta("rolo", C, corda_)
        sobrado(17.6, -15.2, -.3, 6.4, 7., 6.6, -.10, reb[0], 51, 2, True); sobrado(24.8, -16.4, -.3, 7., 8., 7.6, -.10, reb[2], 52, 2)
        L_ = ([], []); pau(L_, (13.0, -.2, -11.6), (13.0, 3.5, -11.6), .075, .06); pau(L_, (13.0, 3.35, -11.6), (12.35, 3.35, -11.5), .035); junta("poste", L_, bpy.data.materials["ferro"]); caixas("lampiao", [(12.4, 2.85, -11.5, .26, .36, .26, .3, -.2), (12.4, 3.20, -11.5, .34, .12, .34, .3, .7)], bpy.data.materials["ferro"], 2, 0, .01)
        [hide(q) for q in (bar, bar2, cx1, cx2, ces)]

elif LUG == "coliseu":
    # arena grega pequena: podio, degraus de pedra em volta, colunas doricas em cima, meio caida; templo no morro atras
    haze.__defaults__ = ((.86, .74, .58), (.56, .62, .66)); kh = .0030 if far else .006
    calc = tinta(skin("calcario", "sandstone_cracks", 4.2, kh, (.095, .092, .052), up=(.93, 1.35), val=.56), (.84, .98, 1.10)); marm = tinta(skin("marmore", "sandstone_cracks", 2.4, kh, (.10, .095, .055), up=(.95, 1.4), val=.68), (.84, .99, 1.14)); esc = plain("vao", (.018, .015, .012), k=kh)

    def coluna(nome, H, R, seed, corte=None, tambor=5):
        """coluna dorica: vinte caneluras, barriga leve, equino e abaco; corte = altura em que quebrou"""
        q = np.random.default_rng(seed); m_, n_ = 120, 90; th = np.linspace(0, 6.2832, m_, endpoint=False); v = np.linspace(0, 1, n_); ca = H * .93; P = []; lim = (corte or 9e9) + gf(q.normal(0, 1, m_), 6, mode="wrap") * .5 * R * 3; da = q.normal(0, .012 * R, (tambor + 2, 2))
        can = 1 - .075 * np.abs(np.sin(th * 10)) ** .7
        for t in v:
            y = t * ca; j = int(t * tambor * .999); junta_ = 1 - .05 * math.exp(-((t * tambor - round(t * tambor)) / .035) ** 2); r_ = R * (1 - .22 * t + .035 * math.sin(math.pi * t)) * can * junta_ * (1 + .010 * gf(q.normal(0, 1, m_), 3, mode="wrap")); yy = np.minimum(y, lim); P += [(r_[i] * math.cos(th[i]) + da[j][0], yy[i], r_[i] * math.sin(th[i]) + da[j][1]) for i in range(m_)]
        Q = [(i * m_ + j, (i + 1) * m_ + j, (i + 1) * m_ + (j + 1) % m_, i * m_ + (j + 1) % m_) for i in range(n_ - 1) for j in range(m_)]; k = len(P); top = min(ca, corte or 9e9)
        if corte is None:
            for a_, b_ in ((.80, 0), (1.18, .55), (1.26, .8)): P += [(R * a_ * math.cos(t), ca + (H - ca) * b_ * .62, R * a_ * math.sin(t)) for t in th]
            Q += [(k + i * m_ + j, k + (i + 1) * m_ + j, k + (i + 1) * m_ + (j + 1) % m_, k + i * m_ + (j + 1) % m_) for i in range(2) for j in range(m_)]; k = len(P); s_ = R * 1.32; y0, y1 = ca + (H - ca) * .50, H
            P += [(a_ * s_, y, b_ * s_) for y in (y0, y1) for a_, b_ in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; Q += [(k, k + 1, k + 2, k + 3), (k + 7, k + 6, k + 5, k + 4)] + [(k + i, k + 4 + i, k + 4 + (i + 1) % 4, k + (i + 1) % 4) for i in range(4)]
        else: P.append((0, top - .15 * R, 0)); b0 = (n_ - 1) * m_; Q += [(b0 + j, k, b0 + (j + 1) % m_) for j in range(m_)]
        o = obj(nome, np.array(P), Q); o.data.materials.append(marm); return o

    if far:
        CX, CZ = 0., -2.; cip = [None] * 3; nv, alt, pro = 11, .50, .95; R0 = 23.
        queda = lambda t: float(np.clip(sst(.20, .03, abs(t + 2.02)) * 1.0 + sst(.13, .02, abs(t + 1.20)) * .9, 0, 1))  # os dois trechos que cairam (angulo)
        P1, Dg, Lb = [], [], []; q = np.random.default_rng(4)
        for i in range(150):  # podio liso com friso
            t = -math.pi + math.pi * (i + .5) / 150; x, z = CX + math.cos(t) * R0 * 1.25, CZ + math.sin(t) * R0; an = math.atan2(-math.cos(t) * 1., -math.sin(t) * -1.) ; an = math.atan2(math.cos(t) * 1.0, math.sin(t) * 1.25); w = math.pi * R0 * 1.13 / 150 * 1.22; por = min(abs(t + 1.571), abs(t + 2.60), abs(t + .62)); h = 2.3 * (1 - .55 * queda(t))
            if por < .050: P1.append((x, 2.05, z, w, .50, 1.3, an, 0)); continue
            P1 += [(x, -.6, z, w, h + .6, 1.1, an, 0), (x, h, z, w, .20, 1.5, an, 0)]
        caixas("podio", P1, calc, 3, .0, .02)
        for k in range(nv):
            r_ = R0 + .9 + k * pro; n_ = int(130 + k * 5)
            for i in range(n_):
                t = -math.pi + math.pi * (i + .5) / n_; d = queda(t)
                if d * nv > nv - k + q.normal(0, .7) or q.random() < .018: continue
                x, z = CX + math.cos(t) * r_ * 1.25, CZ + math.sin(t) * r_; an = math.atan2(math.cos(t), math.sin(t) * 1.25); esca = min(abs(t + a_) for a_ in (.80, 1.48, 1.75, 2.35)) < .012; y = 2.3 + k * alt
                Dg.append((x + q.normal(0, .02), y - 1.0 - (.25 if esca else 0), z, math.pi * r_ * 1.13 / n_ * 1.20, alt + 1.0 + q.normal(0, .015) - 2.6 * d * (q.random() < .5), pro * 1.25, an + q.normal(0, .01), 0))
                if d < .05 and not esca: Lb.append((x - math.cos(t) * .10, y + alt - .15, z - math.sin(t) * .10, math.pi * r_ * 1.13 / n_ * 1.17, .16 + q.normal(0, .008), pro * 1.25, an, 0))  # beira do assento, que passa do espelho e faz sombra
        caixas("degraus", Dg, tinta(skin("espelho", "sandstone_cracks", 4.2, kh, (.05, .05, .03), up=(.9, 1.3), val=.40), (.80, .96, 1.12)), 5, .010, .025); caixas("beiras", Lb, calc, 6, .004, .03); en = []
        for i in range(260):  # pedras caidas no pe' dos trechos abertos
            t0 = -2.02 if i < 170 else -1.20; t = t0 + q.normal(0, .12 if i < 170 else .08); r_ = R0 + q.uniform(-3.2, 9); en.append((CX + math.cos(t) * r_ * 1.25, max(-.3, (r_ - R0) * .30 - .4) + q.uniform(-.2, .3), CZ + math.sin(t) * r_, q.uniform(.4, 1.5), q.uniform(.3, .7), q.uniform(.4, 1.0), q.uniform(0, 6.28), .08))
        caixas("escombro", en, calc, 7, .03, .03); cols = [coluna("col%d" % i, 5.6, .52, 60 + i) for i in range(2)] + [coluna("toco%d" % i, 5.6, .52, 70 + i, c_) for i, c_ in enumerate((3.3, 1.6, 4.4))]; rc = R0 + .9 + nv * pro + .5; yc = 2.3 + nv * alt; AR = []; N_ = 46; ok = []
        for i in range(N_):
            t = -math.pi + math.pi * (i + .5) / N_; d = queda(t); ok.append(d < .04 and i not in (5, 12, 25, 38, 41)); x, z = CX + math.cos(t) * rc * 1.25, CZ + math.sin(t) * rc
            if d < .45: put([cols[i % 2] if ok[-1] else cols[2 + i % 3]], x, z, 1., q.uniform(0, 6.28), yc - .3)
            if d < .6: AR.append((x, yc - 2.2, z, 2.4, 2.0, 2.2, math.atan2(math.cos(t), math.sin(t) * 1.25), 0))
        for i in range(N_ - 1):
            if ok[i] and ok[i + 1]:
                t = -math.pi + math.pi * (i + 1) / N_; x, z = CX + math.cos(t) * rc * 1.25, CZ + math.sin(t) * rc; an = math.atan2(math.cos(t), math.sin(t) * 1.25); w = math.pi * rc * 1.13 / N_ * 1.20; AR += [(x, yc + 5.25, z, w, .62, 1.05, an, 0), (x, yc + 5.87, z, w, .55, .95, an, 0), (x, yc + 6.42, z, w, .28, 1.45, an, 0)] + [(x + (j - 1) * w * .33 * math.cos(an), yc + 5.90, z - (j - 1) * w * .33 * math.sin(an), .42, .5, 1.06, an, 0) for j in range(3)]
        caixas("arquitrave", AR, marm, 8, .006, .02); hide(cols)
        # morro com o templo inteiro, oliveiras e ciprestes
        hill = lambda X, Z, n=None: 46. * np.exp(-((X - 78) / 62) ** 2 - ((Z + 235) / 60) ** 2) + np.maximum(0, (-Z - 60) * .06) * (1 + .4 * np.sin(X * .02 + .6)) - 1.; hy = lambda x, z: float(hill(np.array(float(x)), np.array(float(z))))
        terrain("colina", -330, 330, -44, -330, lambda X, Z, n: hill(X, Z) + .5 * noise(n, ((4, 1.), (1.5, .4)), 3), 520, 260, plain("colina", (.17, .145, .075), var=.45, sc_=.18, k=kh))
        tc = coluna("coltemplo", 9.2, .95, 90); tx, tz = 78., -226.; ty = hy(tx, tz) + .6; TB = [(tx, ty - 5 + i * 1.0, tz, 40 - i * 2, 4.2 if i == 0 else 1.0, 20 - i * 2, .14, 0) for i in range(4)]; c, s_ = math.cos(.14), math.sin(.14); loc = lambda u, v: (tx + u * c + v * s_, tz - u * s_ + v * c)
        for i in range(12):
            for v in (-6.6, 6.6): p = loc((i / 11 - .5) * 31, v); put([tc], p[0], p[1], 1, i, ty - 1)
        TB += [(tx, ty + 8.1, tz, 33.5, 1.6, 15.4, .14, 0), (tx, ty + 9.7, tz, 34.6, .5, 16.4, .14, 0), (tx, ty - 1, tz, 24, 9.2, 8.4, .14, 0)]; caixas("templo", TB, marm, 9, 0, .05); P = [(*loc(a_, b_), 0) for a_, b_ in ((-17.3, -8.2), (17.3, -8.2), (17.3, 8.2), (-17.3, 8.2), (-17.3, 0), (17.3, 0))]; P = [(x, ty + 10.2 + (4.2 if i > 3 else 0), z) for i, (x, z, _) in enumerate(P)]; o = obj("telhado", np.array(P), [(3, 2, 5, 4), (1, 0, 4, 5), (0, 3, 4), (2, 1, 5)]); o.data.materials.append(marm); hide([tc])
        ol = model("tree_small_02", ((.022, .030, .014), (.16, .175, .090)), kh); mc_ = clara(plain("cipreste", (.030, .044, .020), var=.5, sc_=1.2, k=kh), .25); cps = []
        for v in range(3):  # cipreste: chama de folhinhas
            r_ = np.random.default_rng(80 + v); H_ = 9. + v; P, Q = [], []
            for i in range(15000):
                u = r_.random() ** .8; rad = .95 * (math.sin(math.pi * min(1, .10 + .90 * u) ** .62) ** .8) * (1 + .13 * math.sin(u * 23 + v) * math.sin(v + u * 7)); a_ = r_.uniform(0, 6.28); rr = rad * (1 - .45 * r_.random() ** 2); c0 = np.array([math.cos(a_) * rr, .3 + u * H_, math.sin(a_) * rr]); e_ = np.array([math.cos(a_) * .35, 1., math.sin(a_) * .35]) + r_.normal(0, .25, 3); e_ /= np.linalg.norm(e_); sd = np.cross(e_, r_.normal(0, 1, 3)); sd /= np.linalg.norm(sd); l_ = r_.uniform(.14, .30); k = len(P); P += [c0 - sd * .035, c0 + sd * .035, c0 + e_ * l_]; Q.append((k, k + 1, k + 2))
            o = obj("cip%d" % v, np.array(P), Q); o.data.materials.append(mc_); cps.append(o)
        for i in range(150):
            z = -g.uniform(48, 210); x = g.uniform(-1.2, 1.2) * (8.6 - z)
            if abs(x - 78) < 26 and z < -185: continue
            if g.random() < .42: put([cps[i % 3]], x, z, g.uniform(.9, 1.5), i, hy(x, z) - .3)
            else: put(ol, x, z, g.uniform(1.0, 1.8), i, hy(x, z) - .2)
        for x, z, s_ in ((-33, -33, 1.15), (-36, -36, 1.3), (-15, -42, 1.2), (37, -34, 1.25), (24, -41, 1.1), (27, -43, 1.3)): put([cps[int(s_ * 10) % 3]], x, z, s_, x, -1.)
        hide(cps); hide(ol)
        for zz, hh, sd in ((-1400, 260, 3), (-800, 110, 8)):
            def fn(X, Z, n, zz=zz, hh=hh, sd=sd): r = 1 - np.abs(noise(n, ((40, 1.), (15, .4), (6, .15)), sd)) * .75; t = np.clip((zz * .76 - Z) / (-zz * .22), 0, 1); return hh * (.25 + .65 * r) * np.sin(t * math.pi / 2) - 8
            terrain("serra%d" % sd, zz * 1.6, -zz * 1.6, zz * .76, zz * 1.08, fn, 460, 170, plain("serra%d" % sd, (.12, .11, .085), var=.4, sc_=.02, k=kh * .40))
    else:
        put([coluna("per_a", 7.6, .68, 1)], -11.4, -12., 1, .2, .55); put([coluna("per_b", 7.6, .68, 2, 3.4)], -7.6, -11.2, 1, .9, .55); put([coluna("per_c", 7.6, .68, 3)], -15.4, -12.8, 1, 2., .55); put([coluna("per_d", 7.6, .68, 4)], 15.2, -12.4, 1, 1., .55); put([coluna("per_e", 7.6, .68, 5, 5.3)], 11.2, -11.6, 1, 2.2, .55)
        for o in [x for x in bpy.data.objects if x.name.startswith("per_") and not x.name.endswith("i")]: o.hide_render = True
        AR = [(-11.5, -.5, -12., 12.2, .62, 3.0, .06, 0), (-11.5, .12, -12.15, 11.4, .44, 2.4, .06, 0), (14.4, -.5, -12., 10.2, .62, 3.0, -.06, 0), (14.4, .12, -12.15, 9.4, .44, 2.4, -.06, 0), (-13.4, 8.15, -12.4, 6.2, .85, 1.35, .20, 0), (-13.4, 9.0, -12.4, 6.0, .7, 1.2, .20, 0)]
        caixas("base", AR, calc, 3, .01, .04)
        tb = coluna("tambor", 1.5, .66, 8, 1.15)  # tambores e capitel caidos
        for x, z, a_, t_ in ((-5.6, -10.3, .5, 1.5), (-9.5, -9.9, 2.2, 1.45), (8.6, -10.2, 1.0, 1.55), (17.8, -10.0, 2.6, 1.5)):
            n = bpy.data.objects.new("t", tb.data); sc.collection.objects.link(n); n.rotation_mode = "XYZ"; n.location = (x, -z, .50); n.rotation_euler = (t_, 0, a_)
        tb.hide_render = True; bust = model("marble_bust_01", None, kh); caixas("pedestal", [(7.2, -.3, -11.4, 1.5, .55, 1.5, .1, 0), (7.2, .25, -11.4, 1.15, 1.5, 1.15, .1, .03), (7.2, 1.75, -11.4, 1.4, .22, 1.4, .1, 0)], marm, 4, 0, .03)
        for m in {s.material for o in bust for s in o.material_slots}: tinta(m, (.62, .56, .46))
        stand(bust[0], 3.6, 7.2, -11.4, 1.97, -1.35); hide(bust)
        caixas("blocos", [(x_, -.15, g.uniform(-11., -9.7), g.uniform(.4, 1.0), g.uniform(.3, .55), g.uniform(.35, .7), g.uniform(0, 6.28), .05) for x_ in np.r_[g.uniform(-16, -5.4, 12), g.uniform(6.6, 18, 12)]], calc, 9, .025, .03)
        anf = plain("anfora", (.24, .115, .060), .8, .3, 5, kh)
        for x, z, s_ in ((9.6, -10.6, 1.), (10.1, -10.9, .85), (-6.7, -10.2, .9)):  # anforas
            pr = [(0, .05), (.06, .09), (.35, .20), (.62, .25), (.82, .19), (.93, .09), (1.10, .075), (1.16, .11), (1.18, .10)]; P = [(x + r_ * s_ * math.cos(t), y * s_, z + r_ * s_ * math.sin(t)) for y, r_ in zip(np.linspace(0, 1.18, 40), np.interp(np.linspace(0, 1.18, 40), [p[0] for p in pr], [p[1] for p in pr])) for t in np.linspace(0, 6.2832, 32, endpoint=False)]; o = obj("anfora", np.array(P), [(i * 32 + j, (i + 1) * 32 + j, (i + 1) * 32 + (j + 1) % 32, i * 32 + (j + 1) % 32) for i in range(39) for j in range(32)]); o.data.materials.append(anf); o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons)); A_ = ([], [])
            for sg in (-1, 1): [pau(A_, (x + sg * s_ * (.08 + .17 * math.sin(t0)), s_ * (1.05 - .32 * t0 / 3.14), z), (x + sg * s_ * (.08 + .17 * math.sin(t0 + .4)), s_ * (1.05 - .32 * (t0 + .4) / 3.14), z), .022 * s_) for t0 in np.arange(0, 2.9, .4)]
            junta("asas", A_, anf)
        sh = model("shrub_03", None, kh)
        for x in (-17., -9.0, 9.4, 16.6): stand(sh[int(abs(x)) % len(sh)], g.uniform(.9, 1.5), x, -10.2 - g.random() * .5, -.15, x)
        hide(sh)

elif LUG == "queimada":
    # mata depois do fogo: troncos pretos em pe', galho quebrado, cinza no chao e fumaca baixa entre as arvores
    haze.__defaults__ = ((.66, .58, .49), (.42, .43, .44)); kh = .0125 if far else .0045; LOW = (-1., 7., 1.9) if far else None
    carv = [tinta(skin("carvao%d" % i, t, m_, kh, (.13, .125, .12), up=(.80, 1.15), wide=w_, val=.16 if far else .105), c) for i, (t, m_, w_, c) in enumerate((("pine_bark", 1.1, 1.6, (1., .93, .88)), ("bark_willow_02", 1.2, 1.5, (.9, .9, .92)), ("japanese_cedar_bark", 1.3, 1.8, (1.15, .92, .76))))]; cin = plain("cinza", (.080, .076, .072), var=.55, sc_=1.1, k=kh)

    def queimado(nome, H, seed, mat, abre=.35, niveis=3, grosso=1., n0=46, m0=18):
        """arvore sem folha: tronco torto e gretado, galhos que o fogo comeu, ponta estilhacada"""
        r = np.random.default_rng(seed); P, Q = [], []
        def galho(p, d, L, R, nv, tronco=False):
            n_, m_ = (n0, m0) if tronco else (max(6, int(14 * L / (H * .3))), 10 if nv > 0 else 6); pts = [p]; c = p.copy(); v = d.copy()
            for i in range(n_ - 1): v = v + r.normal(0, .022 if tronco else .085, 3) + np.array([0, .004 if tronco else -.008, 0]); v /= np.linalg.norm(v); c = c + v * L / (n_ - 1); pts.append(c.copy())
            pts = np.array(pts); T = np.gradient(pts, axis=0); T /= np.linalg.norm(T, axis=1)[:, None]; u = np.cross(T, [.13, .2, 1.]); u /= np.linalg.norm(u, axis=1)[:, None]; w = np.cross(T, u); k0 = len(P); gr = gf(r.normal(size=(n_, m_)), (3.5, .7), mode=("nearest", "wrap")); gr /= gr.std() + 1e-6; t = np.linspace(0, 1, n_)
            rr = R * (1 - (.72 if not tronco or niveis else .45) * t) * (1 + (.9 * np.exp(-t * H / .55) if tronco else 0)); q0 = len(P)
            for i in range(n_):
                raiz = .30 * math.exp(-t[i] * H / .5) if tronco else 0
                for j in range(m_): a = 6.2832 * j / m_; P.append(pts[i] + (u[i] * math.cos(a) + w[i] * math.sin(a)) * rr[i] * (1 + (.085 if tronco else .05) * gr[i, j] + raiz * math.sin(a * 5 + seed)) + (T[i] * max(0, r.normal(0, 1)) * rr[i] * 2.6 if i == n_ - 1 else 0))
            Q.extend([(k0 + i * m_ + j, k0 + (i + 1) * m_ + j, k0 + (i + 1) * m_ + (j + 1) % m_, k0 + i * m_ + (j + 1) % m_) for i in range(n_ - 1) for j in range(m_)])
            if nv <= 0: return
            for g_ in range(r.integers(5, 9) if tronco else r.integers(2, 4)):
                s_ = r.uniform(.34, .97) if tronco else r.uniform(.35, .95); i = int(s_ * (n_ - 1)); a = r.uniform(0, 6.28); e = T[i] * r.uniform(.25, .9) + (u[i] * math.cos(a) + w[i] * math.sin(a)) * r.uniform(.6, 1.1); e /= np.linalg.norm(e); quebrado = r.random() < abre
                galho(pts[i], e, L * r.uniform(.20, .42) * (.25 if quebrado else 1.) * (1.15 - .5 * s_ if tronco else 1.), rr[i] * r.uniform(.35, .6), 0 if quebrado else nv - 1)
        galho(np.array([0, -.3, 0.]), np.array([r.normal(0, .05), 1., r.normal(0, .05)]), H, (.020 * H + .05) * grosso, niveis, True)
        o = obj(nome, np.array(P), Q); o.data.materials.append(mat); o.data.polygons.foreach_set("use_smooth", [True] * len(Q)); return o

    if far:
        hill = lambda X, Z, n=None: np.maximum(0, (-Z - 30) * .085) * (1 + .5 * np.sin(X * .035 + .9) + .2 * np.sin(X * .11)) - .25; hy = lambda x, z: float(hill(np.array(float(x)), np.array(float(z))))
        terrain("chao", -230, 230, -24, -200, lambda X, Z, n: hill(X, Z) + .16 * noise(n, ((1.5, 1.), (.7, .4)), 3), 700, 300, cin); arv = [queimado("q%d" % i, 9. + (i * 1.7) % 6, 30 + i, carv[i % 3], .30 + .08 * (i % 4), 3 if i % 3 else 2, n0=34, m0=10) for i in range(9)]
        for i in range(520):
            z = -(23 + 120 * g.random() ** 1.25); x = g.uniform(-1.2, 1.2) * (8.6 - z); u = x / (8.6 - z)
            if abs(u + .06) < .10 and z > -58 or abs(u + .58) < .05 and z > -44: continue  # a luz entra por aqui
            put([arv[i % 9]], x, z, g.uniform(.7, 1.35), g.uniform(0, 6.28), hy(x, z) - .1, g.normal(0, .05))
        for i in range(90): z = -(24 + 50 * g.random()); x = g.uniform(-1.2, 1.2) * (8.6 - z); put([arv[i % 9]], x, z, g.uniform(.4, .8), g.uniform(0, 6.28), hy(x, z) + .15, g.choice([-1, 1]) * g.uniform(1.35, 1.52))  # caidas
        hide(arv)
        for zz, hh, sd in ((-420, 74, 3), (-250, 34, 8)):
            def fn(X, Z, n, zz=zz, hh=hh, sd=sd): r = noise(n, ((50, 1.), (18, .35), (4, .05)), sd); t = np.clip((zz * .78 - Z) / (-zz * .2), 0, 1); return hh * np.clip(.55 + .30 * r, .1, 1.1) * np.sin(t * math.pi / 2) - 3
            terrain("morro%d" % sd, zz * 1.7, -zz * 1.7, zz * .78, zz * 1.05, fn, 460, 150, plain("morro%d" % sd, (.045, .043, .041), var=.5, sc_=.06, k=kh * .42))
    else:
        for i, (x, z, H_, a, nv) in enumerate(((-7.6, -10.6, 9.5, .3, 3), (-11.6, -12.2, 12., 1.9, 3), (-15.2, -11.4, 8., 4., 2), (-18.8, -13.2, 11., 2.6, 3), (7.9, -10.8, 10.5, 5.2, 3), (11.6, -12.6, 8., .8, 2), (14.6, -11.2, 12.5, 3.3, 3), (18.8, -12.8, 9.5, 1.3, 3))): o = queimado("g%d" % i, H_, 60 + i, carv[i % 3], .34, nv, (1.5, 1.0, 1.25, 1.5, 1.1, 1.35, 1.6, 1.1)[i], n0=150, m0=54); o.rotation_euler = (0, 0, 0); put([o], x, z, 1., a, -.25); o.hide_render = True
        cai = queimado("caido", 7.5, 80, carv[0], .75, 2, n0=150, m0=54); put([cai], -12.4, -10.2, .95, 1.75, .18, 1.50); put([cai], 12.2, -10.1, .8, -1.35, .15, 1.52); cai.hide_render = True
        tc = [model(n_, None, kh) for n_ in ("tree_stump_01", "tree_stump_02", "dead_tree_trunk_02", "pine_roots")]
        for m in {s.material for t in tc for o in t for s in o.material_slots}: tinta(m, (.20, .18, .17))
        for q, x, z, s_, a in ((0, -5.7, -10.2, 1.1, .4), (1, 6.3, -10.3, 1.0, 2.), (2, 9.9, -10.1, 1.1, .4), (2, -9.6, -9.9, 1., 3.5), (1, -17.0, -10.4, 1.4, 1.), (0, 16.9, -10.2, 1.3, 3.)): stand(tc[q][0], s_, x, z, .02, a)
        rk = rochas(("namaqualand_boulder_03", "namaqualand_boulders_01"), kh)
        for m in {s.material for q in rk for o in q for s in o.material_slots}: tinta(m, (.20, .22, .24))
        pedras(rk, ((-13.9, -10.8, .55, 2., 0), (13.4, -10.8, .48, 4., 0), (5.3, -10.5, .28, 1., 0)), .3); [hide(q) for q in rk + tc]

else:
    # milharal maduro ate' o horizonte; celeiro de tabua, moinho e arvores por cima das espigas
    haze.__defaults__ = ((.86, .74, .55), (.56, .62, .66)); kh = .0030 if far else .006
    mf = [clara(plain("folha%d" % i, c, var=.4, sc_=1.3, k=kh), .4) for i, c in enumerate(((.235, .195, .070), (.36, .270, .120), (.155, .160, .055)) if far else ((.17, .150, .050), (.27, .205, .085), (.115, .125, .040)))]; mc_ = plain("colmo", (.20, .165, .070), var=.35, sc_=3, k=kh); me_ = plain("espiga", (.34, .255, .115), var=.35, sc_=6, k=kh); mad = scan("tabua", "weathered_brown_planks", 1.7, kh); cinza = tinta(scan("cinza", "wood_planks_grey", 1.9, kh), (1.9, 1.5, 1.15)); esc = plain("vao", (.016, .014, .012), k=kh)

    def milho(nome, H, seed, fino=14):
        """pe' de milho: colmo com nos, folhas em arco que dobram, espiga na palha e pendao no alto"""
        r = np.random.default_rng(seed); P, Q, M = [], [], []; tom = seed % 3
        def fita(C, w, sd, m, dobra=.28):
            C = np.asarray(C); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1)[:, None]; S_ = sd - T * (T @ sd)[:, None]; S_ /= np.maximum(np.linalg.norm(S_, axis=1)[:, None], 1e-6); N = np.cross(T, S_); N *= np.sign(N[:, 1:2] + 1e-6); k = len(P)
            for i in range(len(C)): P.extend([C[i] - S_[i] * w[i] + N[i] * w[i] * dobra, C[i], C[i] + S_[i] * w[i] + N[i] * w[i] * dobra])
            for i in range(len(C) - 1):
                for j in (0, 1): a = k + i * 3 + j; Q.append((a, a + 1, a + 4, a + 3)); M.append(m)
        lean = r.normal(0, .05, 2); eixo = lambda y: np.array([lean[0] * y ** 1.3, y, lean[1] * y ** 1.3]); B = ([], [])
        for y0, y1 in zip(np.linspace(0, H * .88, 7)[:-1], np.linspace(0, H * .88, 7)[1:]): pau(B, eixo(y0), eixo(y1), .016 - .010 * y0 / H, .0165 - .010 * y1 / H)
        k = len(P); P.extend(B[0]); Q.extend([tuple(k + v for v in q) for q in B[1]]); M.extend([3] * len(B[1])); a0 = r.uniform(0, 6.28)
        for i in range(13):  # folhas alternadas dos dois lados
            y = H * (.10 + .78 * i / 12); a = a0 + (i % 2) * math.pi + r.normal(0, .35); d = np.array([math.cos(a), 0, math.sin(a)]); L = H * .36 * math.sin(math.pi * (.22 + .66 * i / 12)) * r.uniform(.85, 1.15); t = np.linspace(0, 1, fino); th = .45 + r.uniform(1.5, 2.4) * t ** 1.5 + (r.random() < .3) * 1.2 * (t > r.uniform(.4, .7)); C = eixo(y) + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 1., 0]), 0) * L / fino
            C[:, 1] += .010 * np.sin(t * 22 + i); fita(C, .034 * H / 2.3 * np.minimum(1, .45 + t * 4) * (1 - t ** 2.2) + .001, np.cross(d, [0, 1., 0]) + r.normal(0, .15, 3), 1 if i < 4 or r.random() < .25 else tom)
        for i in range(r.integers(1, 3)):  # espigas
            y = H * r.uniform(.40, .55); a = a0 + i * 3.1 + r.normal(0, .4); d = np.array([math.cos(a) * .38, 1., math.sin(a) * .38]); d /= np.linalg.norm(d); b0 = eixo(y) + np.array([math.cos(a), 0, math.sin(a)]) * .02; pr = ((0, .012), (.05, .026), (.13, .030), (.20, .022), (.25, .006)); B = ([], [])
            for (s0, r0), (s1, r1) in zip(pr[:-1], pr[1:]): pau(B, b0 + d * s0, b0 + d * s1, r0, r1)
            k = len(P); P.extend(B[0]); Q.extend([tuple(k + v for v in q) for q in B[1]]); M.extend([4] * len(B[1]))
        for i in range(9): a = r.uniform(0, 6.28); d = np.array([math.cos(a), 0, math.sin(a)]); t = np.linspace(0, 1, 6); th = (.15 + .5 * r.random()) * (.4 + t); C = eixo(H * .88) + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 1., 0]), 0) * .26 / 6; fita(C, np.full(6, .0045), np.cross(d, [0, 1., 0]), 4)
        o = obj(nome, np.array(P), Q); [o.data.materials.append(x) for x in mf + [mc_, me_]]; o.data.polygons.foreach_set("material_index", M); return o

    def semeia(pe, n_, X, Zz, y, smin=.8, smax=1.15):
        """muitas copias de um pe': uma face por planta"""
        an = g.uniform(0, 6.28, n_); sz = g.uniform(smin, smax, n_) * .5; c, s_ = np.cos(an) * sz, np.sin(an) * sz; F = np.stack([np.stack([X + a * c - b * s_, y, Zz - (a * s_ + b * c)], -1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 1).reshape(-1, 3); e_ = obj(pe.name + "_em", F, np.arange(len(F)).reshape(-1, 4).tolist()); pe.parent = e_; e_.instance_type = "FACES"; e_.use_instance_faces_scale = True; e_.show_instancer_for_render = False

    def celeiro(x, z, y, w, d, h, a, seed):
        c, s_ = math.cos(a), math.sin(a); loc = lambda u, v, t: np.array([x + u * c + v * s_, y + t, z - u * s_ + v * c]); pf = lambda u: h + (w * .36 * min(1, (w / 2 - abs(u)) / (w * .20)) if abs(u) > w * .30 else w * .36 + w * .15 * (1 - abs(u) / (w * .30))); q = np.random.default_rng(seed); B = []; n_ = int(w / .28)
        for sg in (-1, 1):  # tabuas em pe' na empena, com falhas
            for i in range(n_):
                u = ((i + .5) / n_ - .5) * w
                if sg > 0 and abs(u) < w * .17: p = loc(u, sg * d / 2, 0); B.append((p[0], y + 3.6, p[2], w / n_ * .96, pf(u) - 3.6, .08, a, 0)); continue
                if q.random() < .03: continue
                p = loc(u, sg * d / 2, 0); B.append((p[0], y, p[2], w / n_ * .96, pf(u) - q.uniform(0, .05), .08, a, 0))
            for i in range(int(d / .28)):
                if q.random() < .03: continue
                v = ((i + .5) / int(d / .28) - .5) * d; p = loc(sg * w / 2, v, 0); B.append((p[0], y, p[2], .08, h, d / int(d / .28) * .96, a, 0))
        caixas("celeiro%d" % seed, B, mad, seed, .004, 0); caixas("dentro%d" % seed, [(x, y, z, w * .96, h * .98, d * .96, a, 0)], esc); P, Q = [], []; us = np.r_[np.linspace(-w / 2 - .4, -w * .30, 5), np.linspace(-w * .30, 0, 5)[1:]]; us = np.r_[us, -us[::-1][1:]]; nv = 26
        for i in range(nv + 1): P += [loc(u, (i / nv - .5) * (d + 1.), pf(np.clip(u, -w / 2, w / 2)) - (.3 if abs(u) > w / 2 else 0) + .10 + .05 * math.sin(i * .9 + u) - .35 * math.exp(-((i - 15) / 4) ** 2) * (abs(u) < w * .3)) for u in us]
        m_ = len(us); Q = [(i * m_ + j, i * m_ + j + 1, (i + 1) * m_ + j + 1, (i + 1) * m_ + j) for i in range(nv) for j in range(m_ - 1)]; o = obj("cob%d" % seed, np.array(P), Q); o.data.materials.append(cinza); o.modifiers.new("e", "SOLIDIFY").thickness = .14
        caixas("travas%d" % seed, [(*loc(0, d / 2 + .04, 3.55), w * .40, .22, .12, a, 0), (*loc(-w * .18, d / 2 + .04, 0), .22, 3.6, .12, a, 0), (*loc(w * .18, d / 2 + .04, 0), .22, 3.6, .12, a, 0), (*loc(0, d / 2 + .02, h + w * .22), 1.3, 1.5, .10, a, 0)], cinza, 3, 0, .01)

    if far:
        hill = lambda X, Z, n=None: np.maximum(0, (-Z - 30) * .030) * (1 + .5 * np.sin(X * .018 + .9) + .2 * np.sin(X * .05)) - .2; hy = lambda x, z: float(hill(np.array(float(x)), np.array(float(z))))
        terrain("roca", -330, 330, -22, -300, lambda X, Z, n: hill(X, Z) + .08 * noise(n, ((1.5, 1.),), 3), 420, 220, plain("roca", (.12, .088, .048), var=.4, sc_=.4, k=kh)); pes = [milho("pe%d" % i, 2.15 + .09 * i, 10 + i, 9) for i in range(6)]; sede = ((-15.5, -70, 15), (34, -104, 15))
        for i, p_ in enumerate(pes):  # em fileiras
            n_ = 9500; Zz = -(22 + 170 * g.random(n_) ** 1.55); Zz = np.round(Zz / .8) * .8 + g.normal(0, .09, n_); X = g.uniform(-1.25, 1.25, n_) * (8.6 - Zz); on = np.ones(n_, bool)
            for cx, cz, r_ in sede: on &= (np.hypot(X - cx, Zz - cz) > r_ * .8) & ~((np.abs(X - cx * (Zz - 8.6) / (cz - 8.6)) < 1.2 + r_ * .16) & (Zz > cz) & (Zz < cz + 20))
            X, Zz = X[on], Zz[on]; semeia(p_, len(X), X, Zz, hill(X, Zz))
        celeiro(-15.5, -72, hy(-15.5, -72) - .3, 11.5, 15., 5.4, .42, 3); celeiro(-28.5, -80, hy(-28, -80) - .3, 7.5, 9., 3.6, .42, 4)
        # moinho de torre, com as velas de ripa
        mx_, mz = 34., -104.; my = hy(mx_, mz) - .4; cal = tinta(skin("caiado", "plastered_stone_wall", 3., kh, (.06, .065, .04), low=.8, val=.78), (1., .92, .80)); P = [(mx_ + (3.4 - 1.15 * t) * math.cos(b_), my + 11. * t, mz + (3.4 - 1.15 * t) * math.sin(b_)) for t in np.linspace(0, 1, 30) for b_ in np.linspace(0, 6.2832, 48, endpoint=False)]; o = obj("torre", np.array(P), [(i * 48 + j, (i + 1) * 48 + j, (i + 1) * 48 + (j + 1) % 48, i * 48 + (j + 1) % 48) for i in range(29) for j in range(48)]); o.data.materials.append(cal)
        P = [(mx_ + 2.55 * math.cos(b_) * math.sqrt(1 - t * t), my + 11. + 2.5 * t, mz + 2.55 * math.sin(b_) * math.sqrt(1 - t * t)) for t in np.linspace(0, 1, 14) for b_ in np.linspace(0, 6.2832, 48, endpoint=False)]; o = obj("capelo", np.array(P), [(i * 48 + j, (i + 1) * 48 + j, (i + 1) * 48 + (j + 1) % 48, i * 48 + (j + 1) % 48) for i in range(13) for j in range(48)]); o.data.materials.append(cinza); B = ([], []); e_ = np.array([-.28, 0, .96]); e_ /= np.linalg.norm(e_); ld = np.cross([0, 1., 0], e_); hub = np.array([mx_, my + 12., mz]) + e_ * 3.1; pau(B, hub - e_ * 2, hub + e_ * .4, .22)
        for i in range(4):
            a = .42 + i * 1.5708; d = ld * math.cos(a) + np.array([0, 1., 0]) * math.sin(a); n_ = np.cross(e_, d); pau(B, hub, hub + d * 7.4, .13, .07)
            for t in np.linspace(1.5, 7.2, 17): pau(B, hub + d * t, hub + d * t + n_ * 1.5, .035)
            for w in (.5, 1., 1.5): pau(B, hub + d * 1.5 + n_ * w, hub + d * 7.2 + n_ * w, .03)
        junta("velas", B, mad); caixas("vaos", [(mx_ - 1.0, my, mz + 3.25, 1.1, 2.1, .5, 0, 0), (mx_ - .6, my + 5.4, mz + 2.85, .7, 1., .4, 0, 0), (mx_ + 1.2, my + 8., mz + 2.35, .6, .8, .4, 0, 0)], esc)
        ol = model("tree_small_02", ((.026, .030, .012), (.19, .165, .060)), kh); gr = model("island_tree_02", ((.022, .028, .010), (.15, .145, .045)), kh)
        for i in range(70):
            z = -g.uniform(110, 210) if i < 56 else -g.uniform(62, 90); x = g.uniform(-1.2, 1.2) * (8.6 - z); u = x / (8.6 - z)
            if -.32 < u < -.05 and z > -130 or abs(u - .30) < .07 or abs(u + .55) < .05: continue
            put(gr if g.random() < .6 else ol, x, z, g.uniform(1.3, 2.3), i, hy(x, z) - .2)
        hide(ol); hide(gr)
        for zz, hh, sd in ((-900, 92, 3), (-520, 34, 8)):
            def fn(X, Z, n, zz=zz, hh=hh, sd=sd): r = noise(n, ((60, 1.), (20, .3)), sd); t = np.clip((zz * .78 - Z) / (-zz * .2), 0, 1); return hh * np.clip(.5 + .35 * r, .08, 1.1) * np.sin(t * math.pi / 2) - 4
            terrain("serra%d" % sd, zz * 1.7, -zz * 1.7, zz * .78, zz * 1.05, fn, 460, 150, plain("serra%d" % sd, (.085, .088, .055), var=.4, sc_=.03, k=kh * .45))
    else:
        pes = [milho("pe%d" % i, 2.25 + .10 * i, 40 + i, 18) for i in range(5)]
        for i, p_ in enumerate(pes):
            n_ = 250; X = np.where(g.random(n_) < .5, g.uniform(-22, -7.4, n_), g.uniform(7.8, 22, n_)); Zz = g.uniform(-13.6, -10.2, n_); Zz = np.round(Zz / .7) * .7 + g.normal(0, .08, n_); on = (np.abs(X + 9.6) > 1.3) | (Zz < -11.6); X, Zz = X[on], Zz[on]; semeia(p_, len(X), X, Zz, X * 0 - .15)
        # espantalho: cruz de pau, casaco velho que pende, chapeu de palha
        ex, ez = -9.6, -10.6; B = ([], []); pau(B, (ex, -.3, ez), (ex + .05, 2.95, ez), .055); pau(B, (ex - 1.05, 2.18, ez), (ex + 1.10, 2.28, ez + .05), .045); junta("cruz", B, mad); pan = plain("casaco", (.060, .052, .042), var=.5, sc_=4, k=kh); pal = plain("palha", (.30, .225, .105), var=.45, sc_=12, k=kh); r = np.random.default_rng(3)
        def pano(nome, c0, c1, prof, n_=40, m_=48, am=.06, mat=pan):
            c0, c1 = np.array(c0, float), np.array(c1, float); d = c1 - c0; d /= np.linalg.norm(d); u = np.cross(d, [0, 0, 1.]); u /= np.linalg.norm(u); w = np.cross(d, u); P = []; ru = gf(r.normal(size=(n_, m_)), (6, 1.6), mode=("nearest", "wrap")); ru /= ru.std(); bar = gf(r.normal(size=m_), 1.2, mode="wrap") * .12
            for i, t in enumerate(np.linspace(0, 1, n_)):
                a_, b_ = np.interp(t, [p[0] for p in prof], [p[1] for p in prof]), np.interp(t, [p[0] for p in prof], [p[2] for p in prof])
                for j in range(m_): q = 6.2832 * j / m_; k_ = 1 + am * ru[i, j] * (1 + 2 * t); P.append(c0 + (c1 - c0) * (t + bar[j] * (t > .97)) + u * math.cos(q) * a_ * k_ + w * math.sin(q) * b_ * k_)
            o = obj(nome, np.array(P), [(i * m_ + j, (i + 1) * m_ + j, (i + 1) * m_ + (j + 1) % m_, i * m_ + (j + 1) % m_) for i in range(n_ - 1) for j in range(m_)]); o.data.materials.append(mat); o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons)); return o
        pano("corpo", (ex + .03, 2.42, ez), (ex + .03, .85, ez), ((0, .10, .09), (.08, .25, .14), (.45, .24, .15), (.55, .25, .16), (1, .40, .26)))
        for sg in (-1, 1): pano("manga", (ex + sg * .16, 2.30, ez), (ex + sg * 1.02, 2.10, ez), ((0, .13, .12), (.5, .10, .10), (1, .15, .14)), 26, 32); [pau(B2, (ex + sg * 1.0, 2.14, ez), (ex + sg * (1.0 + r.uniform(.15, .34)), 2.14 + r.uniform(-.22, .08), ez + r.uniform(-.1, .1)), .006) for B2 in [([], [])] for _ in range(26) for __ in [0] if not (_ == 25 and junta("fiapo", B2, pal) is None)]
        pano("cabeca", (ex + .05, 2.86, ez), (ex + .05, 2.46, ez), ((0, .05, .05), (.25, .145, .14), (.6, .15, .15), (.9, .08, .08), (1, .10, .10)), 24, 32, .05, plain("saco", (.27, .21, .135), var=.3, sc_=9, k=kh)); pano("copa", (ex + .06, 3.06, ez), (ex + .05, 2.80, ez), ((0, .02, .02), (.1, .12, .11), (1, .16, .15)), 20, 32, .04, pal); pano("aba", (ex + .05, 2.83, ez), (ex + .03, 2.74, ez), ((0, .15, .14), (1, .40, .36)), 16, 48, .05, pal)
        ce = []; B = []  # cerca velha
        for x in np.r_[np.arange(-21, -5.6, 2.3), np.arange(6.4, 21, 2.3)]: B.append((x, -.3, -9.95 + g.normal(0, .05), .15, 1.45 + g.uniform(-.15, .15), .13, g.normal(0, .1), .05))
        for x in np.r_[np.arange(-19.85, -6.5, 2.3), np.arange(7.55, 20, 2.3)]:
            for y in (.35, .82):
                if g.random() < .85: B.append((x, y + g.normal(0, .03), -9.86, 2.4, .13, .045, 0, 0))
        o = caixas("cerca", B, cinza, 5, .02, .01); abob = tinta(plain("abobora", (.20, .098, .036), .75, .4, 4, kh), (1, 1, 1))
        for x, z, s_ in ((6.9, -9.6, .24), (7.5, -9.5, .18), (-6.3, -9.6, .22), (9.9, -9.55, .27), (-12.9, -9.5, .25)):  # aboboras no pe' da cerca
            P = [(x + s_ * 1.15 * math.cos(p) * math.cos(t) * (1 + .07 * abs(math.sin(t * 5))), s_ * .8 * (math.sin(p) + .9) , z + s_ * 1.15 * math.cos(p) * math.sin(t) * (1 + .07 * abs(math.sin(t * 5)))) for p in np.linspace(-1.5, 1.5, 24) for t in np.linspace(0, 6.2832, 60, endpoint=False)]; o = obj("abobora", np.array(P), [(i * 60 + j, (i + 1) * 60 + j, (i + 1) * 60 + (j + 1) % 60, i * 60 + (j + 1) % 60) for i in range(23) for j in range(60)]); o.data.materials.append(abob); o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons)); B = ([], []); pau(B, (x, s_ * 1.48, z), (x + .03, s_ * 1.48 + .09, z + .02), .022, .015); junta("cabo", B, mad)
sc.render.film_transparent = True
