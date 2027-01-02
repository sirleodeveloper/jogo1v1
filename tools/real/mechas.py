"""Cabelo e barba esculpidos: cada mecha e' um pedaco solido que nasce no couro cabeludo e segue um penteado. Sem textura com recorte.
python mechas.py pasta_dos_pkl pasta_das_pessoas saida   -> mechas_m.pkl, mechas_f.pkl (cabelos, um cranio por sexo) e a barba em cada pessoa"""
import sys, os, pickle
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import tris, norms, unit, sst, caster, lap
from mathutils import Vector

NOMES = [("coque", "Coque alto"), ("nuca", "Coque na nuca"), ("rabo", "Rabo de cavalo"), ("espetado", "Repicado"), ("tras", "Penteado para trás"), ("longo", "Longo solto"), ("tranca", "Trança longa"), ("nordico", "Raspado com trança"),
         ("chanel", "Curto reto"), ("crespo", "Crespo"), ("rasteira", "Tranças rasteiras"), ("trancinhas", "Tranças soltas"), ("ondas", "Ondulado solto"), ("coroa", "Trança em coroa"), ("rente", "Rente")]
BARBAS = [("bigode", "Bigode"), ("cavanhaque", "Cavanhaque"), ("cheia", "Barba cheia"), ("longa", "Barba trançada")]


class Cabeca:
    def __init__(s, base, V=None):
        s.b = base; s.BI = {x[0]: i for i, x in enumerate(base["BONES"])}; s.V = base["V"] if V is None else V; F = tris([tuple(v for v, _ in q) for q in base["quads"]["body"]]); s.t = caster([(s.V, F)]); s.N = norms(s.V, F)
        s.ey = base["topY"] - .108; s.top = base["topY"]; s.q = base["q"]; s.zc = base["pos"][s.BI["Head"]][2] + .012; s.c = np.array([0, s.ey + .030, s.zc])

    def pele(s, az, el):
        """ponto do couro cabeludo: az 0 = frente, 90 = esquerda; el = altura em graus, 90 = topo"""
        a, e = np.radians(az), np.radians(el); d = Vector((np.sin(a) * np.cos(e), np.sin(e), np.cos(a) * np.cos(e))); h = s.t.ray_cast(Vector(s.c) + d * .4, -d, .5); return np.array(h[0]), np.array(h[1])

    def fora(s, p, dist):
        q, n, _, d = s.t.find_nearest(Vector(p)); q, n = np.array(q), np.array(n); h = (p - q) @ n; return p if h >= dist else q + n * dist


def junto(cb, p, most):
    """nao deixa a mecha abrir em aba: no maximo tao longe da pele"""
    q, n, _, d = cb.t.find_nearest(Vector(p)); q = np.array(q); return p if d <= most else q + (p - q) / d * (most + (d - most) * .35)


def corre(cb, p, d0, passo, n, campo, alt, cola=0., grav=.0):
    """caminho da mecha: comeca em p, segue campo(p, t) -> direcao, sem afundar na cabeca. alt(t) = folga da pele"""
    P = [p.copy()]; d = unit(d0)
    for i in range(1, n):
        t = i / (n - 1); d = unit(d * .45 + unit(campo(P[-1], t)) * .55 + np.array([0, -grav * t, 0])); q = P[-1] + d * passo; q = cb.fora(q, alt(t)); q = q if not cola or q[1] < cb.q + .02 else junto(cb, q, alt(t) + cola); d = unit(q - P[-1]); P.append(q)
    return np.array(P)


RG = np.random.default_rng(7)


def afina(C, up, k):
    """mais pontos ao longo do fio, por curva suave"""
    from scipy.interpolate import CubicSpline
    s = np.r_[0, np.cumsum(np.maximum(np.linalg.norm(np.diff(C, axis=0), axis=1), 1e-6))]; t = np.linspace(0, s[-1], max(len(C), int(round(len(C) * k)))); return CubicSpline(s, C)(t), np.stack([np.interp(t, s, up[:, c]) for c in range(3)], 1)


