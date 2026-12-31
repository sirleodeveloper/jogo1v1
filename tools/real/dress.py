"""Veste os dois lutadores do teste realista e exporta o .glb.
python dress.py ronin corpo.pkl pasta_sim pasta_mh saida.glb"""
import sys, os, pickle, json
import numpy as np, bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import *
from sim import soft, axis_t, VY, NY, NX
from body import mhclo

who, bodyf, SIM, MH, OUT = sys.argv[1:6]
kit = who.split("_")[0]  # ronin, ronin_f, samurai, samurai_f: a roupa e' a mesma, o corpo muda
bpy.ops.wm.read_factory_settings(use_empty=True)
b = pickle.load(open(bodyf, "rb")); V = b["V"]; W0 = b["W"]; BI = {x[0]: i for i, x in enumerate(b["BONES"])}; pos = b["pos"]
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
# ------------------------------------------------ pele
fq = b["quads"]["body"]; c = V[np.array(BQ)].mean(1); w = W0[np.array(BQ)].mean(1)
xv = np.clip((c[:, 1] - VY) / (NY - VY), 0, 1.2) * NX + .035
k = (w[:, BI["Head"]] + w[:, BI["Neck"]] > .5) | ((c[:, 2] > .0) & (c[:, 1] > VY - .05) & (np.abs(c[:, 0]) < xv)) | ((c[:, 1] > NY - .02) & (np.abs(c[:, 0]) < .10))
for s, sg in (("L", 1), ("R", -1)):
    k |= ((c - J("LoArm" + s)) @ (J("Hand" + s) - J("LoArm" + s)) / np.sum((J("Hand" + s) - J("LoArm" + s)) ** 2) > .45) & (c[:, 0] * sg > .2) & (c[:, 1] > .8)
fc = np.array([(q[0], q[a], q[a + 1]) for i in np.nonzero(k)[0] for q in [fq[i]] for a in (1, 2)]); u, inv = np.unique(fc.reshape(-1, 2), axis=0, return_inverse=True); F = inv.reshape(-1, 3)
uv = b["VT"][u[:, 1]] * [1, -1] + [0, 1]; P = V[u[:, 0]]; parts.append(["skin", P, F, uv, full(W0[u[:, 0]]), BN[u[:, 0]]])


def fitted(name, folder, bone_=None, lift=0.):
    P, vt, F3, I = mhclo(V, os.path.join(MH, folder)); u, inv = np.unique(F3.reshape(-1, 2), axis=0, return_inverse=True); F = inv.reshape(-1, 3)
    n = norms(P, F3[:, :, 0]); P = P + n * lift
    W = rigid(len(u), bone_) if bone_ else full(W0[I[u[:, 0]]].mean(1)); parts.append([name, P[u[:, 0]], F, vt[u[:, 1]] * [1, -1] + [0, 1], W, n[u[:, 0]]]); return P


fitted("eyes", "sys/eyes/high-poly", "Head"); fitted("lashes", "sys/eyelashes/eyelashes01"); fitted("brows", "sys/eyebrows/" + ("eyebrow010" if kit == "ronin" else "eyebrow006"))

# ------------------------------------------------ blusa
KP, KF = pickle.load(open(SIM + "/%s_kosode.pkl" % who, "rb")); KF = KF[(KP[KF].mean(1)[:, 1] > 1.015) | (np.abs(KP[KF].mean(1)[:, 0]) > .20)]; u_k, KF = np.unique(KF, return_inverse=True); KF = KF.reshape(-1, 3); KP = smooth(KP[u_k], KF, 1, k=.4); KW = near(KP, KF, 14)
UVs, pick, cen = [], np.zeros(len(KF), int), KP[KF].mean(1); kn = np.cross(KP[KF[:, 1]] - KP[KF[:, 0]], KP[KF[:, 2]] - KP[KF[:, 0]])
UVs.append(KP[:, [0, 1]] * [1, -1])
pick[kn[:, 2] < 0] = 1; UVs.append(KP[:, [0, 1]] * [-1, -1] + [3, 0])
for s, sg in (("L", 1), ("R", -1)):
    a, m, h = J("UpArm" + s), J("LoArm" + s), J("Hand" + s)
    L = np.clip(axis_t(KP, a, m), -.4, 1) * .235 + np.clip(axis_t(KP, m, h), 0, 1.3) * .24; t2 = np.clip(axis_t(KP, m, h), 0, 1); cc = np.where(t2[:, None] > 0, m + t2[:, None] * (h - m), a + np.clip(axis_t(KP, a, m), 0, 1)[:, None] * (m - a))
    r = KP - cc; ax = unit(m - a); f = unit(np.cross(ax, [0, 1, 0])) * sg; up = np.cross(f, ax)
    ang = np.arctan2(r @ np.array([0, 1., 0]), r @ np.array([0, 0, 1.]))
    on = cen[:, 0] * sg > .215; back = kn[:, 2] < 0
    UVs += [np.stack([5 + sg + (KP - a) @ np.array([0, 1., 0]) * -1, L], 1), np.stack([9 + sg + (KP - a) @ np.array([0, 1., 0]), L], 1)]
    pick[on & ~back] = len(UVs) - 2; pick[on & back] = len(UVs) - 1
    # manga que pende
    e = m + (h - m) * .55; bone("Slv" + s, "LoArm" + s, e); bone("SlvEnd" + s, "Slv" + s, e + [0, -.17, 0])
    drop = np.clip(-(r @ np.array([0, 1., 0])), 0, 1); k_ = sst(.055, .15, drop) * sst(.1, .5, t2) * (KP[:, 0] * sg > .22)
    KW *= (1 - k_)[:, None]; KW[:, NEW["Slv" + s]] += k_
