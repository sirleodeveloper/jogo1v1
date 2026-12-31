"""As pessoas do jogo: cada uma com o proprio rosto, esculpido (morphs do MakeHuman, CC0). A pele e' foto (peles do MakeHuman, CC0) com marcas, rugas e barba pintadas por cima.
python pessoas.py ids|todos pasta_dos_pkl pasta_makehuman_data pasta_mhp saida
Traco: planos marcados, vinco avermelhado, sombrancelha grossa, olho com contorno. O corpo do pescoco para baixo e o cranio sao
iguais em cada sexo, para roupa e cabelo servirem em todos.  -> pessoa_<id>.pkl (malha) e pessoa_<id>.webp (pintura; alfa = couro cabeludo)"""
import sys, os, pickle, glob
import numpy as np, cv2
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import body
from cloth import tris, norms, lap, unit, sst, caster
from scipy.ndimage import gaussian_filter as gf
from scipy.spatial import cKDTree
RES = 2048; KP = RES / 1024
HV = .80  # parte da altura da textura que e' cabeca; embaixo ficam maos e olhos
# tracos comuns: osso aparente, face chupada, nariz reto e fino, sobrancelha baixa, olho aberto
COMUM = [("*cheek/#-cheek-bones-incr", .50), ("*cheek/#-cheek-volume-decr", .50), ("*cheek/#-cheek-inner-decr", .30), ("eyebrows/eyebrows-trans-forward", .55), ("*eyes/#-eye-scale-incr", .25), ("nose/nose-scale-horiz-decr", .30), ("nose/nose-scale-vert-incr", .25), ("nose/nose-scale-depth-incr", .45), ("nose/nose-greek-incr", .30),
         ("*eyes/#-eye-bag-decr", .4), ("*ears/#-ear-wing-decr", .5), ("head/head-fat-decr", .55), ("neck/neck-double-decr", .5)]
