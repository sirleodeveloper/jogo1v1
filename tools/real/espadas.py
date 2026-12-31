"""Laminas do jogo num arquivo so': python -I espadas.py pasta_dos_modelos assets/real
Origem na boca da guarda, lamina em +Y, fio em -X. Cada ponto leva: largura (-1 fio .. +1 dorso), meio da lamina em x, e parte (0 cabo, 1 guarda, 2 lamina).
katana, estoque e sabre: Poly Haven (CC0). Guardas: feitas aqui."""
import json, struct, sys, os
import numpy as np, cv2
SRC, OUT = sys.argv[1:3]
def load(p):
    if p.endswith(".glb"):
        d = open(p, "rb").read(); n = struct.unpack("<I", d[12:16])[0]; j = json.loads(d[20:20 + n]); B = d[28 + n:]
    else:
        j = json.load(open(p)); B = open(os.path.join(os.path.dirname(p), j["buffers"][0]["uri"]), "rb").read()
    def acc(i):
        a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]; t = {5126: "<f4", 5123: "<u2", 5125: "<u4"}[a["componentType"]]
        return np.frombuffer(B, t, a["count"] * k, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, k).astype(float)
    m = j["meshes"][0]["primitives"][0]; A = m["attributes"]; return acc(A["POSITION"]), acc(A["NORMAL"]), acc(A["TEXCOORD_0"]), acc(m["indices"]).astype(int).reshape(-1, 3)
def tang(P, N, U, F):
    e1, e2 = P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]; u1, u2 = U[F[:, 1]] - U[F[:, 0]], U[F[:, 2]] - U[F[:, 0]]; d = u1[:, 0] * u2[:, 1] - u2[:, 0] * u1[:, 1]; d = np.where(np.abs(d) < 1e-12, 1e-12, d)[:, None]
    t = (e1 * u2[:, 1:] - e2 * u1[:, 1:]) / d; b = (e2 * u1[:, :1] - e1 * u2[:, :1]) / d; T, B_ = np.zeros_like(P), np.zeros_like(P)
    for i in range(3): np.add.at(T, F[:, i], t); np.add.at(B_, F[:, i], b)
    T -= N * (T * N).sum(1)[:, None]; T /= np.maximum(np.linalg.norm(T, axis=1), 1e-9)[:, None]; w = np.where((np.cross(N, T) * B_).sum(1) < 0, 1., -1.); return np.c_[T, w]  # verde da textura para cima
idx, blob = {}, b""
def put(name, P, N, U, F, extra, **k):
    global blob
    T = tang(P, N, U, F); raw = np.concatenate([P.ravel(), N.ravel(), T.ravel(), U.ravel(), extra.ravel()]).astype("<f4").tobytes() + F[:, ::-1].astype("<i4").tobytes()
    idx[name] = dict(at=len(blob), n=len(P), f=len(F), **k); blob += raw; print(name, len(P), len(F), k)
def parts(P, g0, g1, ytip):
    ex = np.zeros((len(P), 4)); y = P[:, 1]; bl = y > g1; ex[:, 2] = np.where(bl, 2, np.where(y > g0, 1, 0)); B = P[bl]; ys = np.unique(np.round(B[:, 1], 3)); C = []
    for a in np.linspace(g1, ytip, 60):
        q = B[np.abs(B[:, 1] - a) < .06]; k = np.argsort(np.abs(q[:, 1] - a)) if len(q) else []
        q = q[np.abs(q[:, 1] - a) <= max(.012, np.abs(q[k[min(5, len(k) - 1)], 1] - a))] if len(q) else B[-4:]; C.append((a, q[:, 0].min(), q[:, 0].max()))
    C = np.array(C); lo, hi = np.interp(y, C[:, 0], C[:, 1]), np.interp(y, C[:, 0], C[:, 2]); ex[:, 0] = np.where(bl, np.clip((P[:, 0] - lo) / np.maximum(hi - lo, 1e-4) * 2 - 1, -1, 1), 0); m = np.interp(y, C[:, 0], np.convolve(np.pad((C[:, 1] + C[:, 2]) / 2, 4, "edge"), np.ones(9) / 9, "valid")); ex[:, 1] = np.where(bl, m - m[bl].flat[np.argmin(y[bl])], 0); return ex
P, N, U, F = load(OUT + "/katana.glb"); r = np.hypot(P[:, 0], P[:, 2]); g = P[(r > .024) & (np.abs(P[:, 1]) < .04), 1]; print("guarda da katana", g.min(), g.max())
put("katana", P, N, U, F, parts(P, g.min() - .001, .031, .696), tip=.696, guard=[g.min() - .0015, g.max() + .0015])
def tex(d, name):
    for s, o, q, z in (("diff", "", 86, 1024), ("nor_gl", "_n", 84, 1024), ("arm", "_m", 80, 512)):
        f = [x for x in os.listdir(d + "/textures") if s in x][0]; cv2.imwrite("%s/tex/%s%s.jpg" % (OUT, name, o), cv2.resize(cv2.imread(d + "/textures/" + f), (z, z), interpolation=cv2.INTER_AREA), [1, q])