v, F, uv = charts(KP, KF, UVs, pick); parts.append(["kosode", KP[v], F, uv, KW[v], norms(KP, KF)[v]])

# gola: tira que desce do pescoco e cruza no peito
cast = caster([(KP, KF), (V, BF)])
neckc = np.array([0, 0, J("Neck")[2] - .012])
def collar(side, lift, inset, w_, end):
    pts = []
    for a in np.linspace(0, 1, 7):  # nuca -> lado do pescoco
        th = np.pi - side * a * np.pi * .52; d = np.array([np.sin(th), 0, np.cos(th)]); y = NY + .010 - .012 * a + .004; h = hit(cast, neckc + [0, y, 0] + d * .3, -d, .3); r = np.linalg.norm((h - neckc)[[0, 2]]) if h is not None else .065
        pts.append((neckc + [0, y, 0] + d * np.clip(r, .050, .064) + d * lift, d * .93 + [0, .36, 0]))
    x0, y0 = pts[-1][0][:2]
    for a in np.linspace(0, 1, 12)[1:]:
        x = x0 + (end[0] - x0) * a + side * (-inset); y = y0 + (end[1] - y0) * a; best = None
        for dx in (-.012, 0, .012):
            h = hit(cast, [x + dx, y, .6], [0, 0, -1], .8)
            if h is not None and (best is None or h[2] > best): best = h[2]
        pts.append((np.array([x, y, (best or .1) + lift]), np.array([x * 1.2, .35 * (1 - a), 1.])))
    C = np.array([p for p, _ in pts]); N = np.array([n for _, n in pts])
    for _ in range(3): C[1:-1, 2] = .5 * C[1:-1, 2] + .25 * (C[2:, 2] + C[:-2, 2])
    C = spline(C, 56); N = unit(spline(N, 56)); return ribbon(C, N, w_, .0035, nw=7, crown=.0015)
if kit == "ronin":
    m = join(collar(-1, .003, .010, .040, (.080, 1.062)), collar(1, .008, .010, .040, (-.080, 1.062))); add("juban", m, near(m[0], None, 0, TORSO + ("Neck",)))
    m = join(collar(-1, .007, -.008, .050, (.095, 1.060)), collar(1, .013, -.008, .050, (-.095, 1.060))); add("collar", m, near(m[0], None, 0, TORSO + ("Neck",)))
else:
    m = join(collar(-1, .003, .004, .040, (.080, 1.062)), collar(1, .008, .004, .040, (-.080, 1.062))); add("collar", m, near(m[0], None, 0, TORSO + ("Neck",)))

# forro da nuca: tapa o vao entre a gola e as costas da blusa
P, F, u_ = bodypart(lambda c, w: (c[:, 1] > NY - .085) & (c[:, 1] < NY + .004) & (c[:, 2] < neckc[2] - .022) & (np.abs(c[:, 0]) < .085), .0075, 4); add("collar", (P, F, P[:, :2]), full(W0[u_]))

# forro do decote: entre a gola e a beirada da blusa aparece pano, nunca pele
if kit == "ronin":
    P, F, u_ = bodypart(lambda c, w: (c[:, 1] > NY - .150) & (c[:, 1] < NY + .012) & (c[:, 2] > neckc[2] - .03) & (np.abs(c[:, 0]) < .042 + .062 * np.clip((c[:, 1] - NY + .150) / .150, 0, 1)) & (np.abs(c[:, 0]) > .004 + .049 * np.clip((c[:, 1] - NY + .150) / .150, 0, 1)), .0022, 0); add("collar", (P, F, P[:, :2]), full(W0[u_]))

# ------------------------------------------------ hakama
HP, HF = pickle.load(open(SIM + "/%s_hakama.pkl" % who, "rb")); HP = smooth(HP, HF, 1, k=.35); hn = norms(HP, HF); HW = np.zeros((len(HP), 64)); y = HP[:, 1]
kn_ = J("LoLegL")[1]
for s, sg in (("L", 1), ("R", -1)):
    on = HP[:, 0] * sg > 0; leg = sst(.97, .80, y + .05 * np.clip(-HP[:, 2] * 6, -1, 1))
    HW[on, BI["Hips"]] = (1 - leg)[on]; HW[on, BI["UpLeg" + s]] = leg[on]
    if kit == "ronin":
        knee = J("LoLeg" + s); ank = J("Foot" + s)
        for n, d in (("F", (0, 1)), ("B", (0, -1)), ("O", (sg, 0)), ("I", (-sg, 0))):
            q = np.array([knee[0] + d[0] * .085, .50, knee[2] + d[1] * .10]); q2 = np.array([ank[0] + d[0] * .105, .32, ank[2] + d[1] * .125]); q3 = np.array([ank[0] + d[0] * .115, .13, ank[2] + d[1] * .14])
            bone("Hk1%s%s" % (n, s), "UpLeg" + s, q); bone("Hk2%s%s" % (n, s), "Hk1%s%s" % (n, s), q2); bone("HkE%s%s" % (n, s), "Hk2%s%s" % (n, s), q3)
        cx = J("UpLeg" + s)[0] + (knee[0] - J("UpLeg" + s)[0]) * np.clip((J("UpLeg" + s)[1] - y) / (J("UpLeg" + s)[1] - knee[1]), 0, 1.6)
        d = unit(np.stack([HP[:, 0] - cx, HP[:, 2] - .015], 1)); k1 = sst(.60, .44, y); k2 = sst(.36, .24, y)
        ds = [np.clip(d @ np.array(x, float), 0, 1) ** 2 for x in ((0, 1), (0, -1), (sg, 0), (-sg, 0))]
        for n, q in zip("FBOI", ds):
            fw = .42; HW[on, NEW["Hk1%s%s" % (n, s)]] = (leg * k1 * (1 - k2) * q)[on] * (1 - fw); HW[on, NEW["Hk2%s%s" % (n, s)]] = (leg * k1 * k2 * q)[on] * (1 - fw)
        HW[on, BI["UpLeg" + s]] *= (1 - k1)[on]; HW[on, BI["LoLeg" + s]] += (leg * k1)[on] * fw
    else:
        k1 = sst(.58, .42, y); HW[on, BI["UpLeg" + s]] *= (1 - k1)[on]; HW[on, BI["LoLeg" + s]] = (leg * k1)[on]
