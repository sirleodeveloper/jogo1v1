"""Os cinco cenarios. Cada funcao monta a cena no Blender e grava as camadas:
fundo (ceu e serras), meio (construcoes e arvores), campo (atras dos lutadores), chao (onde pisam),
frente (cobre os pes) e perto (desfocado, encostado na camera)."""
import math
import numpy as np
from scipy import ndimage as ndi


def _k(z):
    """o relevo so comeca depois da area de luta"""
    t = min(1.0, max(0.0, (-z - 2.2) / 7.0)); return t * t * (3 - 2 * t) * (1 + max(0, -z - 9) * .035)


def _go(B, S, out, w, h, spp, only, name, sky, L):
    """L: nome -> dict(fog=(cor,d0,d1,k), blur, paint={}, scale, fade)"""
    if only is None or "fundo" in only:
        B.save(out, name + "_fundo", sky(w // 2, h // 2), q=92)
    for n, o in L.items():
        if only is not None and n not in only:
            continue
        k = o.get("scale", 1.0)
        ww, hh = int(w * k), int(h * k)
        rgb, a, z = S.render(n, ww, hh, spp)
        if "tint" in o:
            rgb = o["tint"](rgb, a, z)
        if "fog" in o:
            c, d0, d1, f = o["fog"]
            rgb = B.fog(rgb, z, c, d0, d1, f)
        if o.get("blur"):
            b = o["blur"] * ww / 3072
            pa = ndi.gaussian_filter(a, b)
            rgb = ndi.gaussian_filter(rgb * a[..., None], (b, b, 0)) / np.maximum(pa, 1e-4)[..., None]
            a = pa
        x = B.paint(rgb, a, **o.get("paint", {}))
        if "fade" in o:  # some na borda do fundo do chao: z do jogo entre f0 e f1
            X, Y = B.ray(ww, hh)
            zz = B.CAM[2] - B.CAM[1] / np.maximum(-Y, 1e-3)
            f0, f1 = o["fade"]
            a = a * np.clip((zz - f0) / (f1 - f0), 0, 1)
        B.save(out, f"{name}_{n}", x, a, q=o.get("q", 86))


def lirios(B, out, w, h, spp, only):
    """Por do sol: lirios-aranha vermelhos, lago, pagode e serras na nevoa."""
    S = B.Scene(); m = B.mat
    stem = m("haste", "2f3a22", "46502c", .3, z=("14120e", .3)); red = m("lirio", "a01a1a", "d23428", .5)
    dark = m("lirio2", "701217", "9c2020", .45)
    gr = m("capim", "2c2f1c", "4a4526", .35, z=("120f0c", .25))
    earth = m("terra", "3a2a20", "2e211a", noise=.45, scale=1.3, bump=.7)
    wood = m("madeira", "231a18", noise=.3); roof = m("telha", "1f1c20", noise=.3); wall = m("parede", "4a3a30", noise=.2)
    bark = m("tronco", "241a16"); leaf = m("folha", "7a2a1c", "a8502a", .45); leafd = m("folha2", "332a1e", "55381f", .4)
    S.h = lambda x, z: _k(z) * (.55 * math.sin(x * .16 + 1.1) + .30 * math.sin(x * .37 - z * .2) - .1)
    li = [B.lily(i, [stem, red], .60) for i in range(5)] + [B.lily(9 + i, [stem, dark], .52) for i in range(3)]
    g = [B.grass(46, .46, .24, .9, .006, [gr], (.35, 0), seed=i) for i in range(4)]
    low = [B.grass(26, .16, .20, .9, .005, [gr], (.3, 0), seed=20 + i) for i in range(3)]
    S.world("a8887a", "e09a70", 1.25); S.sun((.10, -.24, .96), "ffa868", 5.0, .06); S.sun((-.5, -.8, -.3), "a08c90", .9, .6)
    # meio
    S.plane("meio", earth, -13, -26, disp=.05)
    p = B.pagoda([wood, wall, roof], 5.2, 2, 2.4); S.put("meio", p, 9.6, -.5, -27, 1.15, .45)
    p1 = B.pagoda([wood, wall, roof], 3.6, 1, 2.2); S.put("meio", p1, 2.6, -.6, -34, 1.1, -.3)
    for i, (x, z, k) in enumerate([(-15, -20, 1.2), (-20, -26, 1.35), (-25, -23, 1.1), (21, -24, 1.2), (26, -30, 1.4), (19.5, -38, 1.2), (-30, -33, 1.5), (32, -26, 1.3)]):
        S.put("meio", B.tree(40 + i, [bark, leaf if i % 3 else leafd], 6.2, 9000, leaf=.20), x, -.2, z, k, i)
    S.scatter("meio", li, 900, -24, -13.5, (1.0, 1.4)); S.scatter("meio", g, 900, -26, -13, (1.2, 1.8))
    # campo
    S.plane("campo", earth, -.8, -15, disp=.03, res=.5)
    S.scatter("campo", li, 5200, -14, -1.75, (.8, 1.45), lambda x, z: .25 + .75 * math.sin(x * .7 + z * .9) ** 2)
    S.scatter("campo", g, 2600, -14, -1.7, (.8, 1.4))
    S.scatter("campo", li, 520, -2.7, -1.35, (.28, .75)); S.scatter("campo", g, 700, -2.6, -1.3, (.4, .9))
    # chao pisado
    S.plane("chao", earth, 5, -2.6, disp=.018, res=.18)
    S.scatter("chao", low, 900, -2.2, 4.4, (.5, 1.2), lambda x, z: .12 + .88 * min(1, abs(z + .1) / 1.5) ** 2)
    S.scatter("chao", li, 90, 2.4, 4.6, (.5, .8))
    # frente
    S.scatter("frente", low, 330, .85, 1.5, (.9, 1.6)); S.scatter("frente", li, 46, .95, 1.5, (.45, .66))
    S.scatter("perto", li, 120, 2.9, 3.7, (.8, 1.1), lambda x, z: .10 + .9 * (math.sin(x * .8 + 1) > .1), y=-.22); S.scatter("perto", g, 120, 2.9, 3.8, (.8, 1.1), y=-.1)

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "3a2620"), (-.03, "8a5640"), (.03, "c47a52"), (.12, "bf7350"), (.22, "96584a"), (.34, "5c3d42")], ("6d4440", .6, 5, 26, .1), 4, (-.17, .115, .098, "f4b468", "7a3418", .8))
        im = B.ridges(im, [(.055, .085, "8d5a48", "c07a55", 5, None, 11), (.022, .085, "6d4840", "a86a4c", 6, (180, .0016, .006, 0), 23), (-.008, .060, "493432", "8a5842", 7, (420, .0016, .013, 0), 31)], 1)
        X, Y = B.ray(w, h)  # lago com o reflexo do sol
        k = np.clip((-.022 - Y) / .008, 0, 1) * np.clip((Y + .10) / .02, 0, 1)
        n = B.fbm(h, w, w / 8, h / 150, 5, 4)
        c = B.lin("8a5a48") * (1 + .12 * n[..., None]) + B.lin("f0a060") * (np.exp(-((X + .20) / .05) ** 2) * np.clip(n * .8 + .45, 0, 1.3))[..., None] * .9
        im = im * (1 - k[..., None]) + c * k[..., None]
        return B.paint(im, r=2, grain=.05)
    P = dict(r=1, sat=.95, con=1.0)
    _go(B, S, out, w, h, spp, only, "lirios", sky, {
        "meio": dict(fog=("9a614a", 14, 66, .92), paint=dict(P, gain=.85)),
        "campo": dict(fog=("8f5542", 8, 30, .75), paint=dict(P, gain=.95)),
        "chao": dict(fog=("8f5542", 9, 18, .6), paint=dict(P, gain=.9), fade=(-2.3, -1.5)),
        "frente": dict(paint=dict(P, gain=.62)),
        "perto": dict(blur=9, scale=.5, paint=dict(P, r=0, gain=.30))})


