"""Da' vida ao que exporta.py ja' gravou, sem mexer na forma de ninguem: expressoes, boca e olhos (rostos.py) e correntes de cabelo e barba (correntes.py).
python vida.py pasta_antes pasta_das_pessoas pasta_dos_pkl pasta_makehuman_data assets/real   -> pessoas.bin, pessoas.json, rostos.bin"""
import sys, os, json, brotli, pickle
import numpy as np
from scipy.spatial import cKDTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rostos, correntes
from cloth import tris
from pessoas import GENTE, estiliza, selecao


def le(B, e):
    """o contrario de exporta.grava"""
    n, d = e[2], brotli.decompress(B[e[0]:e[0] + e[1]]); g = lambda a, b, c, t="<f4": np.frombuffer(d[n * a:n * b], t).reshape(-1, c).copy(); I = np.frombuffer(d[n * 104:], "<i4").copy(); P = g(0, 12, 3)
    if len(e) > 5: P = np.cumsum(P, 0, dtype=np.float32); I = np.cumsum(I)
    c = np.cumsum([0, e[3] * 3] + [x[1] * 3 for x in e[4]]); return dict(P=P, resto=g(12, 72, 15), J=g(72, 88, 4, "<i4"), W=g(88, 104, 4), I=[I[a:b] for a, b in zip(c[:-1], c[1:])])


