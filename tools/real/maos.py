"""Maos com dedos de verdade: ossos nos dedos e a pegada de cada espada calculada na pele e no cabo.
python maos.py pasta_makehuman_data pasta_dos_corpos pasta_das_pessoas assets/real [pegadas]
Abre a mao das pessoas (pessoa_*.pkl, antes de exporta.py) e grava assets/real/maos.json.  "pegadas": so' o json.

Referencial da mao esquerda (a direita e' o espelho): A = rumo da lamina na palma, D = para os dedos, N = para fora da palma.
tomba = quanto o cabo deita de A para D; giro = quanto o fio sai de D em volta do cabo. A tabela cobre os dois e o jogo mistura as vizinhas."""
import sys, os, io, json, pickle, builtins, glob
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy.spatial import cKDTree, ConvexHull
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import norms, tris, unit
import body

TOMBA = [-10, 0, 12, 25, 37]; GIRO = [-30, 0, 30, 60, 90, 120, 150]  # o cabo e' oval: meia volta depois a secao e' a mesma, e 150 repete -30
OFF = {"katana": -.176, "estoque": -.178, "sabre": -.158}  # mao de tras, no fim do cabo (origem na mao da guarda)
GUARDA = {"katana": .052, "estoque": .040, "sabre": .034}  # onde a guarda comeca
FINO = {"estoque": .74}  # o cabo do estoque veio com 45 mm: afina para caber na mao (o mesmo em real/pecas.gd)
mold = {}
DEDOS = ["Dedo%d%d" % (f, k) for f in range(1, 6) for k in (1, 2, 3)]


def rot(a, g):
    a = np.asarray(a, float); n = np.linalg.norm(a)
    if n < 1e-9: return np.eye(3)
    a = a / n; K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]]); return np.eye(3) + np.sin(g) * K + (1 - np.cos(g)) * K @ K


def aberta(D, b, sx):
    """a mao antes de fechar, na medida do corpo do jogo; e as juntas dos dedos"""
    real = builtins.open
    def abre(p, *a, **k):
        f = real(p, *a, **k)
        if str(p).endswith("build_character.py"):
            t = f.read(); q = "        V = np.where(ws[:, None] > 0, acc"; assert q in t
            return io.StringIO(t.replace("    grips = {}\n", "    grips = {}; ABERTA = V.copy()\n"))
        return f
    src = {}
    body_load = body.load
    ns = {}
    # body.load devolve so' parte do que precisamos: guarda os locais pela pegada do dicionario
    velho = body.__dict__.get("exec", exec)
    def meu(c, n): velho(c, n); f = n["build"]; n["build"] = lambda s: src.setdefault("L", f(s)); src["ns"] = n
    builtins.open = abre; body.exec = meu
    try: L_ = body_load(D, "male" if sx == "m" else "female")
    finally: builtins.open = real; del body.exec
    L, ns = src["L"], src["ns"]; conv = L["conv"]; A = conv(L["ABERTA"]); C = L_["V"]
    # mesma escala do corpo guardado, mao por mao
    out = A.copy(); J = {}; WR = ns["WR"]
    for s, sg in (("L", 1), ("R", -1)):
        m = (b["W"][:, [x[0] for x in b["BONES"]].index("Hand" + s)] > .5) & (np.arange(len(C)) < 13380); p, q = C[m], b["V"][m]; p0, q0 = p.mean(0), q.mean(0); k = np.sqrt(((q - q0) ** 2).sum() / ((p - p0) ** 2).sum()); T = lambda x: (np.asarray(x) - p0) * k + q0
        print(sx, s, "escala", round(k, 4), "sobra mm", np.abs(T(p) - q).max() * 1000); mm = A[:, 0] * sg > .3; out[mm] = T(A[mm])
        for f in range(1, 6):
            for i in (1, 2, 3): J["Dedo%d%d%s" % (f, i, s)] = T(L["hd"]("finger%d-%d.%s" % (f, i, s)))
            J["Ponta%d%s" % (f, s)] = T(L["tl"]("finger%d-3.%s" % (f, s)))
    W = np.zeros((len(C), 30)); tot = np.zeros(len(C))
    for bn, l in WR.items():
        a = np.array(l); i = a[:, 0].astype(int); np.add.at(tot, i, a[:, 1])
        if bn.startswith("finger"): W[i, "LR".index(bn[-1]) * 15 + (int(bn[6]) - 1) * 3 + int(bn[8]) - 1] += a[:, 1]
    return out, J, W / np.maximum(tot, 1e-6)[:, None]