def mecha(C, up, larg, gros, torce=0., ponta=1., cheia=False, fios=2):
    """solido de folha: lombo redondo, ventre chato, ponta fina, e fios finos correndo por cima, que quebram o contorno. up = para fora da cabeca em cada ponto.
    fios=0: uma peca so', com os mesmos pontos do caminho (gomo de tranca, cordao)"""
    if fios: C, up = afina(C, np.broadcast_to(up, C.shape), 1.45)
    n = len(C); T = unit(np.gradient(C, axis=0)); up = unit(up - T * np.einsum("ij,ij->i", up, T)[:, None]); B = np.cross(T, up); t = np.linspace(0, 1, n)
    perfil = np.clip(np.minimum(.62 + 2.2 * t, 1) * (1 - np.clip((t - .45) / .55, 0, 1) ** 1.7 * ponta), .03, 1); w, g = larg * perfil, gros * np.maximum(perfil, .10); a = torce * t
    def fita(xs, hs, lum, c0, larg_, alt_, fundo):
        m = len(xs) + (1 if fundo else 0); P = np.zeros((n, m, 3))
        for j, (x, h) in enumerate(zip(xs, hs)):
            bx, by = x * larg_ * .5, h * alt_; P[:, j] = c0 + B * (bx * np.cos(a) - by * np.sin(a) * .6)[:, None] + up * (by * np.cos(a) + bx * np.sin(a) * .8)[:, None]
        if fundo: P[:, -1] = c0 - up * (alt_ * .35)[:, None]
        F = []; nf = m if cheia and fundo else len(xs) - 1
        for i in range(n - 1):
            for j in range(nf): j2 = (j + 1) % m; F += [(i * m + j, (i + 1) * m + j2, (i + 1) * m + j), (i * m + j, i * m + j2, (i + 1) * m + j2)]
        F = np.array(F); V = P.reshape(-1, 3); fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); c = np.repeat(c0 - up * (alt_ * .5)[:, None], m, 0)
        if np.einsum("ij,ij->i", fn, V[F].mean(1) - c[F].mean(1)).sum() < 0: F = F[:, ::-1]
        l = np.r_[lum, [.40]] if fundo else np.array(lum); l = l[None] * (.66 + .34 * sst(0, .35, t))[:, None]; uv = np.stack([np.tile((np.r_[xs, [0]] if fundo else np.array(xs)) * .5 + .5, (n, 1)), np.tile(t[:, None], (1, m))], -1); return V, F, uv.reshape(-1, 2), l.ravel(), np.repeat(t, m)
    # tom: raiz e beirada um pouco mais escuras, lombo claro; a mudanca e' macia para nao virar chuvisco de longe
    L = [fita(np.array([-1, -.72, -.36, .04, .42, .76, 1]), np.array([0, .62, .92, 1.0, .88, .58, 0]), [.52, .72, .88, 1.0, .84, .70, .52], C, w, g, True)]
    for k in range(fios):
        x0 = (k + .5) / fios * 1.3 - .65 + RG.uniform(-.18, .18); fase, amp = RG.uniform(0, 6.28), RG.uniform(.05, .16); x = np.clip(x0 + amp * np.sin(t * 4.2 + fase), -.92, .92); h = np.sqrt(np.maximum(0, 1 - x ** 2)); c0 = C + B * (x * w * .5)[:, None] + up * (h * g * RG.uniform(.92, 1.12))[:, None]
        L.append(fita(np.array([-1., 0., 1.]), np.array([-.5, .55, -.5]), [.66, 1.04, .66], c0, np.maximum(w * RG.uniform(.20, .30), .0009), np.maximum(g * .34, .0004), False))
    return tuple(junta(L)) if fios else L[0]


def junta(L):
    V, F, U, C, S, k = [], [], [], [], [], 0
    for v, f, u, c, s in L: V.append(v); F.append(f + k); U.append(u); C.append(c); S.append(s); k += len(v)
    return [np.concatenate(x) for x in (V, F, U, C, S)]


