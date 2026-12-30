"""Tecido de verdade: monta a peca em volta do corpo e deixa a fisica do Blender fazer as dobras."""
import bpy, numpy as np
from scipy.spatial import cKDTree
import scipy.sparse as sp

Z = lambda p: np.stack([p[..., 0], -p[..., 2], p[..., 1]], -1)   # jogo -> blender
Y = lambda p: np.stack([p[..., 0], p[..., 2], -p[..., 1]], -1)   # blender -> jogo


def unit(a):
    return a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)


def sst(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def tris(Q):
    out = []
    for q in Q:
        for k in range(1, len(q) - 1):
            out.append((q[0], q[k], q[k + 1]))
    return np.array(out)


def norms(P, F):
    n = np.zeros_like(P); fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
    for k in range(3):
        np.add.at(n, F[:, k], fn)
    return unit(n)


def lap(n, F):
    e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); e = np.concatenate([e, e[:, ::-1]])
    A = sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)).tocsr(); A.data[:] = 1
    d = np.asarray(A.sum(1)).ravel(); return sp.diags(1 / np.maximum(d, 1)) @ A


def smooth(P, F, it, mask=None, k=.6):
    L = lap(len(P), F)
    for _ in range(it):
        q = P + k * (L @ P - P)
        P = q if mask is None else np.where(mask[:, None], q, P)
    return P


def compact(P, Q, *more):
    u = np.unique(np.concatenate([np.asarray(q) for q in Q])); m = -np.ones(len(P), int); m[u] = np.arange(len(u))
    return (P[u], [tuple(m[list(q)]) for q in Q]) + tuple(a[u] for a in more) + (u,)


def obj(name, P, Q):
    me = bpy.data.meshes.new(name); me.from_pydata(Z(np.asarray(P)).tolist(), [], [tuple(int(i) for i in q) for q in Q]); me.update()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o


def read(o, depsgraph=True):
    if depsgraph:
        e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = e.to_mesh()
    else:
        me = o.data
    P = np.zeros(len(me.vertices) * 3); me.vertices.foreach_get("co", P); P = Y(P.reshape(-1, 3))
    Q = [tuple(p.vertices) for p in me.polygons]
    return P, Q


def subdiv(P, Q, n, simple=False):
    o = obj("s", P, Q); m = o.modifiers.new("s", "SUBSURF"); m.levels = n; m.subdivision_type = "SIMPLE" if simple else "CATMULL_CLARK"
    P, Q = read(o); bpy.data.objects.remove(o); return P, Q


def simulate(P, Q, bodies, frames=35, pin=None, grow=.0, mass=.25, bend=.4, stiff=12., self_=True, gravity=1., thick=.004, friction=12., quality=5, rest=None):
    """bodies: [(P, F)] colisores. pin: peso 0..1 por vertice. grow: pano maior que o molde (faz dobra)."""
    sc = bpy.context.scene; cols = []
    for BP, BF in bodies:
        b = obj("col", BP, BF); b.modifiers.new("c", "COLLISION"); b.collision.thickness_outer = thick; b.collision.cloth_friction = friction; cols.append(b)
    o = obj("cloth", P, Q); c = o.modifiers.new("cloth", "CLOTH"); s = c.settings
    s.quality = quality; s.mass = mass; s.tension_stiffness = stiff; s.compression_stiffness = stiff; s.shear_stiffness = stiff * .5; s.bending_stiffness = bend
    s.tension_damping = 8; s.compression_damping = 8; s.shear_damping = 6; s.bending_damping = .6; s.air_damping = 2.5
    s.shrink_min = -grow; s.effector_weights.gravity = gravity
    if rest is not None:
        o.shape_key_add(name="Basis"); k = o.shape_key_add(name="rest"); k.value = 0
        k.data.foreach_set("co", Z(np.asarray(rest)).ravel()); s.rest_shape_key = k
    if pin is not None:
        g = o.vertex_groups.new(name="pin")
        for w in np.unique(np.round(pin, 2)):
            if w > 0:
                g.add([int(i) for i in np.nonzero(np.round(pin, 2) == w)[0]], float(w), "REPLACE")
        s.vertex_group_mass = "pin"; s.pin_stiffness = 6
    cs = c.collision_settings; cs.collision_quality = 4; cs.distance_min = thick; cs.use_self_collision = self_; cs.self_distance_min = .003; cs.self_friction = 5
    sc.frame_start = 1; sc.frame_end = frames; c.point_cache.frame_start = 1; c.point_cache.frame_end = frames
    for f in range(1, frames + 1):
        sc.frame_set(f)
    R, _ = read(o)
    for x in cols + [o]:
        bpy.data.objects.remove(x)
    return R