Lh = lap(len(HP), HF)
for _ in range(8): HW = .5 * HW + .5 * (Lh @ HW)
th = np.arctan2(HP[:, 2] - .015, np.abs(HP[:, 0]) - .13); u0 = th * .155 + (HP[:, 0] > 0) * 2; u1 = np.where(th < 0, th + 2 * np.pi, th) * .155 + (HP[:, 0] > 0) * 2
q = th[HF]; v, F, uv = charts(HP, HF, [np.stack([u0, -y], 1), np.stack([u1, -y], 1)], (q.max(1) - q.min(1) > 3).astype(int)); parts.append(["hakama", HP[v], F, uv, HW[v], hn[v]])

# ------------------------------------------------ faixas da cintura
cast = caster([body_only(KP, KF), body_only(HP, HF), body_only(V, BF)])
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
if kit == "ronin":
    m = belt(1.052, .078, .010, .005, .0, .0012, .003); add("obi", m, near(m[0], None, 0, TORSO))
    m = join(belt(1.012, .030, .007, .003, .02, .0008), belt(.990, .028, .009, .003, -.018, .0008)); add("himo", m, near(m[0], None, 0, ("Hips", "Spine")))
    f = hit(cast, [0, 1.0, .6], [0, 0, -1]); bow([0.012, .998, f[2] + .012], [0, 0, 1], .062, "himo")

# ------------------------------------------------ pernas e pes
shin = lambda c, w: (c[:, 1] < .47) & (c[:, 1] > .075) & (np.abs(c[:, 0]) > .02) & (c[:, 1] < .6)
P, F, u_ = bodypart(shin, .006, 3); add("kyahan", (P, F, np.stack([np.arctan2(P[:, 0] - np.sign(P[:, 0]) * .165, P[:, 2]) * .055, -P[:, 1]], 1)), full(W0[u_]))
P, F, u_ = bodypart(lambda c, w: c[:, 1] < .115, .0055, 7); add("tabi", (P, F, P[:, [0, 2]] * 1.), full(W0[u_]))
cords = []; soles = []
for s, sg in (("L", 1), ("R", -1)):
    f = P[P[:, 0] * sg > 0]; low = f[f[:, 1] < .045][:, [0, 2]]
    from scipy.spatial import ConvexHull
    hl = low[ConvexHull(low).vertices]; cc = hl.mean(0); C = resample(np.stack([hl[:, 0], 0 * hl[:, 0], hl[:, 1]], 1), 44, True)
    for _ in range(4): C = .5 * C + .25 * (np.roll(C, 1, 0) + np.roll(C, -1, 0))
    d = unit(C - [cc[0], 0, cc[1]]); prof = [(-.030, .008), (.004, .010), (.009, .005), (.009, -.004), (.002, -.010), (-.030, -.010)]; R = np.stack([C + d * a + np.array([0, h + .002, 0]) for a, h in prof], 1); n, kk = R.shape[:2]
    FF = [t for i in range(n) for j in range(kk - 1) for t in ((i * kk + j, (i + 1) % n * kk + j, (i + 1) % n * kk + j + 1), (i * kk + j, (i + 1) % n * kk + j + 1, i * kk + j + 1))]
    A = R.reshape(-1, 3); kbase = len(A); A = np.vstack([A, [cc[0], .010, cc[1]], [cc[0], -.008, cc[1]]]); FF += [((i + 1) % n * kk, i * kk, kbase) for i in range(n)] + [(i * kk + kk - 1, (i + 1) % n * kk + kk - 1, kbase + 1) for i in range(n)]; FF = np.array(FF)
    fn = np.cross(A[FF[:, 1]] - A[FF[:, 0]], A[FF[:, 2]] - A[FF[:, 0]]); 
    if (fn * (A[FF].mean(1) - [cc[0], 0, cc[1]])).sum() < 0: FF = FF[:, ::-1]
    soles.append((A, FF, A[:, [0, 2]] + [0, A[:, 1].mean()]))
    fc_ = caster([(P, F[P[F].mean(1)[:, 0] * sg > 0])]); ank = J("Foot" + s)
    for y_, tl in ((.088, .010), (.104, -.012), (.072, .030)):
        C, N = ringpath(fc_, y_, .004, 40, (ank[0], ank[2] + .01), tl, 1); cords.append(tube(C, .0042, 6, True, lobes=3, twist=160))
    top = lambda x, z: (hit(fc_, [x, .3, z], [0, -1, 0]) if hit(fc_, [x, .3, z], [0, -1, 0]) is not None else np.array([x, .03, z])) + [0, .005, 0]
    z0, z1 = low[:, 1].min(), low[:, 1].max(); tz = z0 + (z1 - z0) * .86; tx = cc[0] - sg * .012 + (low[low[:, 1] > tz][:, 0].mean() - cc[0]) * .6
    for e in (1, -1):
        q = [top(tx, tz)] + [top(tx + (cc[0] + e * .040 - tx) * a, tz + (z0 + (z1 - z0) * .42 - tz) * a) for a in (.35, .7, 1.)]; q.append(np.array([cc[0] + e * .048, .018, z0 + (z1 - z0) * .30])); cords.append(tube(spline(q, 22), .0045, 6, lobes=3, twist=160))
