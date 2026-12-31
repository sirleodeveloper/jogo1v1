"""Costura uma roupa em volta do corpo e exporta o .glb (so' pano, couro e ferro: a pessoa vem de pessoas.py).
python dress.py kimono_m corpo.pkl pasta_sim pasta_mh saida.glb   kits: kimono armadura cota gibao tunica manto cabeca, com _m ou _f"""
import sys, os, pickle, json
import numpy as np, bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import *
from sim import soft, axis_t, VY, NY, NX
from body import mhclo
from pessoas import estiliza

who, bodyf, SIM, MH, OUT = sys.argv[1:6]
kit = who.split("_")[0]
bpy.ops.wm.read_factory_settings(use_empty=True)
b = estiliza(pickle.load(open(bodyf, "rb"))); V = b["V"]; W0 = b["W"]; BI = {x[0]: i for i, x in enumerate(b["BONES"])}; pos = b["pos"]
bones = [(x[0], x[1], pos[i]) for i, x in enumerate(b["BONES"])]
J = lambda n: pos[BI[n]]
BQ = [tuple(v for v, _ in q) for q in b["quads"]["body"]]; BF = tris(BQ); BN = norms(V, BF); S = soft(b)
parts = []  # nome, P, F, UV, W, suave
rng = np.random.default_rng(4)
NEW = {}


def bone(n, p, q):
    NEW[n] = len(bones); bones.append((n, p, np.asarray(q, float)))


def full(W):
    return np.pad(W, ((0, 0), (0, 64 - W.shape[1])))


def rigid(n, name):
    W = np.zeros((n, 64)); W[:, BI.get(name, NEW.get(name, 0))] = 1; return W


def near(P, F=None, it=6, only=None):
    B = W0 if only is None else W0 * np.isin(np.arange(W0.shape[1]), [BI[k] for k in only]); ok = B.sum(1) > .2
    return full(closest_weights(P, V[ok], None, B[ok] / B[ok].sum(1, keepdims=True), it, F))


def add(name, m, W=None, smooth_n=True, F=None):
    P, F, UV = m; parts.append([name, np.asarray(P, float), np.asarray(F), np.asarray(UV, float), W if W is not None else near(P, F), smooth_n])


def bodypart(sel, off, it=0, uv=None):
    """pedaco do corpo inflado: luva, meia, perneira, mascara"""
    c = V[np.array([q[:4] for q in BQ])].mean(1); w = W0[np.array([q[:4] for q in BQ])].mean(1); k = sel(c, w); idx = np.nonzero(k)[0]
    F = tris([BQ[i] for i in idx]); u, inv = np.unique(F, return_inverse=True); F = inv.reshape(-1, 3); P = V[u]
    if it: P = smooth(P, F, it, k=.5)
    N = norms(P, F); P = P + N * off; return P, F, u


def body_only(P, F):
    """sem os bracos, para o contorno da cintura nao os abracar"""
    c = P[F].mean(1); return P, F[(np.abs(c[:, 0]) < .185 + .25 * np.clip(c[:, 1] - 1.16, 0, 1)) | (c[:, 1] < .92)]


TORSO = ("Hips", "Spine", "Chest", "ClavL", "ClavR")
def fitted(name, folder, bone_=None, lift=0.):
    P, vt, F3, I = mhclo(V, os.path.join(MH, folder)); u, inv = np.unique(F3.reshape(-1, 2), axis=0, return_inverse=True); F = inv.reshape(-1, 3)
    n = norms(P, F3[:, :, 0]); P = P + n * lift
    W = rigid(len(u), bone_) if bone_ else full(W0[I[u[:, 0]]].mean(1)); parts.append([name, P[u[:, 0]], F, vt[u[:, 1]] * [1, -1] + [0, 1], W, n[u[:, 0]]]); return P

H_ = .053
def vfix(m, h):
    v = m[2][:, 1] / h + .5
    if np.corrcoef(v, m[0][:, 1])[0, 1] > 0: v = 1 - v
    m[2][:, 1] = v; return m
def lame(C, N, h=H_, closed=False, tilt=.16, u0=0.):
    N = unit(N) + np.array([0, tilt, 0]); m = ribbon(C, N, h, .0032, closed, 5, .0028); m[2][:, 0] = m[2][:, 0] / .056 + u0; return vfix(m, h)


