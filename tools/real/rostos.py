"""Rosto que se mexe. Cada expressao e' a soma de unidades faciais do MakeHuman (targets/expression, CC0), no padrao FACS, medida no rosto de cada pessoa.
Aqui tambem nascem o interior da boca e os dentes, que a malha nao tinha, e os dois ossos dos olhos. Usado por vida.py."""
import os
import numpy as np
from scipy.spatial import cKDTree
from cloth import norms, unit, tris, sst

ETNIA = ("african", "asian", "caucasian")
# nome -> unidades (o que a musculatura faz; entre parenteses o numero FACS)
FORMAS = [
 ("fecha_e", {"eye-left-closure": 1.}), ("fecha_d", {"eye-right-closure": 1.}),                       # 43/45 palpebra
 ("aperta", {"eye-left-slit": .8, "eye-right-slit": .8}),                                             # 7 aperta a palpebra
 ("arregala", {"eye-left-opened-up": .9, "eye-right-opened-up": .9}),                                 # 5
 ("cenho", {"eyebrows-left-down": 1., "eyebrows-right-down": 1., "nose-compression": .55}),           # 4
 ("aflige", {"eyebrows-left-inner-up": 1., "eyebrows-right-inner-up": 1.}),                           # 1
 ("ergue", {"eyebrows-left-up": .8, "eyebrows-right-up": .8, "eyebrows-left-extern-up": .3, "eyebrows-right-extern-up": .3}),  # 2
 ("nariz", {"nose-left-elevation": .9, "nose-right-elevation": .9, "nose-left-dilatation": .5, "nose-right-dilatation": .5}),  # 9
 ("abre", {"mouth-open": 1.}),                                                                        # 26
 ("dentes", {"mouth-retraction": .55, "mouth-upward-retraction": .55, "mouth-parling": .5}),          # 20, 10: cerra os dentes
 ("cerra", {"mouth-compression": .9}),                                                                # 24
 ("cai", {"mouth-depression": .8, "mouth-depression-retraction": .3}),                                # 15
 ("sopra", {"mouth-pursing": .5, "mouth-protusion": .45, "mouth-part-later": .35}),                   # 22/25 solta o ar
 ("pescoco", {"neck-platysma": .9}),                                                                  # 21
]
NOMES = [n for n, _ in FORMAS]
_t = {}


def alvo(D, e, n):
    if (e, n) not in _t:
        d = np.zeros((19158, 3)); p = "%s/targets/expression/units/%s/%s.target" % (D, e, n)
        for l in open(p):
            if l[0] not in "#\n": t = l.split(); i = int(t[0]); (d.__setitem__(i, [float(x) for x in t[1:4]]) if i < 19158 else None)
        _t[e, n] = d * .1
    return _t[e, n]


def volta(l, V, c):
    """borda da palpebra ou da boca separada em cima e embaixo, dos cantos para o meio"""
    P = V[l]; x = P[:, 0]; a, b = int(np.argmin(x)), int(np.argmax(x)); r = np.roll(np.arange(len(l)), -a); k = int(np.nonzero(r == b)[0][0]); u, v = l[r[:k + 1]], l[np.r_[r[k:], r[:1]]][::-1]
    return (u, v) if V[u][:, 1].mean() > V[v][:, 1].mean() else (v, u)


def bordas(Q, V, q):
    from pessoas import lacos
    B = [l for l in lacos(Q, V) if V[l][:, 1].min() > q and len(l) > 8]; B.sort(key=lambda l: V[l][:, 1].mean()); return B[0], {("L" if V[l][:, 0].mean() > 0 else "R"): l for l in B[1:3]}


def pisca(V, d, borda, c, r):
    """a palpebra de cima chega ate' a de baixo, encostada no globo: sem fresta e sem furar o olho"""
    up, lo = volta(borda, V, c); W = V + d; A, B = W[up], W[lo]; t = lambda P: (P[:, 0] - P[0, 0]) / (P[-1, 0] - P[0, 0]); alvo_ = np.stack([np.interp(t(A), t(B), B[:, k]) for k in range(3)], 1); alvo_[:, 1] -= .0004; alvo_ += unit(alvo_ - c) * .0003
    falta = alvo_ - A; falta[[0, -1]] *= 0; near = np.nonzero((np.abs(d).sum(1) > 1e-6) & (np.linalg.norm(V - c, axis=1) < r * 2.6))[0]; T = cKDTree(V[up]); e, i = T.query(V[near]); k = np.exp(-(e / .0045) ** 2) * (V[near][:, 1] >= V[up][i][:, 1] - .0006); d = d.copy(); d[near] += falta[i] * k[:, None]
    W = V + d; n = np.linalg.norm(W - c, axis=1); m = (np.linalg.norm(V - c, axis=1) < r * 1.5) & (n < r * 1.045) & (V[:, 2] > c[2]); d[m] += (W - c)[m] / n[m, None] * (r * 1.045 - n[m])[:, None]; return d, float(np.abs(falta).max())