m = join(*soles); add("straw", m, near(m[0], None, 0, ("FootL", "FootR"))); m = join(*cords); add("straw", m, near(m[0], None, 0, ("FootL", "FootR", "LoLegL", "LoLegR")))

H_ = .053
def vfix(m, h):
    v = m[2][:, 1] / h + .5
    if np.corrcoef(v, m[0][:, 1])[0, 1] > 0: v = 1 - v
    m[2][:, 1] = v; return m
def lame(C, N, h=H_, closed=False, tilt=.16, u0=0.):
    N = unit(N) + np.array([0, tilt, 0]); m = ribbon(C, N, h, .0032, closed, 5, .0028); m[2][:, 0] = m[2][:, 0] / .056 + u0; return vfix(m, h)

# ------------------------------------------------ cabelo do ronin / armadura do samurai
if kit == "ronin":
    HR = fitted("hair", "hair/hair/rehmanpolanski_hair_bun_brown", "Head", .001)
    for s, sg in (("L", 1), ("R", -1)):  # guarda de couro no antebraco, amarrada
        a, h = J("LoArm" + s), J("Hand" + s); P, F, u_ = bodypart(lambda c, w: (axis_t(c, a, h) > .42) & (axis_t(c, a, h) < 1.02) & (c[:, 0] * sg > .3), .0055, 4)
        ax = unit(h - a); x_ = unit(np.cross(ax, [0, 1, 0])); y_ = np.cross(x_, ax); r = P - a; add("tekko", (P, F, np.stack([np.arctan2(r @ x_, r @ y_) * .04, r @ ax], 1)), full(W0[u_]))
        cb = caster([(P, F)]); M = []
        for t in (.50, .60, .70, .80, .92):
            o = a + (h - a) * t; C = []
            for q in np.linspace(0, 2 * np.pi, 26, endpoint=False):
                d = x_ * np.cos(q) + y_ * np.sin(q) + ax * .15 * np.sin(q + t * 9); g = hit(cb, o + d * .2, -d, .2); C.append((g if g is not None else o + d * .035) + unit(d) * .0022)
            M.append(tube(np.array(C), .0026, 6, True, lobes=2, twist=300))
        m = join(*M); add("cord", m, near(m[0], None, 0, ("LoArm" + s, "LoTw" + s, "Hand" + s)))