def cabo(ox):
    """secao do cabo onde cada mao pega, na origem da pegada: x = fio, z = lado; e o eixo dele"""
    d = json.load(open(ox + "/espadas.json")); b = open(ox + "/espadas.bin", "rb").read(); o = {}
    for k in OFF:
        e = d[k]; P = np.frombuffer(b, "<f4", e["n"] * 3, e["at"]).reshape(-1, 3) * [-1, 1, -1] + [0, .062, 0]; o[k] = {}; sst = lambda a, b_, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b_ - a), 0, 1)); P[:, [0, 2]] *= (1 - (1 - FINO.get(k, 1.)) * sst(-.245, -.215, P[:, 1]) * sst(.040, .020, P[:, 1]))[:, None]
        for s, y in (("R", -.004), ("L", OFF[k])):
            q = P[(P[:, 1] > y - .046) & (P[:, 1] < min(y + .046, GUARDA[k] - .012))]; h = [q[np.abs(q[:, 1] - t) < .012] for t in np.linspace(y - .036, min(y + .036, GUARDA[k] - .024), 5)]
            c = np.array([[(r[:, 0].max() + r[:, 0].min()) / 2, r[:, 1].mean()] for r in h if len(r) > 5 and np.ptp(r[:, 0]) > .012]); m, n = np.polyfit(c[:, 1], c[:, 0], 1)
            r = q[:, [0, 2]] - np.stack([m * q[:, 1] + n, 0 * q[:, 1]], 1); H = r[ConvexHull(r).vertices]; H = H * np.where(np.abs(H) > 0, 1, 1); o[k][s] = (H, float(m * y + n), float(m), y)
            print(k, s, "secao mm", np.round(np.ptp(r, axis=0) * 1000, 1), "centro", round(float(m * y + n) * 1000, 1), "inclina", round(float(np.degrees(np.arctan(m))), 1))
    return o


def sdf(H):
    """distancia assinada ate' o contorno, em tabela"""
    G = np.linspace(-.12, .12, 241); X = np.stack(np.meshgrid(G, G, indexing="ij"), -1).reshape(-1, 2); a, b = H, np.roll(H, -1, 0); d = b - a
    t = np.clip(((X[:, None] - a) * d).sum(2) / (d ** 2).sum(1), 0, 1); r = np.linalg.norm(X[:, None] - a - d * t[..., None], axis=2).min(1); n = np.stack([d[:, 1], -d[:, 0]], 1); dentro = (((X[:, None] - a) * n).sum(2) <= 0).all(1); T = np.where(dentro, -r, r).reshape(241, 241)
    def f(p):
        q = np.clip((p + .12) * 1000, 0, 239.99); i = q.astype(int); u = q - i; x, y = i[..., 0], i[..., 1]; u, v = u[..., 0], u[..., 1]
        return (T[x, y] * (1 - u) + T[x + 1, y] * u) * (1 - v) + (T[x, y + 1] * (1 - u) + T[x + 1, y + 1] * u) * v
    return f


class Mao:
    """mao esquerda: vertices, pesos e juntas"""
    def __init__(self, V, W, J, ids, punho):
        self.V, self.W, self.J = V[ids], W[ids][:, :15], J; self.H = punho; j = lambda f, k: J["Dedo%d%dL" % (f, k)]; self.j = j; self.t = lambda f: J["Ponta%dL" % f]
        ks = np.array([j(f, 1) for f in (2, 3, 4, 5)]); cr = unit(ks[0] - ks[3]); d = np.array([unit(j(f, 2) - j(f, 1)) for f in (2, 3, 4, 5)]).mean(0); D = unit(d - cr * (d @ cr)); fl = np.mean([unit(np.cross(j(f, 2) - j(f, 1), self.t(f) - j(f, 3))) for f in (2, 3, 4)], 0)
        N = np.cross(cr, D) * np.sign(cr @ fl); self.cr, self.kn = cr, ks.mean(0); self.sg = np.sign(cr @ fl)  # girar em volta de cr*sg fecha os dedos
        self.A = unit(cr + D * .15); self.N = N; self.D = unit(np.cross(N, self.A) * np.sign(np.cross(N, self.A) @ D)); self.resto = np.clip(1 - self.W.sum(1), 0, 1)
        self.palma = (self.resto > .5) & ((self.V - self.kn) @ self.D > -.075); self.dono = np.where(self.W.sum(1) > .5, self.W.argmax(1), -1)

    def pose(self, R):
        """R: giro local de cada osso -> vertices, matriz e origem de cada osso"""
        G, O = [None] * 15, [None] * 15; P = self.V * self.resto[:, None]
        for f in range(5):
            g, o = np.eye(3), self.j(f + 1, 1)
            for k in range(3):
                i = f * 3 + k; h = self.j(f + 1, k + 1)
                if k: o = O[i - 1] + G[i - 1] @ (h - self.j(f + 1, k))
                g = g @ R[i]; G[i], O[i] = g, o; w = self.W[:, i]; m = w > 0; P[m] += w[m, None] * ((self.V[m] - h) @ g.T + o)
        return P, G, O


