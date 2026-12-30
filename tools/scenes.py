"""Os cinco cenarios. Cada funcao monta a cena no Blender e grava as camadas:
fundo (ceu e serras), meio (construcoes e arvores), campo (atras dos lutadores), chao (onde pisam),
frente (cobre os pes) e perto (desfocado, encostado na camera)."""
import math
import numpy as np
from scipy import ndimage as ndi


def _k(z):
    """o relevo so comeca depois da area de luta"""
    t = min(1.0, max(0.0, (-z - 2.2) / 7.0)); return t * t * (3 - 2 * t) * (1 + max(0, -z - 9) * .035)


def _kd(z):
    """como _k, para lugares de chao fundo: plano ate -5,6"""
    t = min(1.0, max(0.0, (-z - 5.4) / 6.0)); return t * t * (3 - 2 * t) * (1 + max(0, -z - 11) * .035)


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
        im = B.sky(w, h, [(-.38, "331d1a"), (-.03, "84443a"), (.03, "a85444"), (.12, "944a42"), (.22, "743c3c"), (.34, "4a2c32")], ("6d4440", .6, 5, 26, .1), 4)
        im = B.disc(im, w, h, -.13, .125, .225, "d85a3e", "7a2c1c", .5, .12, 5, .35)
        im = B.ridges(im, [(.055, .085, "7c4238", "a85848", 5, None, 11), (.022, .085, "5c3430", "8c4a3e", 6, (180, .0016, .006, 0), 23), (-.008, .060, "3a2424", "6e3a34", 7, (420, .0016, .013, 0), 31)], 1)
        X, Y = B.ray(w, h)  # lago com o reflexo do sol
        k = np.clip((-.022 - Y) / .008, 0, 1) * np.clip((Y + .10) / .02, 0, 1)
        n = B.fbm(h, w, w / 8, h / 150, 5, 4)
        c = B.lin("70403a") * (1 + .12 * n[..., None]) + B.lin("d8603a") * (np.exp(-((X + .13) / .07) ** 2) * np.clip(n * .8 + .45, 0, 1.3))[..., None] * .9
        im = im * (1 - k[..., None]) + c * k[..., None]
        return B.paint(im, r=2, sat=.80, grain=.05)
    P = dict(r=1, sat=.95, con=1.0)
    _go(B, S, out, w, h, spp, only, "lirios", sky, {
        "meio": dict(fog=("7d463c", 14, 66, .88), paint=dict(P, gain=.85)),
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

    S.field("longe", m("serra", "4d6262", "3c5050", noise=.35, scale=.02, up=("b9c6c6", .60, 95.)), -520, 520, -860, -150, 1000, 460, lambda X, Z: np.maximum(np.maximum(_mount(B, 71, 210, 235, -80, -860, -330, .55, 0)(X, Z), _mount(B, 83, 130, 135, -62, -430, -190, -.4)(X, Z)), _mount(B, 95, 70, 58, -44, -250, -150, .3)(X, Z)))

    def sky(w, h):  # lua cheia, enorme, entre as serras
        im = B.sky(w, h, [(-.38, "343c36"), (-.02, "8f8369"), (.05, "94805f"), (.16, "7a6a54"), (.34, "4c4c44")], ("a8946f", .45, 3.0, 11, .05), 8)
        im = B.disc(im, w, h, -.335, .140, .190, "f2dcae", "b88c54", .40, .34, 9)
        im = _over(B, S, im, w, h, spp, ("8f9a8a", 110, 900, .72))
        return B.paint(im, r=2, sat=.9, grain=.045)
    P = dict(r=1, sat=.90, con=1.0)
    _go(B, S, out, w, h, spp, only, "colina", sky, {
        "meio": dict(fog=("6f918c", 14, 58, .85), paint=dict(P, gain=.8)),
        "campo": dict(fog=("6d8d80", 8, 34, .7), paint=dict(P, gain=.85)),
        "chao": dict(fog=("6d8d80", 9, 18, .6), paint=dict(P, gain=.8), fade=(-2.3, -1.5)),
        "frente": dict(paint=dict(P, gain=.62)),
        "perto": dict(blur=9, scale=.5, paint=dict(P, r=0, gain=.30))})


def torii(B, out, w, h, spp, only):
    """Agua parada, um torii sozinho, lua enorme."""
    S = B.Scene(); m = B.mat
    wood = m("madeira", "191616", noise=.35, scale=4); rock = m("pedra", "33383a", "24282a", noise=.4, scale=2.4, bump=.6)
    reed = m("junco", "3a3d30", "55543e", .3, z=("16191a", .4)); sand = m("areia", "34393a", "2c3132", noise=.35, scale=1.1, bump=.5)
    r = [B.grass(16, .95, .22, .35, .0055, [reed], (.18, 0), 7, i) for i in range(3)]
    S.world("5a7480", "48606a", .8); S.sun((-.05, -.35, .90), "cfe2e6", 3.0, .1)
    t = B.torii([wood], 5.4, 5.6); S.put("meio", t, -.9, -.12, -15.5)
    for i, (x, z, k) in enumerate([(-11, -12, 1.3), (-12.4, -13, .8), (10.5, -17, 1.8), (12.6, -16, 1.0), (15, -24, 2.4)]):
        S.put("meio", B.stone_slab("pedra", i, [rock]), x, 0, z, k, i)
    L = B.stone_slab("lanterna", 1, [rock]); S.put("campo", L, -6.4, -.35, -5.6, 1.05); S.put("campo", L, 6.8, -.45, -7.2, 1.05, .3)
    S.scatter("campo", r, 200, -7.5, -2.2, (.7, 1.25), lambda x, z: 1. if abs(x) > 4.6 and math.sin(x * 1.7 + z) > .25 else .02)
    for i in range(22):
        x = B.rng.uniform(-13, 13); S.put("campo", B.stone_slab("pedra", 20 + i, [rock]), x, -.05, B.rng.uniform(-7, -2.4), B.rng.uniform(.15, .55), i)
    S.scatter("perto", r, 34, 2.9, 3.6, (.6, .85), lambda x, z: 1. if abs(x) > 3 and math.sin(x * .9 + 2) > .45 else 0, y=-.2)

    S.field("longe", m("serra", "5a6470", "4c5662", noise=.3, scale=.02, up=("7f959c", .6, 40.)), -900, 900, -1050, -620, 1300, 420, lambda X, Z: _mount(B, 44, 170, 104, -84, -1050, -680, .75, -120)(X, Z))

    def sky(w, h):  # noite clara: a lua sai de dentro da agua, atras do portal
        im = B.sky(w, h, [(-.38, "0e222c"), (-.029, "4a6a72"), (.03, "3a5964"), (.12, "223c48"), (.22, "14262f"), (.34, "0c181f")], ("5f7f88", .35, 2.6, 15, .15), 21)
        im = B.stars(im, w, h, 520)
        im = B.disc(im, w, h, -.035, .055, .235, "c4d4d0", "5f8a92", .55, .50, 9)
        im = _over(B, S, im, w, h, spp, ("3f5c66", 300, 1000, .80))
        X, Y = B.ray(w, h)
        hz = np.exp(-((Y + .022) / .012) ** 2)[..., None] * .75; im = im * (1 - hz) + B.lin("56757c") * hz  # a linha onde agua e ceu se perdem
        return B.paint(im, r=1, sat=.85, grain=.04)
    P = dict(r=1, sat=.8, con=1.0)
    _go(B, S, out, w, h, spp, only, "torii", sky, {
        "meio": dict(fog=("3c5862", 12, 120, .55), paint=dict(P, gain=.55)),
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


def _over(B, S, im, w, h, spp, fog):
    """poe a camada "longe" (serras e nuvens em 3D) sobre o ceu pintado"""
    rgb, a, z = S.render("longe", w, h, spp)
    rgb = B.fog(rgb, z, *fog)
    return im * (1 - a[..., None]) + rgb * a[..., None]


def _mount(B, seed, size, amp, base, z0, z1, side=0., gap=0.):
    """serra: sobe entre z0 e z1; side joga o pico para um lado, gap abre um vale no meio"""
    def h(X, Z):
        e = np.clip((Z - z0) / (z1 - z0), 0, 1); e = np.sin(e * np.pi) ** .7
        n = B.rough(X, Z, size, seed)
        k = 1 + side * X / 400
        if gap:
            k = k * (1 - .75 * np.exp(-(X / gap) ** 2))
        return base + amp * e * n * np.clip(k, .1, 2)
    return h


def sakura(B, out, w, h, spp, only):
    """Floresta de cerejeiras: chao de petalas, troncos escuros, luz atravessando a nevoa."""
    S = B.Scene(); m = B.mat
    bark = m("tronco", "231b1b", "2c2322", noise=.45, scale=3, bump=.6); f1 = m("flor", "b8808a", "dcb0b2", .55); f2 = m("flor2", "8d5563", "b27c86", .5)
    earth = m("terra", "3b2e2a", "2c2422", noise=.4, scale=1.4, bump=.6); gr = m("capim", "3c4526", "59603a", .4, z=("1a1a12", .2)); pet = m("petala", "b98a90", "d8b4b4", .3); rock = m("pedra", "4a4a4a", "383a3a", noise=.4, scale=2.2, bump=.6, up=("4a5232", .55, -9.))
    t = [B.sakura(i, [bark, f1, f2], 6.6, 52000, .085) for i in range(6)]
    fl = B.M(); r = B.rng; n = 700; a = r.uniform(0, 6.28, n)
    c = np.stack([r.uniform(-.5, .5, n), r.uniform(-.5, .5, n), r.uniform(.006, .02, n)], 1); u = np.stack([np.cos(a), np.sin(a), r.normal(0, .25, n)], 1)
    fl.strips(c[:, None] + u[:, None] * (np.array([0, .5, 1.]) * .040)[None, :, None], np.full((n, 3), 1.) * np.array([.004, .014, .004]), np.stack([-np.sin(a), np.cos(a), r.normal(0, .25, n)], 1)); fl = fl.mesh("petalas", [pet])
    low = [B.grass(30, .20, .20, 1.0, .005, [gr], (.4, 0), seed=i) for i in range(4)]
    S.h = lambda x, z: _kd(z) * (.35 * math.sin(x * .19 + .9) + .10 * math.sin(x * .6 + z * .3) + .15)
    S.world("d8c6c4", "c0a8a6", 1.15); S.sun((-.42, -.62, .66), "ffe2c4", 4.6, .08)
    S.field("longe", m("serra", "5c5560", "4a4652", noise=.3, scale=.02), -420, 420, -520, -190, 700, 260, _mount(B, 4, 170, 150, -22, -520, -170, .5))
    S.plane("meio", earth, -11, -46, disp=.05)
    for i, (x, z, k) in enumerate([(-9.5, -14, 1.9), (10.5, -15, 2.0), (-4.6, -18, 1.9), (5.6, -21, 2.0), (-16, -19, 2.1), (17.5, -21, 2.1), (-10, -27, 2.1), (12, -30, 2.2), (0.5, -33, 2.1), (-21, -30, 1.6), (25, -31, 1.6), (-14, -38, 1.6), (6, -41, 1.6), (19, -42, 1.7), (-29, -41, 1.7), (33, -43, 1.7)]):
        S.put("meio", t[i % 6], x, S.h(x, z) - .15, z, k, i * 1.7)
    S.scatter("meio", [fl], 420, -30, -11.5, (1.5, 2.6)); S.scatter("meio", low, 700, -24, -11.5, (1.2, 1.8))
    S.plane("campo", earth, -.8, -12, disp=.04, res=.5)
    for i, (x, z, k) in enumerate([(-7.4, -6.6, 1.75), (8.6, -7.0, 1.9), (-13.6, -9.5, 1.9), (15.0, -9.8, 2.0), (1.8, -10.6, 1.7)]):
        S.put("campo", t[(i + 2) % 6], x, S.h(x, z) - .12, z, k, i * 2.1 + .6)
    for i, (x, z, k) in enumerate([(3.4, -7.4, 1.1), (-2.6, -8.8, .9), (10.4, -6.6, .8)]):
        S.put("campo", B.stone_slab("pedra", i + 3, [rock]), x, .05, z, k, i)
    S.put("campo", B.stone_slab("lanterna", 1, [rock]), -3.9, 0, -6.9, 1.0)
    S.scatter("campo", [fl], 620, -11.5, -1.6, (.9, 1.7)); S.scatter("campo", low, 1100, -11.5, -1.6, (.8, 1.5), lambda x, z: .25 + .75 * (math.sin(x * .8 + z) > 0))
    S.plane("chao", earth, 5, -6.2, disp=.018, res=.18)
    S.scatter("chao", [fl], 620, -6.0, 4.6, (.8, 1.3), lambda x, z: .30 + .7 * (math.sin(x * .9 + z * 1.3) > -.2)); S.scatter("chao", low, 520, -5.8, 4.5, (.4, .9), lambda x, z: .1 + .9 * min(1, abs(z) / 1.7) ** 2)
    b = [B.branch(i, [bark, f1], 3.4, 5200, .085) for i in range(3)]
    for x, y, rot, k, i in ((-7.0, 3.95, .1, 1., 0), (7.2, 3.95, math.pi - .15, 1., 1)):
        S.put("perto", b[i], x, y, 2.4, k, rot)

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "7a6864"), (-.02, "cdb4ae"), (.06, "d8c4bc"), (.16, "bfb2b4"), (.34, "8f8c98")], ("ddcdc6", .6, 3.5, 13, -.1), 71)
        X, Y = B.ray(w, h); im = im + (B.lin("ffe6c8") * .55) * np.exp(-(np.hypot(X + .30, (Y - .20) * 1.2) / .22) ** 1.3)[..., None]
        im = _over(B, S, im, w, h, spp, ("c3aeb0", 60, 560, .9))
        return B.paint(im, r=2, sat=.85, grain=.05)
    P = dict(r=1, sat=.86, con=1.0)
    _go(B, S, out, w, h, spp, only, "sakura", sky, {
        "meio": dict(fog=("c2a9a8", 12, 50, .92), paint=dict(P, gain=.82)),
        "campo": dict(fog=("b09896", 9, 34, .55), paint=dict(P, gain=.80)),
        "chao": dict(fog=("b09896", 9, 18, .4), paint=dict(P, gain=.80), fade=(-5.7, -4.3)),
        "perto": dict(blur=7, scale=.5, paint=dict(P, r=0, gain=.42))})


def neve(B, out, w, h, spp, only):
    """Passo de montanha enterrado na neve: picos, pinheiros carregados, portal meio coberto."""
    S = B.Scene(); m = B.mat; W = "c9d2da"
    snow = m("neve", W, noise=.06, scale=.8, bump=.25); bark = m("tronco", "262322"); nd = m("agulha", "1f2b2a", "2c3a36", .2, up=(W, .52, -9.)); rock = m("pedra", "3c4147", "2a2e34", noise=.4, scale=2.2, bump=.7, up=(W, .55, -9.))
    peak = m("pico", "4a525c", "3a414b", noise=.35, scale=.03, up=(W, .50, 10.)); wood = m("madeira", "3a2522", noise=.35, scale=4, up=(W, .7, -9.)); roof = m("telha", "2a2a30", noise=.3, up=(W, .4, -9.)); wall = m("parede", "4a403a", noise=.2)
    dry = m("seco", "5a5042", "74664e", .4)
    S.h = lambda x, z: _kd(z) * (.55 * math.sin(x * .17 + 2.2) + .22 * math.sin(x * .5 + z * .3) + .25)
    S.world("a8b6c6", "9aa8b8", 1.0); S.sun((.52, -.30, .60), "f2ece4", 3.0, .10)
    S.field("longe", peak, -520, 520, -760, -170, 900, 420, lambda X, Z: np.maximum(_mount(B, 11, 210, 260, -70, -760, -230, -.35, 90)(X, Z), _mount(B, 23, 120, 105, -34, -330, -150, .4)(X, Z)))
    ps = [B.pine(i, [bark, nd], 7.5) for i in range(5)]
    S.plane("meio", snow, -11, -60, disp=.05)
    for i in range(46):
        x = B.rng.uniform(-44, 44); z = B.rng.uniform(-46, -15)
        if abs(x) < 5 + (-z - 14) * .12:
            continue
        S.put("meio", ps[i % 5], x, S.h(x, z) - .3, z, B.rng.uniform(.8, 1.45), i)
    g = B.torii([wood], 4.6, 5.0); S.put("meio", g, 1.2, -.75, -16.5, 1.05, .08)
    p = B.pagoda([wood, wall, roof], 4.4, 2, 2.3); S.put("meio", p, -8.6, .1, -31, 1.2, .4)
    S.plane("campo", snow, -.8, -12.5, disp=.09, res=.35)
    for i, (x, z, k) in enumerate([(-5.4, -6.8, 1.7), (6.4, -7.6, 2.2), (9.6, -6.4, 1.2), (-9.8, -8.4, 2.0), (2.2, -9.6, .9)]):
        S.put("campo", B.stone_slab("pedra", i + 9, [rock]), x, .0, z, k, i)
    S.put("campo", B.stone_slab("lanterna", 2, [rock]), -3.0, -.15, -7.0, 1.05, .2); S.put("campo", B.stone_slab("lanterna", 2, [rock]), 4.0, -.2, -7.0, 1.05)
    S.put("campo", ps[1], -12.5, 0, -9.5, 1.0); S.put("campo", ps[3], 13.5, 0, -10, 1.1, 1)
    d = [B.grass(9, .55, .14, .8, .005, [dry], (.45, 0), seed=i) for i in range(3)]
    S.scatter("campo", d, 150, -11, -4, (.7, 1.2), lambda x, z: .1 + .9 * (math.sin(x * .8 + z) > .5))
    S.plane("chao", snow, 5, -6.2, disp=.055, res=.16)
    S.scatter("perto", d, 26, 2.9, 3.6, (.8, 1.1), lambda x, z: 1. if abs(x) > 2.5 else .1, y=-.15)

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "8c98a4"), (-.03, "aab4be"), (.05, "b4bcc4"), (.16, "8b98a8"), (.34, "5a6a80")], ("c2c8d0", .8, 3.2, 9, -.15), 91)
        X, Y = B.ray(w, h); im = im + (B.lin("fff0dc") * .35) * np.exp(-(np.hypot(X - .42, (Y - .20) * 1.2) / .20) ** 1.3)[..., None]
        im = _over(B, S, im, w, h, spp, ("a4b0be", 120, 900, .78))
        return B.paint(im, r=2, sat=.85, grain=.045)
    P = dict(r=1, sat=.85, con=1.0)
    _go(B, S, out, w, h, spp, only, "neve", sky, {
        "meio": dict(fog=("a2aebb", 14, 70, .66), paint=dict(P, gain=.72)),
        "campo": dict(fog=("9aa7b5", 9, 40, .55), paint=dict(P, gain=.70)),
        "chao": dict(fog=("9aa7b5", 9, 18, .4), paint=dict(P, gain=.68), fade=(-5.7, -4.3)),
        "perto": dict(blur=9, scale=.5, paint=dict(P, r=0, gain=.35))})