else:
    allb = caster([body_only(KP, KF), body_only(HP, HF), body_only(V, BF)]); L = []
    # peitoral em laminas
    for i in range(7):
        y_ = 1.015 + i * .043; C, N = ringpath(allb, min(y_, 1.27), .016 + .004 * np.sin(i / 6 * np.pi), 120, (0, .02), 0, 8); C[:, 1] = y_
        if i < 4: L.append(lame(C, N, closed=True))
        else:
            xw = [.158, .148, .138][i - 4]
            for f in (1, -1):
                kk = (N[:, 2] * f > .15) & (np.abs(C[:, 0]) < xw); id_ = np.nonzero(kk)[0]; id_ = id_[np.argsort(np.arctan2(C[id_, 0], C[id_, 2] * f - .0))]; cc = resample(C[id_], 40); nn = unit(np.stack([cc[:, 0] * 2.2, 0 * cc[:, 0], np.full(40, .2 * f)], 1)); L.append(lame(cc, nn))
    m = join(*L); WW = np.zeros((len(m[0]), 64)); kk = sst(1.04, 1.14, m[0][:, 1]); WW[:, BI["Chest"]] = kk; WW[:, BI["Spine"]] = 1 - kk; add("lames", m, WW)
    fr = hit(allb, [.09, 1.30, .6], [0, 0, -1])[2] + .018; bk = hit(allb, [.09, 1.30, -.6], [0, 0, 1])[2] - .018; st = []
    for sg in (1, -1):
        t = hit(allb, [sg * .100, 1.7, .0], [0, -1, 0]); C = spline([[sg * .098, 1.285, fr], [sg * .100, 1.355, fr - .035], [sg * .102, t[1] + .007, .005], [sg * .102, 1.36, bk + .035], [sg * .10, 1.285, bk]], 40); N = C - np.array([sg * .05, 1.28, 0]); N[:, 0] = 0; st.append(ribbon(C, N, .058, .006, nw=7, crown=.003))
    m = join(*st); add("lacquer", m, rigid(len(m[0]), "Chest"))
    # saia de laminas: cada painel tem seu osso
    for i in range(7):
        a = 2 * np.pi * (i + .5) / 7 + np.pi / 7 * 0; C0, N0 = ringpath(allb, .975, .018, 140, (0, .02), 0, 8); M = []; idx = (np.arange(-9, 10) + int(a / 6.283 * 140)) % 140; c0 = C0[idx].mean(0); n0 = unit(N0[idx].mean(0)); bn = "Kz%d" % i; bone(bn, "Hips", [C0[idx[9]][0], .985, C0[idx[9]][2]])
        for j in range(5):
            cc = resample(C0[idx], 14); cc = c0 + (cc - c0) * (1.05 + .035 * j); cc[:, 1] = .957 - j * .045; cc += n0 * (.004 + .013 * j); M.append(lame(cc, np.tile(n0, (14, 1)) + (cc - c0) * 3, .054, u0=i * .3))
        e = C0[idx[9]] + n0 * .07; bone(bn + "e", bn, [e[0], .74, e[2]]); m = join(*M); add("lames", m, rigid(len(m[0]), bn))
    # faixa por cima da armadura
    acst = caster([body_only(p[1], p[2]) for p in parts if p[0] in ("lames", "kosode", "hakama")]); C, N = ringpath(acst, 1.028, .003, 110, (0, .02), 0, 6); m = ribbon(C, N, .046, .004, True, 7, .002, fold=.0012); add("obi", m, near(m[0], None, 0, ("Hips", "Spine")))
    f = C[np.argmax(C[:, 2])]; bow([.03, 1.028, f[2] + .008], [0.1, 0, 1], .06, "obi", .26)
    for s, sg in (("L", 1), ("R", -1)):
        # ombreira
        a, m_, h = J("UpArm" + s), J("LoArm" + s), J("Hand" + s); ax = unit(m_ - a); out = unit(np.array([sg, .55, 0]) - ax * (np.array([sg, .55, 0]) @ ax)); sd = np.cross(ax, out); M = []
        for j in range(6):
            o = a - ax * .010 + ax * j * .043 + out * (.088 + .006 * j); xs = np.linspace(-1, 1, 16); cc = o + sd * (xs * (.112 + .003 * j))[:, None] - out * (.030 * xs ** 2)[:, None]; N = np.tile(out, (16, 1)) + sd * (xs * .5)[:, None] - ax * .12; r = ribbon(cc, N, .053, .0032, nw=5, crown=.0028); r[2][:, 0] /= .056; M.append(vfix(r, .053))
        # testa da ombreira
        o = a - ax * .040 + out * .080; xs = np.linspace(-1, 1, 16); cc = o + sd * (xs * .112)[:, None] - out * (.030 * xs ** 2)[:, None]; cap = ribbon(cc, np.tile(out, (16, 1)) - ax * .5, .030, .006, nw=7, crown=.004)
        bone("Sode" + s, "UpArm" + s, a - ax * .03 + out * .06); bone("SodeE" + s, "Sode" + s, a + ax * .23 + out * .10); r = join(*M); add("lames_ombro", r, rigid(len(r[0]), "Sode" + s)); add("lacquer_ombro", cap, rigid(len(cap[0]), "Sode" + s))
        # talas do antebraco e placa da mao
        cb = caster([(KP, KF), (V, BF)]); ax = unit(h - m_); x_ = unit(np.cross(ax, [0, 1, 0])) * sg; y_ = unit(np.cross(x_, ax)) * sg; outd = unit(np.array([sg, .3, -.3]) - ax * (np.array([sg, .3, -.3]) @ ax)); sd = np.cross(ax, outd); M = []; vb = caster([(V, BF)])
        for q in np.radians([-62, -31, 0, 31, 62]):
            d = outd * np.cos(q) + sd * np.sin(q); C = []
            for t in np.linspace(.20 + .10 * abs(np.sin(q)), .93, 9): o = m_ + (h - m_) * t; g = hit(vb, o + d * .2, -d, .2); C.append(o + d * ((np.linalg.norm(g - o) if g is not None else .035) + .019))
            M.append(ribbon(np.array(C), np.tile(d, (9, 1)), .0165, .0030, nw=5, crown=.0025))
        r = join(*M); add("iron", r, near(r[0], None, 0, ("LoArm" + s, "LoTw" + s)))
        M = []
        for t in (.26, .58, .90):
            C = [];
            for q in np.linspace(0, 2 * np.pi, 26, endpoint=False): d = outd * np.cos(q) + sd * np.sin(q); o = m_ + (h - m_) * t; g = hit(vb, o + d * .2, -d, .2); C.append(o + d * ((np.linalg.norm(g - o) if g is not None else .035) + .0225 + .002 * (np.cos(q) > .3)))
            C = np.array(C); M.append(ribbon(C, C - (m_ + (h - m_) * t), .016, .002, True, nw=5))
        r = join(*M); add("lacquer", r, near(r[0], None, 0, ("LoArm" + s, "LoTw" + s)))
        P, F, u_ = bodypart(lambda c, w: (axis_t(c, m_, h) > .90) & (axis_t(c, m_, h) < 1.32) & (c[:, 0] * sg > .3) & (((c - h) @ outd) > -.004), .0065, 5); add("tekko", (P, F, (P - h) @ np.stack([sd, ax], 1)), full(W0[u_]))
        # caneleira
        M = []; kc = lambda y_: J("LoLeg" + s) + (J("Foot" + s) - J("LoLeg" + s)) * (J("LoLeg" + s)[1] - y_) / (J("LoLeg" + s)[1] - J("Foot" + s)[1])
        for q in np.radians([-75, -50, -25, 0, 25, 50, 75]):
            d = np.array([np.sin(q), 0, np.cos(q)]); C = []
            for y_ in np.linspace(.385, .115, 10): o = kc(y_); g = hit(vb, o + d * .25, -d, .25); C.append(o + d * ((np.linalg.norm(g - o) if g is not None else .05) + .010))
            M.append(ribbon(np.array(C), np.tile(d, (10, 1)), .0235, .0030, nw=5, crown=.0028))
        r = join(*M); add("iron", r, rigid(len(r[0]), "LoLeg" + s)); M = []
        for y_ in (.35, .16):
            C, N = ringpath(caster([(V, BF[V[BF].mean(1)[:, 0] * sg > 0])]), y_, .0135, 40, tuple(kc(y_)[[0, 2]]), 0, 4); M.append(ribbon(C, N, .016, .0022, True, nw=5, fold=.0008))
        r = join(*M); add("obi", r, rigid(len(r[0]), "LoLeg" + s))