def pega(M, f, tomba, giro, guarda, antes=None):
    """tenta a palma mais ou menos encostada e fica com a que os dedos fecham melhor"""
    def nota(x): return sum(max(0, -p - 2) + .6 * max(0, p) for p in x[1]["dedos"]) + 1.5 * max(0, x[1]["fundo"] - 4) + x[0] * 300
    l = [(h, _pega(M, f, tomba, giro, guarda, antes, h, True)) for h in (0, .002, .004, .006, .009)]; return _pega(M, f, tomba, giro, guarda, antes, min(l, key=nota)[0])


def _pega(M, f, tomba, giro, guarda, antes, alto, prova=False):
    """fecha a mao no cabo (f = distancia ate' ele). guarda: sobra ate' a guarda ou None. Devolve giros locais e o centro da pegada"""
    A, D, N = M.A, M.D, M.N; t, r = np.radians(tomba), np.radians(giro); ax = unit(A * np.cos(t) + D * np.sin(t)); f2 = unit(D - ax * (D @ ax)); ed = rot(ax, r) @ f2; lat = np.cross(ed, ax)  # base da espada: x fio, y lamina, z = x cruz y
    dist = lambda P, C: f(np.stack([(P - C) @ ed, (P - C) @ lat], -1)); base = M.kn - M.D * .008 
    # o cabo encosta na pele da palma, sem afundar mais que 2 mm
    lo, hi = -.02, .06; pv = M.V[M.palma]
    for _ in range(24):
        m = (lo + hi) / 2; d = np.sort(dist(pv, base + N * m))[4]; lo, hi = (m, hi) if d < -.002 else (lo, m)
    C = base + N * (hi + alto); R = [np.eye(3)] * 15; eixo = unit(M.cr * .35 * M.sg + ax * np.sign(ax @ M.cr) * M.sg * .65)
    for q in range(2, 6):
        d0 = M.j(q, 2) - M.j(q, 1); junta = M.D * 1. + M.cr * (3.4 - q) * -.05; v = unit(d0 - N * (d0 @ N)); w = unit(junta - N * (junta @ N)); ab = rot(N, np.arctan2(np.cross(v, w) @ N, v @ w) * .85); G = ab; O = M.j(q, 1); ac = []
        for k, most in enumerate((92, 108, 68)):
            i = (q - 1) * 3 + k; h = M.j(q, k + 1); O = O if k == 0 else O + G @ (h - M.j(q, k)); G0 = G; ponta = (M.j(q, k + 2) if k < 2 else M.t(q)) - h; vs = np.nonzero((M.W[:, i] > .45) & ((M.V - h) @ ponta / (ponta @ ponta) > (.45, .30, .15)[k]))[0]; loc = (M.V[vs] - h); ang = most
            # os tres nos: fecha ate' a pele deste trecho encostar
            resto = [np.nonzero(M.W[:, i + z] > .6)[0] for z in range(1, 3 - k)]; resto = M.V[np.concatenate(resto)] - h if resto else None  # o que vem depois, ainda esticado, tambem nao atravessa
            for g in np.arange(0, most + .1, 2.):
                Gt = rot(eixo, np.radians(g)) @ G0; d = np.sort(dist(loc @ Gt.T + O, C))[2]
                if resto is not None: d = min(d, np.sort(dist(resto @ Gt.T + O, C))[2])
                if d < -.0015: ang = max(0, g - 1); break
            G = rot(eixo, np.radians(ang)) @ G0; ac.append(ang); R[i] = G0.T @ G if k else G
    P, G, O = M.pose(R)
    if prova: d = dist(P, C); return {"dedos": [np.sort(d[M.dono == i])[2] * 1000 for i in range(3, 15) if i % 3], "fundo": -d[M.dono > 2].min() * 1000}
    # polegar: da' a volta pelo outro lado e pousa no indicador e no medio
    pol = np.nonzero(M.W[:, :3].sum(1) > .5)[0]; pv, pw, pr = M.V[pol], M.W[pol, :3], M.resto[pol]; own = pw.argmax(1); H = [M.j(1, k) for k in (1, 2, 3)] + [M.t(1)]
    outros = cKDTree(P[np.isin(M.dono, [3, 4, 5, 6, 7, 8])]); nv = norms_dedo(P, M)[np.isin(M.dono, [3, 4, 5, 6, 7, 8])]; ov = P[np.isin(M.dono, [3, 4, 5, 6, 7, 8])]
    alvo_a = (P[M.dono == 8].mean(0) - C) @ ax * .55 + (P[M.dono == 5].mean(0) - C) @ ax * .45  # entre as pontas do indicador e do medio
    ux = np.array([M.cr, N, M.D])
    def dobra(v):
        g, o, S = np.eye(3), H[0], pv * pr[:, None]; ob = [o]
        for k in range(3):
            w = (ux[0] * v[k * 3] + ux[1] * v[k * 3 + 1] + ux[2] * v[k * 3 + 2]); g = g @ rot(w, np.linalg.norm(w)); S = S + pw[:, k:k + 1] * ((pv - H[k]) @ g.T + o); o = o + g @ (H[k + 1] - H[k]); ob.append(o)
        return S, ob
    def custo(v):
        S, ob = dobra(v); d = dist(S, C); e = d[own > 0]; dn, ix = outros.query(S); dentro = np.maximum(0, .0010 - np.einsum("ij,ij->i", S - ov[ix], nv[ix])) * (dn < .010); y = (S - C) @ ax; tip = ob[3]
        c = 3e5 * np.mean(np.minimum(d + .001, 0) ** 2) + 2.5e5 * np.mean(dentro ** 2) + 2200 * (((tip - C) @ ax - alvo_a) ** 2) + 900 * max(0, np.sort(d[own == 2])[3]) ** 2 * 4 + 500 * max(0, np.sort(d[own == 1])[3]) ** 2
        c += 1500 * max(0, .006 - (tip - C) @ D) ** 2 + 1500 * max(0, .004 - (tip - C) @ N) ** 2 + .05 * (v[:3] ** 2).sum() + .10 * (v[3:] ** 2).sum() + .35 * (v[[5, 8]] ** 2).sum()
        if guarda is not None: c += 4e4 * np.mean(np.maximum(0, y - guarda) ** 2)
        return c
    rg = np.random.default_rng(3); best = np.zeros(9) if antes is None else antes.copy(); bc = custo(best); n = 1500 if antes is None else 500
    for it in range(n):
        v = best + rg.normal(0, (.25 if antes is None else .08) * (1 - it / n) + .008, 9) * (rg.random(9) < .4); v = np.clip(v, -1.1, 1.1); c = custo(v)
        if c < bc: best, bc = v, c
    for k in range(3): w = ux[0] * best[k * 3] + ux[1] * best[k * 3 + 1] + ux[2] * best[k * 3 + 2]; R[k] = rot(w, np.linalg.norm(w))
    P, G, O = M.pose(R); d = dist(P, C); dd = M.dono
    med = {"fundo_mm": round(float(-d.min() * 1000), 1), "pontas_mm": [round(float(np.sort(d[dd == q * 3 + 2])[2] * 1000), 1) for q in range(5)], "topo_mm": round(float(((P[dd >= 0] - C) @ ax).max() * 1000), 1)}
    return R, C, best, med, (P, ax, ed, lat)


