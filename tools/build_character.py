#!/usr/bin/env python3
"""Gera os personagens (.glb + mascara de rosto + json de pegada) sem usar Blender.

Uso (ambiente com bpy, scipy e fast-simplification): python -I tools/build_character.py <pasta makehuman/data> <pasta de saida>
Base: malha, morphs e pesos do MakeHuman (arquivos de dados CC0).
Todos os ossos sao gravados sem rotacao de repouso: a pose global de um osso
e' so a rotacao em relacao ao repouso.
"""
import sys, json, struct, os
import numpy as np
from PIL import Image, ImageFilter
import fast_simplification
from scipy.spatial import cKDTree
import bpy  # noqa: abre o caminho de mathutils
from mathutils import Vector
from mathutils.bvhtree import BVHTree

DATA, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)

BONES = [  # nome, pai, osso de origem (cabeca), filtros de peso
    ("Hips", None, "root"), ("Spine", "Hips", "spine04"), ("Chest", "Spine", "spine02"),
    ("Neck", "Chest", "neck01"), ("Head", "Neck", "neck03"),
]
for s in "LR":
    BONES += [("Clav" + s, "Chest", "clavicle." + s), ("UpArm" + s, "Clav" + s, "upperarm01." + s),
              ("LoArm" + s, "UpArm" + s, "lowerarm01." + s), ("Hand" + s, "LoArm" + s, "wrist." + s),
              ("UpLeg" + s, "Hips", "upperleg01." + s), ("LoLeg" + s, "UpLeg" + s, "lowerleg01." + s),
              ("Foot" + s, "LoLeg" + s, "foot." + s)]
BI = {b[0]: i for i, b in enumerate(BONES)}


def bone_of(n):
    s = n[-1] if n[-2:] in (".L", ".R") else ""
    b = n[:-2] if s else n
    table = [("root", "Hips"), ("pelvis", "Hips"), ("spine05", "Hips"), ("spine04", "Spine"), ("spine03", "Spine"),
             ("spine", "Chest"), ("breast", "Chest"), ("neck01", "Neck"), ("neck02", "Neck")]
    for k, v in table:
        if b.startswith(k):
            return v
    for k, v in [("clavicle", "Clav"), ("shoulder", "Clav"), ("upperarm", "UpArm"), ("lowerarm", "LoArm"),
                 ("wrist", "Hand"), ("metacarpal", "Hand"), ("finger", "Hand"), ("upperleg", "UpLeg"),
                 ("lowerleg", "LoLeg"), ("foot", "Foot"), ("toe", "Foot")]:
        if b.startswith(k) and s:
            return v + s
    return "Head"


def load_obj(p):
    v, vt, g, cur = [], [], {}, None
    for l in open(p):
        t = l.split()
        if not t:
            continue
        if t[0] == "v":
            v.append([float(x) for x in t[1:4]])
        elif t[0] == "vt":
            vt.append([float(x) for x in t[1:3]])
        elif t[0] == "g":
            cur = g.setdefault(t[1], [])
        elif t[0] == "f":
            c = [tuple(int(x or 1) - 1 for x in (q.split("/") + ["1"])[:2]) for q in t[1:]]
            cur.append((c[0], c[1], c[2]))
            if len(c) == 4:
                cur.append((c[0], c[2], c[3]))
    return np.array(v), np.array(vt), {k: np.array(f) for k, f in g.items() if f}


def target(V, name, k):
    for l in open(os.path.join(DATA, "targets/macrodetails", name + ".target")):
        if l[0] in "#\n":
            continue
        t = l.split()
        V[int(t[0])] += k * np.array([float(t[1]), float(t[2]), float(t[3])])


V0, VT, G = load_obj(os.path.join(DATA, "3dobjs/base.obj"))
SK = json.load(open(os.path.join(DATA, "rigs/default.mhskel")))
WR = json.load(open(os.path.join(DATA, "rigs/default_weights.mhw")))["weights"]
NV = len(V0)
W = np.zeros((NV, len(BONES)))
for bn, lst in WR.items():
    a = np.array(lst)
    np.add.at(W[:, BI[bone_of(bn)]], a[:, 0].astype(int), a[:, 1])
W /= np.maximum(W.sum(1, keepdims=True), 1e-6)
LIP = np.zeros(NV)
for bn, lst in WR.items():
    if bn.startswith("oris"):
        for i, w in lst:
            LIP[int(i)] += w


def rot(axis, ang):
    a = axis / np.linalg.norm(axis)
    K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K


def unit(a):
    return a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)


def normals(V, F):
    n = np.zeros_like(V)
    fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    for k in range(3):
        np.add.at(n, F[:, k], fn)
    return unit(n)


def smooth(V, F, it, mask=None):
    e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    e = np.concatenate([e, e[:, ::-1]])
    for _ in range(it):
        s = np.zeros_like(V)
        c = np.zeros(len(V))
        np.add.at(s, e[:, 0], V[e[:, 1]])
        np.add.at(c, e[:, 0], 1)
        m = c > 0
        A = V.copy()
        A[m] = V[m] * 0.5 + 0.5 * s[m] / c[m][:, None]
        V = A if mask is None else np.where(mask[:, None], A, V)
    return V


def sstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# quanto da malha fica depois de talhada. Rosto e olhos nao perdem nada.
KEEP = {"skin": 1, "skin_hands": .5, "eyes": 1, "lashes": 1, "beard": 1, "hair": .5, "hair_buzz": 1, "cape": .9, "mantle": .9, "collar": .6, "scarf": .8,
        "headband": .6, "pauldrons": 1, "kneecaps": 1, "helm": 1, "kettle": 1, "kasa": 1, "coif": 1, "hood_up": 1, "belt_over": 1}
# pano que faz dobra (altura do vinco em metros); a malha e' dividida antes para a dobra ter onde existir
FOLD = {"top_long": .013, "top_short": .012, "top_vest": .007, "pants": .014, "pants_slim": .007, "hakama": .006, "tunic": .009, "tunic_short": .007, "tabard": .009, "coat": .008,
        "mail_skirt": .004, "boots": .005, "wraps": .004, "belt": 0, "shoes": 0, "faulds": 0, "cuirass": 0, "greaves": 0, "bracers": 0, "hood": 0}
JOINTS = []


def split(P, F, *att):
    e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1)
    u, inv = np.unique(e, axis=0, return_inverse=True)
    m = inv.reshape(3, -1).T + len(P)
    a, b, c = F.T
    F = np.concatenate([np.stack(t, 1) for t in ((a, m[:, 0], m[:, 2]), (b, m[:, 1], m[:, 0]), (c, m[:, 2], m[:, 1]), (m[:, 0], m[:, 1], m[:, 2]))])
    return [F] + [np.concatenate([x, (x[u[:, 0]] + x[u[:, 1]]) / 2]) for x in (P,) + att]


def facet(P, N, UV, C, WW, F, keep):
    """poucos triangulos grandes: o corpo ganha planos, como talhado, e o celular desenha menos"""
    used, inv = np.unique(F, return_inverse=True)
    P, N, UV, C, WW, F = P[used], N[used], UV[used], C[used], WW[used], inv.reshape(-1, 3)
    p, f = fast_simplification.simplify(P.astype(np.float32), F.astype(np.uint32), 1 - keep, agg=4)[:2]
    p, f = np.asarray(p, float), np.asarray(f)
    d, i = cKDTree(P).query(p, k=4)
    w = 1 / (d + 1e-5) ** 2
    w /= w.sum(1, keepdims=True)
    mix = lambda a: (a[i] * w[..., None]).sum(1)
    n = normals(p, f)
    return p, n, p[:, :2] if np.allclose(UV, P[:, :2]) else mix(UV), mix(C), mix(WW), f