def triplano(name, P, F, W, N=None):
    """mapa por lado (frente, costas, laterais, cima), em metros"""
    N = norms(P, F) if N is None else N; n = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); a = np.abs(n) * [1., .8, 1.]; k = a.argmax(1); pick = np.where(k == 2, n[:, 2] < 0, np.where(k == 0, 2 + (n[:, 0] < 0), 4)).astype(int)
    v, F2, uv = charts(P, F, [P[:, [0, 1]] * [1, -1], P[:, [0, 1]] * [-1, -1] + [3, 0], P[:, [2, 1]] * [-1, -1] + [5, 0], P[:, [2, 1]] * [1, -1] + [7, 0], P[:, [0, 2]] + [9, 0]], pick); parts.append([name, P[v], F2, uv, W[v], N[v]])


def borda(P, F, it=14, so=None):
    """alisa so' a beirada: o corte por triangulos deixava dentes de serra"""
    e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); u, c = np.unique(e, axis=0, return_counts=True); u = u[c == 1]; P = P.copy(); n = np.bincount(u.ravel(), minlength=len(P)); on = n == 2
    if so is not None: on &= so
    for _ in range(it):
        S_ = np.zeros_like(P); np.add.at(S_, u[:, 0], P[u[:, 1]]); np.add.at(S_, u[:, 1], P[u[:, 0]]); P[on] = .5 * P[on] + .5 * S_[on] / 2
    return P


def casca(name, sel, off, it=4, desl=None, forma=None):
    """peca justa: pedaco do corpo inflado e amaciado"""
    P, F, u_ = bodypart(sel, off, it); P = forma(P, F) if forma else P; P = borda(P, F); N = norms(P, F)
    if desl is not None: P = P + N * desl(P)[:, None]
    triplano(name, P, F, full(W0[u_])); return P, F


def belt(y, w_, off, th, tilt=0., fold=0., cr=.002):
    C, N = ringpath(cast, y, off, 110, (0, .02), tilt, 6); return ribbon(C, N, w_, th, True, 7, cr, fold=fold)
def bow(at, n, sz, name, tails=.24):
    """no' com lacos e pontas soltas"""
    n = unit(np.asarray(n, float)); x = unit(np.cross([0, 1, 0], n)); y_ = np.cross(n, x); o = np.asarray(at, float); M = []
    M.append(ribbon(spline([o - y_ * .016 + n * .004, o + n * .016, o + y_ * .016 + n * .004], 9), np.tile(n, (9, 1)), .026, .006, nw=5, crown=.004))
    for sg in (1, -1):
        C = spline([o + n * .006, o + x * sg * sz * .5 + n * .020 + y_ * .012, o + x * sg * sz + n * .012 - y_ * .004, o + x * sg * sz * .5 + n * .006 - y_ * .012, o + n * .003], 22); t = np.gradient(C, axis=0); M.append(ribbon(C, np.cross(np.tile(y_, (22, 1)), t), .022, .0022, nw=5, fold=.0008))
    a = join(*M); add(name, a, near(a[0], None, 0, ("Hips", "Spine")))
    for i, sg in enumerate((1, -1)):
        bn = "Tie%d" % i; p0 = o + x * sg * .012 + n * .008; bone(bn + "a", "Hips", p0); bone(bn + "b", bn + "a", p0 - y_ * tails * .5 + x * sg * .01); bone(bn + "e", bn + "b", p0 - y_ * tails + x * sg * .02)
        C = spline([p0, p0 - y_ * tails * .3 + x * sg * .012 + n * .008, p0 - y_ * tails * .65 + x * sg * .010 + n * .012, p0 - y_ * tails * (1 + .08 * sg) + x * sg * .02 + n * .008], 24); r = ribbon(C, np.tile(n, (24, 1)) + x * .15 * sg, .024, .0020, nw=5, fold=.0010)
        t = ((p0 - r[0]) @ y_) / tails; WW = np.zeros((len(t), 64)); k = sst(.3, .7, t); WW[:, NEW[bn + "a"]] = 1 - k; WW[:, NEW[bn + "b"]] = k; add(name, r, WW)