def closest_weights(P, BP, BF, BW, it=10, F=None):
    """peso de cada ponto da roupa = o do corpo mais perto, amaciado ao longo do pano"""
    t = cKDTree(BP); d, i = t.query(P, k=6); w = 1 / np.maximum(d, 1e-4) ** 2; w /= w.sum(1, keepdims=True)
    W = (BW[i] * w[..., None]).sum(1)
    if F is not None and it:
        L = lap(len(P), F)
        for _ in range(it):
            W = .5 * W + .5 * (L @ W)
    return W / np.maximum(W.sum(1, keepdims=True), 1e-9)


def decimate(P, F, n):
    """menos triangulos, guardando de que ponto veio cada um"""
    import fast_simplification as fs
    if len(F) <= n:
        return P, F
    A, B = fs.simplify(P.astype(np.float32), F.astype(np.int32), target_reduction=1 - n / len(F))
    return np.asarray(A, float), np.asarray(B)


def ao(P, N, F, extra=None, rays=48, dist=.35):
    from mathutils.bvhtree import BVHTree
    from mathutils import Vector
    A = P.tolist(); T = F.tolist()
    if extra:
        for EP, EF in extra:
            k = len(A); A += EP.tolist(); T += (np.asarray(EF) + k).tolist()
    b = BVHTree.FromPolygons(A, T)
    g = np.random.default_rng(1); d = unit(g.normal(size=(rays, 3))); o = np.zeros(len(P))
    for i in range(len(P)):
        n = N[i]; s = 0.; t = 0.
        q = Vector(P[i] + n * .0025)
        for r in d:
            c = r @ n
            if c < 0:
                r, c = -r, -c
            t += c
            h = b.ray_cast(q, Vector(r), dist)
            s += c * (1. if h[0] is None else min(1., h[3] / dist) * .8)
        o[i] = s / t
    return o


def caster(meshes):
    from mathutils.bvhtree import BVHTree
    A, T = [], []
    for P, Q in meshes:
        k = len(A); A += np.asarray(P).tolist(); T += [[int(i) + k for i in q] for q in Q]
    return BVHTree.FromPolygons(A, T)


def hit(b, o, d, far=2.):
    from mathutils import Vector
    h = b.ray_cast(Vector(o), Vector(unit(np.asarray(d, float))), far)
    return None if h[0] is None else np.array(h[0])


def resample(C, n, closed=False):
    C = np.asarray(C, float)
    if closed: C = np.vstack([C, C[:1]])
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]
    t = np.linspace(0, s[-1], n + closed)[:n]
    return np.stack([np.interp(t, s, C[:, k]) for k in range(3)], 1)


def spline(C, n):
    from scipy.interpolate import CubicSpline
    C = np.asarray(C, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1) + 1e-6)]
    return CubicSpline(s, C)(np.linspace(0, s[-1], n))


def ribbon(C, N, w, th, closed=False, nw=5, crown=0., uv=1., fold=0., ends=True):
    """fita com espessura ao longo de C; N = para fora; w = largura (ou lista)"""
    C, N = np.asarray(C, float), unit(np.asarray(N, float)); n = len(C)
    T = unit(np.roll(C, -1, 0) - np.roll(C, 1, 0)) if closed else unit(np.gradient(C, axis=0))
    B = unit(np.cross(N, T)); N = unit(np.cross(T, B)); w = np.broadcast_to(w, n)
    a = np.linspace(-1, 1, nw); prof = [(x, th + crown * (1 - x * x)) for x in a] + [(1, 0)] + [(x, 0.) for x in a[::-1][1:-1]] + [(-1, 0)]
    prof[0] = (-.96, th * .85); prof[nw - 1] = (.96, th * .85)
    m = len(prof); P = np.zeros((n, m, 3)); UV = np.zeros((n, m, 2)); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]
    for j, (x, z) in enumerate(prof):
        wob = fold * np.sin(s * 47 + j * 1.9) * (j < nw)
        P[:, j] = C + B * (x * w / 2)[:, None] + N * (z + wob)[:, None]; UV[:, j] = np.stack([s * uv, x * w / 2 * uv], 1)
    F = []
    for i in range(n if closed else n - 1):
        i2 = (i + 1) % n
        for j in range(m):
            j2 = (j + 1) % m; F += [(i * m + j, i2 * m + j, i2 * m + j2), (i * m + j, i2 * m + j2, i * m + j2)]
    if not closed and ends:
        for i, f in ((0, 1), (n - 1, -1)):
            for j in range(1, m - 1): F.append((i * m, i * m + j, i * m + j + 1)[::f])
    F = np.array(F); P = P.reshape(-1, 3)
    # vira tudo para fora
    fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); c = np.repeat(C, m, 0) + 0
    if (np.einsum("ij,ij->i", fn, P[F].mean(1) - (c + np.repeat(N, m, 0) * th * .5)[F].mean(1))).sum() < 0: F = F[:, ::-1]
    return P, F, UV.reshape(-1, 2)