def formas(V, F, O, pal, mix, D, k):
    """V: corpo inteiro com este rosto | devolve deslocamento e normal de cada forma"""
    N = norms(V, F); out = []
    for n, un in FORMAS:
        d = sum(m * p * alvo(D, e, u) for e, m in zip(ETNIA, mix) for u, p in un.items() if m) * k
        if n.startswith("fecha"): s = "L" if n[-1] == "e" else "R"; d, f = pisca(V, d, pal[s], *O[s])
        out.append((d, unit(norms(V + d, F))))
    return N, out


def boca(V, l, desl):
    """saco da boca e duas fileiras de dentes. desl: deslocamento de cada forma no corpo | devolve P, N, AO, alfa (0 carne, .5 dente), F e o deslocamento"""
    up, lo = volta(l, V, None); P, A, Z, DD, FF = [], [], [], [[] for _ in desl], []; n = len(l); c = V[l].mean(0); off = [0]
    def poe(p, ao, al, ds):
        P.append(p); A.append(np.full(len(p), ao)); Z.append(np.full(len(p), al)); [DD[i].append(x) for i, x in enumerate(ds)]; off.append(off[-1] + len(p)); return off[-2]
    L = V[l]; fora = (L - c) * [1, 1, 0]; fora = fora / np.maximum(np.linalg.norm(fora, axis=1), 1e-5)[:, None]; an = []
    for dz, ab, ao, k in ((0, 0, .50, 1.), (.004, .0015, .34, 1.), (.014, .007, .16, .9), (.030, .006, .05, .75)):
        an.append(poe(L + fora * ab - [0, 0, dz], ao, 0., [d[l] * k for d in desl]))
    fim = poe(c[None] - [0, .004, .036], .02, 0., [d[l].mean(0)[None] * .6 for d in desl])
    for a, b in zip(an[:-1], an[1:]):
        for i in range(n): j = (i + 1) % n; FF += [(a + i, a + j, b + j), (a + i, b + j, b + i)]
    for i in range(n): FF.append((an[-1] + i, an[-1] + (i + 1) % n, fim))
    q = np.concatenate(P); f = np.array(FF); nn = np.cross(q[f[:, 1]] - q[f[:, 0]], q[f[:, 2]] - q[f[:, 0]])
    if np.einsum("ij,ij->i", nn, c - [0, 0, .012] - q[f].mean(1)).sum() < 0: f = f[:, ::-1]  # a face olha para dentro da boca
    FF = [f]; meio = lambda b: V[b[len(b) // 2]]; mx = .80 * abs(L[:, 0]).max(); zf = min(meio(up)[2], meio(lo)[2]) - .0045; yl = .5 * (meio(up)[1] + meio(lo)[1]); m = 17; x = np.linspace(-1, 1, m)
    # o dente so' anda com a mandibula: quem cerra os dentes mostra os dentes cerrados
    for s, b, y0, h, rec, kd in ((1, up, yl - .0012, .0085, .0, 0.), (-1, lo, yl - .0016, .0075, .0022, .92)):
        gap = .0006 * np.abs(np.sin(np.linspace(0, np.pi * 8, m)))  # cada dente com a ponta um pouco redonda
        z = zf - rec - .016 * np.abs(x) ** 2.3; X = np.stack([x * mx * (1 if s > 0 else .93), np.full(m, y0), z], 1); dl = [np.repeat(d[b[len(b) // 2]][None], m, 0) * (kd if k_ == NOMES.index("abre") else 0.) for k_, d in enumerate(desl)]; sombra = .92 - .45 * x ** 2
        a0 = poe(X + np.stack([0 * x, s * gap, 0 * x], 1), .8, .5, dl); a1 = poe(X + [0, s * h, -.0006], .55, .5, dl); a2 = poe(X + [0, s * (h + .004), .0004], .5, 0., dl); A[-3][:] = sombra; A[-2][:] = sombra * .7; A[-1][:] = sombra * .45
        g = []
        for a, b_ in ((a0, a1), (a1, a2)):
            for i in range(m - 1): g += [(a + i, a + i + 1, b_ + i + 1), (a + i, b_ + i + 1, b_ + i)]
        g = np.array(g); q = np.concatenate(P); nn = np.cross(q[g[:, 1]] - q[g[:, 0]], q[g[:, 2]] - q[g[:, 0]]); FF.append(g[:, ::-1] if nn[:, 2].sum() < 0 else g)
    P, F = np.concatenate(P), np.concatenate(FF); return P, norms(P, F), np.concatenate(A), np.concatenate(Z), F, [np.concatenate(d) for d in DD]
