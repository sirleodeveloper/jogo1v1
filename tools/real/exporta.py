"""Leva pessoas, cabelos e barbas para o jogo.
python exporta.py pasta_das_pessoas assets/real   -> pessoas.bin, pessoas.json (malhas) e tex/pessoa_<id>.bin (WebP)"""
from PIL import Image
import sys, os, json, brotli, pickle
import numpy as np, cv2
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import sst, norms, unit
from pessoas import GENTE
from mechas import NOMES, BARBAS
from maos import DEDOS
GE, OUT = sys.argv[1:3]; BIN = bytearray(); IX = {"pessoas": {}, "pele": {}, "cabelo": {"m": {}, "f": {}}, "barba": {}, "nomes": {"cabelo": NOMES, "barba": BARBAS}}
q = lambda a, k: (np.round(np.asarray(a, float) * k) / k).astype("<f4").tobytes()  # numeros redondos ocupam menos


def fio_dir(P, N, UV, F):
    """direcao em que o fio corre (V da textura), para o brilho do cabelo"""
    e1, e2 = P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]; a, b = UV[F[:, 1]] - UV[F[:, 0]], UV[F[:, 2]] - UV[F[:, 0]]; t = -e1 * b[:, :1] + e2 * a[:, :1]; t *= np.sign(a[:, :1] * b[:, 1:] - a[:, 1:] * b[:, :1]); T = np.zeros_like(P)
    for k in range(3): np.add.at(T, F[:, k], t)
    return unit(T - N * np.einsum("ij,ij->i", T, N)[:, None])