def tube(C, r, k=8, closed=False, uv=1., twist=0., lobes=0):
    """cordao; lobes = fios torcidos visiveis"""
    C = np.asarray(C, float); n = len(C); r = np.broadcast_to(r, n)
    T = unit(np.roll(C, -1, 0) - np.roll(C, 1, 0)) if closed else unit(np.gradient(C, axis=0))
    u = unit(np.cross(T[0], [0, 1, 0]) + 1e-6); U = [u]
    for i in range(1, n): u = unit(u - T[i] * (u @ T[i])); U.append(u)
    U = np.array(U); Bn = np.cross(T, U); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]
    P = []; UV = []
    for j in range(k):
        a = 2 * np.pi * j / k; rr = r * (1 + (.16 * np.cos(lobes * a - s * twist) if lobes else 0))
        P.append(C + U * (np.cos(a) * rr)[:, None] + Bn * (np.sin(a) * rr)[:, None]); UV.append(np.stack([s * uv, np.full(n, a / 6.28 * .03 * uv)], 1))
    P = np.stack(P, 1).reshape(-1, 3); UV = np.stack(UV, 1).reshape(-1, 2); F = []
    for i in range(n if closed else n - 1):
        i2 = (i + 1) % n
        for j in range(k): j2 = (j + 1) % k; F += [(i * k + j, i2 * k + j2, i2 * k + j), (i * k + j, i * k + j2, i2 * k + j2)]
    if not closed:
        for i, f in ((0, 1), (n - 1, -1)):
            for j in range(1, k - 1): F.append((i * k, i * k + j, i * k + j + 1)[::-f])
    F = np.array(F)[:, ::-1]
    fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
    if np.einsum("ij,ij->i", fn, (P - np.repeat(C, k, 0))[F].mean(1)).sum() < 0: F = F[:, ::-1]
    return P, F, UV


def join(*ms):
    P, F, U, k = [], [], [], 0
    for p, f, u in ms: P.append(p); F.append(np.asarray(f) + k); U.append(u); k += len(p)
    return np.concatenate(P), np.concatenate(F), np.concatenate(U)


def ringpath(b, y, off, n=96, c=(0, 0), tilt=0., sm=3):
    """contorno do que ja esta vestido na altura y"""
    th = np.linspace(0, 2 * np.pi, n, endpoint=False); D = np.stack([np.sin(th), np.zeros(n), np.cos(th)], 1); R = []
    O = np.array([c[0], y, c[1]])
    for d in D:
        o = O + [0, d[2] * tilt, 0]; h = hit(b, o + d * .6, -d, .6); R.append(np.linalg.norm(h - o) if h is not None else np.nan)
    R = np.array(R); g = np.isnan(R); R[g] = np.interp(th[g], th[~g], R[~g], period=2 * np.pi)
    for _ in range(sm): R = np.maximum((np.roll(R, 1) + np.roll(R, -1) + R) / 3, R - .004)
    return O + D * (R + off)[:, None] + np.stack([0 * th, D[:, 2] * tilt, 0 * th], 1), D


def charts(P, F, UVs, pick):
    """cada triangulo escolhe um mapa; vertices duplicados so' na costura"""
    key = F * len(UVs) + np.asarray(pick)[:, None]; u, inv = np.unique(key, return_inverse=True)
    v, c = u // len(UVs), u % len(UVs); return v, inv.reshape(-1, 3), np.stack(UVs)[c, v]


