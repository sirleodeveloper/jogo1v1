import sys, os, pickle, time
import numpy as np, bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import *
LV = 1
VY, NY, NX = 1.235, 1.435, .056  # decote: ponta, altura e meia largura no pescoco


def bodyshell(b, sel, off=0., raw=False):
    V = b["V"] if raw else soft(b); Q = [tuple(v for v, _ in q) for q in b["quads"]["body"]]
    allF = tris(Q); N = norms(V, allF)
    return compact(V + N * off, [q for q in Q if sel(V[list(q)].mean(0), b["W"][list(q)].mean(0))], b["W"])


def soft(b):
    """corpo de apoio do pano: sem mamilo, umbigo nem musculo marcado"""
    if "soft" not in b:
        F = tris([tuple(v for v, _ in q) for q in b["quads"]["body"]]); V = b["V"]
        BI = {x[0]: i for i, x in enumerate(b["BONES"])}
        t = b["W"][:, [BI[k] for k in ("Hips", "Spine", "Chest", "ClavL", "ClavR")]].sum(1)
        S = smooth(V, F, 10); b["soft"] = V + (S - V) * sst(.3, .9, t)[:, None]
    return b["soft"]


def axis_t(p, a, c):
    return (p - a) @ (c - a) / ((c - a) @ (c - a))


def kosode(b, sleeve=.74, flare=1., low=.93, frames=24, grow=.02, slack=.16, open_=True, vox=.0125, r0=.062, bend=.12, big=.032):
    """peca de cima: volume folgado, malha uniforme, aberta em V"""
    BI = {x[0]: i for i, x in enumerate(b["BONES"])}; pos = b["pos"]; J = lambda n: pos[BI[n]]; neck = J("Neck")[1]
    V = soft(b); BQ = [tuple(v for v, _ in q) for q in b["quads"]["body"]]; BF = tris(BQ); N = norms(V, BF)
    arms = b["W"][:, [BI[k + s] for k in ("UpArm", "LoArm", "Hand", "UpTw", "LoTw") for s in "LR"]].sum(1)
    parts = [obj("t", V + N * big * (1 - .9 * sst(neck, neck + .04, V[:, 1]) * (np.abs(V[:, 0]) < .12))[:, None], BQ)]
    ends = {}
    for s, sg in (("L", 1), ("R", -1)):
        a, m, h = J("UpArm" + s), J("LoArm" + s), J("Hand" + s); e = m + (h - m) * sleeve; ends[s] = (e, unit(h - m), sg)
        C = spline([a - (a - J("Clav" + s)) * .15, a, a + (m - a) * .5, m, m + (h - m) * min(.5, (sleeve + .25) * .5), m + (h - m) * (sleeve + .25)], 40); L = np.linspace(0, 1, 40)
        T = unit(np.gradient(C, axis=0)); dn = np.array([0, -1., 0]) - T * (T @ [0, -1., 0])[:, None]; dn = unit(dn); sd = np.cross(T, dn); ring = []
        for q in np.linspace(0, 2 * np.pi, 28, endpoint=False):
            r = r0 + .030 * flare * sst(.3, .9, L); dr = r * (1 + 1.15 * flare * max(0, np.cos(q)) ** 1.5 * sst(.25, .8, L))
            ring.append(C + dn * (np.cos(q) * dr)[:, None] + sd * (np.sin(q) * r)[:, None])
        R = np.stack(ring, 1); n, k = R.shape[:2]; Q = [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for i in range(n - 1) for j in range(k)]
        Q += [tuple(range(k))[::-1], tuple((n - 1) * k + j for j in range(k))]; parts.append(obj("s", R.reshape(-1, 3), Q))
    A, B = [], []
    for o in parts:
        p_, q_ = read(o, False); k = sum(len(x) for x in A); A.append(p_); B += [tuple(i + k for i in q) for q in q_]; bpy.data.objects.remove(o)
    o = obj("v", np.concatenate(A), B); r = o.modifiers.new("r", "REMESH"); r.mode = "VOXEL"; r.voxel_size = vox; P, Q = read(o); bpy.data.objects.remove(o)
    F = tris(Q); P = smooth(P, F, 3); c = P[np.array([q[:3] for q in Q])].mean(1); keep = (c[:, 1] > low) & ~((c[:, 1] > neck - .03) & (np.hypot(c[:, 0], (c[:, 2] - J("Neck")[2] + .010) * .92) < .067)) & (c[:, 1] < neck + .05)
    for s in "LR":
        e, d, sg = ends[s]; keep &= ~((c[:, 0] * sg > .22) & ((c - e) @ d > 0))
    # tira o que caiu abaixo das mangas (coxas ficam fora pelo low)
    Q = [q for q, k in zip(Q, keep) if k]
    if open_:
        x_ = lambda y: np.clip((y - VY) / (NY - VY), 0, 1.2) * NX
        Q = [q for q in Q if not (P[list(q)].mean(0)[2] > -.02 and P[list(q)].mean(0)[1] > VY and abs(P[list(q)].mean(0)[0]) < x_(P[list(q)].mean(0)[1]) - .004)]
    P, Q, _ = compact(P, Q); F = tris(Q)
    import scipy.sparse.csgraph as cg
    n, lb = cg.connected_components(lap(len(P), F) != 0); big_ = np.bincount(lb).argmax(); Q = [q for q in Q if lb[q[0]] == big_]; P, Q, _ = compact(P, Q); F = tris(Q); P = rim_smooth(P, F)
    # pano maior que o corpo no comprimento: enruga sozinho acima da faixa e nas mangas
    rest = P.copy(); rest[:, 1] += slack * np.clip(P[:, 1] - 1.0, 0, .3) * (np.abs(P[:, 0]) < .21)
    for s, sg in (("L", 1), ("R", -1)):
        a, m, h = J("UpArm" + s), J("LoArm" + s), J("Hand" + s); k = P[:, 0] * sg > .20
        rest[k] += (np.clip(axis_t(P[k], a, m), 0, 1)[:, None] * (m - a) + np.clip(axis_t(P[k], m, h), 0, 1)[:, None] * (h - m)) * slack
    F = tris(Q); 
    pin = sst(low + .075, low + .03, P[:, 1]) * (np.abs(P[:, 0]) < .24)
    t = time.time()
    R = simulate(P, Q, [(soft(b), BQ)], frames=frames, pin=pin, rest=rest, grow=grow, bend=bend, mass=.30, friction=4, self_=True, quality=5)
    print("kosode", len(P), round(time.time() - t, 1), "s", flush=True)
    return R, F