def colina(B, out, w, h, spp, only):
    """Encosta de capim alto ao vento, vales azuis sumindo na nevoa."""
    S = B.Scene(); m = B.mat
    g1 = m("capim", "3f5a24", "6c8434", .5, z=("131c0e", .55)); g2 = m("capim2", "2c4420", "4c6a2c", .45, z=("0f170c", .5)); dry = m("seco", "7a7a44", "8f8a52", .5, z=("1c2010", .5))
    earth = m("terra", "2a2c1c", "343020", noise=.4, scale=1.4, bump=.6); bush = m("moita", "24381e", "3c5628", .4); bark = m("tronco", "221e18"); rock = m("pedra", "4c5450", "3a4240", noise=.35, scale=2, bump=.5)
    W = (.95, .0)
    S.h = lambda x, z: _k(z) * (.075 * x + .55 * math.sin(x * .21 + .6) - .55 + .25 * math.sin(x * .5 + z * .3))
    g = [B.grass(62, .95, .30, 1.0, .0062, [g1], W, 7, i) for i in range(5)] + [B.grass(50, .85, .30, 1.05, .006, [g2], W, 7, 10 + i) for i in range(3)] + [B.grass(24, 1.05, .26, .95, .005, [dry], W, 7, 30)]
    low = [B.grass(34, .22, .22, 1.0, .0052, [g1 if i % 2 else g2], (.8, 0), seed=40 + i) for i in range(4)]
    S.world("b8ccd0", "a8c0ba", 1.5); S.sun((-.55, -.60, .58), "eef2dc", 3.6, .2)
    S.plane("meio", earth, -12, -16)
    for i in range(26):
        x = B.rng.uniform(-40, 40); S.put("meio", B.tree(60 + i % 5, [bark, bush], 3.0, 7000, leaf=.16, thick=.03), x, -2.0 - B.rng.uniform(0, 1.4), B.rng.uniform(-34, -20), B.rng.uniform(.8, 1.4), i)
    S.scatter("meio", g, 1500, -19, -13, (1.2, 1.8), rot=False, y=-.7)
    S.plane("campo", earth, -.8, -13.5, disp=.05, res=.5)
    S.scatter("campo", g, 7600, -13, -1.75, (.75, 1.3), rot=False)
    S.scatter("campo", g, 1500, -2.7, -1.3, (.25, .75), rot=False)
    for x, z, k in ((-6.5, -6, 1.7), (5.4, -8.5, 2.3), (9, -5, 1.2)):
        S.put("campo", B.stone_slab("pedra", int(k * 10), [rock]), x, .1, z, k, k)
    S.plane("chao", earth, 5, -2.6, disp=.018, res=.18)
    S.scatter("chao", low, 3600, -2.2, 4.5, (.55, 1.2), lambda x, z: .30 + .7 * min(1, abs(z) / 1.6), rot=False)
    S.scatter("frente", low, 700, .80, 1.45, (.9, 1.7), rot=False)
    S.scatter("perto", g, 190, 2.9, 3.8, (.6, .85), lambda x, z: .15 + .85 * (math.sin(x * .7) > -.1), rot=False, y=-.16)

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "2c4444"), (-.02, "7fa0a0"), (.05, "b4c6be"), (.14, "bfcbc2"), (.34, "8fa6a6")], ("d8ded2", .45, 4, 20, .15), 8)
        im = B.ridges(im, [(.105, .040, "96aeac", "aabfba", 4, None, 3), (.070, .060, "7b9a9b", "9ab3af", 5, None, 14), (.030, .070, "5d8285", "86a5a3", 5, (300, .0014, .004, 0), 25), (-.020, .075, "446a6b", "759793", 5, (500, .0014, .006, 0), 36), (-.085, .080, "2f5150", "5f8481", 6, (620, .0016, .010, 0), 47)], 1)
        return B.paint(im, r=2, grain=.05)
    P = dict(r=1, sat=.90, con=1.0)
    _go(B, S, out, w, h, spp, only, "colina", sky, {
        "meio": dict(fog=("6f918c", 14, 58, .85), paint=dict(P, gain=.8)),
        "campo": dict(fog=("6d8d80", 8, 34, .7), paint=dict(P, gain=.85)),
        "chao": dict(fog=("6d8d80", 9, 18, .6), paint=dict(P, gain=.8), fade=(-2.3, -1.5)),
        "frente": dict(paint=dict(P, gain=.62)),
        "perto": dict(blur=9, scale=.5, paint=dict(P, r=0, gain=.30))})