class Glb:
    def __init__(self, bones):
        """bones: [(nome, pai, posicao)]"""
        self.b = bones; self.i = {x[0]: i for i, x in enumerate(bones)}; self.bin = bytearray()
        self.j = {"asset": {"version": "2.0", "generator": "jogo1v1"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [], "meshes": [], "accessors": [], "bufferViews": [], "materials": []}
        for n, p, q in bones:
            t = np.asarray(q) - (np.asarray(bones[self.i[p]][2]) if p else 0); self.j["nodes"].append({"name": n, "translation": [float(x) for x in t]})
        for k, (n, p, q) in enumerate(bones):
            if p: self.j["nodes"][self.i[p]].setdefault("children", []).append(k)
        ib = np.tile(np.eye(4, dtype=np.float32), (len(bones), 1, 1)); ib[:, 3, :3] = -np.array([x[2] for x in bones])
        self.j["skins"] = [{"joints": list(range(len(bones))), "skeleton": 0, "inverseBindMatrices": self.acc(ib.reshape(-1, 16), 5126, "MAT4")}]

    def acc(self, a, ct, ty, tgt=None, norm=False, mm=False):
        while len(self.bin) % 4: self.bin += b"\0"
        d = a.tobytes(); bv = {"buffer": 0, "byteOffset": len(self.bin), "byteLength": len(d)}
        if tgt: bv["target"] = tgt
        self.bin += d; self.j["bufferViews"].append(bv); q = {"bufferView": len(self.j["bufferViews"]) - 1, "componentType": ct, "count": len(a), "type": ty}
        if norm: q["normalized"] = True
        if mm: q["min"], q["max"] = a.min(0).tolist(), a.max(0).tolist()
        self.j["accessors"].append(q); return len(self.j["accessors"]) - 1

    def mesh(self, name, P, N, UV, C, W, F):
        f = np.float32; o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); w /= np.maximum(w.sum(1, keepdims=True), 1e-9)
        at = {"POSITION": self.acc(P.astype(f), 5126, "VEC3", 34962, mm=True), "NORMAL": self.acc(unit(N).astype(f), 5126, "VEC3", 34962), "TEXCOORD_0": self.acc(UV.astype(f), 5126, "VEC2", 34962),
              "TEXCOORD_1": self.acc(P[:, :2].astype(f), 5126, "VEC2", 34962), "COLOR_0": self.acc((np.clip(C, 0, 1) * 255).astype(np.uint8), 5121, "VEC4", 34962, norm=True),
              "JOINTS_0": self.acc(o.astype(np.uint8), 5121, "VEC4", 34962), "WEIGHTS_0": self.acc(w.astype(f), 5126, "VEC4", 34962)}
        self.j["materials"].append({"name": name}); self.j["meshes"].append({"name": name, "primitives": [{"attributes": at, "indices": self.acc(F.astype(np.uint32).ravel(), 5125, "SCALAR", 34963), "material": len(self.j["materials"]) - 1}]})
        self.j["nodes"].append({"name": name, "mesh": len(self.j["meshes"]) - 1, "skin": 0}); self.j["scenes"][0]["nodes"].append(len(self.j["nodes"]) - 1)

    def save(self, p):
        import json, struct
        while len(self.bin) % 4: self.bin += b"\0"
        self.j["buffers"] = [{"byteLength": len(self.bin)}]; js = json.dumps(self.j).encode(); js += b" " * (-len(js) % 4)
        with open(p, "wb") as f: f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(js) + len(self.bin)) + struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(self.bin), b"BIN\0") + bytes(self.bin))


def rim_smooth(P, F, it=14):
    """bordas cortadas ficam retas, como bainha"""
    e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); u, c = np.unique(e, axis=0, return_counts=True); r = u[c == 1]
    n = len(P); A = sp.coo_matrix((np.ones(2 * len(r)), (np.r_[r[:, 0], r[:, 1]], np.r_[r[:, 1], r[:, 0]])), (n, n)).tocsr(); d = np.asarray(A.sum(1)).ravel(); on = d > 0
    L = sp.diags(1 / np.maximum(d, 1)) @ A
    for _ in range(it): P = np.where(on[:, None], .4 * P + .6 * (L @ P), P)
    m = ~on; Lf = lap(n, F); near = (Lf @ on.astype(float)) > 0; near |= (Lf @ near.astype(float)) > 0
    for _ in range(6): P = np.where((near & m)[:, None], .5 * P + .5 * (Lf @ P), P)
    return P
