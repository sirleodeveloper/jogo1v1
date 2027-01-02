"""Correntes de ossos para o cabelo e a barba que pendem. A malha e' a mesma: so' muda quem puxa cada ponto.
Cabelo solto = um leque de correntes em volta da nuca, com peso continuo entre vizinhas (nenhuma mecha se descola da outra); rabo, tranca e barba longa = uma corrente so'.
No jogo quem move e' real/fios.gd."""
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from mathutils import Vector
from cloth import sst
from mechas import Cabeca

LEQUE = {"longo": (8, 3, .005), "ondas": (8, 3, .005), "trancinhas": (8, 3, .005), "chanel": (8, 2, .012), "rasteira": (4, 3, -.055)}  # correntes, trechos, altura em relacao ao olho
CAUDA = {"rabo": 5, "tranca": 5, "nordico": 4}
_c = {}


def crua(b, chave):
    if chave not in _c: _c[chave] = Cabeca(b)
    return _c[chave]


def crua_de(b, V):
    if id(V) not in _c: _c[id(V)] = Cabeca(b, V)
    return _c[id(V)]


def solidos(m):
    F = m["I"][0].reshape(-1, 3); n = len(m["P"]); _, L = connected_components(coo_matrix((np.ones(len(F) * 2), (np.r_[F[:, 0], F[:, 1]], np.r_[F[:, 1], F[:, 2]])), shape=(n, n)), directed=False); return L


def longe(cb, P):
    return np.array([cb.t.find_nearest(Vector(p))[3] for p in P])


def por(L, v, f):
    o = np.full(L.max() + 1, -np.inf if f is np.maximum else np.inf); f.at(o, L, v); return o


def segue(cb, y):
    """quanto o corpo leva cada no' (cabeca, pescoco, peito): a mesma conta de mechas.fecha"""
    lo = np.clip((cb.q + .005 - y) / .11, 0, 1); n = lo * np.clip(1 - (cb.q - .08 - y) / .10, 0, 1); return [round(float(x), 3) for x in (n, lo - n)]


def nos(P, y0, y1, k, cb):
    """centro do cabelo em k + 1 alturas"""
    o = []
    for y in np.linspace(y0, y1, k + 1):
        w = np.exp(-((P[:, 1] - y) / .012) ** 2) + 1e-9; c = (P * w[:, None]).sum(0) / w.sum(); o.append([c[0], y, c[2]])
    return np.array(o)


def trechos(t, k):
    """t: posicao ao longo da corrente em trechos (0 = raiz). Devolve trecho a, trecho b, peso de b; -1 = preso na cabeca"""
    s = np.clip(t, -.5, k - .5) - .5; a = np.floor(s).astype(int); f = s - a; f = f * f * (3 - 2 * f); b = np.minimum(a + 1, k - 1); return np.maximum(a, -1), b, f


def monta(m, pecas, nc, head=0):
    """pecas: (pontos, peso, corrente, trecho). Junta ate' 4 por ponto"""
    n = len(m["P"]); M = np.zeros((n, nc + 1))
    for ids, w, j in pecas: np.add.at(M, (ids, j), w)
    return M


def grava4(m, M, base):
    o = np.argsort(-M, 1)[:, :4]; w = np.take_along_axis(M, o, 1); w = np.round(w / np.maximum(w.sum(1, keepdims=True), 1e-9) * 255) / 255; w[:, 0] += 1 - w.sum(1); m["J"] = np.where((o == 0) | (w <= 0), 0, o + base - 1).astype(np.int32); m["W"] = np.round(w * 1020) / 1020


def leque(m, cb, n, k, y0):
    P = m["P"]; az = np.degrees(np.arctan2(P[:, 0], -(P[:, 2] - cb.zc))); on = P[:, 1] < y0 - .012; bm = np.percentile(np.abs(az[on]), 97) * (1 - .5 / n); bj = np.linspace(-bm, bm, n); passo = bj[1] - bj[0]; C = []
    for j in range(n):
        q = P[on & (np.abs(az - bj[j]) < passo * .75)]; y1 = np.percentile(q[:, 1], 3); C.append(nos(P[np.abs(az - bj[j]) < passo * .75], y0, y1, k, cb))
    s = np.clip((az - bj[0]) / passo, 0, n - 1); a = np.minimum(np.floor(s).astype(int), n - 2); f = s - a; f = f * f * (3 - 2 * f); ids = np.arange(len(P)); pe = []
    for d, w in ((0, 1 - f), (1, f)):
        j = a + d; top = y0; bot = np.array([c[-1, 1] for c in C])[j]; A, B, u = trechos((top - P[:, 1]) / (top - bot) * k, k)
        pe += [(ids, w * (1 - u), np.where(A < 0, 0, 1 + j * k + A)), (ids, w * u, 1 + j * k + B)]
    return monta(m, pe, n * k), C