def nuvens(B, out, w, h, spp, only):
    """Patio de pedra no alto da serra, acima de um mar de nuvens sem fim."""
    S = B.Scene(); m = B.mat
    cl = m("nuvem", "d8d2cc", trans=.25); rock = m("pedra", "4b4a48", "393a3a", noise=.45, scale=2., bump=.8, up=("4c5238", .72, -99.)); st = m("laje", "5a5854", "45443f", noise=.4, scale=1.8, bump=.6); sd = m("pedra2", "474542", "34332f", noise=.45, scale=2.4, bump=.7)
    peak = m("pico", "45444a", "34343a", noise=.35, scale=.03, up=("8f8f8a", .62, 30.)); bark = m("tronco", "2a211d"); leaf = m("copa", "28332a", "3a4632", .3); wood = m("madeira", "3b2622", noise=.35, scale=4); roof = m("telha", "2b2a2e", noise=.3); wall = m("parede", "6a5a4c", noise=.2)
    S.world("9fb0c8", "d0b8a4", 1.1); S.sun((-.40, -.80, .30), "ffd2a0", 5.2, .06)
    S.field("longe", cl, -620, 620, -880, -60, 1500, 1000, lambda X, Z: -36 + .62 * B.puffs(X, Z, (70, 34, 16, 8), 3) * np.clip((-Z - 40) / 160, .55, 1))
    S.field("longe", peak, -620, 620, -820, -240, 900, 420, _mount(B, 31, 190, 250, -140, -820, -210, .55, 120))
    # agulhas de pedra saindo das nuvens
    def spire(sd_, hh, rr):
        def f(X, Z):
            d = np.hypot(X, Z * 1.2) / rr; n = B.rough(X * 3, Z * 3, rr * 2.2, sd_, 6)
            return -26 + hh * np.clip(1 - d ** 1.25, 0, 1) ** .55 * (.72 + .42 * n)
        return f
    for i, (x, z, hh, rr) in enumerate([(-19, -46, 34, 7.), (23, -52, 38, 8.), (-38, -70, 44, 11.), (44, -84, 47, 12.), (6, -90, 33, 8.)]):
        f = spire(40 + i, hh, rr)
        o = S.field("meio", rock, -rr, rr, -rr, rr, 220, 220, f); o.location = (x, -z, 0)
        for j in range(5):
            a = j * 1.3 + i; px, pz = .22 * rr * math.cos(a), .22 * rr * math.sin(a); y = float(f(np.array([[px]]), np.array([[pz]]))[0, 0])
            S.put("meio", B.tree(90 + j, [bark, leaf], 2.6, 5000, leaf=.14, flat=.6), x + px, y - .15, z + pz, 1.0 + .3 * (j % 2), a)
    f = spire(41, 38, 8.); S.put("meio", B.pagoda([wood, wall, roof], 3.0, 2, 1.8), 23, float(f(np.array([[0.]]), np.array([[0.]]))[0, 0]) - .4, -52, 1.1, .4)
    # beira do patio
    for iz, z in enumerate(np.arange(-5.2, 4.8, .92)):
        x = -13.5 + (iz % 2) * .6
        while x < 13.5:
            ww = B.rng.uniform(.95, 1.6); edge = z < -4.2
            if not (edge and B.rng.uniform() < .35):
                q = B.M(); q.box((0, 0, 0), (ww * .975, .895, .16), 0, jag=.012)
                for L in ("chao",):
                    S.put(L, q.mesh("laje", [st]), x + ww / 2, B.rng.normal(-.06, .008), z, 1, B.rng.normal(0, .012), tilt=B.rng.normal(0, .005))
            x += ww
    S.field("campo", rock, -30, 30, -9.5, -4.6, 420, 80, lambda X, Z: -.10 - 7 * np.clip((-Z - 5.3) / 3.4, 0, 1) ** 1.4 + .9 * (B.rough(X, Z, 3.2, 8, 5) - .55) * np.clip((-Z - 4.9) / .8, 0, 1))
    c1 = B.column(1, [sd], 4.6, False); c2 = B.column(2, [sd], 2.3, True); c3 = B.column(3, [sd], 1.2, True)
    for c, x, z in ((c1, -6.6, -4.6), (c2, -3.3, -4.7), (c3, 3.5, -4.7), (c1, 6.8, -4.6), (c2, 10.4, -4.6), (c3, -10.2, -4.6)):
        S.put("campo", c, x, 0, z)
    S.put("campo", B.tree(77, [bark, leaf], 3.6, 9000, leaf=.13, flat=.75, spread=.72, thick=.045), 9.0, -.5, -5.6, 1.0, .5)
    S.put("campo", B.stone_slab("lanterna", 1, [sd]), -8.4, 0, -4.3, 1.0)

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "a08a80"), (-.04, "d9b398"), (.03, "dcbca2"), (.12, "a9a6ac"), (.22, "71829a"), (.34, "45587a")], ("d6bcac", .7, 3.0, 16, .0), 121)
        X, Y = B.ray(w, h); d = np.hypot(X + .34, Y - .075); im = im + (B.lin("ffcf98") * .9) * np.exp(-(d / .20) ** 1.1)[..., None]
        k = np.clip((.030 - d) / .003, 0, 1)[..., None]; im = im * (1 - k) + B.lin("fff0d4") * k
        im = _over(B, S, im, w, h, spp, ("d6b49e", 130, 950, .70))
        return B.paint(im, r=2, sat=.88, grain=.045)
    P = dict(r=1, sat=.88, con=1.0)
    _go(B, S, out, w, h, spp, only, "nuvens", sky, {
        "meio": dict(fog=("c9ac9a", 30, 130, .72), paint=dict(P, gain=.8)),
        "campo": dict(fog=("b89f90", 12, 50, .4), paint=dict(P, gain=.78)),
        "chao": dict(fog=("b89f90", 9, 20, .25), paint=dict(P, gain=.76), fade=(-5.9, -5.8))})