HOMEM = [("chin/chin-bones-incr", .55), ("chin/chin-prominent-incr", .35), ("eyebrows/eyebrows-angle-down", .50), ("eyebrows/eyebrows-trans-down", .35), ("neck/neck-scale-horiz-incr", .20), ("forehead/forehead-temple-decr", .25)]
MULHER = [("chin/chin-triangle", .35), ("chin/chin-width-decr", .25), ("chin/chin-height-decr", .35), ("chin/chin-bones-decr", .30), ("eyebrows/eyebrows-angle-up", .15), ("*eyes/#-eye-corner2-up", .35), ("mouth/mouth-scale-horiz-decr", .20), ("mouth/mouth-lowerlip-volume-incr", .35), ("mouth/mouth-upperlip-volume-incr", .30)]
A_, S_, C_ = "african", "asian", "caucasian"
# pele = cor base (sRGB) | labio | olho | barba = sombra de barba feita | idade = 0 jovem .. 1 velho | marcas
GENTE = {
 "kenji": dict(sx="m", mix=(.05, .80, .15), idade=.30, pele=(196, 150, 116), olho=(74, 48, 30), barba=.45, sob=(22, 17, 15), marcas=["corte_face"],
    tr=[("head/head-rectangular", .35), ("nose/nose-width2-decr", .3), ("nose/nose-hump-incr", .25), ("chin/chin-width-incr", .2), ("mouth/mouth-angles-down", .25), ("*eyes/#-eye-epicanthus-in", .3)]),
 "tadao": dict(sx="m", mix=(.03, .82, .15), idade=.85, pele=(184, 138, 104), olho=(60, 40, 28), barba=.25, sob=(70, 66, 62), marcas=["rugas"],
    tr=[("head/head-square", .45), ("nose/nose-width3-incr", .35), ("chin/chin-width-incr", .45), ("mouth/mouth-angles-down", .55), ("eyebrows/eyebrows-angle-down", .35), ("*eyes/#-eye-eyefold-down", .5), ("mouth/mouth-laugh-lines-in", .5)]),
 "eirik": dict(sx="m", mix=(.0, .0, 1.), idade=.45, pele=(214, 164, 138), olho=(120, 150, 165), barba=.50, sob=(112, 74, 40), marcas=["corte_olho"],
    tr=[("head/head-square", .55), ("nose/nose-scale-vert-incr", .25), ("nose/nose-hump-incr", .55), ("nose/nose-width1-incr", .4), ("chin/chin-width-incr", .55), ("chin/chin-height-incr", .3), ("forehead/forehead-trans-forward", .25)]),
 "kwame": dict(sx="m", mix=(1., .0, .0), idade=.30, pele=(104, 66, 44), olho=(58, 34, 20), barba=.35, sob=(20, 14, 12), marcas=[],
    tr=[("head/head-rectangular", .30), ("nose/nose-scale-horiz-incr", .75), ("nose/nose-width3-incr", .45), ("nose/nose-greek-decr", .30), ("nose/nose-scale-depth-decr", .35), ("nose/nose-scale-vert-decr", .25), ("mouth/mouth-upperlip-volume-incr", .3), ("chin/chin-width-incr", .35), ("chin/chin-prominent-incr", .3), ("mouth/mouth-lowerlip-volume-incr", .3)]),
 "rodrigo": dict(sx="m", mix=(.10, .0, .90), idade=.40, pele=(198, 146, 110), olho=(96, 74, 40), barba=.60, sob=(34, 24, 19), marcas=["corte_labio"],
    tr=[("head/head-diamond", .30), ("nose/nose-greek-incr", .45), ("nose/nose-point-down", .35), ("nose/nose-scale-depth-incr", .15), ("chin/chin-cleft-incr", .5), ("chin/chin-height-incr", .25), ("head/head-scale-horiz-decr", .20)]),
 "aiko": dict(sx="f", mix=(.02, .85, .13), idade=.15, pele=(216, 172, 142), olho=(66, 42, 28), barba=0, sob=(24, 18, 17), marcas=[],
    tr=[("head/head-oval", .30), ("nose/nose-width3-decr", .30), ("*eyes/#-eye-epicanthus-in", .25)]),
 "mei": dict(sx="f", mix=(.0, .90, .10), idade=.55, pele=(204, 158, 124), olho=(52, 34, 24), barba=0, sob=(40, 34, 32), marcas=["rugas_leves", "pinta"],
    tr=[("head/head-diamond", .40), ("nose/nose-hump-incr", .25), ("chin/chin-height-incr", .3), ("mouth/mouth-scale-horiz-incr", .2), ("mouth/mouth-angles-down", .3)]),
 "isolda": dict(sx="f", mix=(.0, .0, 1.), idade=.22, pele=(224, 178, 156), olho=(104, 138, 112), barba=0, sob=(116, 62, 36), marcas=["sardas"],
    tr=[("head/head-rectangular", .20), ("nose/nose-greek-incr", .35), ("nose/nose-point-up", .25), ("chin/chin-prominent-incr", .35), ("chin/chin-width-incr", .2)]),
 "zahra": dict(sx="f", mix=(.35, .0, .65), idade=.30, pele=(170, 118, 82), olho=(116, 84, 40), barba=0, sob=(20, 15, 14), marcas=["kohl", "tatuagem"],
    tr=[("head/head-oval", .35), ("nose/nose-hump-incr", .55), ("nose/nose-scale-depth-incr", .3), ("nose/nose-point-down", .2), ("*eyes/#-eye-scale-incr", .15)]),
 "makena": dict(sx="f", mix=(.92, .0, .08), idade=.25, pele=(116, 74, 50), olho=(54, 32, 20), barba=0, sob=(18, 13, 12), marcas=["corte_face_f"],
    tr=[("head/head-oval", .20), ("nose/nose-scale-horiz-incr", .45), ("nose/nose-width3-incr", .15), ("nose/nose-greek-decr", .20), ("nose/nose-scale-depth-decr", .25), ("chin/chin-prominent-incr", .3), ("forehead/forehead-nubian-incr", .25)]),
 "arjun": dict(sx="m", mix=(.18, .12, .70), idade=.35, pele=(158, 108, 76), olho=(64, 40, 24), barba=.55, sob=(22, 16, 14), marcas=["corte_face"],
    tr=[("head/head-oval", .35), ("nose/nose-hump-incr", .55), ("nose/nose-greek-incr", .30), ("nose/nose-point-down", .30), ("*eyes/#-eye-scale-incr", .15), ("chin/chin-width-incr", .30), ("chin/chin-prominent-incr", .20)]),
 "manu": dict(sx="m", mix=(.32, .50, .18), idade=.28, pele=(150, 100, 66), olho=(54, 34, 22), barba=.20, sob=(18, 13, 12), marcas=[],
    tr=[("head/head-square", .60), ("head/head-round", .25), ("nose/nose-scale-horiz-incr", .50), ("nose/nose-width3-incr", .30), ("chin/chin-width-incr", .60), ("mouth/mouth-lowerlip-volume-incr", .35), ("mouth/mouth-scale-horiz-incr", .25), ("forehead/forehead-trans-forward", .20)]),
 "bayar": dict(sx="m", mix=(.0, .97, .03), idade=.55, pele=(188, 134, 96), olho=(62, 42, 28), barba=.22, sob=(28, 22, 20), marcas=["rugas"],
    tr=[("head/head-round", .45), ("head/head-diamond", .35), ("nose/nose-width1-incr", .30), ("nose/nose-greek-decr", .25), ("*eyes/#-eye-eyefold-down", .45), ("*eyes/#-eye-epicanthus-in", .45), ("chin/chin-width-incr", .35), ("chin/chin-height-decr", .20)]),
 "farid": dict(sx="m", mix=(.08, .07, .85), idade=.70, pele=(190, 140, 106), olho=(84, 62, 36), barba=.55, sob=(58, 50, 46), marcas=["rugas"],
    tr=[("head/head-rectangular", .40), ("nose/nose-hump-incr", .75), ("nose/nose-scale-vert-incr", .30), ("nose/nose-point-down", .45), ("nose/nose-width1-incr", .20), ("mouth/mouth-laugh-lines-in", .40), ("chin/chin-height-incr", .30)]),
 "citlali": dict(sx="f", mix=(.10, .62, .28), idade=.25, pele=(168, 112, 78), olho=(50, 32, 20), barba=0, sob=(20, 15, 14), marcas=[],
    tr=[("head/head-round", .25), ("nose/nose-greek-incr", .45), ("nose/nose-hump-incr", .40), ("nose/nose-width3-incr", .20), ("mouth/mouth-scale-horiz-incr", .25), ("chin/chin-width-incr", .20), ("forehead/forehead-temple-decr", .20)]),
 "leila": dict(sx="f", mix=(.10, .05, .85), idade=.20, pele=(202, 152, 120), olho=(92, 104, 66), barba=0, sob=(26, 19, 17), marcas=["kohl", "pinta"],
    tr=[("head/head-oval", .45), ("nose/nose-hump-incr", .30), ("nose/nose-greek-incr", .25), ("*eyes/#-eye-scale-incr", .20), ("chin/chin-triangle", .20), ("mouth/mouth-upperlip-volume-incr", .20)]),
 "astrid": dict(sx="f", mix=(.0, .0, 1.), idade=.72, pele=(216, 170, 148), olho=(110, 142, 164), barba=0, sob=(150, 132, 112), marcas=["rugas", "corte_olho"],
    tr=[("head/head-square", .35), ("nose/nose-scale-vert-incr", .20), ("nose/nose-width1-incr", .20), ("chin/chin-width-incr", .35), ("chin/chin-prominent-incr", .35), ("mouth/mouth-angles-down", .30)]),
 "nandi": dict(sx="f", mix=(1., .0, .0), idade=.35, pele=(88, 56, 40), olho=(48, 28, 18), barba=0, sob=(16, 12, 11), marcas=[],
    tr=[("head/head-round", .30), ("nose/nose-scale-horiz-incr", .60), ("nose/nose-width3-incr", .40), ("nose/nose-scale-depth-decr", .30), ("mouth/mouth-upperlip-volume-incr", .30), ("mouth/mouth-lowerlip-volume-incr", .35), ("chin/chin-width-incr", .25), ("*eyes/#-eye-scale-incr", .10)]),
}