def touca(cb, linha, alt=.0035, lum=.50):
    """fundo que nao deixa ver pele entre as mechas. linha(az) = altura minima (graus)"""
    na, ne = 40, 9; P, C = [], []
    for j in range(ne):
        for i in range(na): az = 360 * i / na - 180; e0 = linha(abs(az)); p, n = cb.pele(az, e0 + (89.9 - e0) * j / (ne - 1)); P.append(p + n * alt * (0 if j == 0 else 1)); C.append(lum)
    F = np.array([t for j in range(ne - 1) for i in range(na) for t in ((j * na + i, j * na + (i + 1) % na, (j + 1) * na + (i + 1) % na), (j * na + i, (j + 1) * na + (i + 1) % na, (j + 1) * na + i))]); P = np.array(P); return P, F, np.stack([np.tile(np.arange(na) / 4, ne), np.repeat(np.arange(ne) / ne, na)], 1), np.array(C), np.zeros(len(P))


LINHA = lambda a: np.interp(a, [0, 25, 45, 58, 72, 88, 100, 118, 150, 180], [24, 25, 19, 6, -12, -15, -2, -28, -46, -48])


def trancado(C, r, larg=1., lum=.9, pts=7):
    """tranca de tres pontas ao longo de C: gomos alternados"""
    n = len(C); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; r = np.broadcast_to(r, n); T = unit(np.gradient(C, axis=0)); u = unit(np.cross(T[0], [.1, 0, 1])); U = [u]
    for i in range(1, n): u = unit(u - T[i] * (u @ T[i])); U.append(u)
    U = np.array(U); B = np.cross(T, U); L = []; y = 0.; k = 0
    while y < s[-1] - 1e-4:
        rr = float(np.interp(y, s, r)); sg = 1 if k % 2 else -1; q = np.linspace(0, 1, pts); ys = np.clip(y + (q - .25) * rr * 3.0, 0, s[-1]); I = lambda A: np.stack([np.interp(ys, s, A[:, c]) for c in range(3)], 1); c, a, b = I(C), unit(I(U)), unit(I(B)); p = c + a * (sg * rr * (.75 - 1.15 * q))[:, None] + b * (rr * .28 * np.sin(q * np.pi))[:, None]
        for lado in (1, -1): v, f, uv, cc, ss = mecha(p + b * (lado * rr * .10), b * lado, rr * 1.25 * larg, rr * .62, ponta=.55, fios=0); L.append((v, f, uv, cc * lum, np.interp(ys, s, s / s[-1]).repeat(8)))
        y += rr * 1.02; k += 1
    return L


def onda(cb, C, k, az):
    """ondulacao larga, que cresce da raiz para a ponta"""
    n = len(C); t = np.linspace(0, 1, n); T = unit(np.gradient(C, axis=0)); o = unit((C - cb.c) * [1, .1, 1]); B = np.cross(T, o); f = np.radians(az) * 3 + k * .9; a = .0085 * sst(.12, .5, t); return np.array([cb.fora(q, .005) for q in C + B * (a * np.sin(t * 15 + f))[:, None] + o * (a * .55 * np.cos(t * 15 + f))[:, None]])


def fio_dir(P, N, UV, F):
    """direcao em que o fio corre (V da textura), para o brilho do cabelo"""
    e1, e2 = P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]; a, b = UV[F[:, 1]] - UV[F[:, 0]], UV[F[:, 2]] - UV[F[:, 0]]; t = -e1 * b[:, :1] + e2 * a[:, :1]; t *= np.sign(a[:, :1] * b[:, 1:] - a[:, 1:] * b[:, :1]); T = np.zeros_like(P)
    for k in range(3): np.add.at(T, F[:, k], t)
    return unit(T - N * np.einsum("ij,ij->i", T, N)[:, None])