def hakama(b, hem=.13, top=1.045, wide=1.0, pleat=1.0, frames=20, gather=0.):
    """calca larga pregueada: um tubo por perna, preso na cintura"""
    BI = {x[0]: i for i, x in enumerate(b["BONES"])}; pos = b["pos"]; J = lambda n: pos[BI[n]]
    V = b["V"]; wy = V[(abs(V[:, 1] - top) < .015) & (np.abs(V[:, 0]) < .25)]
    cz = (wy[:, 2].min() + wy[:, 2].max()) / 2; ax, az = np.abs(wy[:, 0]).max() + .014, (wy[:, 2].max() - wy[:, 2].min()) / 2 + .014
    nu, nv = 120, 60; crotch = J("UpLegL")[1] - .16
    allP, allQ = [], []
    for sg in (1, -1):
        s = "L" if sg > 0 else "R"; hip, kn, ft = J("UpLeg" + s), J("LoLeg" + s), J("Foot" + s)
        P = np.zeros((nv, nu, 3))
        for j in range(nv):
            v = j / (nv - 1); y = top + (hem - top) * v
            c = hip + (kn - hip) * np.clip((hip[1] - y) / (hip[1] - kn[1]), 0, 1) if y > kn[1] else kn + (ft - kn) * (kn[1] - y) / (kn[1] - ft[1])
            d = sst(top, top - .30, y)
            th = np.linspace(0, 2 * np.pi, nu, endpoint=False)  # 0 = fora, 90 = frente
            # em cima: meia elipse da cintura, fechada no meio do corpo
            ex = np.maximum(np.cos(th), -.0) * ax; ez = np.sin(th) * az
            ins = np.cos(th) < 0
            ex = np.where(ins, .003, ex)
            top_ = np.stack([ex, np.full(nu, y), cz + ez], 1)
            rx, rz = (.125 + .055 * v) * wide, (.140 + .062 * v) * wide
            g = 1 - gather * sst(.80, 1.0, v); rx, rz = rx * g, rz * g
            low = np.stack([abs(c[0]) + .012 + np.cos(th) * rx, np.full(nu, y), c[2] + .01 + np.sin(th) * rz], 1)
            low[:, 0] = np.maximum(low[:, 0], .004)
            p = top_ * (1 - d) + low * d
            # pregas: dente de serra na frente, uma larga atras
            fr = np.exp(-((th - np.pi / 2) / .95) ** 4); bk = np.exp(-((th - 1.5 * np.pi) / .8) ** 4)
            saw = ((th * 5.2 / np.pi) % 1.0); sw = np.where(saw < .82, saw / .82, (1 - saw) / .18)
            amp = pleat * (.006 + .020 * sst(0, .7, v)) * (fr + .7 * bk) * (1 - .55 * gather)
            nrm = np.stack([np.cos(th), np.zeros(nu), np.sin(th)], 1)
            P[j] = p + nrm * (amp * (sw - .5))[:, None]
        P[..., 0] *= sg
        k = sum(len(a) for a in allP); allP.append(P.reshape(-1, 3))
        for j in range(nv - 1):
            for i in range(nu):
                i2 = (i + 1) % nu
                yy = P[j + 1, i, 1]
                if yy > crotch and abs(P[j, i, 0]) < .006 and abs(P[j, i2, 0]) < .006 and abs(P[j + 1, i, 0]) < .006: continue
                q = (k + j * nu + i, k + j * nu + i2, k + (j + 1) * nu + i2, k + (j + 1) * nu + i)
                allQ.append(q if sg < 0 else q[::-1])
    P = np.concatenate(allP); P, Q, u = compact(P, allQ)
    pin = np.maximum(sst(top - .09, top - .04, P[:, 1]), (np.abs(P[:, 0]) < .008) * (P[:, 1] > crotch) * .8)
    if gather: pin = np.maximum(pin, sst(hem + .03, hem + .01, P[:, 1]) * .9)
    BQ = [tuple(v for v, _ in q) for q in b["quads"]["body"]]
    t = time.time(); R = simulate(P, Q, [(soft(b), BQ)], frames=frames, pin=pin, grow=.02, bend=.9, mass=.35, stiff=15, self_=True)
    print("hakama", len(P), round(time.time() - t, 1), "s", flush=True)
    return R, tris(Q)