# ------------------------------------------------ cabeca: pecas que se poem e tiram
# elmo
hd = V[W0[:, BI["Head"]] > .9]; topy = hd[:, 1].max(); hc = np.array([0, topy - .118, (hd[hd[:, 1] > topy - .12][:, 2].min() + hd[hd[:, 1] > topy - .12][:, 2].max()) / 2]); R = np.array([.098, .140, .122])
nu, nv = 192, 22; th = np.linspace(0, 2 * np.pi, nu, endpoint=False); G = np.zeros((nv, nu, 3))
for j in range(nv):
    a = j / (nv - 1) * np.pi / 2 * .985; rib = 1 + .020 * np.maximum(0, np.cos(th * 32)) ** 10 * min(1, np.cos(a) * 1.8); G[j] = hc + np.stack([np.sin(th) * np.cos(a) ** .82 * R[0] * rib, np.full(nu, np.sin(a) * R[1]), np.cos(th) * np.cos(a) ** .82 * R[2] * rib], 1)
F = np.array([t for j in range(nv - 1) for i in range(nu) for t in ((j * nu + i, j * nu + (i + 1) % nu, (j + 1) * nu + (i + 1) % nu), (j * nu + i, (j + 1) * nu + (i + 1) % nu, (j + 1) * nu + i))]); P = G.reshape(-1, 3); uv = np.stack([np.tile(th, nv) * .1, np.repeat(np.arange(nv), nu) * .008], 1); add("iron_elmo", (P, F, uv), rigid(len(P), "Head"))
tp = P[-1] * [0, 1, 0] + [0, 0, hc[2]]; lath = lambda pr, c_, n_=24: (np.array([[c_[0] + np.cos(a) * r, c_[1] + y_, c_[2] + np.sin(a) * r] for r, y_ in pr for a in np.linspace(0, 2 * np.pi, n_, endpoint=False)]), np.array([t for j in range(len(pr) - 1) for i in range(n_) for t in ((j * n_ + i, (j + 1) * n_ + i, (j + 1) * n_ + (i + 1) % n_), (j * n_ + i, (j + 1) * n_ + (i + 1) % n_, j * n_ + (i + 1) % n_))]))
A, F = lath([(.026, -.002), (.027, .003), (.018, .006), (.016, .011), (.011, .012), (.009, .006), (.002, .004)], tp); add("gold_elmo", (A, F, A[:, [0, 2]]), rigid(len(A), "Head"))
aa = np.linspace(-1.12, 1.12, 40); rm = lambda off, y_, a_=aa: hc + np.stack([np.sin(a_) * (R[0] + off), np.full(len(a_), y_), np.cos(a_) * (R[2] + off)], 1)
C = rm(.030 - .010 * (aa / 1.1) ** 2, -.006); add("lacquer_elmo", ribbon(C, np.tile([0, 1., 0], (40, 1)) + (C - hc) * 4.2, .062, .003, nw=9, crown=.003), rigid(40 * 18, "Head") if False else None); parts[-1][4] = rigid(len(parts[-1][1]), "Head")
C = resample(rm(.004, .010, np.linspace(0, 2 * np.pi, 80, endpoint=False)), 80, True); r = ribbon(C, C - hc - [0, .01, 0], .020, .0035, True, nw=5, crown=.002); add("gold_elmo", r, rigid(len(r[0]), "Head"))
M = []
for j in range(4):
    a_ = np.linspace(1.18 - j * .02, 2 * np.pi - 1.18 + j * .02, 60); C = rm(.012 + .016 * j, -.014 - .034 * j, a_); C[:, 1] -= .006 * np.cos(a_ - np.pi) * j; M.append(ribbon(C, (C - hc) * [1, 0, 1] + [0, .075, 0], .044, .003, nw=5, crown=.0025)); M[-1][2][:, 0] /= .056; vfix(M[-1], .044)
r = join(*M); add("lames_elmo", r, rigid(len(r[0]), "Head")); M = []
for sg in (1, -1):  # abas viradas ao lado do rosto
    C = np.stack([hc + np.array([sg * (.108 + .030 * np.sin(t * 1.4)), -.018, .058 + .030 * np.cos(t * 1.4) - .022]) for t in np.linspace(0, 1, 10)]); M.append(ribbon(C, np.cross(np.gradient(C, axis=0), [0, 1, 0]) * -sg, .046, .003, nw=5, crown=.001))