P, N, U, F = load(SRC + "/antique_estoc/m.gltf"); R = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]]); P, N = P @ R.T, N @ R.T; P[:, 1] -= .165; put("estoque", P, N, U, F, parts(P, -.04, .02, P[:, 1].max()), tip=float(P[:, 1].max()), guard=None); tex(SRC + "/antique_estoc", "estoque")
P, N, U, F = load(SRC + "/wooden_handle_saber/m.gltf"); R = np.array([[0, 0, -1], [0, 1, 0], [1, 0, 0]]); P, N = P @ R.T, N @ R.T; P[:, 1] -= .105; y = P[:, 1]; P[:, 1] = np.where(y < -.05, -.05 + (y + .05) * 1.55, y); put("sabre", P, N, U, F, parts(P, -.05, .025, P[:, 1].max()), tip=float(P[:, 1].max()), guard=None); tex(SRC + "/wooden_handle_saber", "sabre")
# guardas: contorno em volta da lamina, 4,5 mm de grossura, borda arredondada
def tsuba(name, rad, holes=()):
    n = 72; a = np.linspace(0, 2 * np.pi, n, endpoint=False); ro = rad(a); h = .0024
    if holes: # vazada: aro, raios e miolo
        ang = np.zeros(n, bool); 
        for c, w in holes: ang |= np.abs((a - c + np.pi) % (2 * np.pi) - np.pi) < w
        rings = [(.012, h), (.0185, h), (.0185, h), (ro - .0065, h), (ro - .0012, h), (ro, h * .3), (ro, -h * .3), (ro - .0012, -h), (ro - .0065, -h), (.0185, -h), (.012, -h)]
    else: ang = np.zeros(n, bool); rings = [(.004, h * .8), (.016, h * .8), (ro - .006, h * .8), (ro - .004, h), (ro - .0012, h), (ro, h * .3), (ro, -h * .3), (ro - .0012, -h), (ro - .004, -h), (ro - .006, -h * .8), (.016, -h * .8), (.004, -h * .8)]
    P = np.array([[np.cos(t) * q[i] * .94, y, np.sin(t) * q[i]] for q, y in ((np.broadcast_to(q, n), y) for q, y in rings) for i, t in enumerate(a)]); F = []
    k = len(rings); up = [j for j in range(k - 1) if rings[j][1] > 0 and rings[j + 1][1] > 0]
    for j in range(k - 1):
        for i in range(n):
            i2 = (i + 1) % n; q = [j * n + i, (j + 1) * n + i, (j + 1) * n + i2, j * n + i2]
            if holes and ang[i] and ang[i2] and j in (2, k - 3): continue
            F += [(q[0], q[2], q[1]), (q[0], q[3], q[2])]
    if holes: # parede dos vaos
        A, B = 2 * n, (k - 3) * n; T = []
        for i in range(n):
            i2 = (i + 1) % n
            if ang[i] and ang[i2]:
                for o, s in ((0, 1), (n, -1)):
                    t, b = A + o, (k - 3) * n + (n if o == 0 else 0); w = [t + i, t + i2, b + i2, b + i]; F += [(w[0], w[1], w[2]), (w[0], w[2], w[3])][::s] if s == 1 else [(w[0], w[2], w[1]), (w[0], w[3], w[2])]
    F = np.array(F); N = np.zeros_like(P); fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
    c = P[F].mean(1); out = np.stack([c[:, 0] * 0, np.sign(c[:, 1]), c[:, 2] * 0], 1)
    for i in range(3): np.add.at(N, F[:, i], fn)
    N /= np.maximum(np.linalg.norm(N, axis=1), 1e-9)[:, None]
    if (N[n:2 * n, 1] < 0).mean() > .5: N, F = -N, F[:, ::-1]
    ex = np.zeros((len(P), 4)); ex[:, 2] = 1; put(name, P, N, P[:, [0, 2]] + P[:, [1, 1]], F, ex)
tsuba("mokko", lambda a: .0385 - .0050 * np.abs(np.cos(2 * a)) ** 6 + .0015)
tsuba("quadrada", lambda a: .034 / (np.abs(np.cos(a)) ** 5 + np.abs(np.sin(a)) ** 5) ** (1 / 5))
tsuba("flor", lambda a: .0375 + .0028 * np.abs(np.cos(4 * a)) ** .6)
tsuba("vazada", lambda a: .0395 + 0 * a, [(np.pi * (.25 + .5 * i), .60) for i in range(4)])
tsuba("curta", lambda a: .0235 + 0 * a)
open(OUT + "/espadas.bin", "wb").write(blob); json.dump(idx, open(OUT + "/espadas.json", "w")); print(len(blob) // 1024, "KB")