def saia(b, top=1.04, hem=.52, wide=.10, folds=9, deep=.016, frames=22, bend=.7, racha=0., mass=.35):
    """pano unico em volta das duas pernas, da cintura a' barra: grade de 60 linhas x 160 colunas, sem buracos"""
    BI = {x[0]: i for i, x in enumerate(b["BONES"])}; pos = b["pos"]; V = soft(b); BQ = [tuple(v for v, _ in q) for q in b["quads"]["body"]]; BF = tris(BQ); c = V[BF].mean(1); cast = caster([(V, BF[(np.abs(c[:, 0]) < .20) | (c[:, 1] < .80)])]); nu, nv = 160, 60; th = np.linspace(0, 2 * np.pi, nu, endpoint=False); P = np.zeros((nv, nu, 3)); R = None
    for j in range(nv):
        v = j / (nv - 1); y = top + (hem - top) * v; C, D = ringpath(cast, y, .012, nu, (0, .005), 0, 14); r = np.linalg.norm((C - [0, 0, .005])[:, [0, 2]], axis=1)
        R = r if R is None else np.maximum(r, R)  # de cima para baixo so' abre: passa reto sobre o vao das pernas
        w = deep * sst(.05, .8, v) * (.5 + .5 * np.sin(folds * th + 1.3 * np.sin(2 * th)) * (1 + .3 * np.sin(5 * th))); P[j] = np.array([0, y, .005]) + D * (R * (1 + wide * v) + w)[:, None]
    P = P.reshape(-1, 3); Q = [(j * nu + i, (j + 1) * nu + i, (j + 1) * nu + (i + 1) % nu, j * nu + (i + 1) % nu) for j in range(nv - 1) for i in range(nu)]
    pin = np.repeat(sst(top - .07, top - .03, np.linspace(top, hem, nv)), nu); t = time.time(); S = simulate(P, Q, [(V, BQ)], frames=frames, pin=pin, grow=.015, bend=bend, mass=mass, stiff=15, self_=True)
    print("saia", len(P), round(time.time() - t, 1), "s", flush=True); return S, tris(Q)


def simcache(tag, fn, *a, **k):
    f = os.path.join(TMP, tag + ".pkl")
    if not os.path.exists(f):
        pickle.dump(fn(*a, **k), open(f, "wb"))
    return pickle.load(open(f, "rb"))


if __name__ == "__main__":
    TMP = sys.argv[3]; b = pickle.load(open(sys.argv[1], "rb")); bpy.ops.wm.read_factory_settings(use_empty=True)
    who, piece = sys.argv[2], sys.argv[4]
    A = {"kimono": {"kosode": dict(), "hakama": dict()},
         "armadura": {"kosode": dict(sleeve=.86, flare=.12, r0=.056, big=.020), "hakama": dict(hem=.36, gather=.50, pleat=.75, wide=1.02)},
         "cota": {"kosode": dict(sleeve=.10, flare=.10, r0=.066, big=.020, open_=False, bend=.05, slack=.10), "saia": dict(hem=.66, wide=.05, folds=11, deep=.012, bend=.3, mass=.6)},
         "gibao": {"kosode": dict(sleeve=.97, flare=.10, r0=.062, big=.012, open_=False, slack=.22, grow=.03)},
         "tunica": {"kosode": dict(sleeve=.80, flare=.55, r0=.060, big=.022, open_=False), "saia": dict(hem=.36, wide=.16, folds=8, deep=.020)},
         "manto": {"kosode": dict(sleeve=.88, flare=.20, r0=.064, big=.026, open_=False, slack=.20), "hakama": dict(hem=.27, gather=.62, pleat=.45, wide=1.10), "saia": dict(hem=.62, wide=.17, folds=9, deep=.018)}}[who.split("_")[0]][piece]
    simcache(who + "_" + piece, {"kosode": kosode, "hakama": hakama, "saia": saia}[piece], b, **A)