_ray = np.random.default_rng(5).normal(size=(40, 3))
_ray /= np.linalg.norm(_ray, axis=1, keepdims=True)


def occlusion(P, N, F):
    """sombra que mora nas dobras, axilas e virilha, guardada em cada ponto"""
    t = BVHTree.FromPolygons([Vector(p) for p in P], [tuple(int(k) for k in f) for f in F])
    o = np.zeros(len(P))
    for i, (p, n) in enumerate(zip(P, N)):
        a = Vector(p + n * .004)
        d = _ray + n * 1.02
        d /= np.linalg.norm(d, axis=1, keepdims=True)
        s = 0.
        for q in d:
            h = t.ray_cast(a, Vector(q), .30)[3]
            if h is not None:
                s += 1 - h / .30
        o[i] = 1 - s / len(d)
    return np.clip(o, 0, 1) ** 1.5


def folds(P, joints, amp):
    """dobras de pano: vincos diagonais que nascem nas juntas"""
    x, y, z = P.T
    r = np.sin(y * 62 + x * 23 + 2.1 * np.sin(z * 17 + y * 9)) + .6 * np.sin(y * 105 - x * 41 + 3 * np.sin(x * 19))
    r = 1 - np.abs(r / 1.6)
    k = sum(np.exp(-(np.linalg.norm(P - j, axis=1) / s) ** 2) for j, s in joints)
    return amp * (r - .45) * np.clip(.22 + k, 0, 1)


class Glb:
    def __init__(self):
        self.bin = b""
        self.j = {"asset": {"version": "2.0", "generator": "jogo1v1"}, "scene": 0, "scenes": [{"nodes": []}],
                  "nodes": [], "meshes": [], "accessors": [], "bufferViews": [], "skins": [], "materials": []}

    def acc(self, a, ctype, typ, tgt=None, norm=False, mm=False):
        while len(self.bin) % 4:
            self.bin += b"\0"
        b = a.tobytes()
        bv = {"buffer": 0, "byteOffset": len(self.bin), "byteLength": len(b)}
        if tgt:
            bv["target"] = tgt
        self.bin += b
        self.j["bufferViews"].append(bv)
        d = {"bufferView": len(self.j["bufferViews"]) - 1, "componentType": ctype, "count": len(a), "type": typ}
        if norm:
            d["normalized"] = True
        if mm:
            d["min"], d["max"] = a.min(0).tolist(), a.max(0).tolist()
        self.j["accessors"].append(d)
        return len(self.j["accessors"]) - 1

    def skeleton(self, pos):
        base = len(self.j["nodes"])
        for i, (n, p, _) in enumerate(BONES):
            t = pos[i] - (pos[BI[p]] if p else 0)
            self.j["nodes"].append({"name": n, "translation": [float(x) for x in t]})
        for i, (n, p, _) in enumerate(BONES):
            if p:
                self.j["nodes"][base + BI[p]].setdefault("children", []).append(base + i)
        ib = np.tile(np.eye(4, dtype=np.float32), (len(BONES), 1, 1))
        ib[:, 3, :3] = -pos
        self.j["skins"].append({"joints": list(range(base, base + len(BONES))), "skeleton": base,
                                "inverseBindMatrices": self.acc(ib.reshape(-1, 16), 5126, "MAT4")})
        self.j["scenes"][0]["nodes"].append(base)

    def mesh(self, name, P, N, UV, C, WW, F, UV2=None):
        """F: triangulos; descarta vertices sem uso."""
        k = KEEP.get(name, KEEP.get(name.split("_")[0], .30))
        if name in FOLD:
            F, P, N, UV, C, WW = split(P, F, N, UV, C, WW)
            if FOLD[name]:
                P = P + unit(N) * np.maximum(folds(P, JOINTS, FOLD[name]), -.004)[:, None]
                UV = P[:, :2]
        if k < 1:
            P, N, UV, C, WW, F = facet(P, N, UV, C, WW, F, k)
        used, inv = np.unique(F, return_inverse=True)
        F = inv.reshape(-1, 3)
        P, N, UV, C, WW = P[used], N[used], UV[used], C[used], WW[used]
        # posicao em repouso (x, y em UV e z em UV2): a trama do tecido nao escorrega quando o corpo dobra
        rest = P if UV2 is None else UV2
        UV2 = np.stack([rest[:, 2], occlusion(P, unit(N), F)], 1)
        o = np.argsort(-WW, 1)[:, :4]
        w = np.take_along_axis(WW, o, 1)
        w /= np.maximum(w.sum(1, keepdims=True), 1e-9)
        f = np.float32
        at = {"POSITION": self.acc(P.astype(f), 5126, "VEC3", 34962, mm=True),
              "NORMAL": self.acc(unit(N).astype(f), 5126, "VEC3", 34962),
              "TEXCOORD_0": self.acc(UV.astype(f), 5126, "VEC2", 34962),
              "TEXCOORD_1": self.acc(UV2.astype(f), 5126, "VEC2", 34962),
              "COLOR_0": self.acc((np.clip(C, 0, 1) * 255).astype(np.uint8), 5121, "VEC4", 34962, norm=True),
              "JOINTS_0": self.acc(o.astype(np.uint8), 5121, "VEC4", 34962),
              "WEIGHTS_0": self.acc(w.astype(f), 5126, "VEC4", 34962)}
        self.j["materials"].append({"name": name})
        self.j["meshes"].append({"name": name, "primitives": [
            {"attributes": at, "indices": self.acc(F.astype(np.uint32).reshape(-1), 5125, "SCALAR", 34963),
             "material": len(self.j["materials"]) - 1}]})
        self.j["nodes"].append({"name": name, "mesh": len(self.j["meshes"]) - 1, "skin": 0})
        self.j["scenes"][0]["nodes"].append(len(self.j["nodes"]) - 1)
        print("  %-14s %5d v %5d t" % (name, len(P), len(F)))

    def save(self, p):
        while len(self.bin) % 4:
            self.bin += b"\0"
        self.j["buffers"] = [{"byteLength": len(self.bin)}]
        js = json.dumps(self.j).encode()
        js += b" " * (-len(js) % 4)
        with open(p, "wb") as f:
            f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(js) + len(self.bin)))
            f.write(struct.pack("<I4s", len(js), b"JSON") + js)
            f.write(struct.pack("<I4s", len(self.bin), b"BIN\0") + self.bin)