def estiliza(b):
    """proporcao do traco: cranio e rosto mais estreitos, do olho ao queixo um pouco mais comprido. Vale para o molde (roupa, elmo) e para todos"""
    if b.get("estilo"): return b
    BI = {x[0]: i for i, x in enumerate(b["BONES"])}; V = b["V"] = b["V"].copy(); h = b["pos"][BI["Head"]]; q_ = b["quads"]["body"]; i_ = [p for f in q_ for p in f]; vt = b["VT"][[j for _, j in i_]]; ch = V[i_[int(np.argmin(np.hypot(vt[:, 0] - .957, vt[:, 1] - .4829)))][0]][1]; ey = b["topY"] - .108; w = sst(ch - .060, ch - .005, V[:, 1] + .30 * np.clip(-V[:, 2] + .02, 0, .12)) * (np.abs(V[:, 0]) < .14); fem = b["pos"][BI["UpArmL"]][0] < .185
    V[:, 0] *= 1 - w * (.075 + .045 * sst(ey - .015, ch + .01, V[:, 1])); V[:, 2] -= w * .0; dy = .011 * sst(ey + .01, ch, V[:, 1]) * w * sst(-.01, .05, V[:, 2]); V[:, 1] -= dy; b["q"] = ch - .011; b["estilo"] = 1; b.pop("soft", None); return b


def escultura(pid, D, base):
    g = GENTE[pid]; sexo = "male" if g["sx"] == "m" else "female"
    L = COMUM + (HOMEM if g["sx"] == "m" else MULHER) + g["tr"]
    ns_mix = tuple((n, k) for n, k in zip((A_, S_, C_), g["mix"]))
    # os tracos deste rosto entram no lugar dos de fabrica
    b = estiliza(body.load(D, sexo, mix=ns_mix, face=1., old=.12 + .75 * g["idade"], faces={"both": L, "male": [], "female": []}))
    BI = {x[0]: i for i, x in enumerate(b["BONES"])}; V0 = base["V"]; h = BI["Head"]
    # encaixa pelo osso da cabeca e pela altura do olho
    A = b["V"]; t = base["pos"][h] - b["pos"][h]; k = (base["topY"] - base["pos"][h][1]) / (b["topY"] - b["pos"][h][1])
    P = (A - b["pos"][h]) * k + base["pos"][h]
    wn = base["W"]; w = sst(base["q"] - .055, base["q"] - .012, V0[:, 1] + .35 * np.clip(-V0[:, 2] + .03, 0, .1)) * (np.abs(V0[:, 0]) < .13)
    eye = base["topY"] - .108; zc = base["pos"][h][2] + .008
    # cranio comum: acima da testa e atras das orelhas nada muda
    cr = np.maximum(sst(eye + .034, eye + .062, V0[:, 1] - .10 * np.clip(V0[:, 2] - zc - .05, 0, .1)), sst(zc - .005, zc - .045, V0[:, 2]) * sst(base["q"] - .02, base["q"] + .02, V0[:, 1]))
    w = w * (1 - cr); V = V0 + (P - V0) * w[:, None]
    F = tris([tuple(v for v, _ in q) for q in base["quads"]["body"]]); L_ = lap(len(V), F); m = (w > .02) & (w < .98)
    for _ in range(6): V[:len(L_.indptr) - 1] = np.where(m[:, None], .5 * V + .5 * (L_ @ V), V)
    return V, F, BI, g


def selecao(V, F, base, BI):
    """pele que aparece: cabeca, pescoco, colo, antebraco e mao"""
    W = base["W"]; c = V[F].mean(1); w = W[F].mean(1); J = lambda n: base["pos"][BI[n]]
    k = (w[:, BI["Head"]] + w[:, BI["Neck"]] > .35) | ((c[:, 2] > 0) & (c[:, 1] > 1.185) & (np.abs(c[:, 0]) < np.clip((c[:, 1] - 1.235) / .2, 0, 1.2) * .056 + .040)) | ((c[:, 1] > 1.412) & (np.abs(c[:, 0]) < .105))
    for s, sg in (("L", 1), ("R", -1)):
        a, h = J("LoArm" + s), J("Hand" + s); k |= ((c - a) @ (h - a) / ((h - a) @ (h - a)) > .40) & (c[:, 0] * sg > .2) & (c[:, 1] > .8)
    return k


def olhos(V, base, mhp):
    """centro e raio de cada globo, e a palpebra que o cobre"""
    P, vt, F3, I = body.mhclo(V, os.path.join(mhp, "sys/eyes/high-poly")); out = {}
    for s, sg in (("L", 1), ("R", -1)):
        q = P[P[:, 0] * sg > 0]; A = np.c_[2 * q, np.ones(len(q))]; r = np.linalg.lstsq(A, (q ** 2).sum(1), rcond=None)[0]; c = r[:3]; out[s] = (c, float(np.median(np.linalg.norm(q - c, axis=1))))
    return out


def globo(c, r, sg):
    """calota da frente do olho; uv plana, para o desenho nao rodar"""
    n, m = 9, 24; P = [c + [0, 0, r]]; U = [(0, 0)]
    for i in range(1, n):
        a = i / (n - 1) * 1.45
        for j in range(m): t = 2 * np.pi * j / m; d = np.array([np.sin(a) * np.cos(t), np.sin(a) * np.sin(t), np.cos(a)]); P.append(c + d * r * (1 + .035 * np.exp(-(a / .40) ** 4))); U.append((a / 1.45 * np.cos(t), a / 1.45 * np.sin(t)))
    F = [(0, 1 + j, 1 + (j + 1) % m) for j in range(m)] + [t for i in range(n - 2) for j in range(m) for t in ((1 + i * m + j, 1 + (i + 1) * m + j, 1 + (i + 1) * m + (j + 1) % m), (1 + i * m + j, 1 + (i + 1) * m + (j + 1) % m, 1 + i * m + (j + 1) % m))]
    P = np.array(P); ang = -.045 * sg; R = np.array([[np.cos(ang), 0, np.sin(ang)], [0, 1, 0], [-np.sin(ang), 0, np.cos(ang)]]); return (P - c) @ R.T + c, np.array(F), np.array(U)