def menu(B, out, w, h, spp, only):
    """Tela inicial: uma cerejeira velha no alto do morro, vale e serras no fim da tarde."""
    S = B.Scene(); m = B.mat
    bark = m("tronco", "1f1819", "281f1f", noise=.45, scale=3, bump=.7); f1 = m("flor", "ab6d78", "d6a4a8", .55); f2 = m("flor2", "7e4552", "a76c78", .5)
    S.world("8f93a6", "a88c8a", .95); S.sun((-.72, -.48, .42), "ffcaa0", 4.6, .07)
    S.field("longe", m("serra", "4a4a58", "3b3c4a", noise=.3, scale=.02, up=("9a98a2", .55, 60.)), -520, 520, -760, -170, 900, 420, lambda X, Z: np.maximum(_mount(B, 52, 200, 215, -78, -760, -260, .5, 0)(X, Z), _mount(B, 61, 110, 78, -52, -330, -140, -.5)(X, Z)))
    t = B.sakura(14, [bark, f1, f2], 7.4, 120000, .078, .046, 1.7, .33)
    S.put("meio", t, 4.5, .10, -6.2, 1.34, 1.1)
    b = [B.branch(i + 5, [bark, f1], 3.6, 6500, .075) for i in range(2)]
    S.put("perto", b[0], 6.3, 3.75, 2.2, 1.0, math.pi - .1); S.put("perto", b[1], 6.6, 2.6, 2.3, .7, math.pi + .2)

    def sky(w, h):
        im = B.sky(w, h, [(-.38, "4a4048"), (-.03, "b08a80"), (.04, "bd968a"), (.13, "8d8088"), (.23, "5b5f74"), (.34, "383f56")], ("b89a94", .7, 3.0, 12, -.05), 141)
        X, Y = B.ray(w, h); im = im + (B.lin("ffc592") * .6) * np.exp(-(np.hypot(X + .62, (Y - .05) * 1.3) / .24) ** 1.2)[..., None]
        im = _over(B, S, im, w, h, spp, ("a88a86", 90, 820, .74))
        return B.paint(im, r=2, sat=.85, grain=.05)
    P = dict(r=1, sat=.86, con=1.0)
    _go(B, S, out, w, h, spp, only, "menu", sky, {
        "meio": dict(fog=("9a807e", 12, 60, .3), paint=dict(P, gain=.78)),
        "perto": dict(blur=6, scale=.5, paint=dict(P, r=0, gain=.40))})


SCENES = {"lirios": lirios, "colina": colina, "torii": torii, "capim": capim, "ruinas": ruinas, "sakura": sakura, "neve": neve, "nuvens": nuvens, "menu": menu}