def cauda(m, cb, k, quais, M, prox):
    """uma corrente so' para os solidos escolhidos"""
    P = m["P"]; ids = np.nonzero(quais)[0]; q = P[ids]; y0, y1 = q[:, 1].max() - .012, np.percentile(q[:, 1], 2); C = nos(q, y0, y1, k, cb); A, B, u = trechos((y0 - q[:, 1]) / (y0 - y1) * k, k); M[ids] = 0
    np.add.at(M, (ids, np.where(A < 0, 0, prox + A)), 1 - u); np.add.at(M, (ids, prox + B), u); return C


def cabelo(BIN, B, e, nome, b, le, abre, grava):
    m = le(B, e); m["resto"] = abre(m["resto"], e[2]); cb = crua(b, id(b)); P = m["P"]; C = []; M = None
    if nome in LEQUE:
        n, k, d = LEQUE[nome]; M, C = leque(m, cb, n, k, cb.ey + d)
    else:
        L = solidos(m); D = longe(cb, P); dm, ym, yM = por(L, D, np.maximum), por(L, P[:, 1], np.minimum), por(L, P[:, 1], np.maximum); M = np.zeros((len(P), 1 + 9)); M[:, 0] = 1; px = 1
        if nome in CAUDA:
            k = CAUDA[nome]; zz = por(L, P[:, 2], np.maximum); t = (dm > .020) & (ym < cb.ey + .05) & (zz < cb.zc - .02); C.append(cauda(m, cb, k, t[L], M, px)); px += k
        zM = por(L, P[:, 2], np.minimum); fr = (yM - ym > .050) & (ym < cb.ey - .025) & (zM > cb.zc - .005) & (yM < cb.ey + .05); xm = por(L, P[:, 0], np.maximum)
        if nome in ("coque", "nuca", "rabo") and fr.any(): # fios soltos na frente da orelha
            for sg in (1, -1): C.append(cauda(m, cb, 2, (fr & ((xm > 0) == (sg > 0)))[L], M, px)); px += 2
        M = M[:, :px]
    if C: grava4(m, M, 3)  # 0 cabeca, 1 pescoco, 2 peito, 3.. correntes
    r = grava(BIN, m, e, [[[round(float(x), 4) for x in p] + segue(cb, p[1]) for p in c] for c in C]); print("cabelo", nome, "correntes", [len(c) - 1 for c in C], "KB", e[1] // 1024, "->", r[1] // 1024, flush=True); return r


def bigode(m, rosto, V, lb):
    """as 14 mechas do bigode (140 pontos cada, sempre as primeiras do arquivo) penteadas de novo sobre o labio desta pessoa: antes saiam retas e a ponta ficava no ar.
    Mesmos pontos e triangulos, outro lugar."""
    import mechas; from mechas import fio_dir; from cloth import norms
    mechas.RG = np.random.default_rng(11); bo = V[np.unique(lb)]; my = bo[:, 1].mean(); mw = np.abs(bo[:, 0]).max(); k = 0; P, R = m["P"], m["resto"]
    def solo(p): z, n, _, _ = rosto.t.find_nearest(Vector(p)); return np.array(z), np.array(n)
    def frente(x, y): o = Vector((x, y, rosto.zc + .3)); return np.array(rosto.t.ray_cast(o, Vector((0, 0, -1)), .4)[0])
    for sg in (1, -1):
        for i in range(7):
            f = i / 6; p, n = solo(frente(sg * (.0016 + f * mw * .80), my + .0128 - .0030 * f)); C, U = [p + n * .0004], [n]; L = .0135 + .0075 * f
            for j in range(1, 7):
                x = abs(p[0]) / mw; d = np.array([sg * 1., -.30 - 1.0 * min(max(x - .55, 0), .75), 0]); d -= n * (d @ n); d /= np.linalg.norm(d); p, n = solo(p + d * L / 6); C.append(p + n * (.0011 - .0009 * j / 6)); U.append(n)
            v, F, uv, _, _ = mechas.mecha(np.array(C), np.array(U), .0078 - .0008 * f, .0027, ponta=1.); assert len(v) == 140
            i_ = slice(k, k + 140); N = norms(v, F); P[i_] = np.round(v * 16384) / 16384; R[i_, :3] = np.round(N * 128) / 128; R[i_, 3:6] = np.round(fio_dir(v, N, uv, F) * 64) / 64; R[i_, 9:11] = np.round(v[:, :2] * 512) / 512; R[i_, 13] = np.round((v[:, 2] + .5) * 256) / 256; k += 140


def barba(BIN, B, e, nome, V, abre_, lb, b, le, abre, grava):
    """a barba acompanha o queixo (osso 3); a longa termina numa corrente"""
    m = le(B, e); m["resto"] = abre(m["resto"], e[2]); bigode(m, crua_de(b, V), V, lb); P = m["P"]; cb = crua(b, id(b)); from_ = np.nonzero((V[:, 1] > cb.q - .05) & (np.abs(V[:, 0]) < .12) & (V[:, 2] > cb.zc))[0]
    from scipy.spatial import cKDTree
    _, i = cKDTree(V[from_]).query(P, k=3); d = abre_[from_[i]].mean(1); piv, ang = queixo(V, abre_, cb); g = np.array([0, *(P - piv)[:, 1:].T]) if False else P - piv; full = np.stack([0 * g[:, 0], -np.sin(ang) * g[:, 2] + (np.cos(ang) - 1) * g[:, 1], (np.cos(ang) - 1) * g[:, 2] + np.sin(ang) * g[:, 1]], 1); w = np.clip(np.einsum("ij,ij->i", d, full) / np.maximum((full ** 2).sum(1), 1e-9), 0, 1)
    M = np.zeros((len(P), 2 + 3)); M[:, 0] = 1 - w; M[:, 1] = w; C = []
    if nome == "longa":
        L = solidos(m); ym = por(L, P[:, 1], np.minimum); yM = por(L, P[:, 1], np.maximum); t = (ym < cb.q - .012) & (yM < cb.q + .025); ids = np.nonzero(t[L])[0]; q = P[ids]; y0, y1 = q[:, 1].max() - .01, q[:, 1].min() + .01; C = [nos(q, y0, y1, 3, cb)]; A, B_, u = trechos((y0 - q[:, 1]) / (y0 - y1) * 3, 3); M[ids] = 0; np.add.at(M, (ids, np.where(A < 0, 1, 2 + A)), 1 - u); np.add.at(M, (ids, 2 + B_), u)
    grava4(m, M, 3); return grava(BIN, m, e, [[[round(float(x), 4) for x in p] + [0, 0] for p in c] for c in C])


def queixo(V, d, cb):
    """eixo e abertura da mandibula que mais se parecem com a expressao de boca aberta"""
    i = np.nonzero((V[:, 1] < cb.q + .025) & (V[:, 1] > cb.q - .01) & (np.abs(V[:, 0]) < .03) & (V[:, 2] > cb.zc + .05))[0]; P, Q = V[i], V[i] + d[i]; best = (9, None, None)
    for py in np.linspace(cb.ey - .06, cb.ey + .01, 15):
        for pz in np.linspace(cb.zc - .02, cb.zc + .04, 13):
            a, c = (P - [0, py, pz])[:, 1:], (Q - [0, py, pz])[:, 1:]; an = np.arctan2((a[:, 1] * c[:, 0] - a[:, 0] * c[:, 1]).sum(), (a * c).sum())  # gira +z para -y
            an = -an; y, z = a[:, 0] * np.cos(an) - a[:, 1] * np.sin(an), a[:, 1] * np.cos(an) + a[:, 0] * np.sin(an); er = np.hypot(y - c[:, 0], z - c[:, 1]).mean()
            if er < best[0]: best = (er, np.array([0, py, pz]), float(an))
    return best[1], best[2]