def torii(B, out, w, h, spp, only):
    """Agua parada, um torii sozinho, ceu frio."""
    S = B.Scene(); m = B.mat
    wood = m("madeira", "191616", noise=.35, scale=4); rock = m("pedra", "33383a", "24282a", noise=.4, scale=2.4, bump=.6)
    reed = m("junco", "3a3d30", "55543e", .3, z=("16191a", .4)); sand = m("areia", "34393a", "2c3132", noise=.35, scale=1.1, bump=.5)
    r = [B.grass(16, .95, .22, .35, .0055, [reed], (.18, 0), 7, i) for i in range(3)]
    S.world("aeb8c0", "8c9498", 1.0); S.sun((.12, -.35, .92), "e8dccf", 1.1, .3)
    t = B.torii([wood], 5.4, 5.6); S.put("meio", t, -.9, -.12, -15.5)
    for i, (x, z, k) in enumerate([(-11, -12, 1.3), (-12.4, -13, .8), (10.5, -17, 1.8), (12.6, -16, 1.0), (15, -24, 2.4)]):
        S.put("meio", B.stone_slab("pedra", i, [rock]), x, 0, z, k, i)
    L = B.stone_slab("lanterna", 1, [rock]); S.put("campo", L, -6.4, -.35, -5.6, 1.05); S.put("campo", L, 6.8, -.45, -7.2, 1.05, .3)
    S.scatter("campo", r, 200, -7.5, -2.2, (.7, 1.25), lambda x, z: 1. if abs(x) > 4.6 and math.sin(x * 1.7 + z) > .25 else .02)
    for i in range(22):
        x = B.rng.uniform(-13, 13); S.put("campo", B.stone_slab("pedra", 20 + i, [rock]), x, -.05, B.rng.uniform(-7, -2.4), B.rng.uniform(.15, .55), i)
    for i in range(80):
        S.put("chao", B.stone_slab("pedra", 50 + i % 12, [rock]), B.rng.uniform(-11, 11), -.03, B.rng.choice([B.rng.uniform(-2.3, -1.2), B.rng.uniform(1.4, 4.4)]), B.rng.uniform(.05, .22), i)
    S.scatter("perto", r, 34, 2.9, 3.6, (.6, .85), lambda x, z: 1. if abs(x) > 3 and math.sin(x * .9 + 2) > .45 else 0, y=-.2)

    def water(w, h, near):
        X, Y = B.ray(w, h)
        d = B.CAM[1] / np.maximum(-Y, .004); wx = X * d
        zz = B.CAM[2] - d
        c0 = B.lin("8d989c"); c1 = B.lin("39444a"); c2 = B.lin("171d21")
        t = np.clip(-Y / .33, 0, 1)[..., None]
        im = np.where(t < .35, c0 + (c1 - c0) * (t / .35) ** .7, c1 + (c2 - c1) * ((t - .35) / .65))
        n = B.fbm(h, w, w / 5, h / 60, 3, 5); im = im * (1 + .10 * n[..., None] * np.clip(1.4 - t, 0, 1))
        # reflexo do torii, tremido
        s = np.exp(-((np.abs(X + .9 / 24.1 + n * .0025) - 2.62 / 24.1) / .0052) ** 2) * np.clip((-Y - .066) / .004, 0, 1) * np.clip(1.15 + Y / .21, 0, 1)
        im = im * (1 - .62 * s[..., None])
        return im, wx, zz

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "39444a"), (-.004, "a3a9a8"), (.05, "b9b6b1"), (.13, "a9b1b8"), (.34, "79858f")], ("5f6a73", .75, 4.5, 24, .15), 21)
        im = B.ridges(im, [(-.002, .038, "7e898e", "939c9e", 4, None, 5), (-.012, .028, "59656b", "77838a", 5, (300, .0012, .003, 0), 9)], 1)
        wt, _, _ = water(w, h, False); X, Y = B.ray(w, h); k = np.clip((-.004 - Y) / .003, 0, 1)[..., None]
        return B.paint(im * (1 - k) + wt * k, r=2, grain=.04)
    if only is None or "chao" in only:
        rgb, a, z = S.render("chao", w, h, spp)
        wt, wx, zz = water(w, h, True)
        n = B.fbm(h, w, w / 9, h / 120, 13, 5)
        wt = wt * (1 + .16 * np.clip(n, -1, 2)[..., None])
        rgb = wt * (1 - a[..., None]) + rgb * a[..., None] * .8
        B.save(out, "torii_chao", B.paint(rgb, r=2, sat=.85, grain=.05), np.clip((zz + 3.4) / 1.6, 0, 1), q=88)
    P = dict(r=1, sat=.8, con=1.0)
    _go(B, S, out, w, h, spp, only, "torii", sky, {
        "meio": dict(fog=("949c9e", 12, 90, .8), paint=dict(P, gain=.8)),
        "campo": dict(fog=("7f898c", 7, 50, .6), paint=dict(P, gain=.75)),
        "perto": dict(blur=8, scale=.5, paint=dict(P, r=0, gain=.25))})