def norms_dedo(P, M): return unit(norms(P, M.F))


def quat(R):
    from scipy.spatial.transform import Rotation as Q; q = Q.from_matrix(R).as_quat(); return q * (1 if q[3] >= 0 else -1)


def solta(M):
    """mao vazia: dedos soltos, um pouco dobrados, mais para o mindinho"""
    R = [np.eye(3)] * 15; e = M.cr * M.sg
    for q, a in ((2, (16, 24, 12)), (3, (22, 30, 15)), (4, (27, 34, 17)), (5, (31, 36, 18))):
        d0 = M.j(q, 2) - M.j(q, 1); v = unit(d0 - M.N * (d0 @ M.N)); ab = rot(M.N, np.arctan2(np.cross(v, M.D) @ M.N, v @ M.D) * .55)
        for k in range(3): R[(q - 1) * 3 + k] = rot(e, np.radians(a[k])) @ ab if k == 0 else rot(ab.T @ e, np.radians(a[k]))
    for k, a in enumerate((8, 10, 14)): R[k] = rot(M.N * -.3 * M.sg + M.cr * M.sg, np.radians(a))
    return R


def uma(a):
    sx, H, k, s = a; M = mold[sx][5]; f = sdf(H); o = []; v0 = None
    R, C, v0, m, _ = pega(M, f, 0, 30 if s == "L" else 15, None)
    for g in GIRO[:-1]:
        for t in TOMBA:
            R, C, v, m, _ = pega(M, f, t, g, None, v0); ax = unit(M.A * np.cos(np.radians(t)) + M.D * np.sin(np.radians(t))); sobe = 0. if s == "L" else GUARDA[k] - .004 - m["topo_mm"] / 1000; o.append((t, g, R, C - ax * sobe, m))  # a mao da guarda encosta nela sem atravessar
    return k, s, o + [(t, 150, *r) for t, _, *r in o[:len(TOMBA)]]