def grava(BIN, m, e, *mais):
    P, I = m["P"].astype("<f4"), np.concatenate(m["I"]).astype("<i4"); n = len(P); ks = [len(x) // 3 for x in m["I"]]; p = P.copy()
    if len(e) > 5: p[1:] -= P[:-1]; assert (np.cumsum(p, 0, dtype=np.float32) == P).all(); I = np.diff(I, prepend=0).astype("<i4")
    d = (p + 0.).astype("<f4").tobytes() + b"".join((m["resto"][:, a:b] + 0.).astype("<f4").tobytes() for a, b in ((0, 3), (3, 7), (7, 9), (9, 11), (11, 15))) + m["J"].astype("<i4").tobytes() + m["W"].astype("<f4").tobytes() + I.tobytes()
    z = brotli.compress(d, quality=11, lgwin=22); a = len(BIN); BIN.extend(z); return [a, len(z), n, ks[0], [[x[0], k] for x, k in zip(e[4], ks[1:])]] + e[5:6] + list(mais)


def abre(d, n):
    """resto vem gravado bloco a bloco: N, T, UV, UV2, cor"""
    o, c = [], 0
    for k in (3, 4, 2, 2, 4): o.append(d.ravel()[c:c + n * k].reshape(n, k)); c += n * k
    return np.hstack(o)


def pessoa(pid):
    g = GENTE[pid]; BIN, Y = bytearray(), {}
    e = X["pessoas"][pid]; m = le(B, e); n = e[2]; m["resto"] = abre(m["resto"], n); d = pickle.load(open("%s/pessoa_%s.pkl" % (GE, pid), "rb")); V, O, b = d["V"], d["olhos"], base[g["sx"]]; BI = {x[0]: i for i, x in enumerate(b["BONES"])}
    F = tris([tuple(v for v, _ in q) for q in b["quads"]["body"]])
    Q3 = np.array([(q[0], q[a], q[a + 1]) for q in b["quads"]["body"] for a in (1, 2)]); vt = b["VT"][Q3[..., 1]].mean(1) * [1, -1] + [0, 1]; Q3 = Q3[~(((vt[:, 0] > .752) & (vt[:, 1] > .858)) | ((vt[:, 0] < .16) & (vt[:, 1] > .36) & (vt[:, 1] < .46)))]; Q3 = Q3[selecao(b["V"], Q3[..., 0], b, BI)]
    lb, pal = rostos.bordas(Q3[..., 0], V, b["q"]); N, fo = rostos.formas(V, F, O, pal, g["mix"], D, 1.)
    olho = m["resto"][:, 12] > .9; u = np.unique(Q3[..., 0]); er, iv = cKDTree(V[u]).query(m["P"]); iv = u[iv]; mao = np.abs(b["V"][iv][:, 0]) > .2; assert er[~olho & ~mao].max() < 2e-4, (pid, er[~olho & ~mao].max())
    assert (np.abs(m["resto"][0][:3]) <= 1.01).all()
    bp, bn, ba, bz, bf, bd = rostos.boca(V, lb, [x for x, _ in fo]); k = len(bp)
    # a boca entra na mesma malha da pele
    r = np.zeros((k, 15), np.float32); r[:, :3] = np.round(bn * 64) / 64; r[:, 3:7] = [1, 0, 0, 1]; r[:, 7:9] = .5; r[:, 9:11] = np.round(bp[:, :2] * 512) / 512; r[:, 11] = np.round(ba * 128) / 128; r[:, 13] = np.round((bp[:, 2] + .5) * 256) / 256; r[:, 14] = bz
    J = np.zeros((k, 4), np.int32); J[:, 0] = BI["Head"]; W = np.zeros((k, 4), np.float32); W[:, 0] = 1
    oe = np.nonzero(olho)[0]; s = m["P"][oe, 0] > 0; m["J"][oe] = 0; m["W"][oe] = [1, 0, 0, 0]; m["J"][oe, 0] = np.where(s, no, no + 1); m["resto"][:, 14] = 1
    bi = bf[:, ::-1].ravel() + n; M2 = dict(P=np.vstack([m["P"], np.round(bp * 16384) / 16384]), resto=np.vstack([m["resto"], r]), J=np.vstack([m["J"], J]), W=np.vstack([m["W"], W]), I=[np.r_[x, bi] for x in m["I"]])
    e2 = e[:]; Y["pessoas"] = grava(BIN, M2, e2); Y["olhos"] = [np.round(O[s][0], 5).tolist() for s in "LR"]
    # cada forma: so' os pontos que mudam. indice, deslocamento (1/20000 m) e mudanca da normal (1/127)
    L, blob = [], b""
    for (dv, nv), bb in zip(fo, bd):
        p = np.zeros((n + k, 3)); p[:n] = dv[iv]; p[:n][olho | mao] = 0; p[n:] = bb; q = np.zeros((n + k, 3)); q[:n] = (nv - N)[iv]; q[:n][olho | mao] = 0; i = np.nonzero((np.abs(p).max(1) > 4e-5) | (np.abs(q).max(1) > .03))[0]; pi = np.round(p[i] * 20000).astype("<i2"); qi = np.clip(np.round(q[i] * 63), -127, 127).astype("i1"); L.append(len(i)); blob += np.diff(i, prepend=0).astype("<u2").tobytes() + pi.T.tobytes() + qi.T.tobytes()
    z = brotli.compress(blob, quality=11, lgwin=22); Y["rosto"] = [0, len(z), L]; print(pid, "pontos", n + k, "formas", L, len(z) // 1024, "KB", flush=True)
    from mechas import Cabeca; pv, an = correntes.queixo(V, fo[rostos.NOMES.index("abre")][0], correntes.crua(b, id(b))); Y["queixo"] = [round(float(pv[1]), 5), round(float(pv[2]), 5), round(an, 4)]
    if pid in X["barba"]: Y["barba"] = {k_: correntes.barba(BIN, B, v, k_, V, fo[rostos.NOMES.index("abre")][0], lb, b, le, abre, grava) for k_, v in X["barba"][pid].items()}
    return pid, BIN, Y, z


def penteado(a):
    BIN = bytearray(); return a, BIN, correntes.cabelo(BIN, B, X["cabelo"][a[0]][a[1]], a[1], base[a[0]], le, abre, grava)


ANT, GE, PK, D, OUT = sys.argv[1:6]; B = open(ANT + "/pessoas.bin", "rb").read(); X = json.load(open(ANT + "/pessoas.json")); no = len(X["ossos"])
base = {s: estiliza(pickle.load(open("%s/%s.pkl" % (PK, f), "rb"))) for s, f in (("m", "ronin"), ("f", "ronin_f"))}
if __name__ == "__main__":
    from concurrent.futures import ProcessPoolExecutor
    BIN, RO = bytearray(), bytearray(); Y = dict(X); Y["ossos"] = X["ossos"] + ["OlhoL", "OlhoR"]; Y["formas"] = rostos.NOMES; Y["cabelo"] = {"m": {}, "f": {}}; Y.update({k: {} for k in ("pessoas", "olhos", "queixo", "rosto", "barba")})
    with ProcessPoolExecutor(4) as ex:
        anda = lambda e: [len(BIN) + e[0]] + e[1:]
        for pid, b, y, z in ex.map(pessoa, GENTE):
            for k, v in y.items(): Y[k][pid] = anda(v) if k == "pessoas" else ({n: anda(x) for n, x in v.items()} if k == "barba" else v)
            Y["rosto"][pid][0] = len(RO); RO.extend(z); BIN.extend(b)
        for (sx, k), b, e in ex.map(penteado, [(s, k) for s in "mf" for k in X["cabelo"][s]]): Y["cabelo"][sx][k] = anda(e); BIN.extend(b)
    open(OUT + "/pessoas.bin", "wb").write(BIN); open(OUT + "/rostos.bin", "wb").write(RO); json.dump(Y, open(OUT + "/pessoas.json", "w"), separators=(",", ":")); print("pessoas.bin", len(BIN) // 1024, "KB (antes", len(B) // 1024, ") rostos.bin", len(RO) // 1024, "KB")