def capim(B, out, w, h, spp, only):
    """Capim branco e lirios vermelhos sob ceu de cinza."""
    S = B.Scene(); m = B.mat
    st = m("haste", "5c605e", "7a7d78", .35, z=("191b1e", .4)); pl = m("pluma", "b4b9ba", "d2d4d0", .55); stem = m("haste2", "262c26", "38402f", .3, z=("101214", .3)); red = m("lirio", "8c1418", "b8201f", .5)
    gr = m("capim", "565a58", "7d807a", .4, z=("17191c", .2)); earth = m("terra", "2c2c2e", "242426", noise=.4, scale=1.5, bump=.6); rock = m("pedra", "3a3d42", "2b2e33", noise=.4, scale=2, bump=.5); bark = m("tronco", "1c1b1e")
    S.h = lambda x, z: _k(z) * (-.105 * x + .45 * math.sin(x * .25 + 2) - .1 + .2 * math.sin(x * .6 + z * .3))
    pa = [B.pampas(i, [st, pl], 1.02, .50) for i in range(6)]
    li = [B.lily(i, [stem, red], .60) for i in range(4)]
    low = [B.grass(30, .20, .22, 1.0, .005, [gr], (.7, 0), seed=i) for i in range(4)]
    S.world("c0c8d0", "b0b8c0", 1.7); S.sun((-.35, -.45, .82), "e8eef4", 3.2, .3)
    S.plane("meio", earth, -12, -34, disp=.05)
    S.scatter("meio", pa, 2400, -32, -12.5, (1.0, 1.5), rot=False)
    for i, (x, z, k) in enumerate([(-13, -21, 1.0), (17, -27, 1.25), (24, -24, .9)]):
        S.put("meio", B.tree(80 + i, [bark], 6.5, 0, spread=.66, thick=.04), x, -.2, z, k, i)
    for i, (x, z, k) in enumerate([(8.5, -17, 3.4), (11.5, -18, 2.2), (-22, -26, 3.5)]):
        S.put("meio", B.stone_slab("pedra", i, [rock]), x, .1, z, k, i)
    S.plane("campo", earth, -.8, -13.5, disp=.04, res=.5)
    S.scatter("campo", pa, 3400, -13, -1.8, (.75, 1.2), lambda x, z: .35 + .65 * (math.sin(x * .55 + z * .4) > -.55), rot=False)
    S.scatter("campo", li, 1700, -11, -1.75, (.8, 1.2), lambda x, z: 1. if math.sin(x * .55 + z * .4) < .15 else .1)
    S.scatter("campo", li, 300, -2.7, -1.35, (.3, .8)); S.scatter("campo", pa, 420, -2.7, -1.35, (.25, .6), rot=False)
    S.plane("chao", earth, 5, -2.6, disp=.018, res=.18)
    S.scatter("chao", low, 2200, -2.2, 4.5, (.5, 1.2), lambda x, z: .15 + .85 * min(1, abs(z) / 1.6) ** 1.5, rot=False)
    S.scatter("frente", low, 480, .85, 1.5, (.9, 1.6), rot=False); S.scatter("frente", li, 40, .95, 1.5, (.4, .6))
    S.scatter("perto", pa, 40, 2.9, 3.7, (.50, .66), lambda x, z: 1. if math.sin(x * .8 + .5) > .1 else .05, rot=False, y=-.1); S.scatter("perto", li, 80, 2.9, 3.6, (.75, 1.0), lambda x, z: 1. if math.sin(x * .8 + .5) < .2 else 0, y=-.2)

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "5a6066"), (-.02, "a4aab0"), (.06, "b0b6bc"), (.16, "969da6"), (.34, "666e79")], ("4e5661", .75, 3.5, 13, -.1), 33)
        im = B.ridges(im, [(.030, .050, "8d949c", "a3a9af", 4, None, 6), (-.004, .050, "737b84", "969da4", 5, (260, .0012, .006, 0), 17)], 1)
        return B.paint(im, r=2, sat=.9, grain=.05)
    P = dict(r=1, sat=.88, con=1.0)
    _go(B, S, out, w, h, spp, only, "capim", sky, {
        "meio": dict(fog=("9aa1a8", 14, 60, .9), paint=dict(P, gain=.72)),
        "campo": dict(fog=("8c939a", 8, 36, .7), paint=dict(P, gain=.70)),
        "chao": dict(fog=("8c939a", 9, 18, .6), paint=dict(P, gain=.72), fade=(-2.3, -1.5)),
        "frente": dict(paint=dict(P, gain=.55)),
        "perto": dict(blur=9, scale=.5, paint=dict(P, r=0, gain=.26))})