def raster(UV, F, atts, res):
    """espalha atributos dos vertices pelos pontos da textura"""
    H = np.zeros((res, res, sum(a.shape[1] for a in atts)), np.float32); M = np.zeros((res, res), bool); A = np.concatenate(atts, 1); T = UV * [res, res] - .5
    for f in F:
        t = T[f]; x0, y0 = np.floor(t.min(0)).astype(int); x1, y1 = np.ceil(t.max(0)).astype(int) + 1; x0, y0 = max(x0, 0), max(y0, 0); x1, y1 = min(x1, res), min(y1, res)
        if x1 <= x0 or y1 <= y0: continue
        d = (t[1, 0] - t[0, 0]) * (t[2, 1] - t[0, 1]) - (t[2, 0] - t[0, 0]) * (t[1, 1] - t[0, 1])
        if abs(d) < 1e-9: continue
        X, Y = np.meshgrid(np.arange(x0, x1), np.arange(y0, y1)); a = ((X - t[0, 0]) * (t[2, 1] - t[0, 1]) - (t[2, 0] - t[0, 0]) * (Y - t[0, 1])) / d; b = ((t[1, 0] - t[0, 0]) * (Y - t[0, 1]) - (X - t[0, 0]) * (t[1, 1] - t[0, 1])) / d
        e = .02; on = (a >= -e) & (b >= -e) & (a + b <= 1 + e)
        if not on.any(): continue
        a, b = a[on][:, None], b[on][:, None]; q = A[f]; v = q[0] * (1 - a - b) + q[1] * a + q[2] * b; yy, xx = Y[on], X[on]
        z = v[:, -1]; k = ~M[yy, xx] | (z > H[yy, xx, -1]); H[yy[k], xx[k]] = v[k]; M[yy[k], xx[k]] = True
    return H, M


def cheio(H, M, it=60):
    """sangria: o que esta' fora da malha copia o vizinho"""
    from scipy.ndimage import distance_transform_edt as edt
    i = edt(~M, return_distances=False, return_indices=True); return H[i[0], i[1]]


def lacos(F, V):
    """bordas soltas da malha, cada uma como uma volta ordenada"""
    e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); s = {(a, b) for a, b in e.tolist()}; nx = {a: b for a, b in s if (b, a) not in s}; out = []
    while nx:
        a, b = nx.popitem(); l = [a]
        while b != l[0] and b in nx: l.append(b); b = nx.pop(b)
        out.append(np.array(l))
    return out


TOPO = lambda base: (base["topY"] + .012, base["topY"] - .062, base["q"] - .008, 1.215)  # alto, testa, queixo, colo


def mapa(P0, vt, base, BI):
    """uv da pintura: cilindro em volta da cabeca, mais ponto no rosto; maos e antebracos na faixa de baixo (direita = espelho)"""
    zc = base["pos"][BI["Head"]][2] + .012; x, y, z = P0.T; th = np.arctan2(x, z - zc) / np.pi; a = .9
    u = .5 + .5 * (1 + a) * th / (1 + a * np.abs(th)); v = np.interp(-y, [-q for q in TOPO(base)], [0, .10 * HV, .74 * HV, HV * .995]); return np.stack([u, v], 1)