r = join(*M); add("lacquer_elmo", r, rigid(len(r[0]), "Head"))
t = np.linspace(-1, 1, 41); C = hc + np.stack([.108 * np.sin(t * 2.05), .118 - .100 * np.cos(t * 2.05), np.full(41, R[2] + .012)], 1) + np.stack([0 * t, 0 * t, .020 * np.abs(t)], 1); r = ribbon(C, np.tile([0, .15, 1.], (41, 1)), .030 * np.cos(t * 1.5) ** .7 + .001, .0022, nw=5, crown=.0010); add("gold_elmo", r, rigid(len(r[0]), "Head"))
# mascara de meia face
ey = [p for p in parts if p[0] == "eyes"][0][1]; ec = (ey.min(0) + ey.max(0)) / 2; fz = V[W0[:, BI["Head"]] > .9][:, 2].max()
P, F, u_ = bodypart(lambda c, w: (w[:, BI["Head"]] > .6) & (c[:, 2] > ec[2] - .070) & (c[:, 1] < ec[1] - .021 - .25 * np.abs(c[:, 0]) + .10 * np.clip(.012 - np.abs(c[:, 0]), 0, 1)) & (c[:, 1] > b["chinY"] - .012) & (BN[np.array(BQ)].mean(1)[:, 2] > -.35) & (c[:, 2] > ec[2] - .07 + .0), .0, 0)
P = rim_smooth(P, F, 10); 
for _ in range(26): P = np.where((np.abs(P[:, 1] - (ec[1] - .068)) < .040)[:, None] & (P[:, 2:3] > ec[2] - .02), .5 * P + .5 * (lap(len(P), F) @ P), P)
N = norms(P, F); gr = np.sin((P[:, 1] - ec[1]) * 150 + np.abs(P[:, 0]) * 95) * .0020 * sst(.012, .030, np.abs(P[:, 0])); P = P + N * (.0085 + gr)[:, None]; add("mask_menpo", (P, F, P[:, :2]), rigid(len(P), "Head"))
M = []
for j in range(3): a_ = np.linspace(-1.15, 1.15, 24); C = np.array([0, b["chinY"] - .016 - .026 * j, J("Neck")[2] + .004]) + np.stack([np.sin(a_) * (.076 + .008 * j), 0 * a_, np.cos(a_) * (.086 + .012 * j)], 1); M.append(ribbon(C, (C - [0, C[0, 1], 0]) + [0, .02, 0], .036, .003, nw=5, crown=.002)); M[-1][2][:, 0] /= .056; vfix(M[-1], .036)
r = join(*M); add("lames_menpo", r, .5 * rigid(len(r[0]), "Neck") + .5 * rigid(len(r[0]), "Head")); M = []
for sg in (1, -1):
    C = spline([hc + [sg * .098, -.02, .030], np.array([sg * .070, ec[1] - .055, ec[2] - .045]), np.array([sg * .050, b["chinY"] - .010, ec[2] - .005]), np.array([sg * .006, b["chinY"] - .010, ec[2] + .020])], 24); M.append(tube(C, .0040, 7, lobes=3, twist=220))
r = join(*M); add("cord_menpo", r, rigid(len(r[0]), "Head"))
# chapeus conicos: palha trancada e laca; a copa apoia na cabeca
def cone(r, h, y0, n_=48, sag=.0, th_=.004, waves=0):
    pr = [(r * t, h * (1 - t ** (1 + sag))) for t in np.linspace(.004, 1, 12)]; pr = pr + [(r * .995, -th_)] + [(a * .985, y_ - th_) for a, y_ in pr[::-1]]
    P_ = np.array([[hc[0] + np.cos(a) * q, y0 + y_, hc[2] + np.sin(a) * q] for q, y_ in pr for a in np.linspace(0, 2 * np.pi, n_, endpoint=False)]); k_ = len(pr)
    F_ = np.array([t for j in range(k_ - 1) for i in range(n_) for t in ((j * n_ + i, (j + 1) * n_ + (i + 1) % n_, (j + 1) * n_ + i), (j * n_ + i, j * n_ + (i + 1) % n_, (j + 1) * n_ + (i + 1) % n_))])
    an = np.tile(np.linspace(0, 1, n_, endpoint=False), k_); rr = np.repeat([q for q, _ in pr], n_)
    return P_, F_, np.stack([(P_[:, 0] - hc[0]), (P_[:, 2] - hc[2])], 1)
m = cone(.262, .118, topy - .030, sag=.12); add("straw_palha", m, rigid(len(m[0]), "Head"))
C = np.stack([hc[0] + .262 * np.cos(np.linspace(0, 6.2832, 90, endpoint=False)), np.full(90, topy - .032), hc[2] + .262 * np.sin(np.linspace(0, 6.2832, 90, endpoint=False))], 1); m = tube(C, .0045, 6, True, lobes=3, twist=200); add("straw_palha", m, rigid(len(m[0]), "Head"))
m = cone(.190, .105, topy - .036, sag=.55); add("lacquer_jingasa", m, rigid(len(m[0]), "Head"))
A, F = lath([(.030, .096), (.028, .104), (.016, .110), (.002, .112)], np.array([0, topy - .036, hc[2]])); add("gold_jingasa", (A, F, A[:, [0, 2]]), rigid(len(A), "Head"))
for tag in ("palha", "jingasa"):  # cordao que passa atras da orelha e fecha no queixo
    M = []
    for sg in (1, -1):
        C = spline([np.array([sg * .080, topy - .052, hc[2] + .012]), np.array([sg * .083, ec[1] - .012, ec[2] - .078]), np.array([sg * .056, b["chinY"] + .004, ec[2] - .040]), np.array([sg * .004, b["chinY"] - .012, ec[2] - .012])], 24); M.append(tube(C, .0030, 6, lobes=3, twist=200))
    m = join(*M); add("cord_" + tag, m, rigid(len(m[0]), "Head"))