def build(sex):
    print(sex)
    rng = np.random.default_rng(7)
    V = V0.copy()
    for e in ("african", "asian", "caucasian"):
        target(V, "%s-%s-young" % (e, sex), 1 / 3)
    target(V, "universal-%s-young-averagemuscle-averageweight" % sex, 0.75)
    target(V, "universal-%s-young-maxmuscle-averageweight" % sex, 0.25)
    target(V, "proportions/%s-young-averagemuscle-averageweight-idealproportions" % sex, 0.6)
    J = {k: V[i].mean(0) for k, i in SK["joints"].items()}
    hd = lambda b: J[SK["bones"][b]["head"]]
    tl = lambda b: J[SK["bones"][b]["tail"]]

    # --- fecha os dedos em volta do cabo ---
    grips = {}
    for s in "LR":
        ks = [hd("finger%d-1.%s" % (f, s)) for f in (2, 3, 4, 5)]
        across = unit(ks[0] - ks[3])  # do mindinho para o indicador
        ax = np.mean([unit(np.cross(tl("finger%d-1.%s" % (f, s)) - hd("finger%d-1.%s" % (f, s)),
                                    tl("finger%d-3.%s" % (f, s)) - hd("finger%d-3.%s" % (f, s)))) for f in (2, 3, 4)], 0)
        ax = unit(ax)
        ax = across * np.sign(ax @ across)  # eixo limpo, sentido da flexao natural
        M = {}
        newpos = []
        for f in (2, 3, 4, 5):
            R, P = np.eye(3), None
            for k, deg in ((1, 62), (2, 82), (3, 48)):
                bn = "finger%d-%d.%s" % (f, k, s)
                h = hd(bn)
                nh = h if P is None else P[0] @ (h - P[1]) + P[2]
                R = rot(ax, np.radians(deg)) @ R
                P = (R, h, nh)
                M[bn] = P
            newpos.append(M["finger%d-2.%s" % (f, s)][2])
        # polegar: dobra na direcao dos dedos
        th = hd("finger1-2.%s" % s)
        tdir = unit(tl("finger1-3.%s" % s) - th)
        c = np.mean(newpos, 0)
        tax = np.cross(tdir, unit(c - th))
        R, P = np.eye(3), None
        for k, deg in ((1, 12), (2, 22), (3, 30)):
            bn = "finger1-%d.%s" % (k, s)
            h = hd(bn)
            nh = h if P is None else P[0] @ (h - P[1]) + P[2]
            R = rot(tax, np.radians(deg)) @ R
            P = (R, h, nh)
            M[bn] = P
        acc = np.zeros_like(V)
        ws = np.zeros(NV)
        for bn, (R, h, nh) in M.items():
            a = np.array(WR[bn])
            i = a[:, 0].astype(int)
            acc[i] += a[:, 1:2] * ((V[i] - h) @ R.T + nh)
            ws[i] += a[:, 1]
        tot = np.zeros(NV)
        for bn, lst in WR.items():
            a = np.array(lst)
            tot[a[:, 0].astype(int)] += a[:, 1]
        k = np.clip(ws / np.maximum(tot, 1e-6), 0, 1)[:, None]
        V = np.where(ws[:, None] > 0, acc / np.maximum(ws, 1e-6)[:, None] * k + V * (1 - k), V)
        # centro do cabo: meio do tubo formado por nos dos dedos e falanges
        tips = [M["finger%d-3.%s" % (f, s)][2] for f in (2, 3, 4, 5)]
        grips[s] = (np.mean([(a + b * 1.0 + c_ * 1.0) / 3 for a, b, c_ in zip(ks, newpos, tips)], 0), across)

    # --- unidades: metros, pe' no chao ---
    floor = V[G["helper-tights"][:, :, 0].ravel()][:, 1].min() - 0.10
    conv = lambda p: (np.asarray(p) - np.array([0, floor, 0])) * 0.1
    V = conv(V)
    J = {k: conv(v) for k, v in J.items()}
    pos = np.array([hd(b[2]) for b in BONES])
    g = Glb()
    JOINTS[:] = [(pos[BI[a + b]], k) for a, k in (("LoArm", .10), ("UpArm", .11), ("LoLeg", .13), ("UpLeg", .14)) for b in "LR"] + [(pos[BI["Spine"]], .17)]
    g.skeleton(pos)
    H = pos[BI["Head"]]
    chinY = V[np.array([i for i, _ in WR["jaw"]], int)][:, 1].min()
    hv = V[G["body"][:, :, 0].ravel()]
    topY = hv[:, 1].max()
    hh = topY - chinY
    print("  altura %.2f cabeca %.3f" % (topY, hh))
    white = np.ones((NV, 4))
    white[:, :3] = 0

    def simple(name, P, F, C=None, WW=None, UV=None):
        n = normals(P, F)
        g.mesh(name, P, n, UV if UV is not None else P[:, :2], C if C is not None else np.tile([0, 0, 0, 1.], (len(P), 1)), W if WW is None else WW, F)

    # --- pele ---
    B = G["body"]
    Bf = B[:, :, 0]
    nb = normals(V, Bf)
    neckY = pos[BI["Neck"]][1]
    armw = W[:, [BI["LoArmL"], BI["LoArmR"], BI["HandL"], BI["HandR"]]].sum(1)
    handw = W[:, [BI["HandL"], BI["HandR"]]].sum(1)
    headw = W[:, [BI["Neck"], BI["Head"]]].sum(1)
    cY = V[Bf][:, :, 1].mean(1)
    cX = np.abs(V[Bf][:, :, 0].mean(1))
    isarm = armw[Bf].mean(1) > 0.5
    ishead = ((cY > neckY - 0.05) & (cX < 0.13) & ~isarm)
    # uv do rosto recortada para aproveitar a textura
    hf = B[ishead]
    face = hf[(V[hf[:, :, 0]].mean(1)[:, 1] > chinY - 0.02) & (headw[hf[:, :, 0]].mean(1) > 0.9)]
    fuv = VT[face[:, :, 1]]
    lo, hi = fuv.reshape(-1, 2).min(0), fuv.reshape(-1, 2).max(0)
    # descarta ilhas soltas (boca, orelha interna): usa percentis
    lo = np.percentile(fuv.reshape(-1, 2), 1, 0) - 0.02
    hi = np.percentile(fuv.reshape(-1, 2), 99, 0) + 0.02

    def uvmesh(name, F3, C):
        key = F3.reshape(-1, 2)
        u, inv = np.unique(key, axis=0, return_inverse=True)
        uv = (VT[u[:, 1]] - lo) / (hi - lo)
        uv[:, 1] = 1 - uv[:, 1]
        g.mesh(name, V[u[:, 0]], nb[u[:, 0]], uv, C[u[:, 0]], W[u[:, 0]], inv.reshape(-1, 3))

    cs = np.tile([0, 0, 0, 1.], (NV, 1))
    cs[:, 0] = sstep(0.3, 0.7, handw)
    cs[:, 1] = headw
    uvmesh("skin_head", hf, cs)
    hm = handw[Bf].mean(1) > 0.35
    uvmesh("skin_hands", B[isarm & hm], cs)
    uparm = W[:, [BI["UpArmL"], BI["UpArmR"]]].sum(1)
    uvmesh("skin_arms", B[(isarm & ~hm) | (~isarm & (uparm[Bf].mean(1) > 0.5))], cs)

    # --- olhos ---
    eyes = {}
    for s, S in (("l", "L"), ("r", "R")):
        F = G["helper-%s-eye" % s][:, :, 0]
        p = V[np.unique(F)]
        c = (p.min(0) + p.max(0)) / 2
        r = (p.max(0) - p.min(0)).max() / 2
        eyes[S] = (c, r)
    # esfera propria, mais lisa que a original
    P, N_, UV, F = [], [], [], []
    for S, (c, r) in eyes.items():
        n0, nu, nv = len(P), 20, 14
        for a in range(nv + 1):
            for b in range(nu):
                th, ph = np.pi * a / nv, 2 * np.pi * b / nu
                d = np.array([np.sin(th) * np.cos(ph), np.sin(th) * np.sin(ph), np.cos(th)])
                P.append(c + d * r * 0.985)
                N_.append(d)
                UV.append([d[0] * 0.5 + 0.5, -d[1] * 0.5 + 0.5])
        for a in range(nv):
            for b in range(nu):
                q = [n0 + a * nu + b, n0 + (a + 1) * nu + b, n0 + (a + 1) * nu + (b + 1) % nu, n0 + a * nu + (b + 1) % nu]
                F += [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]
    P, N_, UV, F = map(np.array, (P, N_, UV, F))
    we = np.zeros((len(P), len(BONES)))
    we[:, BI["Head"]] = 1
    front = P[:, 2] > np.repeat([eyes["L"][0][2], eyes["R"][0][2]], len(P) // 2) - 0.002
    g.mesh("eyes", P, N_, UV, np.tile([0, 0, 0, 1.], (len(P), 1)), we, F[front[F].all(1)])
    lash = np.concatenate([G["helper-%s-eyelashes-%d" % (s, k)][:, :, 0] for s in "lr" for k in (1, 2)])
    simple("lashes", V, lash)

    # --- mascara do rosto (R labios, G sobrancelha, B rubor) ---
    S = 1024
    pm = np.zeros((S, S, 3))
    lm = np.zeros((S, S))
    ok = np.zeros((S, S), bool)
    for f in face:
        t = (VT[f[:, 1]] - lo) / (hi - lo)
        t[:, 1] = 1 - t[:, 1]
        t *= S
        a, b = np.floor(t.min(0) - 1).astype(int), np.ceil(t.max(0) + 1).astype(int)
        a, b = np.maximum(a, 0), np.minimum(b, S)
        if (b <= a).any() or (b - a).max() > 200:
            continue
        x, y = np.meshgrid(np.arange(a[0], b[0]) + .5, np.arange(a[1], b[1]) + .5)
        d = (t[1, 1] - t[2, 1]) * (t[0, 0] - t[2, 0]) + (t[2, 0] - t[1, 0]) * (t[0, 1] - t[2, 1])
        if abs(d) < 1e-9:
            continue
        l0 = ((t[1, 1] - t[2, 1]) * (x - t[2, 0]) + (t[2, 0] - t[1, 0]) * (y - t[2, 1])) / d
        l1 = ((t[2, 1] - t[0, 1]) * (x - t[2, 0]) + (t[0, 0] - t[2, 0]) * (y - t[2, 1])) / d
        l2 = 1 - l0 - l1
        m = (l0 > -.03) & (l1 > -.03) & (l2 > -.03)
        L = np.stack([l0, l1, l2], -1)[m]
        yy, xx = np.nonzero(m)
        pm[yy + a[1], xx + a[0]] = L @ V[f[:, 0]]
        lm[yy + a[1], xx + a[0]] = L @ LIP[f[:, 0]]
        ok[yy + a[1], xx + a[0]] = True
    ec, er = eyes["L"]
    ax_, y_, z_ = np.abs(pm[..., 0]), pm[..., 1], pm[..., 2]
    noise = np.asarray(Image.fromarray((rng.random((64, 64)) * 255).astype(np.uint8)).resize((S, S), 3)) / 255. - .5
    # sobrancelha: arco acima do olho
    u = (ax_ - ec[0] * 0.42) / (ec[0] * 1.25)
    thick = (0.0042 if sex == "male" else 0.0030) * (1 - 0.65 * np.clip(u, 0, 1)) * sstep(-.06, .1, u) * (1 - sstep(.92, 1.08, u))
    yc = ec[1] + er * 1.50 + er * (0.50 * np.sin(np.clip(u, 0, 1.1) * 2.3) - 0.10)
    brow = np.clip((thick + noise * 0.0014 - np.abs(y_ - yc)) / 0.0011 + .5, 0, 1) * (z_ > ec[2] - 0.01) * (thick > 0.0002)
    lips = sstep(.80, .97, lm) * (z_ > ec[2])
    ck = np.stack([ax_ - ec[0] * 1.25, y_ - (ec[1] - er * 2.6), (z_ - ec[2]) * .5], -1)
    blush = np.exp(-(ck ** 2).sum(-1) / (2 * .013 ** 2)) * .8
    ntip = V[np.unique(face[:, :, 0])]
    ntip = ntip[ntip[:, 2].argmax()]
    blush += np.exp(-((pm - ntip) ** 2).sum(-1) / (2 * .009 ** 2)) * .7
    img = np.stack([lips, brow, np.clip(blush, 0, 1)], -1) * ok[..., None]
    mo = V[LIP > .9].mean(0)
    st_ = np.maximum(sstep(mo[1] + .024, mo[1] - .004, y_), sstep(.030, .056, ax_) * sstep(mo[1] + .052, mo[1], y_)) * sstep(H[2] - .015, H[2] + .025, z_)
    st_ *= 1 - np.exp(-((ax_ / .024) ** 2 + ((y_ - mo[1]) / .010) ** 2)) * 1.0
    st_ = np.clip(st_ * (.85 + noise * .8), 0, 1) * ok
    Image.fromarray((st_ * 255).astype(np.uint8)).resize((512, 512), 1).save(OUT + "/beard_%s.png" % sex)
    # sangra as bordas da ilha
    im = Image.fromarray((img * 255).astype(np.uint8))
    Image.composite(im, im.filter(ImageFilter.MaxFilter(5)), Image.fromarray((ok * 255).astype(np.uint8))).save(OUT + "/face_%s.png" % sex)

    # --- roupa a partir das malhas auxiliares ---
    T = G["helper-tights"][:, :, 0]
    tv = np.unique(T)
    nt = normals(V, T)
    legw = W[:, [BI[a + b] for a in ("UpLeg", "LoLeg", "Foot") for b in "LR"]].sum(1)
    aw = W[:, [BI[a + b] for a in ("UpArm", "LoArm", "Hand") for b in "LR"]].sum(1)
    lo_aw = W[:, [BI[a + b] for a in ("LoArm", "Hand") for b in "LR"]].sum(1)
    hipY = pos[BI["Hips"]][1]
    crotch = pos[BI["UpLegL"]][1] - 0.07
    ankle = pos[BI["FootL"]][1]
    knee = pos[BI["LoLegL"]][1]
    y, x, z = V[:, 1], V[:, 0], V[:, 2]
    fy = lambda F: V[F][:, :, 1].mean(1)
    tint = np.zeros((NV, 4))
    tint[:, 3] = 1

    def cloth(off, it=2):
        P = V + nt * np.broadcast_to(off, (NV,))[:, None]
        return smooth(P, T, it)

    def clip(P, F, planes):
        """corta a malha por planos (n, d, mascara) com borda reta: puxa para o plano o que passou"""
        P = P.copy()
        for n, d, m in planes:
            over = P @ n - d
            out = (over > 0) & m
            F = F[~out[F].all(1)]
            k = np.zeros(NV, bool)
            k[np.unique(F)] = True
            mv = out & k
            P[mv] -= np.outer(over[mv], n)
        return P, F
    ALL = np.ones(NV, bool)
    UP, DN = np.array([0, 1., 0]), np.array([0, -1., 0])
    T0 = T[aw[T].mean(1) < .3]

    def sleeve(t):
        """planos que cortam as mangas: t 0..1 do ombro ao cotovelo, 1..2 do cotovelo ao pulso"""
        o = []
        for s, sg in (("L", 1), ("R", -1)):
            a_, b_, c_ = pos[BI["UpArm" + s]], pos[BI["LoArm" + s]], pos[BI["Hand" + s]]
            q0, q1 = (a_, b_) if t < 1 else (b_, c_)
            n = unit(q1 - q0)
            o.append((n, (q0 + (q1 - q0) * (t if t < 1 else t - 1)) @ n, (x * sg > 0) & ((aw > .25) if t < 1 else (lo_aw > .5))))
        return o
    hem = crotch + 0.030
    neckcut = neckY + 0.02
    flare = sstep(hipY + .14, hem, y) * (1 - aw)
    top = cloth(0.012 - 0.002 * aw + 0.014 * flare, 3)
    c = tint.copy()
    c[:, 0] = sstep(0.0, 0.03, z) * (1 - sstep(.1, .3, aw))
    c[:, 1] = sstep(.35, .65, aw)
    wristd = np.minimum(*[np.linalg.norm(V - pos[BI["Hand" + s]], axis=1) for s in "LR"])
    c[:, 2] = np.maximum((1 - sstep(hem + .03, hem + .05, y)) * (1 - aw), (1 - sstep(.045, .07, wristd)) * aw)
    base_ = [(DN, -hem, ALL), (UP, neckcut, ALL)]
    simple("top_long", *clip(top, T, base_ + sleeve(1.97)), c)
    simple("top_short", *clip(cloth(0.012 + 0.006 * aw + 0.010 * flare, 3), T, base_ + sleeve(.72)), c)
    simple("top_vest", *clip(cloth(0.017 + 0.01 * flare, 3), T, base_ + sleeve(.05)), c)
    # calca
    leg = cloth(0.008 + 0.018 * sstep(knee + .15, ankle, y), 3)
    c2 = tint.copy()
    c2[:, 2] = 1 - sstep(ankle + .035, ankle + .05, y)
    lp = [(DN, -(ankle - .012), ALL), (UP, hipY + .10, ALL)]
    simple("pants", *clip(leg, T0, lp), c2)
    simple("pants_slim", *clip(cloth(0.007), T0, lp), c2)

    # sapatos
    def shoe(off, it):
        P = cloth(off, it)
        P[:, 1] = np.where(P[:, 1] < 0.024, np.clip((P[:, 1] - .016) * 1.5, 0, 1), P[:, 1])
        return P
    c3 = tint.copy()
    c3[:, 2] = 1 - sstep(.014, .020, shoe(.011, 2)[:, 1])
    simple("shoes", *clip(shoe(.011, 2), T0, [(UP, ankle + .03, ALL)]), c3)
    simple("boots", *clip(shoe(.015, 2), T0, [(UP, ankle + .25, ALL)]), c3)
    # faixa/cinto
    simple("belt", *clip(cloth(0.022, 3), T0, [(UP, hipY + .145, ALL), (DN, -(hipY + .075), ALL)]), tint)
    # saias: hakama e abas de casaco
    K = G["helper-skirt"][:, :, 0]
    nk = normals(V, K)
    ang = np.arctan2(x, z)
    pleat = np.sin(ang * 14) * 0.006 * sstep(hipY + .05, knee, y)
    c4 = tint.copy()
    c4[:, 2] = 0.5 + 0.5 * np.sin(ang * 14)
    simple("hakama", *clip(V + nk * (0.018 + pleat)[:, None], K, [(UP, hipY + .12, ALL), (DN, -(ankle + .05), ALL)]), c4)
    c5 = tint.copy()
    c5[:, 2] = 1 - sstep(knee + .045, knee + .065, y)
    P, F = clip(V + nk * 0.026, K, [(UP, hipY + .10, ALL), (DN, -(knee + .02), ALL)])
    # fenda da frente
    for sg in (1, -1):
        pass
    slit = (np.abs(V[F][:, :, 0]).mean(1) < 0.05) & (V[F][:, :, 2].mean(1) > 0.02) & (fy(F) < hipY - .02)
    simple("coat", P, F[~slit], c5)

    # --- pecas historicas ---
    def skirt(name, bottom, off, pl=.004, slits="", lames=0):
        """barra de tunica, cota ou tabardo, tirada da saia auxiliar"""
        o = off + np.sin(ang * 11) * pl * sstep(hipY + .05, bottom, y)
        if lames:
            o = o + .006 * (((hipY + .10 - y) / (hipY + .10 - bottom) * lames) % 1)
        cc = tint.copy()
        cc[:, 2] = 1 - sstep(bottom + .022, bottom + .032, y)
        P, F = clip(V + nk * np.broadcast_to(o, (NV,))[:, None], K, [(UP, hipY + .10, ALL), (DN, -bottom, ALL)])
        P = smooth(P, K, 2, y > bottom + .03)
        q = V[F]
        if slits == "side":
            F = F[~((np.abs(q[:, :, 0]).mean(1) > .115) & (np.abs(q[:, :, 2].mean(1) - .01) < .055) & (fy(F) < hipY - .03))]
        if slits == "front":
            F = F[~((np.abs(q[:, :, 0]).mean(1) < .04) & (fy(F) < hipY - .06))]
        simple(name, P, F, cc)
    skirt("tunic", knee + .09, .020)
    skirt("tunic_short", crotch - .10, .022, .002)
    skirt("tabard", knee + .02, .032, .006, "side")
    skirt("mail_skirt", knee + .14, .026, .003, "front")
    skirt("faulds", crotch - .045, .040, 0., "", 4)
    # cinto por cima da tunica
    P, F = clip(V + nk * .034, K, [(UP, hipY + .098, ALL), (DN, -(hipY + .060), ALL)])
    simple("belt_over", P, F, tint)
    # couraca: peito liso, com vinco no meio
    cu = cloth(0.026, 8)
    ridge = np.exp(-(x / .05) ** 2) * sstep(0., .04, z) * sstep(hipY + .1, hipY + .25, y)
    cu[:, 2] += ridge * .014
    cu_c = tint.copy()
    cu_c[:, 2] = np.maximum(1 - sstep(hipY + .075, hipY + .09, y), sstep(neckcut - .05, neckcut - .035, y))
    simple("cuirass", *clip(cu, T, [(DN, -(hipY + .06), ALL), (UP, neckcut - .015, ALL)] + sleeve(.03)), cu_c)
    # bracadeiras e perneiras
    lowarm = T[lo_aw[T].mean(1) > .5]
    pl_ = []
    for s, sg in (("L", 1), ("R", -1)):
        b_, c_ = pos[BI["LoArm" + s]], pos[BI["Hand" + s]]
        n = unit(c_ - b_)
        pl_ += [(n, (b_ + (c_ - b_) * .90) @ n, x * sg > 0), (-n, -(b_ + (c_ - b_) * .22) @ n, x * sg > 0)]
    simple("bracers", *clip(cloth(.017, 3), lowarm, pl_), tint)
    shin = T0[(V[T0][:, :, 1].mean(1) < knee) & (legw[T0].mean(1) > .5)]
    sp = [(UP, knee - .035, ALL), (DN, -(ankle + .035), ALL)]
    simple("greaves", *clip(cloth(.030, 5), shin, sp), tint)
    simple("wraps", *clip(cloth(.013, 2), shin, sp), tint)

    def grid(name, rows, wfun, closed=False, C=None):
        """superficie a partir de linhas de pontos"""
        m, n = len(rows), len(rows[0])
        P = np.array(rows).reshape(-1, 3)
        F = []
        for a in range(m - 1):
            for b in range(n if closed else n - 1):
                i, j = a * n + b, a * n + (b + 1) % n
                F += [[i, j, i + n], [j, j + n, i + n]]
        F = np.array(F)
        fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
        cen = P.mean(0)
        if (fn * (P[F].mean(1) - cen)).sum() < 0:
            F = F[:, ::-1]
        cc = np.tile([0, 0, 0, 1.], (len(P), 1)) if C is None else np.array(C).reshape(-1, 4)
        return P, F, cc, np.array([wfun(p) for p in P])

    def join(name, parts):
        o, PP, FF, CC, WW_ = 0, [], [], [], []
        for P, F, C, w in parts:
            PP.append(P); FF.append(F + o); CC.append(C); WW_.append(w); o += len(P)
        simple(name, np.concatenate(PP), np.concatenate(FF), np.concatenate(CC), np.concatenate(WW_))

    def dome(c, ax_, rx, ry, rz, a0, a1, wfun, col=0., m=9, n=20, point=0.):
        """calota: eixo ax_, do polo a0 ate a1 (radianos)"""
        ax_ = unit(np.array(ax_, float))
        u = unit(np.cross(ax_, [0.02, .1, 1.]))
        v = np.cross(ax_, u)
        rows, C = [], []
        for i in range(m + 1):
            t = a0 + (a1 - a0) * i / m
            rows.append([c + (ax_ * np.cos(t) * (1 + point * max(0, np.cos(t)) ** 4) + (u * np.cos(b) + v * np.sin(b)) * np.sin(t)) * np.array([rx, ry, rz]) for b in np.linspace(0, 2 * np.pi, n, False)])
            C.append([[0, 0, col if i >= m - 1 else 0, 1]] * n)
        return grid("", rows, wfun, True, C)

    def wv0(**k):
        w = np.zeros(len(BONES))
        for a, b in k.items():
            w[BI[a]] = b
        return w
    pa = []
    for s, sg in (("L", 1), ("R", -1)):
        sh = pos[BI["UpArm" + s]]
        for k, (dx, dy, rr) in enumerate(((.036, .000, .088), (.052, -.034, .080), (.064, -.066, .073))):
            pa.append(dome(sh + np.array([dx * sg - .02 * sg, dy, 0]), (sg * .75, .75, 0), rr, rr, rr * 1.05, 0 if k == 0 else .75, 1.30, lambda p, s=s, k=k: wv0(**{"UpArm" + s: .35 + .25 * k, "Clav" + s: .65 - .25 * k}), 1., 6 if k == 0 else 3, 18))
    join("pauldrons", pa)
    kn = []
    for s, sg in (("L", 1), ("R", -1)):
        kn.append(dome(pos[BI["LoLeg" + s]] + np.array([0, .005, .018]), (0, 0, 1), .062, .066, .062, 0, 1.45, lambda p, s=s: wv0(**{"UpLeg" + s: .5, "LoLeg" + s: .5}), 1., 6, 16))
    join("kneecaps", kn)
    # capa: sai do pescoco, cobre os ombros e cai pelas costas em dobras
    shY = pos[BI["UpArmL"]][1]
    chz = pos[BI["Chest"]][2]
    shw = abs(pos[BI["UpArmL"]][0])

    def cloak(ybot, half, n, m, fold, full=False):
        rows, C = [], []
        top_ = [(neckY + .045, .066, .070), (neckY + .005, .100, .092), (shY + .068, shw * .78, .118), (shY + .045, shw + .040, .135), (shY - .03, shw + .078, .150), (shY - .14, shw + .085, .158)]
        ys = [t[0] for t in top_] + list(np.linspace(shY - .24, ybot, m))
        for i, yy in enumerate(ys):
            if i < len(top_):
                ax, bz = top_[i][1:]
            else:
                q = (i - len(top_) + 1) / m
                ax, bz = shw + .085 - .03 * q, .158 + .075 * q
            dn = np.clip((shY - yy) / (shY - ybot), 0, 1)
            hf_ = half if i < 3 else half - (0 if full else .42) * min(1, (i - 2) / 3)
            row = []
            for t in np.linspace(-hf_, hf_, n, not full):
                f = 1 + fold * dn * np.sin(t * 8 + .6) + fold * .5 * dn * np.sin(t * 15 + 1)
                row.append([ax * np.sin(t) * f, yy - .010 * np.cos(t) * (i < 3), chz + .012 - bz * np.cos(t) * f * (1. if np.cos(t) > 0 else (1.12 if full else .85))])
            rows.append(row)
            C.append([[0, 0, 1. if i == len(ys) - 1 or (not full and k in (0, n - 1)) else 0, 1] for k in range(n)])

        def wf(p):
            k = float(sstep(shY - .10, hipY, p[1]))
            side = float(sstep(.05, shw, abs(p[0]))) * float(sstep(shY - .16, shY + .02, p[1]))
            S = "L" if p[0] > 0 else "R"
            w = wv0(Chest=(1 - k) * (1 - .55 * side), Hips=k)
            w[BI["Clav" + S]] += (1 - k) * .55 * side
            return w
        return grid("", rows, wf, full, C)
    join("cape", [cloak(ankle + .20, 1.95, 46, 9, .10)])
    join("mantle", [cloak(shY - .25, np.pi, 48, 3, .055, True)])
    # cabeca: capuz, coifa de malha, elmo
    hcc = np.array([0, chinY + hh * .56, pos[BI["Head"]][2] + .022])
    whd = lambda p: wv0(Head=1.) if p[1] > chinY + .01 else wv0(Head=.45, Neck=.55)

    def cowl(rx, up, dn_, rz, open_, tail):
        rows = []
        for i in range(12):
            t = open_ + (np.pi - open_) * i / 11
            row = []
            for b in np.linspace(0, 2 * np.pi, 26, False):
                d = np.array([np.sin(b), np.cos(b), 0]) * np.sin(t) + np.array([0, 0, np.cos(t)])
                p = hcc + d * np.array([rx, up if d[1] > 0 else dn_, rz])
                p[2] -= tail * max(0, -d[2]) * max(0, d[1] + .3)
                row.append(p)
            rows.append(row)
        return grid("", rows, whd, True, [[[0, 0, 1. if i == 0 else 0, 1]] * 26 for i in range(12)])
    hx = np.abs(hv[(hv[:, 1] > chinY + hh * .5)][:, 0]).max()
    hz_ = (hv[hv[:, 1] > chinY + hh * .6][:, 2].max() - hv[hv[:, 1] > chinY + hh * .6][:, 2].min()) / 2
    hu = topY - hcc[1]
    join("hood_up", [cowl(hx + .022, hu + .024, hh * .74, hz_ + .030, 1.02, .05)])
    join("coif", [cowl(hx + .013, hu + .012, hh * .68, hz_ + .016, .92, .0)])
    top_c = np.array([0, chinY + hh * .66, hcc[2] - .004])
    tu = topY - top_c[1]
    he = [dome(top_c, (0, 1, 0), hx + .020, tu + .022, hz_ + .024, 0, 1.62, whd, 1., 9, 24, .10)]
    nz_ = top_c[2] + hz_ + .026
    rows = [[[sx * wd, yy, nz_ + zz - abs(sx) * .006] for sx in (-1, 0, 1)] for yy, wd, zz in ((top_c[1] + .012, .016, -.002), (top_c[1] - .02, .011, .004), (top_c[1] - .060, .010, .010), (top_c[1] - .078, .013, .010))]
    he.append(grid("", rows, whd, False, [[[0, 0, 1, 1]] * 3] * 4))
    join("helm", he)
    ke = [dome(top_c, (0, 1, 0), hx + .020, tu + .018, hz_ + .024, 0, 1.45, whd, 0., 8, 26)]
    rows = [[[np.sin(b) * (hx + .018 + e), top_c[1] + .016 - e * .55, top_c[2] + np.cos(b) * (hz_ + .022 + e)] for b in np.linspace(0, 2 * np.pi, 26, False)] for e in (0, .02, .045, .066)]
    ke.append(grid("", rows, whd, True, [[[0, 0, 1. if i in (0, 3) else 0, 1]] * 26 for i in range(4)]))
    join("kettle", ke)

    # kasa: chapeu largo de palha, em cone baixo, com a fita que prende no queixo
    kc = np.array([0, chinY + hh * .90, top_c[2]])
    rows, cc = [], []
    for i, (rr, yy) in enumerate(((.004, .088), (.07, .062), (.14, .030), (.21, -.006), (.262, -.036), (.270, -.050), (.255, -.040), (.10, .020))):
        rows.append([kc + np.array([np.sin(b) * rr, yy + .010 * np.cos(b * 2) * rr, np.cos(b) * rr * .97]) for b in np.linspace(0, 2 * np.pi, 30, False)])
        cc.append([[0, 0, 1. if i in (4, 5) else 0, 1]] * 30)
    join("kasa", [grid("", rows, whd, True, cc)])

    # aneis: gola, cachecol, capuz, faixa de cabeca
    def ring(name, cen, rad, prof, nseg=36, nr=10, wfun=None, tilt=0.0, cmask=0.0):
        P, F, WW, C = [], [], [], []
        for a in range(nseg):
            t = 2 * np.pi * a / nseg
            d = np.array([np.sin(t), 0, np.cos(t)])
            rr = rad(t)
            for b in range(nr):
                q = 2 * np.pi * b / nr
                o, h = prof(t, q)
                p = cen + d * (rr + o) + np.array([0, h + tilt * np.cos(t), 0])
                P.append(p)
                WW.append(wfun(p, q))
                C.append([0, 0, cmask, 1])
        for a in range(nseg):
            for b in range(nr):
                i, j = a * nr + b, ((a + 1) % nseg) * nr + b
                k, l = ((a + 1) % nseg) * nr + (b + 1) % nr, a * nr + (b + 1) % nr
                F += [[i, k, j], [i, l, k]]
        simple(name, np.array(P), np.array(F), np.array(C), np.array(WW))

    def wv(**k):
        w = np.zeros(len(BONES))
        for a, b in k.items():
            w[BI[a]] = b
        return w

    nk0 = pos[BI["Neck"]]
    bodyv = V[np.unique(Bf)]

    def radius(yc_, dy, cen):
        s = bodyv[(np.abs(bodyv[:, 1] - yc_) < dy) & (np.abs(bodyv[:, 0]) < .11)]
        a = np.arctan2(s[:, 0] - cen[0], s[:, 2] - cen[2])
        r = np.hypot(s[:, 0] - cen[0], s[:, 2] - cen[2])
        def f(t):
            d = np.abs((a - t + np.pi) % (2 * np.pi) - np.pi)
            m = d < .3
            return np.percentile(r[m], 85) if m.any() else r.mean()
        ts = np.linspace(0, 2 * np.pi, 73)
        vals = np.array([f(t) for t in ts])
        vals = np.convolve(np.r_[vals[-5:-1], vals, vals[1:5]], np.ones(5) / 5, "same")[4:-4]
        return lambda t: np.interp(t % (2 * np.pi), ts, vals)

    nw = lambda p, q: wv(Chest=.55, Neck=.45)
    nc = np.array([0, nk0[1] + .045, nk0[2] + 0.012])
    rn0 = radius(nc[1] + .015, .012, nc)
    rn = lambda t: min(rn0(t), .074 if sex == 'male' else .064)
    ring("collar", nc, rn, lambda t, q: (.014 + .007 * np.cos(q), .022 * np.sin(q) + .004), wfun=nw, tilt=-.022)
    ring("scarf", nc, rn, lambda t, q: (.024 + .024 * np.cos(q) * (1 + .15 * np.sin(5 * t)), .034 * np.sin(q) + .006 * np.sin(3 * t)), wfun=nw, tilt=-.024)

    def hoodp(t, q):
        b = 0.5 - 0.5 * np.cos(t)  # 0 frente, 1 costas
        return .018 + (.014 + .045 * b) * (1 + np.cos(q)) * .6, (.018 + .040 * b) * np.sin(q) - .035 * b * (1 + np.cos(q)) * .5
    ring("hood", nc, rn, hoodp, wfun=nw, tilt=-.026)

    # --- cabelo ---
    hc = np.array([0, chinY + hh * .62, (hv[:, 2][hv[:, 1] > chinY + hh * .55].min() + hv[:, 2][(hv[:, 1] > chinY + hh * .7)].max()) / 2])
    browY = ec[1] + er * 1.6
    fz = hv[(hv[:, 1] > browY) & (hv[:, 1] < topY)][:, 2].max()

    def hairline(z__):
        zz = (z__ - hc[2]) / (fz - hc[2])  # 1 testa, 0 orelha, -1 nuca
        return np.interp(zz, [-1.2, -.55, -.25, .0, .3, .55, .8, 1.1],
                         [chinY + hh * .16, chinY + hh * .26, chinY + hh * .50, chinY + hh * .62, chinY + hh * .60, chinY + hh * .72, chinY + hh * .84, chinY + hh * .86])
    hl = y - hairline(z)
    capf = Bf[(hl[Bf].min(1) > -0.004) & (W[:, BI["Head"]][Bf].mean(1) > .5) & (cX < .12)]
    whead = np.zeros((NV, len(BONES)))
    whead[:, BI["Head"]] = 1
    # direcao/altura para a textura de fios
    huv = np.stack([np.arctan2(x, z - hc[2]) / np.pi * 4, (y - chinY) / hh * 2], 1)

    if sex == "male":
        mouth = V[LIP > .9].mean(0)
        jaw = sstep(mouth[1] + .024, mouth[1] + .004, y) * sstep(neckY + .055, neckY + .085, y) * sstep(H[2] - .015, H[2] + .025, z)
        side = sstep(.030, .058, np.abs(x)) * sstep(mouth[1] + .055, mouth[1] + .0, y) * sstep(H[2] - .01, H[2] + .02, z) * sstep(neckY + .055, neckY + .085, y)
        lipz = np.exp(-(((x - mouth[0]) / .026) ** 2 + ((y - mouth[1]) / .0105) ** 2))
        bw = np.clip(np.maximum(jaw, side) - lipz * 1.3, 0, 1)
        fr_ = np.unique(face[:, :, 0])
        keep = np.zeros(NV, bool)
        keep[fr_] = True
        bf = Bf[(bw[Bf].min(1) > .12) & keep[Bf].all(1)]
        P = V + nb * (.0015 + .013 * bw * (1 + .5 * np.sin(x * 900) * np.sin(y * 500 + x * 300)))[:, None]
        P[:, 1] -= .016 * bw * sstep(mouth[1] - .012, chinY + .004, y)
        cc = tint.copy()
        cc[:, 2] = .25 + .4 * bw
        whead_ = np.zeros((NV, len(BONES)))
        whead_[:, BI["Head"]] = 1
        g.mesh("beard", P, nb, np.stack([x * 24, y * 9], 1), cc, whead_, bf)

    def cap(name, th):
        P = V + nb * (0.002 + th * sstep(-.004, .03, hl))[:, None]
        cc = tint.copy()
        cc[:, 2] = sstep(chinY + hh * .4, topY, y)
        g.mesh(name, P, nb, huv, cc, whead, capf)
    cap("hair_buzz", 0.003)

    scalp = np.unique(capf)
    # raio do cranio por direcao (para as mechas nao entrarem na cabeca)
    skull = hv[(hv[:, 1] > chinY + hh * .3)]
    sd = unit(skull - hc)
    sr = np.linalg.norm(skull - hc, axis=1)

    def skull_r(d):
        dots = sd @ d
        i = np.argsort(-dots)[:6]
        return sr[i].max()

    class Locks:
        def __init__(s):
            s.P, s.N, s.F, s.UV, s.C, s.W = [], [], [], [], [], []

        def add(s, path, width, thick, wfun=None):
            """mecha: fita com volume, secao em losango, afina na ponta"""
            path = np.array(path)
            n = len(path)
            base = len(s.P)
            tan = unit(np.gradient(path, axis=0))
            shade = rng.uniform(.35, 1)
            for i in range(n):
                t = i / (n - 1)
                out = unit(path[i] - hc)
                side = unit(np.cross(tan[i], out))
                out = unit(np.cross(side, tan[i]))
                w = width * (np.sin(np.pi * min(1, .30 + t * .72)) ** .8 if t < 1 else 0.02) 
                h = thick * (1 - t * .7)
                for (a, b) in ((-1, 0), (-.45, 1), (.45, 1), (1, 0), (0, -.6)):
                    s.P.append(path[i] + side * a * w + out * b * h)
                    s.N.append(unit(out * (.75 + b * .4) + side * a * .7))
                    s.UV.append([a * .5 + .5 + base, t])
                    s.C.append([0, 0, shade * (.55 + .45 * np.sin(np.pi * min(1, t * 1.3))), 1])
                    s.W.append(wfun(path[i]) if wfun else wv(Head=1))
            for i in range(n - 1):
                for b in range(5):
                    p, q = base + i * 5 + b, base + i * 5 + (b + 1) % 5
                    s.F += [[p, q + 5, q], [p, p + 5, q + 5]]

        def out(s, name, extra=0.012):
            P = V + nb * (0.002 + extra * sstep(-.004, .03, hl))[:, None]
            cc = tint.copy()
            cc[:, 2] = .45
            used = np.unique(capf)
            mp = np.zeros(NV, int)
            mp[used] = np.arange(len(used))
            o = len(used)
            PP = np.r_[P[used], np.array(s.P)]
            FF = np.r_[mp[capf], np.array(s.F) + o]
            # sentido das faces coerente com a normal
            N2 = np.r_[nb[used], np.array(s.N)]
            fn = np.cross(PP[FF[:, 1]] - PP[FF[:, 0]], PP[FF[:, 2]] - PP[FF[:, 0]])
            flip = (fn * N2[FF].mean(1)).sum(1) < 0
            FF[flip] = FF[flip][:, ::-1]
            g.mesh(name, PP, N2, np.r_[huv[used], np.array(s.UV)], np.r_[cc[used], np.array(s.C)], np.r_[whead[used], np.array(s.W)], FF)

    def pick(n, cond=None):
        """pontos espalhados no couro cabeludo"""
        c_ = scalp if cond is None else scalp[cond(V[scalp])]
        c_ = c_[hl[c_] > .002]
        sel = [rng.choice(c_)]
        d = np.linalg.norm(V[c_] - V[sel[0]], axis=1)
        for _ in range(min(n, len(c_)) - 1):
            i = d.argmax()
            sel.append(c_[i])
            d = np.minimum(d, np.linalg.norm(V[c_] - V[c_[i]], axis=1))
        return V[sel]

    def flow(p, dirf, length, n, lift, grav):
        """caminha sobre a cabeca seguindo dirf, sem atravessar o cranio"""
        pts = [p]
        d = unit(dirf(p))
        stp = length / n
        for i in range(n):
            out = unit(pts[-1] - hc)
            d = unit(d * .75 + dirf(pts[-1]) * .35 + np.array([0, -grav * (i + 1) / n, 0]))
            d = unit(d - out * (d @ out) * (.9 if i < n - 1 else .3))
            q = pts[-1] + d * stp
            e = q - hc
            rr = np.linalg.norm(e)
            m = skull_r(e / rr) + lift * min(1, (i + 1.5) / 3)
            if q[1] > chinY + hh * .30:
                q = hc + e / rr * (m if rr < m or rr < m * 1.12 else rr)
            pts.append(q)
        return pts

    crown = np.array([0.012, topY, hc[2] - .025])
    jit = lambda s_: rng.normal(0, s_, 3)
    radial = lambda p: unit(p - crown) + np.array([0, -.2, 0])
    # curto baguncado
    L = Locks()
    for p in pick(150):
        fr = p[2] > hc[2] + .045
        j_ = jit(.35)
        L.add(flow(p, lambda q: radial(q) + j_ + np.array([.25, 0, .15 if fr else 0]), rng.uniform(.040, .058) * (.9 if fr else 1), 4, .015, .5), rng.uniform(.010, .014), .006)
    L.out("hair_short")
    # medio, repartido de lado
    L = Locks()
    def part(p):
        s_ = 1 if p[0] > -.022 else -1
        return np.array([s_ * 1.0, -.55, -.55 if p[2] < hc[2] + .05 else -.05])
    for p in pick(150):
        j_ = jit(.16)
        low = (p[1] - chinY) / hh
        L.add(flow(p, lambda q: part(q) + j_, .05 + .15 * np.clip(low, .3, 1) * rng.uniform(.75, 1.05), 6, .017, .9), rng.uniform(.013, .018), .006)
    L.out("hair_medium")
    # longo
    L = Locks()
    hw = lambda p: wv(Head=1) if p[1] > chinY + .02 else wv(Head=np.clip(1 - (chinY + .02 - p[1]) / .14, 0, 1), Chest=np.clip((chinY + .02 - p[1]) / .14, 0, 1))
    def longd(p):
        s_ = 1 if p[0] > 0.004 else -1
        return np.array([s_ * .8, -.6, -.75])
    for p in pick(140):
        j_ = jit(.12)
        pts = flow(p, lambda q: longd(q) + j_, .16, 6, .018, .9)
        e = pts[-1]
        back = sstep(0.03, -.05, e[2] - hc[2])
        for k in range(5):
            e = e + np.array([-e[0] * .03, -.040 * rng.uniform(.75, 1.05), -.010 * back * (k < 2)])
            e[2] = min(e[2], hc[2] - .02 - .012 * k) if e[1] < chinY + .05 else e[2]
            pts.append(e.copy())
        L.add(pts, rng.uniform(.014, .019), .007, hw)
    L.out("hair_long")
    # preso: rabo alto e coque
    for nm, tie in (("hair_ponytail", np.array([0, chinY + hh * .80, hc[2] - .098])), ("hair_topknot", np.array([0, topY + .004, hc[2] - .045]))):
        L = Locks()
        for p in pick(130):
            pts = [p]
            for k in range(1, 7):
                q = p + (tie - p) * (k / 6)
                e = q - hc
                rr = np.linalg.norm(e)
                q = hc + e / rr * (skull_r(e / rr) + .010 + .006 * (k / 6)) if k < 6 else tie + jit(.004)
                pts.append(q)
            L.add(pts, rng.uniform(.010, .014), .005)
        if nm == "hair_ponytail":
            for _ in range(26):
                j_ = jit(.011)
                pts = [tie + j_ * .4 + np.array([0, -.03 * 0, -.01]) * k for k in (0,)]
                for k in range(1, 9):
                    t = k / 8
                    pts.append(tie + np.array([0, .018 * np.sin(np.pi * min(1, t * 2.2)) - .27 * t ** 1.5, -.055 * np.sin(np.pi * .55 * min(1, t * 1.8)) - .008]) + j_ * (1 + 1.2 * np.sin(np.pi * t)))
                L.add(pts, .013, .007, hw)
        else:
            for k0 in range(16):
                a0 = k0 * 2.4
                r0 = .024
                pts = [tie + np.array([np.cos(a0 + t) * r0 * np.sin(.4 + t * .9), .012 + .036 * (k0 % 4) / 4 + .006 * np.sin(t * 2), np.sin(a0 + t) * r0 * np.sin(.4 + t * .9) - .006]) for t in np.linspace(0, 2.4, 6)]
                L.add(pts, .012, .008)
        L.out(nm)
    # faixa na testa
    bc = np.array([0, chinY + hh * .76, hc[2]])
    ring("headband", bc, radius(bc[1], .012, bc), lambda t, q: (.0045 + .003 * np.cos(q), .015 * np.sin(q)), nseg=48, nr=6, wfun=lambda p, q: wv(Head=1), tilt=.012)

    g.save(OUT + "/%s.glb" % sex)
    meta = {"height": topY, "eye": [ec.tolist(), er], "bones": {b[0]: pos[i].round(5).tolist() for i, b in enumerate(BONES)}}
    for s in "LR":
        gc, ga = grips[s]
        meta["grip" + s] = {"pos": conv(gc).round(5).tolist(), "axis": ga.round(5).tolist()}
    return meta


meta = {s: build(s) for s in ("male", "female")}
json.dump(meta, open(OUT + "/characters.json", "w"), indent=1)