def ruinas(B, out, w, h, spp, only):
    """Cemiterio dentro de uma abadia caida: nevoa verde-fria e brasas."""
    S = B.Scene(); m = B.mat
    st = m("pedra", "4e5654", "3a4242", noise=.45, scale=2.2, bump=.7, vary=.3); sd = m("pedra2", "3a403f", "2a3030", noise=.45, scale=2.5, bump=.7)
    bark = m("tronco", "17191a", noise=.3); gr = m("capim", "6e4a22", "9a6a2c", .5, z=("15120e", .3)); gg = m("capim2", "303828", "485038", .4, z=("0f1210", .3)); iron = m("ferro", "141414")
    flag = m("laje", "3e4644", "2c3332", noise=.4, scale=1.8, bump=.6); earth = m("terra", "26261f", "1e1f1a", noise=.45, scale=1.4, bump=.6); fire = m("fogo", "ff9a40", emit=14)
    g = [B.grass(44, .52, .26, .9, .006, [gr], (.3, 0), seed=i) for i in range(4)] + [B.grass(40, .46, .26, .9, .006, [gg], (.3, 0), seed=9 + i) for i in range(3)]
    low = [B.grass(26, .18, .20, .9, .005, [gr if i % 2 else gg], (.3, 0), seed=20 + i) for i in range(4)]
    S.h = lambda x, z: _k(z) * .16 * math.sin(x * .8 + z * .5)
    S.world("8fada6", "9ab8ae", 1.0); S.sun((.25, -.42, .87), "c8e4d8", 2.8, .2)
    # meio: parede com arcos e arvore morta
    S.plane("meio", earth, -11, -30, disp=.04)
    S.put("meio", B.arch_wall(3, [st], 9.5, 7.6, 3.6, 5.4), -8.2, 0, -14.5, 1., .10)
    S.put("meio", B.arch_wall(8, [st], 9.0, 6.6, 3.4, 5.0, ruin=.85), 9.4, 0, -15.5, 1., -.12)
    S.put("meio", B.arch_wall(5, [sd], 16, 8.4, 4.4, 6.2, ruin=.7), .5, 0, -25, 1.)
    S.put("meio", B.arch_wall(6, [sd], 12, 6.4, 3.6, 5.0, ruin=.9), -20.5, 0, -22, 1., .2); S.put("meio", B.arch_wall(7, [sd], 12, 6.0, 3.6, 5.0, ruin=.9), 22, 0, -23, 1., -.2)
    S.put("meio", B.tree(5, [bark], 9.5, 0, spread=.68, thick=.052, flat=.4), 1.9, -.2, -18.5, 1.05, 1.0)
    S.put("meio", B.tree(12, [bark], 8, 0, spread=.66, thick=.045), -15.6, -.2, -17, 1.1, 2.0); S.put("meio", B.tree(14, [bark], 8, 0, spread=.66, thick=.045), 16.5, -.2, -18, 1.1, 0)
    S.scatter("meio", g, 900, -24, -11.5, (1.0, 1.7))
    # campo: colunas, lapides, braseiros
    S.plane("campo", earth, -.8, -12.5, disp=.04, res=.5)
    c1 = B.column(1, [st], 5.4, False); c2 = B.column(2, [st], 3.0, True); c3 = B.column(3, [st], 1.7, True)
    S.put("campo", c1, -6.9, 0, -7.6); S.put("campo", c2, 6.6, 0, -7.0); S.put("campo", c3, 11.5, 0, -6.2); S.put("campo", c1, 14.8, 0, -9.0); S.put("campo", c2, -12.6, 0, -6.4)
    S.put("campo", B.stone_slab("obelisco", 1, [st]), 2.6, 0, -8.6, .92, .15)
    for i, (k, x, z, t) in enumerate([("lapide", -3.9, -5.6, .06), ("cruz", -2.1, -7.4, -.09), ("cruz", 4.7, -5.2, .10), ("lapide", .6, -5.4, -.07), ("lapide", -9.4, -5.0, .10), ("cruz", -10.6, -7.6, .04), ("lapide", 8.9, -4.8, -.10), ("cruz", 10.2, -8.2, -.05), ("lapide", -5.2, -9.4, 0.), ("cruz", 13, -5.4, .12), ("lapide", 6.0, -9.8, .05), ("cruz", -.6, -10, .05)]):
        S.put("campo", B.stone_slab(k, i, [st if i % 2 else sd]), x, -.05, z, 1.0, B.rng.uniform(-.3, .3), tilt=t)
    br = B.M(); br.lathe((0, 0, 0), [[.10, 0], [.05, .1], [.05, .8], [.30, .95], [.36, 1.08], [.30, 1.02], [0, .98]], 12, 0)
    for i in range(3):
        a = i * 2.09; br.tube([[.32 * math.cos(a), .32 * math.sin(a), 0], [.06 * math.cos(a), .06 * math.sin(a), .55], [.28 * math.cos(a), .28 * math.sin(a), 1.0]], [.018] * 3, 5, 0)
    bz = br.mesh("braseiro", [iron])
    for x, z in ((-4.75, -3.3), (5.35, -3.6)):
        S.put("campo", bz, x, 0, z, .95); S.lamp((x, 1.45, z), "ff8a38", 210, .16); S.lamp((x, 1.2, z + .55), "ff8a38", 30, .2)
    S.scatter("campo", g, 2500, -12, -1.8, (.6, 1.25), lambda x, z: .25 + .75 * (math.sin(x * .9 + z * .7) > -.1))
    S.scatter("campo", g, 420, -2.7, -1.35, (.3, .8), lambda x, z: .2 + .8 * (math.sin(x * .9 + z * .7) > -.1))
    S.plane("chao", earth, 5, -2.6, disp=.012, res=.18)
    for iz, z in enumerate(np.arange(-2.2, 4.6, .78)):
        x = -13 + (iz % 2) * .5
        while x < 13:
            ww = B.rng.uniform(.8, 1.35)
            if B.rng.uniform() < .84:
                q = B.M(); q.box((0, 0, 0), (ww * .965, .75, .10), 0, jag=.013); S.put("chao", q.mesh("laje", [flag]), x + ww / 2, B.rng.normal(-.03, .010), z, 1, B.rng.normal(0, .02), tilt=B.rng.normal(0, .008))
            x += ww
    S.scatter("chao", low, 620, -2.2, 4.5, (.4, 1.0), lambda x, z: .10 + .9 * min(1, abs(z) / 1.9) ** 2)
    S.scatter("frente", low, 260, .9, 1.5, (.8, 1.5), lambda x, z: 1. if math.sin(x * 1.1) > -.1 else .15)
    for i, x in enumerate((-7.4, -3.6, 4.1, 8.0)):
        S.put("perto", B.stone_slab("cruz" if i % 2 else "lapide", 30 + i, [sd]), x, -.75, 3.1, .8, .2, tilt=.08)
    S.scatter("perto", g, 120, 2.9, 3.7, (.7, 1.0), y=-.12)

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "2a3432"), (-.03, "7c9890"), (.05, "8fa8a0"), (.15, "6a857f"), (.34, "36494a")], ("3d5252", .75, 5, 14, -.05), 55)
        im = B.ridges(im, [(.035, .07, "6b8781", "86a098", 6, (240, .0018, .05, 0), 4), (-.004, .07, "4e6a66", "7a958e", 7, (300, .0016, .06, 0), 18)], 1)
        return B.paint(im, r=2, sat=.9, grain=.06)
    P = dict(r=1, sat=.95, con=1.0)
    _go(B, S, out, w, h, spp, only, "ruinas", sky, {
        "meio": dict(fog=("708c85", 13, 46, .88), paint=dict(P, gain=.85)),
        "campo": dict(fog=("5e7a74", 9, 40, .6), paint=dict(P, gain=.95)),
        "chao": dict(fog=("5e7a74", 9, 18, .6), paint=dict(P, gain=.95), fade=(-2.3, -1.5)),
        "frente": dict(paint=dict(P, gain=.7)),
        "perto": dict(blur=8, scale=.5, paint=dict(P, r=0, gain=.22))})


SCENES = {"lirios": lirios, "colina": colina, "torii": torii, "capim": capim, "ruinas": ruinas}