def curva(P, pts, larg, n=60):
    """distancia assinada (x,y) a uma linha desenhada: t ao longo dela, d para cima, meia largura"""
    from scipy.interpolate import CubicSpline
    q = np.array(pts, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; t = np.linspace(0, 1, n); C = CubicSpline(s / s[-1], q)(t); T = unit(np.gradient(C, axis=0)); N_ = np.stack([-T[:, 1], T[:, 0]], 1)
    d, i = cKDTree(C).query(P); return t[i], np.einsum("ij,ij->i", P - C[i], N_[i]), np.interp(t[i], np.linspace(0, 1, len(larg)), larg), d


def ruido(sh, sig, sd):
    r = gf(np.random.default_rng(sd).random(sh).astype(np.float32), np.multiply(sig, KP), mode="wrap"); return (r - r.mean()) / r.std()


def pinta(pid, m, base, BI, mhp):
    """m: P N curva ao plano rosto P0 (tudo por ponto da textura) -> RGBA 0..1"""
    g = GENTE[pid]; fem = g["sx"] == "f"; H = m["H"]; P, N, cv, ao, NP, mh, P0 = (H[..., a:b] for a, b in ((0, 3), (3, 6), (6, 7), (7, 8), (8, 11), (11, 13), (13, 16))); cv, ao = cv[..., 0], ao[..., 0]; x, y, z = P[..., 0], P[..., 1], P[..., 2]; ax = np.abs(x); sh = x.shape
    rosto = np.zeros(sh, bool); rosto[:int(RES * HV)] = True; E = {k: v[0] for k, v in m["olhos"].items()}; r = m["olhos"]["L"][1]; ey = E["L"][1]; ex = abs(E["L"][0]); ez = E["L"][2]; ch = base["q"]
    Ptop = base["topY"]; seam = m["boca"]; my = seam[:, 1].mean(); mw = np.abs(seam[:, 0]).max(); mz = seam[:, 2].max(); nose = m["nariz"]; I = g["idade"]
    c = np.ones(sh + (3,), np.float32) * (np.array(g["pele"], np.float32) / 255); esc = 1 - np.mean(g["pele"]) / 255
    FO = .42  # a foto ja' tem sombra e cor: a pintura so' reforca
    mult = lambda c, k, col: c * (1 - FO * k[..., None] * (1 - np.array(col, np.float32)))
    c = c * m["foto"]
    mix = lambda c, k, col: c * (1 - k[..., None]) + k[..., None] * np.array(col, np.float32)
    bola = lambda a, s: np.exp(-(((P - np.array(a)) / np.array(s)) ** 2).sum(-1))
    # zonas de cor: testa amarelada, meio do rosto rosado, queixo frio
    ruge = sum(bola([sg * .043, ey - .032, ez + .005], [.022, .017, .04]) for sg in (1, -1)) * .55 + bola(nose, [.013, .012, .02]) * .75 + sst(.062, .078, ax) * rosto * (np.abs(y - ey + .012) < .05) * .6
    c = mult(c, np.clip(ruge, 0, 1) * (.8 if fem else .7), (1.02, .84, .82)); c = mult(c, sst(ey + .025, ey + .055, y) * rosto * .5, (1.03, 1.0, .92)); c = mult(c, sst(ey - .055, ch, y) * sst(ez - .05, ez, z) * rosto * (.0 if fem else .7), (.92, .95, .98))
    # luz pintada: planos largos virados para o alto e para a frente
    L = unit(np.array([0, .62, .78])); q = np.where(rosto & (y > ch - .01), .55, 0)[..., None]; pl = (NP * q + N * (1 - q)) @ L; pl = np.clip((pl - .35) / .65, -1, 1); k = .45 + .55 * sst(ch - .03, ch + .01, y)
    c = mult(c, np.clip(-pl + .25, 0, 1) * .60 * k, (.64, .46, .42)); c = c * (1 + (np.clip(pl - .30, 0, 1) * .07 * k)[..., None] * np.array([1.0, .98, .92]))
    # vinco e quina: e' o que da' cara de escultura
    fundo = np.clip(-cv * 1.5 - .08, 0, 1) ** .8; quina = np.clip(cv * 1.2 - .10, 0, 1)
    c = mult(c, np.clip((1 - ao) * 1.05 - .12, 0, 1) * .85, (.46, .24, .20)); c = mult(c, fundo * .80, (.40, .21, .18)); c = c * (1 + (quina * .10)[..., None])
    # olho: orbita escura, contorno da palpebra, canto avermelhado
    for s, sg in (("L", 1), ("R", -1)):
        o = E[s]; dx, dy = (x - o[0]) * sg, y - o[1]; orb = np.exp(-(dx / .023) ** 2 - ((dy - .004) / .0135) ** 2) * (z > ez - .02); c = mult(c, np.clip(orb, 0, 1) * (.62 if "kohl" not in g["marcas"] else .8), (.55, .36, .34))
        sulco = np.exp(-(((dy - .0118 + 9 * dx ** 2) / .0014) ** 2) - (dx / .0165) ** 4) * (z > ez); c = mult(c, sulco * .55, (.40, .22, .20))
        saco = np.exp(-(((dy + .0135 - 8 * dx ** 2 + .10 * dx) / .0016) ** 2) - ((dx - .001) / .013) ** 4) * (z > ez); c = mult(c, saco * (.18 + .55 * I), (.55, .36, .34))
        d = m["pal"][s]; alto = sst(-.002, .003, dy - .25 * dx); c = mix(c, np.exp(-(d / (.0011 + (.0011 if fem else .0005) * alto + (.0014 if "kohl" in g["marcas"] else 0))) ** 2) * rosto * (z > ez - .012) * ((.80 if fem else .60) * alto + (.22 if "kohl" not in g["marcas"] else .85) * (1 - alto)), (.075, .045, .045))
        if fem: # delineado puxado para fora
            t, dd, w, _ = curva(np.stack([dx, dy], -1).reshape(-1, 2), [(.012, .0035), (.0165, .0040), (.0215, .0072)], [.0010, .0014, .0002]); c = mix(c, (sst(1.4, .5, np.abs(dd) / w) * (t > 0) * (t < 1)).reshape(sh) * (z > ez - .03) * (.6 if "kohl" in g["marcas"] else 0), (.09, .05, .05))
    # labios, pela foto do molde: a mesma pele tem a boca sempre no mesmo lugar
    lab = m["labio"]; tom = np.array(g["pele"], np.float32) / 255 * (np.array([.86, .60, .58]) if esc < .55 else np.array([.92, .72, .70])); c = c * (1 - (lab * (.45 if fem else .22))[..., None]) + (lab * (.45 if fem else .22))[..., None] * tom * (np.clip(.86 + .9 * (N[..., 1:2]) * .35 + .10, .6, 1.25))
    dm = m["dboca"]; c = mix(c, np.exp(-(dm / .0011) ** 2) * (z > mz - .025) * .75, (.16, .07, .06)); c = mult(c, np.exp(-((y - my + .0155) / .0032) ** 2 - (x / .013) ** 2) * (z > mz - .02) * .45, (.55, .36, .34))
    brl = np.exp(-((y - my + .0062) / .0016) ** 2 - (x / .010) ** 2) * (z > mz - .015); c = c + (brl * .10 * (1 if fem else .5))[..., None]
    # rugas: riscos finos que so' aparecem com a idade
    ris = []; f_ = I if not fem else I * .75
    for sg in (1, -1):
        ris += [([(sg * .0165, nose[1] + .006), (sg * .0255, my + .012), (sg * .0285, my - .004)], [.0004, .0011, .0003], (.0 if fem else .05) + .45 * f_ ** 1.3), ([(sg * (mw + .001), my - .001), (sg * (mw + .004), my - .012)], [.0009, .0002], (.0 if fem else .08) + .5 * f_ ** 1.3)]
        if f_ > .4: ris += [([(sg * (ex + .020), ey + a), (sg * (ex + .031), ey + a * 2.6 + .001)], [.0006, .0001], f_ * .55) for a in (.0045, .0005, -.0035)]
        ris += [([(sg * .0055, ey + .010), (sg * .0042, ey + .026)], [.0003, .0008, .0002], .02 + .7 * f_ ** 1.3)]
    if f_ > .4: ris += [([(a - w, ey + h - .0015), (a - w * .3, ey + h + .0012), (a + w * .4, ey + h + .0004), (a + w, ey + h - .0020)], [.0001, .0008, .0007, .0001], (f_ - .2) * .9) for a, w, h in ((.003, .026, .043), (-.007, .019, .0505), (.012, .014, .0520), (.002, .022, .0585))]
    Q = np.stack([x, y], -1).reshape(-1, 2); fr = (rosto & (z > ez - .045)).reshape(-1)
    for pts, w, k in ris:
        t, d, h, _ = curva(Q, pts, w); h = h * 1.25; q = np.exp(-(d / h) ** 2) * ((t > 0) & (t < 1)) * fr; q2 = np.exp(-((d + h * 2.2) / (h * 2)) ** 2) * ((t > 0) & (t < 1)) * fr; c = mult(c, q.reshape(sh) * k, (.45, .27, .25)); c = c * (1 + (q2.reshape(sh) * k * .08)[..., None])
    # barba feita: azulada, com risco de pincel
    if g["barba"]:
        up = sst(my + .030, my + .008, y - .42 * np.maximum(0, ax - .030) + ruido(sh, (6, 1), 31) * .0016); B = up * sst(ch - .045, ch - .015, y) * sst(ez - .100, ez - .035, z + .25 * (y - my)) * rosto * (1 - lab); B *= 1 - .8 * np.exp(-((y - my + .018) / .006) ** 2 - ((ax - .012) / .006) ** 2); c = mix(c, np.clip(gf(B, 3 * KP) * g["barba"] * (.62 + .10 * ruido(sh, (3, .8), 4)), 0, .8), np.array(g["sob"]) / 255 * .8 + .06)
    # sobrancelha: massa unica com fios marcados
    for sg in (1, -1):
        a = .0015 if fem else 0; e_ = ey + .0165 + (.0030 if fem else .0005); q = [(sg * .0105, e_ - (.0012 if fem else .0032)), (sg * .024, e_ + (.0024 if fem else .0020)), (sg * .0385, e_ + (.0052 if fem else .0050)), (sg * .0510, e_ - .0005 + a)]; w = [.0022, .0033, .0027, .0005] if fem else [.0034, .0046, .0038, .0008]
        t, d, h, dd = curva(Q, q, w); d = d * sg; rg = np.random.default_rng(17 + (sg > 0)); fio = np.zeros(len(t)); r1 = ruido(sh, 3, 9).reshape(-1) * .35
        for q_, (nf, inc) in enumerate(((58, 1.9), (71, 2.6), (47, 1.2))):  # tres camadas de fios inclinados, cada um com forca e comprimento proprios
            u_ = t * nf + d / h * inc + r1 + q_ * .37; i_ = np.floor(u_).astype(int) % 997; v_ = rg.random(997)[i_]; l_ = rg.uniform(.55, 1.25, 997)[i_]; fio = np.maximum(fio, np.exp(-((u_ % 1 - .5) / .24) ** 2) * (.45 + .55 * v_) * sst(l_, l_ - .35, np.abs(d) / h))
        k = sst(1.3, .6, np.abs(d) / h) * ((t > .0) & (t < 1)) * fr * sst(.0, .16, t) * sst(1., .85, t); c = mix(c, (k * .30 + .72 * fio * k ** .4).reshape(sh), np.array(g["sob"]) / 255 * .85)
    M = g["marcas"]; cort = lambda c, pts, w=.0011: None
    def cicatriz(c, pts, w):
        t, d, h, _ = curva(Q, pts, [w * .3, w, w, w * .2]); on = ((t > 0) & (t < 1)) * fr; q = (np.exp(-(d / h) ** 2) * on).reshape(sh); s_ = (np.exp(-((np.abs(d) - h * 1.9) / (h * .8)) ** 2) * on).reshape(sh); c = mult(c, s_ * .45, (.70, .42, .38)); return mix(c, q * .42 * (.75 + .35 * ruido(sh, 5, 41)).clip(.2, 1.2), np.array(g["pele"]) / 255 * [1.02, .84, .80] + .03)
    if "corte_face" in M: c = cicatriz(c, [(.030, ey - .020), (.040, ey - .036), (.046, ey - .054)], .0013)
    if "corte_face_f" in M: c = cicatriz(c, [(-.026, ey - .024), (-.044, ey - .030)], .0011)
    if "corte_olho" in M: c = cicatriz(c, [(-ex + .007, ey + .040), (-ex + .001, ey + .015), (-ex - .003, ey - .014), (-ex - .005, ey - .034)], .0015)
    if "corte_labio" in M: c = cicatriz(c, [(.012, my + .016), (.0145, my + .002), (.013, my - .010)], .0011)
    if "pinta" in M: c = mix(c, np.exp(-(((x + .021) ** 2 + (y - my + .012) ** 2) / .0011 ** 2)) * (z > ez - .02) * .8, (.16, .09, .07))
    if "sardas" in M:
        rg = np.random.default_rng(5); pt = np.stack([rg.normal(0, .032, 260), ey - .020 + rg.normal(0, .011, 260)], 1); d, i = cKDTree(pt).query(Q); rr = rg.uniform(.0004, .0010, 260)[i]; c = mix(c, (np.exp(-(d / rr) ** 2) * fr).reshape(sh) * .42, (.55, .30, .19))
    if "tatuagem" in M: # riscos e pontos no queixo, como os das mulheres amazigh
        q = np.zeros(sh)
        for px in (-.0035, 0, .0035): q = np.maximum(q, sst(.0009, .0004, np.abs(x - px)) * sst(my - .019, my - .021, y) * sst(my - .030, my - .028, y))
        for px in (-.0085, .0085): q = np.maximum(q, sst(.0013, .0007, np.hypot(x - px, y - my + .024)))
        c = mix(c, q * (z > ez - .01) * .62, (.13, .20, .24))
    # maos: no' dos dedos e pontas mais quentes
    if not rosto.all():
        k = ~rosto; c = np.where(k[..., None], mult(c, np.clip(quina * 1.2, 0, 1) * .5, (1.06, .84, .80)), c)
    # pincelada larga: nada fica chapado
    b = 0 * ruido(sh, (2.2, 9), 11) + ruido(sh, (14, 5), 12) * .3; b = b + ruido(sh, (.8, .8), 13) * .45 + ruido(sh, (3.2, 2.6), 15) * .45; c = c * (1 + (b * .020)[..., None] * np.array([1, .9, .8]))
    # risco do cabelo rente (alfa)
    x0, y0, z0 = P0[..., 0], P0[..., 1], P0[..., 2]; zc = base["pos"][BI["Head"]][2] + .012; th = np.abs(np.degrees(np.arctan2(x0, z0 - zc))); e0 = Ptop - .108
    yh = e0 + np.interp(th, [0, 18, 38, 52, 60, 78, 90, 104, 118, 150, 180], [.074, .076, .068, .048, .030, -.004, -.004, .020, -.035, -.075, -.080]); a = sst(-.004, .006, y0 - yh + ruido(sh, (7, 1.2), 21) * .0016) * rosto
    return np.dstack([np.clip(c, 0, 1), np.clip(a, 0, 1)])


def olho_pintado(cor, n=384):
    """esclera acinzentada com sombra da palpebra, iris com aro escuro e o reflexo ja' pintado"""
    y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; r = np.hypot(x, y); c = np.ones((n, n, 3)) * [.80, .755, .72]; c *= (1 - .42 * sst(.25, .95, r))[..., None] * np.array([1, .97, .95]); R = .385
    cor = np.array(cor) / 255; a = np.arctan2(y, x); fib = .5 + .5 * np.sin(a * 34 + 2 * np.sin(a * 7)); ir = cor * (.62 + .75 * sst(-.6, 1, y / R)[..., None]) * (.86 + .24 * fib[..., None] * sst(.3, .9, r / R)[..., None]); ir = ir * (1 - .78 * sst(.76, 1.0, r / R))[..., None]; ir = np.where((r / R < .46)[..., None], .025, ir)
    k = sst(R + .018, R - .018, r)[..., None]; c = c * (1 - k) + ir * k; c *= (1 - .50 * sst(.05, -.55, y))[..., None]  # y para baixo: palpebra faz sombra em cima
    c = c + (np.exp(-(((x + .13) ** 2 + (y + .15) ** 2) / .055 ** 2)) * .75)[..., None]; return np.clip(c, 0, 1)


def malha(pid, D, PK, mhp, OUT):
    sx = GENTE[pid]["sx"]; base = pickle.load(open("%s/%s.pkl" % (PK, "ronin" if sx == "m" else "ronin_f"), "rb")); base = estiliza(base); V, F, BI, g = escultura(pid, D, base); nb = 13380
    # tira o ceu da boca e o fundo do olho: ficam as bordas certas da palpebra e do labio
    fq = [q for q in base["quads"]["body"]]; Q3 = np.array([(q[0], q[a], q[a + 1]) for q in fq for a in (1, 2)]); vt = base["VT"][Q3[..., 1]].mean(1) * [1, -1] + [0, 1]; dentro = ((vt[:, 0] > .752) & (vt[:, 1] > .858)) | ((vt[:, 0] < .16) & (vt[:, 1] > .36) & (vt[:, 1] < .46))
    Q3 = Q3[~dentro]; Q3 = Q3[selecao(base["V"], Q3[..., 0], base, BI)]; GV = Q3[..., 0]; u, inv = np.unique(Q3.reshape(-1, 2), axis=0, return_inverse=True); FF = inv.reshape(-1, 3); iv = u[:, 0]
    O = olhos(V, base, mhp); La = [l for l in lacos(GV, V) if V[l][:, 1].min() > base["q"] and len(l) > 8]; La.sort(key=lambda l: V[l][:, 1].mean()); print(pid, "bordas", [(len(l), np.round(V[l].mean(0), 3).tolist()) for l in La]); boca = V[La[0]]; pal = {("L" if V[l][:, 0].mean() > 0 else "R"): V[l] for l in La[1:3]}
    NV = norms(V, F); lp = lap(len(V), F); cv = np.zeros(len(V)); ed = np.sqrt(np.maximum(np.asarray((lp @ (V ** 2)) - (lp @ V) ** 2).sum(1), 1e-10)); ed = np.maximum(.5 * ed + .5 * (lp @ ed), .0012)
    for it, k in ((1, .5), (3, .5)):
        S = V.copy()
        for _ in range(it): S = lp @ S if it == 1 else .5 * S + .5 * (lp @ S)
        cv += k * np.einsum("ij,ij->i", NV, V - S) / ed * 1.25 / it ** .8
    cv = .6 * cv + .4 * (lp @ cv)
    # sombra que mora nos cantos
    import mathutils; b_ = caster([(V, F)]); ids = np.unique(iv); ao = np.ones(len(V)); dirs = unit(np.random.default_rng(2).normal(size=(40, 3)))
    for i in ids:
        n = NV[i]; o = mathutils.Vector(V[i] + n * .0012); s_ = t_ = 0.
        for r in dirs:
            c = float(r @ n)
            if c < 0: r, c = -r, -c
            t_ += c; h = b_.ray_cast(o, mathutils.Vector(r), .045); s_ += c * (1. if h[0] is None else h[3] / .045 * .6)
        ao[i] = s_ / t_
    ao = .5 * ao + .5 * (lp @ ao); ao = np.clip((ao - .25) / .70, 0, 1)
    # planos: a normal de uma versao com poucos triangulos
    import fast_simplification as fs; hd = F[(base["W"][F].mean(1)[:, [BI["Head"], BI["Neck"]]].sum(1) > .5)]; uu, ii = np.unique(hd, return_inverse=True); p, f = fs.simplify(V[uu].astype(np.float32), ii.reshape(-1, 3).astype(np.int32), target_reduction=1 - 620 / len(hd)); pb = mathutils.bvhtree.BVHTree.FromPolygons(p.tolist(), f.tolist()) if hasattr(mathutils, "bvhtree") else caster([(p, f)]); fn = unit(np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]])); NP = NV.copy()
    for i in ids:
        if V[i][1] > base["q"] - .03 and abs(V[i][0]) < .13: q = fn[pb.find_nearest(mathutils.Vector(V[i]))[2]]; NP[i] = q if q @ NV[i] > .1 else NV[i]
    NP = unit(.55 * NP + .45 * (lp @ NP))
    # uv nova
    P0 = base["V"][iv]; W = base["W"][iv]; mh = base["VT"][u[:, 1]] * [1, -1] + [0, 1]; uv = mapa(P0, mh, base, BI); arm = (np.abs(P0[:, 0]) > .2); R = P0[:, 0] < 0
    mao = arm & (mh[:, 1] > .6); m2 = mh.copy(); m2[mao & R, 0] = 1.125 - m2[mao & R, 0]; ant = arm & ~mao; m2[ant & R, 0] = .7628 - m2[ant & R, 0]; b1 = .99 - HV
    uv[mao] = (m2[mao] - [.569, .803]) / [.197, .188] * [b1, b1] + [.005, HV + .005]; uv[ant] = (m2[ant] - [.600, .085]) / [.155, .165] * [b1, b1] + [b1 + .015, HV + .005]
    # triangulo que atravessa a nuca (costura do cilindro): vertice repetido do outro lado
    fu = uv[FF]; cr = (fu[..., 0].max(1) - fu[..., 0].min(1) > .5) & ~arm[FF].any(1); ex, exi = [], {}; FF = FF.copy()
    for t in np.nonzero(cr)[0]:
        for k in range(3):
            i = FF[t, k]
            if uv[i, 0] < .5: j = exi.setdefault(i, len(iv) + len(ex)); FF[t, k] = j; (ex.append(i) if j == len(iv) + len(ex) else None)
    e = np.array(ex, int); iv2 = np.r_[iv, iv[e]] if len(e) else iv; uv = np.vstack([uv, uv[e] + [1, 0]]) if len(e) else uv; mh = np.vstack([mh, mh[e]]) if len(e) else mh; P0 = base["V"][iv2]
    lado = ~(np.abs(P0[FF].mean(1)[:, 0]) > .2) | (P0[FF].mean(1)[:, 0] > 0); key = np.where(np.abs(P0[:, 0]) > .2, 1., np.hypot(V[iv2][:, 0], V[iv2][:, 2] - base["pos"][BI["Head"]][2]))[:, None]
    H, M = raster(uv, FF[lado], [V[iv2], NV[iv2], cv[iv2, None], ao[iv2, None], NP[iv2], mh, P0, key], RES); H = cheio(H, M)
    def dist(l): C = np.vstack([l, l[:1]]); C = np.concatenate([C[:-1] + (C[1:] - C[:-1]) * t for t in np.linspace(0, 1, 6)[:-1]]); return cKDTree(C).query(H[..., :3].reshape(-1, 3))[0].reshape(RES, RES)
    ph = cv2.imread(glob.glob(mhp + "/sys/skins/young_caucasian_female/*.png")[0]).astype(np.float32); lb = cv2.cvtColor(ph / 255, cv2.COLOR_BGR2LAB); q = (H[..., 11:13] * [ph.shape[1], ph.shape[0]]).astype(np.float32); a_ = cv2.remap(cv2.GaussianBlur(lb[..., 1] - .4 * lb[..., 2], (0, 0), 2), q[..., 0], q[..., 1], cv2.INTER_LINEAR)
    dm = dist(boca); pele = np.median(a_[(dm > .020) & (dm < .03)]); lab = sst(3.0, 8.5, a_ - pele) * (dm < .017); lab = gf(lab.astype(np.float32), 1.2 * KP)
    # pele de foto: mistura das peles do MakeHuman pela origem e idade; so' a variacao em volta do tom medio, o tom continua o da pessoa
    I_ = g["idade"]; gn = "male" if sx == "m" else "female"; ft = 0.
    for et, ke in zip((A_, S_, C_), g["mix"]):
        for ida, ki in (("young", np.clip(1 - I_ / .5, 0, 1)), ("middleage", 1 - abs(I_ - .5) / .5), ("old", np.clip(I_ / .5 - 1, 0, 1))):
            if ke * ki < .08: continue
            e = cv2.imread([f for f in sorted(glob.glob("%s/sys/skins/%s_%s_%s/*.png" % (mhp, ida, et, gn)))][0]).astype(np.float32)[..., ::-1] / 255; q = (H[..., 11:13] * [e.shape[1], e.shape[0]]).astype(np.float32); e = cv2.remap(e, q[..., 0], q[..., 1], cv2.INTER_CUBIC); md = np.median(e[(dm > .02) & (dm < .05)], 0); ft = ft + ke * ki * np.log(np.clip(e / md, .12, 2.2))
            print("  foto", ida, et, round(ke * ki, 2))
    ft = np.exp(ft).astype(np.float32); fi = cv2.GaussianBlur(ft, (0, 0), 3 * KP); ft = np.clip(fi * (ft / fi) ** 1.35, .1, 1.8)
    on = V[:, 1] < O["L"][0][1] - .01; on &= V[:, 1] > boca[:, 1].mean() + .01; on &= np.abs(V[:, 0]) < .01; nz = V[np.nonzero(on)[0][np.argmax(V[on][:, 2])]]
    img = pinta(pid, dict(H=H, olhos=O, boca=boca, pal={s: dist(l) for s, l in pal.items()}, dboca=dm, foto=ft, nariz=nz, labio=lab), base, BI, mhp)
    # globos na mesma malha e na mesma pintura
    n = 384; x0, y0 = int(RES * .42), int(RES * HV) + 6; img[y0:y0 + n, x0:x0 + n, :3] = olho_pintado(g["olho"], n); img[int(RES * HV):, :, 3] = 0
    PP, NN, UU, WW, CC, k = [V[iv2]], [NV[iv2]], [uv], [base["W"][iv2]], [np.stack([.45 + .55 * ao[iv2], np.zeros(len(iv2))], 1)], len(iv2); FA = [FF]
    for s, sg in (("L", 1), ("R", -1)):
        c, r = O[s]; p, f, q = globo(c, r * .995, sg); PP.append(p); NN.append(unit(p - c)); UU.append((np.stack([x0 + n / 2 + q[:, 0] * n * .49, y0 + n / 2 - q[:, 1] * n * .49], 1)) / RES); w = np.zeros((len(p), base["W"].shape[1])); w[:, BI["Head"]] = 1; WW.append(w); CC.append(np.tile([1., 1.], (len(p), 1))); FA.append(f + k); k += len(p)
    out = dict(P=np.concatenate(PP), N=np.concatenate(NN), UV=np.concatenate(UU), W=np.concatenate(WW), C=np.concatenate(CC), F=np.concatenate(FA), olhos=O, pal=pal, boca=boca, V=V, sx=sx)
    pickle.dump(out, open("%s/pessoa_%s.pkl" % (OUT, pid), "wb")); cv2.imwrite("%s/pessoa_%s.png" % (OUT, pid), (img[..., [2, 1, 0, 3]] * 255).astype(np.uint8)); print(pid, "pontos", len(out["P"]), "triangulos", len(out["F"]), flush=True)


if __name__ == "__main__":
    ids, PK, D, MHP, OUT = sys.argv[1:6]
    for i in (GENTE if ids == "todos" else ids.split(",")): malha(i, D, PK, MHP, OUT)