# hachimaki: faixa na testa com no' e pontas atras
hcast = caster([(V, BF[W0[BF].mean(1)[:, BI["Head"]] > .6])]); fy = ec[1] + .046
C, N = ringpath(hcast, fy, .0045, 90, (0, hc[2]), .010, 6); m = ribbon(C, N, .034, .0030, True, 7, .0010, fold=.0010); add("obi_faixa", m, rigid(len(m[0]), "Head"))
bk = C[np.argmin(C[:, 2])]; M = [ribbon(spline([bk + [0, .014, -.002], bk + [0, 0, -.014], bk + [0, -.014, -.002]], 9), np.tile([0, 0, -1.], (9, 1)), .020, .005, nw=5, crown=.003)]
for sg in (1, -1):
    C = spline([bk + [sg * .004, 0, -.008], bk + [sg * .018, -.030, -.026], bk + [sg * .026, -.085, -.030], bk + [sg * .040, -.150 - .02 * sg, -.040]], 24); M.append(ribbon(C, np.tile([sg * .3, .2, -1.], (24, 1)), .026, .0018, nw=5, fold=.0010))
m = join(*M); add("obi_faixa", m, rigid(len(m[0]), "Head"))
# tapa-olho: guarda de espada presa por cordao, como a de Yagyu Jubei
ex = ec * [0, 1, 1] + [abs(ey[ey[:, 0] > 0][:, 0].mean()), 0, 0]; g_ = hit(hcast, ex + [0, .004, .2], [0, 0, -1], .4); q = np.linspace(0, 2 * np.pi, 28, endpoint=False); o = g_ + [0, 0, .006]; M = []
A = np.vstack([[o + [0, 0, .004]]] + [np.stack([o[0] + np.cos(q) * r, o[1] + np.sin(q) * r * .92, o[2] + z_ - .30 * np.clip(np.cos(q), 0, 1) * r], 1) for r, z_ in ((.012, .004), (.0225, .002), (.0235, -.001), (.021, -.004))])
F = [(0, 1 + i, 1 + (i + 1) % 28) for i in range(28)] + [t for j in range(3) for i in range(28) for t in ((1 + j * 28 + i, 1 + (j + 1) * 28 + i, 1 + (j + 1) * 28 + (i + 1) % 28), (1 + j * 28 + i, 1 + (j + 1) * 28 + (i + 1) % 28, 1 + j * 28 + (i + 1) % 28))]
add("iron_tapa", (A, np.array(F), A[:, :2]), rigid(len(A), "Head"))
C, N = ringpath(hcast, o[1] + .018, .0035, 80, (0, hc[2]), .006, 4); C[:, 1] += -.20 * (C[:, 0] - 0) * (C[:, 2] > hc[2]) * .5; m = tube(C, .0024, 6, True, lobes=2, twist=300); add("cord_tapa", m, rigid(len(m[0]), "Head"))
if os.path.isdir(os.path.join(MH, "bandana")): fitted("kosode_pano", "bandana", "Head", .001)

# ------------------------------------------------ torcao do braco, oclusao e saida
def twist(P, W):
    for s in "LR":
        for a, e, tw, lo, hi, inv in (("UpArm", "LoArm", "UpTw", .10, .85, True), ("LoArm", "Hand", "LoTw", .10, .95, False)):
            t = sst(lo, hi, axis_t(P, J(a + s), J(e + s))); k = (1 - t if inv else t) * W[:, BI[a + s]]; W[:, BI[tw + s]] += k; W[:, BI[a + s]] -= k
    return W
g = {}
for n, P, F, uv, W, N in parts: g.setdefault(n, []).append((P, F, uv, W, N))
glb = Glb(bones); tot = 0; occ = caster([(p[1], p[2]) for p in parts if p[0] not in ("hair", "brows", "lashes", "eyes") and "_" not in p[0].replace("_ombro", "")])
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
    A = shade(P, N) if n not in ("eyes", "lashes", "brows") else np.ones(len(P)); A = .6 * A + .4 * (lp @ A)
    glb.mesh(n, P, N, uv, np.stack([A, .5 + .5 * np.clip(cv * 1.5, -1, 1), P[:, 2] + .5, np.ones(len(P))], 1), twist(P, W.copy()), F); tot += len(F); print("%-8s %6d v %6d t" % (n, len(P), len(F)))
print("total", tot, "ossos", len(bones)); glb.save(OUT)
conv = b["grips"]; json.dump({"height": float(b["topY"]), "eye": [[0.03, float(b["topY"] - .105), .1], .0145], "bones": {x[0]: np.round(x[2], 5).tolist() for x in bones[:len(BI)]}, "extra": [[x[0], x[1], np.round(x[2], 5).tolist()] for x in bones[len(BI):]], **{"grip" + s: {"pos": np.round(conv[s][0], 5).tolist(), "axis": np.round(conv[s][1], 5).tolist()} for s in "LR"}}, open(OUT[:-4] + ".json", "w"), indent=1)