def molda(D, PK, sx):
    b = pickle.load(open("%s/%s.pkl" % (PK, "ronin" if sx == "m" else "ronin_f"), "rb")); V, J, W = aberta(D, b, sx); BI = {x[0]: i for i, x in enumerate(b["BONES"])}
    F = tris([tuple(v for v, _ in q) for q in b["quads"]["body"]]); on = b["W"][:, BI["HandL"]] > .35; F1 = F[on[F].all(1)]; ids, inv = np.unique(F1, return_inverse=True); M = Mao(V, W, J, ids, b["pos"][BI["HandL"]]); M.F = inv.reshape(-1, 3); return b, V, J, W, F, M


if __name__ == "__main__":
    D, PK, GE, OX = sys.argv[1:5]; cb = cabo(OX); saida = {"tomba": TOMBA, "giro": GIRO, "ossos": DEDOS, "espadas": {k: {"off": [round(-0. + cb[k]["L"][1], 5), OFF[k], round(cb[k]["L"][2], 5)], "eixo": [round(cb[k]["R"][1], 5), round(cb[k]["R"][2], 5)]} for k in OFF}}
    for sx in "mf":
        b, V, J, W, F, M = mold[sx] = molda(D, PK, sx); H0 = b["pos"][[x[0] for x in b["BONES"]].index("HandL")]
        o = {"juntas": {n: [np.round(J[n + s], 5).tolist() for s in "LR"] for n in DEDOS}, "eixo": np.round(M.A, 5).tolist(), "dedos": np.round(M.D, 5).tolist(), "solta": np.round([quat(r) for r in solta(M)], 4).tolist()}
        with ProcessPoolExecutor(4) as ex:
            for k, s, l in ex.map(uma, [(sx, cb[k][s][0], k, s) for k in OFF for s in "RL"]):
                o[k + s] = {"q": [np.round([quat(r) for r in R], 3).tolist() for _, _, R, _, _ in l], "c": [np.round(C - H0, 5).tolist() for _, _, _, C, _ in l]}
                for t, g, _, _, m in l:
                    if t in (0, 25) and g in (0, 30): print(sx, k, s, t, g, m)
        saida[sx] = o
    json.dump(saida, open(OX + "/maos.json", "w"), separators=(",", ":")); print("maos.json", os.path.getsize(OX + "/maos.json") // 1024, "KB")
    if "pegadas" in sys.argv: sys.exit()
    for p in sorted(glob.glob(GE + "/pessoa_*.pkl")):
        d = pickle.load(open(p, "rb"))
        if d["W"].shape[1] > 23: continue
        b, V, J, W, F, M = mold[d["sx"]]; NV = norms(V, F); u = np.unique(F); BI = {x[0]: i for i, x in enumerate(b["BONES"])}; m = np.nonzero(d["W"][:, [BI["HandL"], BI["HandR"]]].sum(1) > .001)[0]
        e, i = cKDTree(d["V"][u]).query(d["P"][m]); assert e.max() < 1e-6, (p, e.max()); i = u[i]; d["P"][m] = V[i]; d["N"][m] = NV[i]; w = np.zeros((len(d["P"]), 53)); w[:, :23] = d["W"]
        h = d["W"][m][:, [BI["HandL"], BI["HandR"]]]
        for c in (0, 1): w[np.ix_(m, 23 + 15 * c + np.arange(15))] = W[i][:, 15 * c:15 * c + 15]; w[m, BI["Hand" + "LR"[c]]] = np.maximum(0, h[:, c] - W[i][:, 15 * c:15 * c + 15].sum(1))
        d["W"] = w / w.sum(1, keepdims=True); pickle.dump(d, open(p, "wb")); print(os.path.basename(p), "pontos da mao", len(m))