def penteado(cb, id_, fem):
    rg = np.random.default_rng(sum(map(ord, id_)) + fem); L = []; R = lambda a, b: rg.uniform(a, b); E = np.array
    def para(alvo): return lambda p, t: alvo - p
    def fileiras(els, azs, fn, jit=.35):
        n = 30
        for i in range(n): az = (i + R(-.2, .2)) * 360 / n - 180; fn(az, LINHA(abs(az)) + 1.0, 0)
        for k, el in enumerate(els):
            n = azs(el)
            for i in range(n):
                az = (i + .5 * (k % 2) + R(-jit, jit)) * 360 / n - 180
                if el - 5 < LINHA(abs(az)): continue
                fn(az, el + R(-2, 2), k)
    volta = lambda el: max(6, int(26 * np.cos(np.radians(el)) + 3))
    if id_ != "rente" and id_ != "nordico" and id_ != "rasteira": L.append(touca(cb, LINHA))
    if id_ in ("coque", "nuca", "rabo", "tranca", "coroa"):
        # puxado: tudo corre rente para um no'
        no, nn = cb.pele(180, {"coque": 58, "nuca": -26, "rabo": 26, "tranca": -18, "coroa": -34}[id_]); no = no + nn * .010
        def f(az, el, k):
            p, n = cb.pele(az, el); d = np.linalg.norm(no - p)
            if d < .02: return
            m = 9; C = corre(cb, p - n * .001, n * .3 + (no - p), d * 1.12 / (m - 1), m, para(no), lambda t: .0025 + .0060 * np.sin(np.pi * min(t * 1.1, 1)) + .0015 * (k % 2)); up = np.array([cb.pele(np.degrees(np.arctan2(*(c - cb.c)[[0, 2]])), np.degrees(np.arcsin(np.clip(unit(c - cb.c)[1], -1, 1))))[1] for c in C]); L.append(mecha(C, up, R(.017, .023), R(.0050, .0070), ponta=.45))
        fileiras((-36, -20, -4, 12, 24, 38, 40.5, 56, 72), volta, f)
        if id_ in ("coque", "nuca"):
            r0 = {"coque": .021, "nuca": .030}[id_]; o = no + nn * (r0 * .75); x = unit(np.cross([0, 1, 0], nn)) if abs(nn[1]) < .95 else E([1., 0, 0]); y = np.cross(nn, x)
            for j, (rr, h, m) in enumerate(((1., 0., 9), (.72, .55, 7), (.38, .85, 5))):
                for i in range(m):
                    a0 = 2 * np.pi * (i + .5 * j) / m; q = np.linspace(0, 1, 8); a = a0 + q * 1.5; C = o + (x[None] * np.cos(a)[:, None] + y[None] * np.sin(a)[:, None]) * (r0 * rr * (1 - .10 * q))[:, None] + nn * (r0 * h + .004 * np.sin(q * np.pi))[:, None]; L.append(mecha(C, C - o + nn * .012, r0 * .72, r0 * .34, ponta=.5))
            if id_ == "coque": # cordao
                q = np.linspace(0, 2 * np.pi, 14); C = no + (x[None] * np.cos(q)[:, None] + y[None] * np.sin(q)[:, None]) * .017 + nn * .004; v = mecha(C, C - no, .008, .003, ponta=0); L.append((v[0], v[1], v[2], v[3] * .35, v[4] * 0))
        if id_ == "coroa": # a tranca da' a volta na cabeca
            q = np.linspace(-180, 180, 90); C = np.array([(lambda pn: pn[0] + pn[1] * .010)(cb.pele(a, np.interp(abs(a), [0, 50, 95, 140, 180], [46, 40, 20, 2, -6]))) for a in q]); L += trancado(C, np.full(90, .0135))
        if id_ == "rabo":
            for i in range(20):
                a = 2 * np.pi * i / 20; j = E([np.cos(a), np.sin(a), 0]) * R(.005, .013); C = corre(cb, no + j, nn, .034, 10, lambda p, t: E([j[0] * 14 * (.45 - t), -1.0, -.75 * (1 - t) ** 2 - .05 - j[1] * 14 * (.45 - t)]), lambda t: .022 + j[1]); L.append(mecha(C, np.tile(E([j[0], 0, -j[1] - .002]), (len(C), 1)), R(.017, .024), .009, cheia=True))
        if id_ == "tranca":
            C = corre(cb, no + nn * .010, nn * .5 + E([0, -1, 0]), .030, 15, lambda p, t: E([.35 * (t < .5) * (p[0] < .045), -1, .0]), lambda t: .024); C = np.array([np.interp(np.linspace(0, 1, 60), np.linspace(0, 1, 15), C[:, c]) for c in range(3)]).T; L += trancado(C, np.interp(np.linspace(0, 1, 60), [0, .15, .85, 1], [.015, .017, .010, .006]))
            for i in range(5): j = E([R(-.004, .004), 0, R(-.004, .004)]); e = C[-1] + j; L.append(mecha(np.linspace(e, e + E([j[0] * 2, -.055, 0]), 5), np.tile(j + E([0, 0, -.004]), (5, 1)), .010, .005))
        if fem and id_ in ("nuca", "rabo", "coque"): # fios soltos na frente da orelha
            for sg in (1, -1):
                for az, ln in ((50, .10), (57, .075)):
                    p, n = cb.pele(sg * az, LINHA(az) + 3); C = corre(cb, p, n + E([0, -.6, 0]), ln / 7, 8, lambda q, t: E([sg * .12, -1, -.10 + .3 * t]), lambda t: .005 + .003 * t); L.append(mecha(C, np.tile(n, (8, 1)), .0075, .0032))
    elif id_ == "espetado":
        def f(az, el, k):
            p, n = cb.pele(az, el); fr = max(0, np.cos(np.radians(az))); d = unit(E([np.sin(np.radians(az)) * .7 + R(-.5, .5) + .35, .30 + .5 * el / 90 - (.9 if el < 5 else 0), .30 * fr - .75 * (1 - fr) + R(-.3, .3)])); ln = R(.045, .072) * (.62 if el < 8 else 1); C = corre(cb, p, n * .9 + d, ln / 7, 8, lambda q, t: d * (1 - t * .5) + E([0, -.9 * t, 0]) + n * .35 * (1 - t), lambda t: .003 + .014 * np.sin(np.pi * t * .7) * (el > 8), grav=.3, cola=.010); L.append(mecha(C, np.tile(n, (8, 1)) + d * .3, R(.017, .026), R(.007, .010), torce=R(-.7, .7)))
        fileiras((-40, -24, -8, 8, 22, 34, 42, 54, 68, 82), volta, f)
    elif id_ == "tras":
        def f(az, el, k):
            p, n = cb.pele(az, el); C = corre(cb, p, n * .9 + E([0, .3, -1]), .0145 if el > 0 else .010, 9, lambda q, t: E([q[0] * 1.5 * (.5 - t), -.15 - 1.4 * max(0, cb.c[1] - q[1] + .03) / .08, -1.]), lambda t: .0035 + .0075 * np.sin(np.pi * min(1, t * 1.05)) * (el > 0)); L.append(mecha(C, np.array([c - cb.c for c in C]), R(.017, .024), R(.0055, .008), torce=R(-.25, .25)))
        fileiras((-40, -24, -8, 8, 22, 36, 41, 54, 68, 82), volta, f)
    elif id_ in ("longo", "ondas"):
        def f(az, el, k):
            p, n = cb.pele(az, el); sg = np.sign(p[0]) or 1; ln = np.interp(abs(az), [0, 50, 90, 180], [.27, .27, .30, .33]) * R(.88, 1.05) + max(0, el) / 90 * .05; m = 15; frente = abs(az) < 62
            C = corre(cb, p, n * .7 + E([sg * .9, .1, -.5 if frente else 0]), ln / (m - 1), m, lambda q, t: E([sg * (.9 * (abs(q[0]) < .070 and q[1] > cb.ey + .045) + .06), -1. if (abs(q[0]) > .06 or not frente or t > .5) else -.15, -.75 * (frente and q[2] > cb.zc + .035) + (.15 if q[1] < cb.q and not frente else 0)]), lambda t: .0045 + .007 * sst(.1, .6, t) + .003 * (k % 3), cola=.006); C = onda(cb, C, k, az) if id_ == "ondas" else C; L.append(mecha(C, np.array([(c - cb.c) * E([1, .15 if c[1] > cb.ey else 0, 1]) for c in C]), R(.021, .030), R(.006, .009), torce=R(-.5, .5)))
        fileiras((-34, -18, -2, 14, 28, 41, 56, 72, 84), lambda el: max(5, int(22 * np.cos(np.radians(el)) + 2)), f)
    elif id_ == "chanel":
        def f(az, el, k):
            p, n = cb.pele(az, el); sg = np.sign(p[0]) or 1; fr = abs(az) < 38 and el > 30; m = 11
            if fr: ln = .062 + (el - 40) / 90 * .06; C = corre(cb, p, n * .8 + E([0, 0, 1]), ln / (m - 1), m, lambda q, t: E([q[0] * .8, -1, .9 * (q[1] > cb.ey + .075)]), lambda t: .0045 + .003 * t)
            else: ln = max(.05, p[1] - (cb.q + .012) + .055) ; C = corre(cb, p, n * .8 + E([sg * .8, 0, 0]), ln / (m - 1), m, lambda q, t: E([sg * (.8 * (abs(q[0]) < .070 and q[1] > cb.ey + .04)), -1, -.55 * (abs(az) < 75 and q[2] > cb.zc + .045 and q[1] > cb.ey)]), lambda t: .005 + .010 * np.sin(np.pi * min(1, .25 + .75 * t)) + .002 * (k % 2), cola=.004)
            L.append(mecha(C, np.array([(c - cb.c) * E([1, .15 if c[1] > cb.ey + .05 else 0, 1]) for c in C]), R(.019, .027), R(.0055, .008), ponta=.72))
        fileiras((-34, -18, -2, 14, 28, 41, 56, 72, 84), lambda el: max(5, int(24 * np.cos(np.radians(el)) + 2)), f)
    elif id_ == "crespo":
        def f(az, el, k):
            p, n = cb.pele(az, el); h = R(.020, .031) * (1 if el > 5 else .55); x = unit(np.cross(n, [R(-1, 1), R(-1, 1), R(-1, 1)])); y = np.cross(n, x); q = np.linspace(0, 1, 9); a = q * 5.2 + R(0, 6); r = .0085 * (1 - .35 * q); C = p + n * (q * h)[:, None] + (x[None] * np.cos(a)[:, None] + y[None] * np.sin(a)[:, None]) * r[:, None]; v = mecha(C, C - p - n * h * .3, .0125, .0065, ponta=.35); L.append((v[0], v[1], v[2], v[3] * (.75 + .4 * sst(0, 1, v[4])), v[4]))
        L[0] = touca(cb, LINHA, .012, .45); fileiras((-40, -28, -16, -4, 8, 20, 31, 41, 51, 61, 72, 84), lambda el: max(5, int(31 * np.cos(np.radians(el)) + 2)), f)
    elif id_ in ("rasteira", "trancinhas"):
        nl = 7 if id_ == "rasteira" else 0
        for i in range(nl): # trancas coladas, da testa a' nuca
            u = (i / (nl - 1) * 2 - 1); az0 = u * 62; p, n = cb.pele(az0, LINHA(abs(az0)) + 2); alvo = cb.pele(180 - u * 40, -34)[0]; topo = cb.pele(180 * (abs(u) < .02) + np.sign(u) * (90 + 0 * u), 90 - abs(u) * 62)[0]; q = np.linspace(0, 1, 36)[:, None]; C = (1 - q) ** 2 * p + 2 * q * (1 - q) * (topo * 1.9 - (p + alvo) * .45) + q ** 2 * alvo; C = np.array([cb.fora(c + unit(c - cb.c) * -.0 , .0045) if True else c for c in C]); C = np.array([np.array(cb.t.find_nearest(Vector(c))[0]) + np.array(cb.t.find_nearest(Vector(c))[1]) * .0045 for c in C]); f_ = C[-1] + np.outer(np.linspace(0, 1, 16)[1:], [u * .01, -.13 if fem else -.07, .004]); f_ = np.array([cb.fora(c, .012) for c in f_]); L += trancado(np.vstack([C, f_]), .0088, 1.1, pts=5)
        if id_ == "trancinhas":
            L[0] = touca(cb, LINHA, .004, .42)
            def f(az, el, k):
                p, n = cb.pele(az, el); sg = np.sign(p[0]) or 1; fr = abs(az) < 60; ln = np.interp(abs(az), [0, 60, 180], [.24, .25, .29]) * R(.85, 1.05); m = 13; C = corre(cb, p, n + E([sg * .8, 0, -.6]), ln / (m - 1), m, lambda q, t: E([sg * (.9 * (abs(q[0]) < .070 and q[1] > cb.ey + .045) + .05), -1 if (abs(q[0]) > .06 or not fr or t > .5) else -.1, -.75 * (fr and q[2] > cb.zc + .030)]), lambda t: .006 + .006 * sst(.1, .6, t) + .004 * (k % 3), cola=.006); C = np.array([np.interp(np.linspace(0, 1, 26), np.linspace(0, 1, m), C[:, c]) for c in range(3)]).T
                s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; g = .0062 * (1 + .16 * np.sin(s / .0062 * 1.9)); a = np.linspace(0, 2 * np.pi, 6, endpoint=False); T = unit(np.gradient(C, axis=0)); u = unit(np.cross(T, [.2, .1, 1])); b = np.cross(T, u); V = (C[:, None] + (u[:, None] * np.cos(a)[None, :, None] + b[:, None] * np.sin(a)[None, :, None]) * g[:, None, None]).reshape(-1, 3); n_ = len(C); F = np.array([t for i in range(n_ - 1) for j in range(6) for t in ((i * 6 + j, i * 6 + (j + 1) % 6, (i + 1) * 6 + (j + 1) % 6), (i * 6 + j, (i + 1) * 6 + (j + 1) % 6, (i + 1) * 6 + j))]); fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
                if np.einsum("ij,ij->i", fn, V[F].mean(1) - np.repeat(C, 6, 0)[F].mean(1)).sum() < 0: F = F[:, ::-1]
                L.append((V, F, np.stack([np.tile(np.arange(6) / 6, n_), np.repeat(s * 8, 6)], 1), np.repeat(.45 + .55 * (g / .0062 - .84) / .32, 6), np.repeat(np.linspace(0, 1, n_), 6)))
            fileiras((-32, -14, 4, 22, 39, 56, 74), lambda el: max(4, int(17 * np.cos(np.radians(el)) + 1)), f)
    elif id_ == "nordico": # lados raspados (a pintura da pele mostra), faixa trancada no alto
        q = np.linspace(38, 180 + 34, 46); C = np.array([cb.pele(0 if e <= 90 else 180, e if e <= 90 else 180 - e) for e in q]); C = C[:, 0] + C[:, 1] * .008; f_ = C[-1] + np.outer(np.linspace(0, 1, 22)[1:], [.012, -.20, .0]); f_ = np.array([cb.fora(c, .020) for c in f_]); L += trancado(np.vstack([C, f_]), np.r_[np.linspace(.018, .022, 46), np.linspace(.018, .009, 21)], 1.05)
        for az, el in [(sg * a, e) for sg in (1, -1) for e, a in ((42, 14), (50, 22), (60, 32), (72, 60), (72, 110), (58, 150), (44, 158), (30, 162), (14, 164))]:
            p, n = cb.pele(az, el); al = C[np.argmin(np.linalg.norm(C + [0, 0, .035] - p, axis=1))]; X = corre(cb, p, n * .5 + (al - p), np.linalg.norm(al - p) * 1.1 / 7, 8, para(al), lambda t: .003 + .004 * t); L.append(mecha(X, np.array([c - cb.c for c in X]), .018, .006, ponta=.4))
    if id_ == "rente": return None
    return junta(L)