def lods(P, F):
    """versoes com menos triangulos para quando o lutador esta' longe: (erro em metros, indices)"""
    import meshoptimizer as mo; o = []; v = np.ascontiguousarray(P, np.float32); i = np.ascontiguousarray(F.ravel(), np.uint32); esc = float(mo.simplify_scale(v))
    for k in (.42, .16):
        d = np.zeros_like(i); err = np.zeros(1, np.float32); n = mo.simplify(d, i, v, target_index_count=int(len(i) * k) // 3 * 3, target_error=.08, result_error=err)
        if n < len(i) * .9: o.append((float(err[0]) * esc, d[:n].astype("<i4")))
    return o


def grava(P, N, UV, C2, J, W, F, fino=1):
    """por ponto: P 12, N 12, T 16, UV 8, UV2 8, cor 16, ossos 16 (int), pesos 16; depois os indices, inteiros e reduzidos"""
    e_ = 1 if fino else .25; W = np.round(W * 255 * e_) / 255 / e_; W[:, 0] += 1 - W.sum(1); T = np.hstack([fio_dir(P, N, UV, F), np.ones((len(P), 1))]); L = lods(P, F)
    F = F[:, ::-1]; L = [(e, x.reshape(-1, 3)[:, ::-1].ravel()) for e, x in L]  # o motor olha a face pelo outro lado
    d = q(P, 16384 if fino else 8192) + q(N, 128 * e_) + q(T, 64 * e_) + q(UV, 4096 if fino else 256) + q(P[:, :2], 512 * e_) + q(np.hstack([C2, P[:, 2:] + .5, np.ones((len(P), 1))]), 256 * e_) + J.astype("<i4").tobytes() + q(W, 1020 * e_) + F.astype("<i4").tobytes() + b"".join(x.tobytes() for _, x in L)
    r = [len(P), len(F), [[round(e, 6), len(x) // 3] for e, x in L]]
    if not fino: d = passo(d, len(P)); r.append(1)
    z = brotli.compress(d, quality=11, lgwin=22); a = len(BIN); BIN.extend(z); return [a, len(z)] + r


def passo(d, n):
    """cabelo e barba: pontos e indices guardados como diferenca para o anterior. Volta igual (numeros redondos, soma exata) e ocupa um terco menos"""
    P = np.frombuffer(d[:n * 12], "<f4").reshape(-1, 3); I = np.frombuffer(d[n * 104:], "<i4"); D = P.copy(); D[1:] -= P[:-1]; assert (np.cumsum(D, 0, dtype=np.float32) == P).all()
    return (D + 0.).astype("<f4").tobytes() + d[n * 12:n * 104] + np.diff(I, prepend=0).astype("<i4").tobytes()


base = {}
for s, f in (("m", "ronin"), ("f", "ronin_f")): b = pickle.load(open(sys.argv[3] + "/%s.pkl" % f, "rb")); base[s] = b
def quatro(W):
    o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o, w / np.maximum(w.sum(1, keepdims=True), 1e-9)
def torce(b, P, W):
    BI = {x[0]: i for i, x in enumerate(b["BONES"])}; J = lambda n: b["pos"][BI[n]]; W = W.copy()
    for s in "LR":
        a, h = J("LoArm" + s), J("Hand" + s); k = sst(.10, .95, (P - a) @ (h - a) / ((h - a) @ (h - a))) * W[:, BI["LoArm" + s]]; W[:, BI["LoTw" + s]] += k; W[:, BI["LoArm" + s]] -= k
    return W
def fio(m, k): # no cabelo: tom claro/escuro e quanto a ponta esta' solta; ossos fixos Head, Neck, Chest
    J = np.tile([0, 1, 2, 0], (len(m["P"]), 1)); return grava(m["P"], m["N"], m["UV"], np.stack([m["C"], m["S"]], 1), J, m["W"], m["F"], 0)
IX["ossos"] = [x[0] for x in base["m"]["BONES"]]; assert IX["ossos"] == [x[0] for x in base["f"]["BONES"]]
IX["ossos"] += [n + s for s in "LR" for n in DEDOS]  # as pessoas passam por maos.py antes daqui
SO = "so_pessoas" in sys.argv  # cabelo e barba iguais aos que ja' estao em OUT
if SO: VB, VX = open(OUT + "/pessoas.bin", "rb").read(), json.load(open(OUT + "/pessoas.json"))
def copia(e): a = len(BIN); BIN.extend(VB[e[0]:e[0] + e[1]]); return [a] + e[1:]
for i, g in GENTE.items():
    d = pickle.load(open(GE + "/pessoa_%s.pkl" % i, "rb")); J, w = quatro(torce(base[g["sx"]], d["P"], d["W"])); IX["pessoas"][i] = grava(d["P"], d["N"], d["UV"], d["C"], J, w, d["F"])
    if "sem_pintura" not in sys.argv: im = cv2.imread(GE + "/pessoa_%s.png" % i, -1); Image.fromarray(cv2.cvtColor(im, cv2.COLOR_BGRA2RGBA)).save(OUT + "/tex/pessoa_%s.bin" % i, "WEBP", quality=95, exact=True, method=4)  # exact: a cor fica mesmo onde o alfa e' zero
    IX["pele"][i] = "%02x%02x%02x" % tuple(g["pele"])
    if SO and i in VX["barba"]: IX["barba"][i] = {k: copia(v) for k, v in VX["barba"][i].items()}
    elif "barbas" in d: IX["barba"][i] = {k: fio(v, k) for k, v in d["barbas"].items()}
if SO: IX["cabelo"] = {s: {k: copia(v) for k, v in VX["cabelo"][s].items()} for s in "mf"}
for s in "" if SO else "mf":
    for k, v in pickle.load(open(GE + "/mechas_%s.pkl" % s, "rb")).items(): IX["cabelo"][s][k] = fio(v, k)
open(OUT + "/pessoas.bin", "wb").write(BIN); json.dump(IX, open(OUT + "/pessoas.json", "w"), separators=(",", ":")); print("pessoas.bin", len(BIN) // 1024, "KB", {k: v[1] // 1024 for k, v in IX["cabelo"]["f"].items()}, IX["pessoas"]["kenji"])