def sola(P, sg):
    """sola do contorno do pe': devolve a malha, os pontos de baixo e o centro"""
    f = P[P[:, 0] * sg > 0]; low = f[f[:, 1] < .045][:, [0, 2]]
    from scipy.spatial import ConvexHull
    hl = low[ConvexHull(low).vertices]; cc = hl.mean(0); C = resample(np.stack([hl[:, 0], 0 * hl[:, 0], hl[:, 1]], 1), 44, True)
    for _ in range(4): C = .5 * C + .25 * (np.roll(C, 1, 0) + np.roll(C, -1, 0))
    d = unit(C - [cc[0], 0, cc[1]]); prof = [(-.030, .008), (.004, .010), (.009, .005), (.009, -.004), (.002, -.010), (-.030, -.010)]; R = np.stack([C + d * a + np.array([0, h + .002, 0]) for a, h in prof], 1); n, kk = R.shape[:2]
    FF = [t for i in range(n) for j in range(kk - 1) for t in ((i * kk + j, (i + 1) % n * kk + j, (i + 1) % n * kk + j + 1), (i * kk + j, (i + 1) % n * kk + j + 1, i * kk + j + 1))]
    A = R.reshape(-1, 3); kbase = len(A); A = np.vstack([A, [cc[0], .010, cc[1]], [cc[0], -.008, cc[1]]]); FF += [((i + 1) % n * kk, i * kk, kbase) for i in range(n)] + [(i * kk + kk - 1, (i + 1) % n * kk + kk - 1, kbase + 1) for i in range(n)]; FF = np.array(FF)
    fn = np.cross(A[FF[:, 1]] - A[FF[:, 0]], A[FF[:, 2]] - A[FF[:, 0]]); 
    if (fn * (A[FF].mean(1) - [cc[0], 0, cc[1]])).sum() < 0: FF = FF[:, ::-1]
    return (A, FF, A[:, [0, 2]] + [0, A[:, 1].mean()]), low, cc


AQUI = os.path.dirname(os.path.abspath(__file__))
exec(open(AQUI + "/%s.py" % ("cabeca" if kit == "cabeca" else "traje_japao" if kit in ("kimono", "armadura") else "traje_mundo")).read())

# ------------------------------------------------ torcao do braco, oclusao e saida
def twist(P, W):
    for s in "LR":
        for a, e, tw, lo, hi, inv in (("UpArm", "LoArm", "UpTw", .10, .85, True), ("LoArm", "Hand", "LoTw", .10, .95, False)):
            t = sst(lo, hi, axis_t(P, J(a + s), J(e + s))); k = (1 - t if inv else t) * W[:, BI[a + s]]; W[:, BI[tw + s]] += k; W[:, BI[a + s]] -= k
    return W
g = {}
for n, P, F, uv, W, N in parts: g.setdefault(n, []).append((P, F, uv, W, N))
glb = Glb(bones); tot = 0; occ = caster([(p[1], p[2]) for p in parts if "_" not in p[0].replace("_ombro", "")] + [(V, BF)])
from mathutils import Vector
def shade(P, N, rays=22, dist=.22):
    d = unit(np.random.default_rng(1).normal(size=(rays, 3))); o = np.zeros(len(P))
    for i in range(len(P)):
        n = N[i]; q = Vector(P[i] + n * .004); s_ = t_ = 0.
        for r in d:
            c = float(r @ n); 
            if c < 0: r, c = -r, -c
            t_ += c; h = occ.ray_cast(q, Vector(r), dist); s_ += c * (1. if h[0] is None else h[3] / dist * .7)
        o[i] = s_ / t_
    return o
for n, L in g.items():
    k = 0; Fs = []
    for l in L: Fs.append(l[1] + k); k += len(l[0])
    P, uv, W = (np.concatenate([l[i] for l in L]) for i in (0, 2, 3)); F = np.concatenate(Fs); N = np.concatenate([l[4] if isinstance(l[4], np.ndarray) else norms(l[0], l[1]) for l in L])
    lp = lap(len(P), F); cv = np.einsum("ij,ij->i", N, P - lp @ P) / np.maximum(np.sqrt(np.asarray((lp @ (P ** 2)) - (lp @ P) ** 2).sum(1)), 1e-5)
    A = shade(P, N); A = .6 * A + .4 * (lp @ A)
    glb.mesh(n, P, N, uv, np.stack([A, .5 + .5 * np.clip(cv * 1.5, -1, 1), P[:, 2] + .5, np.ones(len(P))], 1), twist(P, W.copy()), F); tot += len(F); print("%-8s %6d v %6d t" % (n, len(P), len(F)))
print("total", tot, "ossos", len(bones)); glb.save(OUT)
conv = b["grips"]; json.dump({"height": float(b["topY"]), "eye": [[0.03, float(b["topY"] - .105), .1], .0145], "bones": {x[0]: np.round(x[2], 5).tolist() for x in bones[:len(BI)]}, "dona": {"kimono": [0, 1, 2, 3], "armadura": [0, 1, -1, -1], "manto": [0, 1, -1, -1]}.get(kit, [-1] * 4), **({"hc": hc.tolist()} if kit == "cabeca" else {}), "extra": [[x[0], x[1], np.round(x[2], 5).tolist()] for x in bones[len(BI):]], **{"grip" + s: {"pos": np.round(conv[s][0], 5).tolist(), "axis": np.round(conv[s][1], 5).tolist()} for s in "LR"}}, open(OUT[:-4] + ".json", "w"), indent=1)