def barba(cb, id_, m):
    """m: a pessoa (boca, olhos) — a barba nasce na pele do proprio rosto"""
    L = []; rg = np.random.default_rng(len(id_)); R = lambda a, b: rg.uniform(a, b); E = np.array; bo = m["boca"]; my = bo[:, 1].mean(); mw = np.abs(bo[:, 0]).max(); z = bo[:, 2].max()
    def pele(x, y):
        d = unit(E([x * 6, 0, 1.])); o = E([x, y, cb.zc]); h = cb.t.ray_cast(Vector(o + d * .3), Vector(-d), .35); return (np.array(h[0]), np.array(h[1])) if h[0] is not None else (None, None)
    def fio(x, y, dr, ln, w, g, alt=.0045, n=7, ponta=1., q0=0.):
        p, nn = pele(x, y)
        if p is None: return
        C = corre(cb, p - nn * .0008, nn * .5 + E(dr), ln / (n - 1), n, lambda q, t: E(dr) + E([-q[0] * 3 * q0, 0, 0]), lambda t: .0018 + alt * np.sin(np.pi * min(t * 1.1, 1) * .8)); L.append(mecha(C, np.tile(nn, (n, 1)) + E([0, 0, .2]), w, g, torce=R(-.3, .3), ponta=ponta))
    if id_ in ("bigode", "cavanhaque", "cheia", "longa"):
        for sg in (1, -1):
            for i in range(7): x = .0022 + i * .0042; fio(sg * x, my + .0125 - .0004 * i ** 1.6 + R(-.0008, .0008), [sg * 1.0, -.42 - .05 * i, 0], .013 + .0016 * i * (1.5 if id_ in ("bigode", "longa") else 1), .0095, .0036, .0028)
    if id_ in ("cavanhaque", "cheia", "longa"):
        for j in range(5):
            for i in range(-3, 4): fio(i * .0055 + R(-.001, .001), my - .0165 - j * .0058, [i * .05, -1, .25], .021 + .0035 * j, .0150, .0048, .0035, q0=.4)
    if id_ in ("cheia", "longa"):
        for sg in (1, -1):
            for j in range(9):
                for i in range(7):
                    x = .020 + j * .0051; y = my + np.interp(x, [.02, .045, .062], [.002, .010, .036]) - i * .0082 + R(-.0015, .0015)
                    if y > cb.q - .004 - .1 * max(0, .03 - x): fio(sg * x, y, [sg * .12, -1, .18], R(.019, .025), .0165, .0046, .0030, q0=.2)
    if id_ == "longa":
        p, n = pele(0, cb.q + .012); C = np.array([p + E([0, -.004, .002]) + E([0, -1, .10]) * t for t in np.linspace(0, .115, 40)]); L += trancado(C, np.interp(np.linspace(0, 1, 40), [0, .7, 1], [.015, .011, .007]))
        e = C[-1]; q = np.linspace(0, 6.28, 9); A = e + np.stack([np.cos(q) * .008, 0 * q, np.sin(q) * .008], 1); v = mecha(A, A - e, .009, .002, ponta=0); L.append((v[0], v[1], v[2], v[3] * .3, v[4]))
        for i in range(4): L.append(mecha(np.linspace(e, e + E([R(-.008, .008), -.03, 0]), 5), np.tile(E([R(-1, 1), 0, 1]), (5, 1)), .010, .005))
    return junta(L)


def fecha(cb, J, ossos_corpo=True):
    V, F, U, C, S = J; N = norms(V, F); ao = np.ones(len(V))
    hd = cb.b["pos"][cb.BI["Head"]][1]; low = np.clip((cb.q + .005 - V[:, 1]) / .11, 0, 1) if ossos_corpo else 0 * V[:, 1]
    w = np.zeros((len(V), 4)); w[:, 0] = 1 - low; w[:, 1] = low * np.clip(1 - (cb.q - .08 - V[:, 1]) / .10, 0, 1); w[:, 2] = 1 - w[:, 0] - w[:, 1]; return dict(P=V, N=N, UV=U, C=C, S=S * np.clip((cb.q + .06 - V[:, 1]) / .12, 0, 1), W=w, F=F)


if __name__ == "__main__":
    from pessoas import GENTE, estiliza
    PK, GE, OUT = sys.argv[1:4]; quais = sys.argv[4].split(",") if len(sys.argv) > 4 else None
    for sx, arq in (("m", "ronin"), ("f", "ronin_f")):
        cb = Cabeca(estiliza(pickle.load(open("%s/%s.pkl" % (PK, arq), "rb")))); f_ = OUT + "/mechas_%s.pkl" % sx; out = pickle.load(open(f_, "rb")) if quais and os.path.exists(f_) else {}
        for id_, nm in NOMES:
            if quais and id_ not in quais: continue
            j = penteado(cb, id_, sx == "f")
            if j: out[id_] = fecha(cb, j); print(sx, id_, len(j[0]), "pontos", len(j[1]), "triangulos", flush=True)
        pickle.dump(out, open(f_, "wb"))
        for pid, g in GENTE.items():
            if sx == "m" and g["sx"] == "m" and os.path.exists("%s/pessoa_%s.pkl" % (GE, pid)):
                m = pickle.load(open("%s/pessoa_%s.pkl" % (GE, pid), "rb")); c2 = Cabeca(cb.b, m["V"]); m["barbas"] = {i: fecha(c2, barba(c2, i, m), False) for i, _ in BARBAS}; pickle.dump(m, open("%s/pessoa_%s.pkl" % (GE, pid), "wb")); print(pid, {k: len(v["F"]) for k, v in m["barbas"].items()}, flush=True)
