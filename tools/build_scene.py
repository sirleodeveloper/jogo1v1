#!/usr/bin/env python3
"""Pinta os cenarios do jogo com o Blender (Cycles, so CPU) e grava camadas prontas.

Uso: python tools/build_scene.py <cenario|todos> <saida> [escala 0..1] [amostras] [camadas,separadas]
Precisa de: pip install bpy numpy scipy pillow   (bpy e' o Blender como modulo do Python)

Coordenadas do jogo: X direita, Y cima, Z para a camera. No Blender: (X, -Z, Y).
Todas as camadas saem da MESMA camera de referencia; no jogo o shader "layer" projeta a imagem
de volta no mundo, entao o plano de cada camada so decide a profundidade (paralaxe).
"""
import sys, os, math, tempfile
import numpy as np
import bpy
from PIL import Image
from scipy import ndimage as ndi

CAM = (0.0, 1.60, 8.6)      # posicao da camera de referencia (jogo)
TX, TY0, TY1 = 1.12, -0.38, 0.32  # tangentes: metade da largura, baixo, cima
W0 = 3072
H0 = int(W0 * (TY1 - TY0) / (2 * TX))

rng = np.random.default_rng(7)


def lin(h):
    c = np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
    return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)


def srgb(a):
    a = np.clip(a, 0, 1)
    return np.where(a <= .0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - .055)


# ------------------------------------------------------------------ malhas
class M:
    """junta fitas e solidos numa malha so"""
    def __init__(s):
        s.v, s.f, s.m, s.n = [], [], [], 0

    def add(s, v, f, mat=0):
        v = np.asarray(v, float)
        s.v.append(v)
        f = np.asarray(f, int)
        if f.shape[1] == 3:
            f = np.c_[f, -np.ones(len(f), int) - s.n]
        s.f.append(f + s.n)
        s.m.append(np.full(len(f), mat))
        s.n += len(v)

    def strips(s, P, W, side, mat=0):
        """P (n,k,3) linhas; W (n,k) meia largura; side (n,3) ou (n,k,3)"""
        n, k, _ = P.shape
        side = np.broadcast_to(side[:, None] if side.ndim == 2 else side, P.shape)
        v = np.stack([P - side * W[..., None], P + side * W[..., None]], 2).reshape(-1, 3)
        b = (np.arange(n)[:, None] * k * 2 + np.arange(k - 1)[None] * 2).ravel()
        s.add(v, np.stack([b, b + 1, b + 3, b + 2], 1), mat)

    def box(s, c, d, mat=0, rot=0., tilt=0., jag=0.):
        x, y, z = np.array(d) / 2
        v = np.array([[i * x, j * y, k * z] for i in (-1, 1) for j in (-1, 1) for k in (-1, 1)], float)
        if jag:
            v += rng.normal(0, jag, v.shape)
        ct, st = math.cos(tilt), math.sin(tilt)
        v = v @ np.array([[ct, 0, -st], [0, 1, 0], [st, 0, ct]])
        cr, sr = math.cos(rot), math.sin(rot)
        v = v @ np.array([[cr, sr, 0], [-sr, cr, 0], [0, 0, 1]])
        s.add(v + np.array(c), [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]], mat)

    def lathe(s, c, prof, seg=14, mat=0, flute=0.):
        prof = np.array(prof, float)
        t = np.linspace(0, 2 * np.pi, seg, False)
        r = prof[:, 0][:, None] * (1 - flute * (np.arange(seg) % 2)[None])
        v = np.stack([r * np.cos(t), r * np.sin(t), np.repeat(prof[:, 1][:, None], seg, 1)], 2).reshape(-1, 3) + np.array(c)
        f = [[i * seg + j, i * seg + (j + 1) % seg, (i + 1) * seg + (j + 1) % seg, (i + 1) * seg + j] for i in range(len(prof) - 1) for j in range(seg)]
        s.add(v, f, mat)

    def tube(s, path, rad, seg=6, mat=0):
        path = np.array(path, float)
        t = np.gradient(path, axis=0)
        t /= np.linalg.norm(t, axis=1)[:, None] + 1e-9
        u = np.cross(t, [0.3, .9, .1]); u /= np.linalg.norm(u, axis=1)[:, None] + 1e-9
        w = np.cross(t, u)
        a = np.linspace(0, 2 * np.pi, seg, False)
        v = (path[:, None] + (u[:, None] * np.cos(a)[None, :, None] + w[:, None] * np.sin(a)[None, :, None]) * np.array(rad)[:, None, None]).reshape(-1, 3)
        k = len(path)
        f = [[i * seg + j, i * seg + (j + 1) % seg, (i + 1) * seg + (j + 1) % seg, (i + 1) * seg + j] for i in range(k - 1) for j in range(seg)]
        s.add(v, f, mat)

    def mesh(s, name, mats, smooth=False):
        me = bpy.data.meshes.new(name)
        v = np.concatenate(s.v); f = np.concatenate(s.f)
        me.from_pydata(v.tolist(), [], [[int(i) for i in q if i >= 0] for q in f])
        for m in mats:
            me.materials.append(m)
        me.polygons.foreach_set("material_index", np.concatenate(s.m).astype(np.int32))
        if smooth:
            me.polygons.foreach_set("use_smooth", np.ones(len(f), bool))
        me.update()
        return me


def mat(name, a, b=None, trans=0.0, rough=1.0, noise=0.0, scale=3.0, emit=0.0, vary=0.25, bump=0.0, z=None, up=None):
    """a..b: cor aleatoria por objeto; z=(cor, altura): escurece perto do chao"""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    t = m.node_tree; N = t.nodes; L = t.links
    N.clear()
    out = N.new("ShaderNodeOutputMaterial")
    mix = N.new("ShaderNodeMix"); mix.data_type = "RGBA"
    mix.inputs[6].default_value = (*lin(a), 1); mix.inputs[7].default_value = (*lin(b or a), 1)
    oi = N.new("ShaderNodeObjectInfo")
    L.new(oi.outputs["Random"], mix.inputs[0])
    col = mix.outputs[2]
    if noise:
        tx = N.new("ShaderNodeTexCoord"); no = N.new("ShaderNodeTexNoise")
        no.inputs["Scale"].default_value = scale; no.inputs["Detail"].default_value = 8; no.inputs["Roughness"].default_value = .65
        L.new(tx.outputs["Object"], no.inputs["Vector"])
        mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = .3; mr.inputs[2].default_value = .7
        mr.inputs[3].default_value = 1 - noise; mr.inputs[4].default_value = 1 + noise
        L.new(no.outputs[0], mr.inputs[0])
        mu = N.new("ShaderNodeVectorMath"); mu.operation = "SCALE"
        L.new(col, mu.inputs[0]); L.new(mr.outputs[0], mu.inputs["Scale"]); col = mu.outputs[0]
    if z:
        g = N.new("ShaderNodeNewGeometry"); sx = N.new("ShaderNodeSeparateXYZ"); L.new(g.outputs["Position"], sx.inputs[0])
        mr = N.new("ShaderNodeMapRange"); mr.inputs[2].default_value = z[1]; L.new(sx.outputs[2], mr.inputs[0])
        m2 = N.new("ShaderNodeMix"); m2.data_type = "RGBA"; m2.inputs[6].default_value = (*lin(z[0]), 1)
        L.new(mr.outputs[0], m2.inputs[0]); L.new(col, m2.inputs[7]); col = m2.outputs[2]
    if up:  # neve ou musgo: (cor, inclinacao minima, altura minima) so no que olha para cima
        g = N.new("ShaderNodeNewGeometry"); sx = N.new("ShaderNodeSeparateXYZ"); L.new(g.outputs["Normal"], sx.inputs[0])
        sp = N.new("ShaderNodeSeparateXYZ"); L.new(g.outputs["Position"], sp.inputs[0])
        a1 = N.new("ShaderNodeMapRange"); a1.inputs[1].default_value = up[1] - .10; a1.inputs[2].default_value = up[1] + .10; L.new(sx.outputs[2], a1.inputs[0])
        a2 = N.new("ShaderNodeMapRange"); a2.inputs[1].default_value = up[2]; a2.inputs[2].default_value = up[2] + max(.05, abs(up[2]) * .5); L.new(sp.outputs[2], a2.inputs[0])
        mu = N.new("ShaderNodeMath"); mu.operation = "MULTIPLY"; L.new(a1.outputs[0], mu.inputs[0]); L.new(a2.outputs[0], mu.inputs[1])
        m3 = N.new("ShaderNodeMix"); m3.data_type = "RGBA"; L.new(mu.outputs[0], m3.inputs[0]); L.new(col, m3.inputs[6]); m3.inputs[7].default_value = (*lin(up[0]), 1); col = m3.outputs[2]
    d = N.new("ShaderNodeBsdfDiffuse"); L.new(col, d.inputs[0])
    if bump:
        bp = N.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = bump; bp.inputs["Distance"].default_value = .05
        L.new(no.outputs[0], bp.inputs["Height"]); L.new(bp.outputs[0], d.inputs["Normal"])
    sh = d.outputs[0]
    if trans:
        tr = N.new("ShaderNodeBsdfTranslucent"); L.new(col, tr.inputs[0])
        ms = N.new("ShaderNodeMixShader"); ms.inputs[0].default_value = trans
        L.new(sh, ms.inputs[1]); L.new(tr.outputs[0], ms.inputs[2]); sh = ms.outputs[0]
    if rough < 1:
        gl = N.new("ShaderNodeBsdfGlossy"); gl.inputs["Roughness"].default_value = rough; gl.inputs[0].default_value = (.6, .6, .6, 1)
        ms = N.new("ShaderNodeMixShader"); ms.inputs[0].default_value = .10
        L.new(sh, ms.inputs[1]); L.new(gl.outputs[0], ms.inputs[2]); sh = ms.outputs[0]
    if emit:
        em = N.new("ShaderNodeEmission"); L.new(col, em.inputs[0]); em.inputs[1].default_value = emit; sh = em.outputs[0]
    L.new(sh, out.inputs[0])
    return m


def G(x, y, z):
    """jogo -> blender"""
    return (x, -z, y)


# ------------------------------------------------------------------ plantas
def grass(n, h, spread, bend, width, mats, wind=(.5, 0.), k=6, seed=0):
    r = np.random.default_rng(seed)
    t = np.linspace(0, 1, k)[None]
    a = r.uniform(0, 2 * np.pi, n); rad = spread * np.sqrt(r.uniform(0, 1, n))
    base = np.stack([rad * np.cos(a), rad * np.sin(a), np.zeros(n)], 1)
    hh = h * r.uniform(.55, 1.1, n)
    d = np.stack([np.cos(a), np.sin(a)], 1) * r.uniform(.2, 1, n)[:, None] * .5 + np.array(wind)
    b = bend * r.uniform(.5, 1.3, n)
    P = np.zeros((n, k, 3))
    P[..., :2] = base[:, None, :2] + d[:, None] * (b[:, None] * hh[:, None] * t ** 2)[..., None]
    P[..., 2] = hh[:, None] * (t - .32 * np.minimum(b, 1.4)[:, None] * t ** 2.4)
    W = width * r.uniform(.6, 1.2, n)[:, None] * np.clip(1 - t ** 1.8, .04, 1)
    s = np.stack([np.cos(a * 3.1), np.sin(a * 3.1), np.zeros(n)], 1)
    m = M(); m.strips(P, W, s)
    return m.mesh("capim", mats)


def lily(seed, mats, h=.62):
    """lirio-aranha: haste, petalas viradas para tras e filetes longos"""
    r = np.random.default_rng(seed); m = M()
    lean = r.normal(0, .06, 2)
    t = np.linspace(0, 1, 6)
    hh = h * r.uniform(.8, 1.12)
    st = np.stack([lean[0] * t ** 2, lean[1] * t ** 2, hh * t], 1)
    m.tube(st, [.005] * 6, 4, 0)
    c = st[-1]
    q = np.linspace(0, 1, 7)
    for i in range(7):
        a = 2 * np.pi * i / 7 + r.uniform(-.2, .2)
        o = np.array([math.cos(a), math.sin(a), .25])
        fc = c + o * .028
        n = 6
        b = r.uniform(0, 2 * np.pi, n)
        u = np.array([-math.sin(a), math.cos(a), 0]); w = np.cross(o, u); w /= np.linalg.norm(w)
        d = o[None] * .55 + (u[None] * np.cos(b)[:, None] + w[None] * np.sin(b)[:, None]) * .75
        L = r.uniform(.080, .120, n)
        P = fc + d[:, None] * (L[:, None] * np.sin(q * 2.2)[None])[..., None] - o[None, None] * (L[:, None] * 1.1 * q[None] ** 3)[..., None]
        P[..., 2] += (L[:, None] * .5 * q[None] ** 2)
        side = np.cross(d, o); side /= np.linalg.norm(side, axis=1)[:, None] + 1e-9
        m.strips(P, 0.0090 * np.clip(np.sin(np.pi * (q * .85 + .12)), .1, 1)[None].repeat(n, 0), side, 1)
        # filetes
        n = 5
        b = r.uniform(-1.0, 1.0, n)
        d = o[None] * 1.0 + u[None] * b[:, None] * .7
        L = r.uniform(.13, .19, n)
        P = fc + d[:, None] * (L[:, None] * q[None])[..., None]
        P[..., 2] += L[:, None] * 1.0 * q[None] ** 2.2
        m.strips(P, np.full((n, 7), .0022), np.broadcast_to(u, (n, 3)), 1)
    return m.mesh("lirio", mats)


def pampas(seed, mats, h=1.0, wind=.45):
    r = np.random.default_rng(seed); m = M()
    n = 7
    t = np.linspace(0, 1, 9)
    for i in range(n):
        a = r.uniform(0, 2 * np.pi); hh = h * r.uniform(.7, 1.15); wd = wind * r.uniform(.7, 1.4)
        st = np.stack([.10 * math.cos(a) + wd * hh * t ** 2.3, .10 * math.sin(a) + .10 * math.sin(a) * t, hh * (t - .14 * t ** 3)], 1)
        m.strips(st[None], np.full((1, 9), .0028), np.array([[0, 1., 0]]), 0)
        # pluma: fios que caem para o lado do vento
        kk = 90
        u = r.uniform(.58, 1.0, kk)
        P0 = np.stack([np.interp(u, t, st[:, j]) for j in range(3)], 1)
        q = np.linspace(0, 1, 5)
        L = .17 * r.uniform(.6, 1.2, kk) * (1.25 - .5 * u)
        sp = r.normal(0, .26, kk); up = r.uniform(.25, .7, kk)
        P = P0[:, None] + np.stack([L[:, None] * q * .85, L[:, None] * q * sp[:, None], L[:, None] * (up[:, None] * q - .85 * q ** 2.2)], 2)
        m.strips(P, .0030 * np.clip(1 - q ** 2, .15, 1)[None].repeat(kk, 0), np.stack([np.zeros(kk), sp, np.ones(kk)], 1), 1)
    k = 26
    a = r.uniform(0, 2 * np.pi, k); q = np.linspace(0, 1, 6)
    L = h * r.uniform(.4, .75, k)
    P = np.stack([(.09 * np.cos(a))[:, None] + (wind * .8 + .3 * np.cos(a))[:, None] * L[:, None] * q ** 2, (.09 * np.sin(a))[:, None] + .25 * np.sin(a)[:, None] * L[:, None] * q ** 2, L[:, None] * (q - .3 * q ** 2.5)], 2)
    m.strips(P, .004 * np.clip(1 - q ** 1.5, .05, 1)[None].repeat(k, 0), np.stack([np.sin(a), np.cos(a), 0 * a], 1), 0)
    return m.mesh("pluma", mats)


def tree(seed, mats, h=6., leaves=0, spread=.62, leaf=.16, droop=0., flat=0., thick=.034):
    r = np.random.default_rng(seed); m = M(); tips = []

    def go(p, d, L, rad, lv):
        k = 6; path = [p]; dd = d.copy()
        for i in range(k):
            dd = dd + r.normal(0, .17, 3) + np.array([0, 0, .05 - droop * lv * .03])
            dd /= np.linalg.norm(dd)
            path.append(path[-1] + dd * L / k)
        m.tube(path, np.linspace(rad, rad * .62, k + 1), 7 if lv < 2 else 4, 0)
        if lv >= 2:
            tips.extend(path[2:])
        if lv < 5:
            for i in range(3 if lv in (0, 1, 2) else 2):
                a = r.uniform(0, 2 * np.pi); u = np.array([math.cos(a), math.sin(a), r.uniform(-.1, .5) * (1 - flat)])
                nd = dd * (1 - spread) + u * spread
                j = -1 if i == 0 else r.integers(3, k + 1)
                go(path[j], nd / np.linalg.norm(nd), L * r.uniform(.60, .80), rad * (.62 if i == 0 else .48), lv + 1)
    go(np.zeros(3), np.array([r.normal(0, .1), 0, 1.]), h * .34, h * thick, 0)
    if leaves:
        tp = np.array(tips)
        c = tp[r.integers(0, len(tp), leaves)] + r.normal(0, leaf * 1.6, (leaves, 3))
        a = r.uniform(0, 2 * np.pi, leaves); b = r.uniform(-.7, .7, leaves)
        u = np.stack([np.cos(a), np.sin(a), b], 1); u /= np.linalg.norm(u, axis=1)[:, None]
        w = np.cross(u, r.normal(0, 1, (leaves, 3))); w /= np.linalg.norm(w, axis=1)[:, None]
        s = leaf * r.uniform(.35, .8, leaves)
        q = np.array([0, .5, 1.])
        P = c[:, None] + u[:, None] * (s[:, None] * q)[..., None]
        m.strips(P, s[:, None] * np.array([.05, .30, .04])[None], w, 1)
    return m.mesh("arvore", mats)


def sakura(seed, mats, h=6., flowers=26000, leaf=.13, thick=.05, wide=1.45, clear=0.):
    """cerejeira: tronco torto que se abre cedo e copa larga em nuvens de flor"""
    r = np.random.default_rng(seed); m = M(); tips = []

    def go(p, d, L, rad, lv):
        k = 7; path = [p]; dd = d.copy()
        for i in range(k):
            dd = dd + r.normal(0, .20, 3) + np.array([0, 0, .07 if lv < 2 else -.02])
            dd /= np.linalg.norm(dd)
            path.append(path[-1] + dd * L / k)
        m.tube(path, np.linspace(rad, rad * .60, k + 1), 9 if lv < 2 else 4, 0)
        if lv >= 2:
            tips.extend(path[1:])
        if lv < 5:
            for i in range(3 if lv < 3 else 2):
                a = r.uniform(0, 2 * np.pi); u = np.array([math.cos(a) * wide, math.sin(a) * wide, r.uniform(.0, .55)])
                nd = dd * .42 + u * .58
                go(path[-1 if i == 0 else r.integers(3, k + 1)], nd / np.linalg.norm(nd), L * r.uniform(.62, .84), rad * (.66 if i == 0 else .50), lv + 1)
    go(np.zeros(3), np.array([r.normal(0, .22), r.normal(0, .1), 1.]), h * .30, h * thick, 0)
    tp = np.array(tips)
    tp = tp[tp[:, 2] > h * clear]
    c = tp[r.integers(0, len(tp), flowers)] + r.normal(0, h * .035, (flowers, 3))
    u = r.normal(0, 1, (flowers, 3)); u /= np.linalg.norm(u, axis=1)[:, None]
    w = np.cross(u, r.normal(0, 1, (flowers, 3))); w /= np.linalg.norm(w, axis=1)[:, None]
    q = leaf * r.uniform(.5, 1., flowers); t = np.array([0, .5, 1.])
    half = flowers * 2 // 3
    for a, b, i in ((0, half, 1), (half, flowers, 2)):
        m.strips(c[a:b, None] + u[a:b, None] * (q[a:b, None] * t)[..., None], q[a:b, None] * np.array([.12, .42, .12])[None], w[a:b], i)
    return m.mesh("cerejeira", mats)


def branch(seed, mats, L=4., flowers=5000, leaf=.10):
    """galho florido que entra no quadro"""
    r = np.random.default_rng(seed); m = M(); pts = []

    def go(p, d, l, rad, lv):
        path = [p]; dd = d.copy()
        for i in range(8):
            dd = dd + r.normal(0, .14, 3) + np.array([0, 0, -.05]); dd /= np.linalg.norm(dd); path.append(path[-1] + dd * l / 8)
        m.tube(path, np.linspace(rad, rad * .4, 9), 5, 0); pts.extend(path[2:] if lv else path[4:])
        if lv < 3:
            for i in range(4 if lv == 0 else 3):
                a = r.normal(0, 1, 3); a[2] -= .35; nd = dd * .8 + a * .6
                go(path[r.integers(2, 9)], nd / np.linalg.norm(nd), l * r.uniform(.35, .6), rad * .5, lv + 1)
    go(np.zeros(3), np.array([1., 0, -.12]), L, L * .012, 0)
    tp = np.array(pts); c = tp[r.integers(0, len(tp), flowers)] + r.normal(0, .07, (flowers, 3))
    u = r.normal(0, 1, (flowers, 3)); u /= np.linalg.norm(u, axis=1)[:, None]; w = np.cross(u, r.normal(0, 1, (flowers, 3))); w /= np.linalg.norm(w, axis=1)[:, None]
    q = leaf * r.uniform(.5, 1., flowers); t = np.array([0, .5, 1.])
    m.strips(c[:, None] + u[:, None] * (q[:, None] * t)[..., None], q[:, None] * np.array([.12, .42, .12])[None], w, 1)
    return m.mesh("galho", mats)


def rough(X, Z, size, seed, oct=7, ridge=True, warp=.35):
    """relevo 0..1: cristas de montanha (ridge) ou colinas lisas"""
    r = np.random.default_rng(seed); out = np.zeros(X.shape); amp = 1.; tot = 0.; w = 1.
    g = r.normal(0, 1, (oct + 2, 256, 256)); g = np.clip(g / 2.2, -1, 1)
    f = lambda k, x, z: ndi.map_coordinates(g[k], [z, x], order=1 if k > 3 else 3, mode="grid-wrap")
    X = X / size; Z = Z / size
    dx, dz = f(-1, X * .7 + 9, Z * .7), f(-2, X * .7, Z * .7 + 5); X = X + dx * warp; Z = Z + dz * warp
    for i in range(oct):
        n = f(i, X * 2 ** i + i * 17.3, Z * 2 ** i + i * 9.1)
        n = (1 - np.minimum(np.abs(n), 1)) ** 2.2 if ridge else n * .5 + .5
        out += n * amp * w; tot += amp
        w = np.clip(n * 1.6, 0, 1) if ridge else 1.
        amp *= .5
    return out / tot


def puffs(X, Z, sizes, seed):
    """mar de nuvens: calotas redondas de varios tamanhos, umas sobre as outras"""
    from scipy.spatial import cKDTree
    r = np.random.default_rng(seed); out = np.zeros(X.shape); q = np.c_[X.ravel(), Z.ravel()]
    x0, x1, z0, z1 = X.min(), X.max(), Z.min(), Z.max()
    for s in sizes:
        n = int((x1 - x0) * (z1 - z0) / (s * s) * 1.5)
        p = np.c_[r.uniform(x0, x1, n), r.uniform(z0, z1, n)]; k = r.uniform(.6, 1.1, n)
        d, i = cKDTree(p).query(q, k=3)
        cap = np.sqrt(np.clip(1 - (d / (s * k[i])) ** 2, 0, 1)) * s * k[i]
        out += cap.max(1).reshape(X.shape) * .55
    return out


def pine(seed, mats, h=7.):
    r = np.random.default_rng(seed); m = M()
    m.tube([[0, 0, 0], [.05, 0, h * .5], [0, 0, h]], [h * .022, h * .015, .01], 6, 0)
    n = 2600
    u = r.uniform(.14, 1, n) ** .8; a = r.uniform(0, 2 * np.pi, n)
    lay = np.round(u * 13) / 13 + r.normal(0, .010, n)
    R = h * .23 * (1 - lay) ** .8 * r.uniform(.25, 1, n) * (1 + .3 * np.sin(a * 3 + lay * 40))
    c = np.stack([R * np.cos(a), R * np.sin(a), lay * h - R * .32], 1)
    d = np.stack([np.cos(a), np.sin(a), -.45 + 0 * a], 1) + r.normal(0, .25, (n, 3))
    q = np.array([0, .5, 1.]); s = h * .045 * r.uniform(.6, 1.2, n)
    m.strips(c[:, None] + d[:, None] * (s[:, None] * q)[..., None], s[:, None] * np.array([.10, .28, .02])[None], np.stack([-np.sin(a), np.cos(a), r.normal(0, .5, n)], 1), 1)
    return m.mesh("pinheiro", mats)


def torii(mats, w=4.4, h=5.0):
    m = M(); r = w * .042
    for s in (-1, 1):
        x = s * w * .5
        m.lathe((0, 0, 0), [[r * 1.5, -.8], [r * 1.5, .25], [r * 1.05, .3], [r, h * .86]], 14, 0)
        m.v[-1] += np.array([x, 0, 0]); k = m.v[-1]; k[:, 0] -= s * np.clip(k[:, 2], 0, 9) * .035
    m.box((0, 0, h * .66), (w * 1.20, r * 1.3, r * 2.0), 0)
    m.box((0, 0, h * .77), (r * 1.6, r * 1.2, h * .16), 0)
    n = 13; x = np.linspace(-1, 1, n)
    for z0, hh, ww, dd in ((h * .86, .20, .70, 1.9), (h * .895, .26, .78, 2.6)):
        for i in range(n - 1):
            a, b = x[i], x[i + 1]
            za, zb = z0 + .30 * abs(a) ** 2.6, z0 + .30 * abs(b) ** 2.6
            v = [[xx * w * ww, yy * r * dd, zz + kk * hh] for xx, zz in ((a, za), (b, zb)) for yy in (-1, 1) for kk in (0, 1)]
            m.add(v, [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]], 0)
    return m.mesh("torii", mats)


def pagoda(mats, w=5., floors=2, h=2.3):
    """telhado com beiral levantado nos cantos"""
    m = M(); z = .5
    m.box((0, 0, .25), (w * 1.15, w * .95, .5), 1)
    for f in range(floors):
        k = 1 - .22 * f; ww = w * k
        m.box((0, 0, z + h * .4 * k), (ww * .74, ww * .58, h * .8 * k), 1)
        for i in np.linspace(-.5, .5, 7):
            for s in (-1, 1):
                m.box((i * ww * .92, s * ww * .40, z + h * .4 * k), (.13, .13, h * .82 * k), 0)
        z += h * .8 * k
        n = 15; g = np.linspace(-1, 1, n); rows = 7
        for sx, sy, L, D in ((1, 0, .47, .62), (-1, 0, .47, .62), (0, 1, .62, .47), (0, -1, .62, .47)):
            V = []
            for j in range(rows):
                q = j / (rows - 1)  # 0 cume, 1 beiral
                e = .20 + .80 * q
                for t in g:
                    zz = z + ww * .34 * (1 - q) ** 1.6 + ww * .10 * q ** 3 * abs(t) ** 3 - ww * .02
                    if sx: V.append([sx * D * ww * e, t * L * ww * e, zz])
                    else: V.append([t * L * ww * e * 1.0, sy * D * ww * e * .78, zz])
            V = np.array(V)
            if sx: V[:, 1] *= .78 * .62 / .47
            else: V[:, 0] *= .62 / .62
            F = [[j * n + i, j * n + i + 1, (j + 1) * n + i + 1, (j + 1) * n + i] for j in range(rows - 1) for i in range(n - 1)]
            m.add(V, F, 2)
        z += ww * .16
    m.box((0, 0, z + w * .1), (w * .40, .22, .34), 2)
    return m.mesh("pagode", mats)


def stone_slab(kind, seed, mats):
    r = np.random.default_rng(seed); m = M()
    if kind == "cruz":
        h = r.uniform(1.0, 1.7)
        m.box((0, 0, h / 2), (.17, .13, h), 0, jag=.008); m.box((0, 0, h * .70), (.72, .125, .16), 0, jag=.008)
    elif kind == "lapide":
        w, h = r.uniform(.5, .75), r.uniform(.8, 1.3); n = 13
        a = np.linspace(0, np.pi, n)
        pts = [[-w / 2, 0], [-w / 2, h * .7]] + [[-w / 2 * math.cos(t), h * .7 + w * .5 * math.sin(t)] for t in a] + [[w / 2, h * .7], [w / 2, 0]]
        pts = np.array(pts); k = len(pts)
        for y in (-.09, .09):
            v = np.c_[pts[:, 0], np.full(k, y), pts[:, 1]]; v = np.r_[v, [[0, y, h * .4]]]
            m.add(v, [[i, (i + 1) % k, k] for i in range(k)], 0)
        v = np.r_[np.c_[pts[:, 0], np.full(k, -.09), pts[:, 1]], np.c_[pts[:, 0], np.full(k, .09), pts[:, 1]]]
        m.add(v, [[i, (i + 1) % k, k + (i + 1) % k, k + i] for i in range(k)], 0)
        m.box((0, 0, .08), (w * 1.35, .5, .18), 0, jag=.01)
    elif kind == "obelisco":
        m.box((0, 0, .2), (1.5, 1.2, .4), 0, jag=.02); m.box((0, 0, .62), (1.15, .92, .45), 0, jag=.015)
        m.box((0, 0, 1.75), (.78, .60, 1.9), 0, jag=.01); m.box((0, 0, 2.75), (1.0, .78, .18), 0, jag=.01); m.box((0, 0, 2.95), (.7, .55, .3), 0, jag=.02)
    elif kind == "pedra":
        n = 90; d = r.normal(0, 1, (n, 3)); d /= np.linalg.norm(d, axis=1)[:, None]
        from scipy.spatial import ConvexHull
        v = d * r.uniform(.75, 1, n)[:, None] * np.array([.55, .42, .34]); hu = ConvexHull(v)
        m.add(v, hu.simplices, 0)
    elif kind == "lanterna":
        m.lathe((0, 0, 0), [[.36, 0], [.36, .15], [.15, .22], [.12, .95], [.30, 1.05], [.32, 1.15], [.0, 1.15]], 6, 0)
        m.lathe((0, 0, 0), [[.20, 1.15], [.20, 1.48], [0, 1.48]], 6, 0)
        m.lathe((0, 0, 0), [[.50, 1.45], [.46, 1.55], [.14, 1.75], [.09, 1.95], [0, 2.0]], 6, 0)
    return m.mesh(kind, mats)


def column(seed, mats, h, broken):
    r = np.random.default_rng(seed); m = M()
    m.box((0, 0, .16), (1.15, 1.15, .32), 0, jag=.012)
    m.lathe((0, 0, .32), [[.52, 0], [.54, .10], [.45, .18]] + [[.42 - .05 * t, .18 + t * (h - .5)] for t in np.linspace(0, 1, 7)], 22, 0, .055)
    if broken:
        v = m.v[-1]; top = v[:, 2] > h - .4; v[top, 2] += r.uniform(-.5, .25, top.sum())
    else:
        m.lathe((0, 0, h), [[.40, -.05], [.52, .15], [.62, .25], [.62, .32]], 22, 0); m.box((0, 0, h + .42), (1.35, 1.35, .22), 0, jag=.01)
    return m.mesh("coluna", mats)


def arch_wall(seed, mats, w, h, aw, ah, d=.9, ruin=.5):
    """parede de blocos com vao em arco e topo quebrado"""
    r = np.random.default_rng(seed); m = M(); bh = .36; y = 0; row = 0
    while y < h:
        x = -w / 2 - (row % 2) * .35
        while x < w / 2:
            bw = r.uniform(.55, .85); cx, cy = x + bw / 2, y + bh / 2
            top = h - ruin * h * (.5 + .5 * math.sin(cx * 1.3 + seed)) * abs(cx / (w / 2)) ** 1.5 - r.uniform(0, .4)
            ins = abs(cx) < aw / 2 and cy < ah - aw / 2 or math.hypot(cx, cy - (ah - aw / 2)) < aw / 2
            if not ins and cy < top:
                m.box((cx, r.normal(0, .025), cy), (bw * .975, d * r.uniform(.95, 1.05), bh * .96), 0, jag=.014)
            x += bw
        y += bh; row += 1
    n = 15
    for i in range(n):
        a = np.pi * (i + .5) / n
        rr = aw / 2 + .17
        m.box((rr * math.cos(a), 0, ah - aw / 2 + rr * math.sin(a)), (.40, d * 1.12, .36 * aw / 3 + .10), 0, tilt=-a, jag=.012)
    return m.mesh("arco", mats)


# ------------------------------------------------------------------ cena
class Scene:
    def __init__(s):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        s.sc = bpy.context.scene
        s.cols = {}
        s.h = lambda x, z: 0.0  # relevo atras da area de luta

    def layer(s, n):
        if n not in s.cols:
            c = bpy.data.collections.new(n); s.sc.collection.children.link(c); s.cols[n] = c
        return s.cols[n]

    def put(s, layer, me, x, y, z, k=1., rot=0., kz=None, tilt=0.):
        o = bpy.data.objects.new(me.name, me)
        o.location = G(x, y, z); o.rotation_euler = (0, tilt, rot); o.scale = (k, k, kz or k)
        s.layer(layer).objects.link(o)
        return o

    def scatter(s, layer, meshes, n, z0, z1, k=(.8, 1.2), dens=None, x=None, rot=True, y=0.):
        """espalha com densidade maior onde a camera ve; dens(x,z) 0..1"""
        c = 0; tries = 0
        while c < n and tries < n * 12:
            tries += 1
            z = rng.uniform(z0, z1)
            lim = x or (CAM[2] - z) * TX * 1.06 + .6
            xx = rng.uniform(-lim, lim)
            if dens and rng.uniform() > dens(xx, z):
                continue
            s.put(layer, meshes[rng.integers(len(meshes))], xx, y + s.h(xx, z), z, rng.uniform(*k), rng.uniform(0, 6.28) if rot else rng.uniform(-.35, .35))
            c += 1

    def plane(s, layer, m, z0, z1, x=60, y=0., disp=0., res=1.0):
        nx, nz = int(2 * x / res), max(2, int(abs(z1 - z0) / res))
        X, Z = np.meshgrid(np.linspace(-x, x, nx), np.linspace(z0, z1, nz))
        Y = np.full(X.shape, y)
        if disp:
            Y += disp * (ndi.gaussian_filter(rng.normal(0, 1, X.shape), 2) * 4)
        if layer in ('meio', 'campo'):
            Y = Y + np.vectorize(s.h)(X, Z)
        v = np.stack([X, -Z, Y], 2).reshape(-1, 3)
        f = [[j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i] for j in range(nz - 1) for i in range(nx - 1)]
        q = M(); q.add(v, f)
        o = bpy.data.objects.new("chao", q.mesh("chao", [m], True)); s.layer(layer).objects.link(o)
        return o

    def field(s, layer, m, x0, x1, z0, z1, nx, nz, h, smooth=True):
        """relevo grande: h(X, Z) devolve a altura de cada ponto"""
        X, Z = np.meshgrid(np.linspace(x0, x1, nx), np.linspace(z0, z1, nz)); Y = h(X, Z)
        i = np.arange((nz - 1) * nx).reshape(nz - 1, nx)[:, :-1].ravel()
        me = bpy.data.meshes.new("relevo"); f = np.stack([i, i + 1, i + nx + 1, i + nx], 1).astype(np.int32)
        me.vertices.add(X.size); me.vertices.foreach_set("co", np.stack([X, -Z, Y], 2).astype(np.float32).ravel())
        me.loops.add(f.size); me.loops.foreach_set("vertex_index", f.ravel()); me.polygons.add(len(f))
        me.polygons.foreach_set("loop_start", np.arange(0, f.size, 4, dtype=np.int32)); me.polygons.foreach_set("use_smooth", np.full(len(f), smooth))
        me.materials.append(m); me.update(calc_edges=True); me.validate()
        o = bpy.data.objects.new("relevo", me); s.layer(layer).objects.link(o); return o

    def sun(s, d, col, e, soft=.05):
        import mathutils
        l = bpy.data.lights.new("sol", "SUN"); l.color = lin(col); l.energy = e; l.angle = soft
        o = bpy.data.objects.new("sol", l); o.rotation_mode = "QUATERNION"
        o.rotation_quaternion = mathutils.Vector(G(*d)).to_track_quat("-Z", "Y"); s.sc.collection.objects.link(o)

    def lamp(s, p, col, e, r=.3):
        l = bpy.data.lights.new("fogo", "POINT"); l.color = lin(col); l.energy = e; l.shadow_soft_size = r
        o = bpy.data.objects.new("fogo", l); o.location = G(*p); s.sc.collection.objects.link(o)

    def world(s, top, low, e):
        w = bpy.data.worlds.new("ceu"); s.sc.world = w; w.use_nodes = True
        t = w.node_tree; N = t.nodes; L = t.links; bg = N["Background"]
        tc = N.new("ShaderNodeTexCoord"); sx = N.new("ShaderNodeSeparateXYZ"); L.new(tc.outputs["Generated"], sx.inputs[0])
        mx = N.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.inputs[6].default_value = (*lin(low), 1); mx.inputs[7].default_value = (*lin(top), 1)
        mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = -.05; mr.inputs[2].default_value = .7
        L.new(sx.outputs[2], mr.inputs[0]); L.new(mr.outputs[0], mx.inputs[0]); L.new(mx.outputs[2], bg.inputs[0]); bg.inputs[1].default_value = e

    def render(s, layer, w, h, spp):
        """devolve cor linear, alfa e distancia ate a camera"""
        sc = s.sc
        cd = bpy.data.cameras.new("c"); co = bpy.data.objects.new("c", cd); sc.collection.objects.link(co); sc.camera = co
        co.location = G(*CAM); co.rotation_euler = (math.pi / 2, 0, 0)
        cd.sensor_fit = "HORIZONTAL"; cd.sensor_width = 36; cd.lens = 18 / TX; cd.clip_end = 900
        cd.shift_y = (TY1 + TY0) / 2 / (2 * TX)
        for n, c in s.cols.items():
            for o in c.objects:
                o.visible_camera = n == layer
                # capim da frente nao pode escurecer o resto
                on = n == layer or n in ('meio', 'campo') and layer != 'longe' and not (n == 'campo' and layer in ('chao', 'frente', 'perto'))
                o.visible_shadow = o.visible_diffuse = o.visible_transmission = on
        r = sc.render; r.engine = "CYCLES"; r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100
        r.film_transparent = True; r.threads_mode = "AUTO"
        cy = sc.cycles; cy.samples = spp; cy.use_denoising = True; cy.denoiser = "OPENIMAGEDENOISE"; cy.use_adaptive_sampling = True; cy.adaptive_threshold = .04
        cy.max_bounces = 4; cy.diffuse_bounces = 3; cy.transmission_bounces = 3; cy.caustics_reflective = cy.caustics_refractive = False
        cy.pixel_filter_type = "BLACKMAN_HARRIS"; r.use_persistent_data = True
        vl = sc.view_layers[0]; vl.use_pass_z = True
        d = tempfile.mkdtemp()
        im = r.image_settings
        if hasattr(im, "media_type"):
            im.media_type = "MULTI_LAYER_IMAGE"
        im.file_format = "OPEN_EXR_MULTILAYER"; im.color_depth = "32"; im.exr_codec = "ZIP"
        r.filepath = d + "/a.exr"
        bpy.ops.render.render(write_still=True)
        import OpenImageIO as oiio
        b = oiio.ImageInput.open(d + "/a.exr"); C, Z = None, None
        i = 0
        while b.seek_subimage(i, 0):
            sp = b.spec(); a = np.asarray(b.read_image(i, 0, 0, sp.nchannels, "float")).reshape(sp.height, sp.width, -1)
            for k, n in enumerate(sp.channelnames):
                if "Combined" in n:
                    C = np.zeros((sp.height, sp.width, 4), np.float32) if C is None else C
                    C[..., "RGBA".index(n[-1])] = a[..., k]
                elif "Depth" in n:
                    Z = a[..., k]
            i += 1
        bpy.data.objects.remove(co)
        A = C[..., 3:]
        rgb = np.where(A > 1e-4, C[..., :3] / np.maximum(A, 1e-4), 0)
        return rgb, A[..., 0], np.minimum(Z, 900)


# ------------------------------------------------------------------ pintura
def fbm(h, w, sx, sy, seed, oct=5):
    r = np.random.default_rng(seed); out = np.zeros((h, w)); amp = 1; tot = 0
    for i in range(oct):
        ny, nx = max(2, int(h / sy * 2 ** i) + 3), max(2, int(w / sx * 2 ** i) + 3)
        g = r.normal(0, 1, (ny, nx))
        out += amp * ndi.map_coordinates(g, np.meshgrid(np.linspace(1, ny - 2, h), np.linspace(1, nx - 2, w), indexing="ij"), order=3 if i < 3 else 1)
        tot += amp ** 2; amp *= .5
    return out / math.sqrt(tot)


def kuwahara(a, r, alpha=None):
    """tinta: cada ponto pega a media do quadrante mais liso"""
    if r < 1:
        return a
    k = 2 * r + 1; best = None; pad = r
    lum = a.mean(2) if alpha is None else a.mean(2) + alpha * 2
    f = lambda q, oy, ox: ndi.uniform_filter(q, (k, k) + ((1,) if q.ndim == 3 else ()), origin=((oy, ox) + ((0,) if q.ndim == 3 else ())), mode="nearest")
    m1, m2 = ndi.uniform_filter(lum, k, mode="nearest"), ndi.uniform_filter(lum * lum, k, mode="nearest")
    var = np.maximum(m2 - m1 * m1, 0); mean = ndi.uniform_filter(a, (k, k, 1), mode="nearest")
    out = np.zeros_like(a); wsum = np.zeros(a.shape[:2])
    for dy in (-r, r):
        for dx in (-r, r):
            v = ndi.shift(var, (dy, dx), order=0, mode="nearest"); m = ndi.shift(mean, (dy, dx, 0), order=0, mode="nearest")
            w = 1 / (1e-5 + v) ** 2
            out += m * w[..., None]; wsum += w
    return out / wsum[..., None]


def ray(w, h):
    X, Y = np.meshgrid(np.linspace(-TX, TX, w), np.linspace(TY1, TY0, h))
    return X, Y


def ridges(img, spec, sc):
    """serras em camadas; cada uma mais perto e mais escura. spec: base, altura, cor, cor da base, forma, arvores, semente"""
    h, w, _ = img.shape
    X, Y = ray(w, h)
    for i, (base, amp, col, low, freq, trees, sd) in enumerate(spec):
        n = fbm(1, w, w / freq, 1, sd, 6)[0]
        n = (n - n.min()) / np.ptp(n)
        top = base + amp * n ** 1.25
        if trees:
            r = np.random.default_rng(sd + 50)
            x = np.linspace(0, w, w)
            t = np.zeros(w)
            for _ in range(int(trees[0] * 2.24)):
                c = r.uniform(0, w); ww = r.uniform(.4, 1.2) * trees[1] * w; hh = r.uniform(.5, 1.3) * trees[2]
                d = np.abs(x - c) / ww
                t = np.maximum(t, hh * np.clip(1 - d, 0, 1) ** (.8 if trees[3] else .5) * (1 + .25 * np.sin(x * .9 + c)))
            top = top + t
        a = np.clip((top[None] - Y) / (2.2 / h * .5), 0, 1)
        g = np.clip((top[None] - Y) / (amp * .75 + .02), 0, 1)
        tex = fbm(h, w, w / 40, h / 10, sd + 9, 5) * .05 + fbm(h, w, w / 160, h / 60, sd + 19, 3) * .035
        c = lin(col)[None, None] * (1 - g[..., None]) + lin(low)[None, None] * g[..., None]
        c = c * (1 + tex[..., None] * (1 - g[..., None] * .7))
        img[:] = img * (1 - a[..., None]) + c * a[..., None]
    return img


def sky(w, h, stops, cloud, seed, sunp=None):
    X, Y = ray(w, h)
    ys = [s[0] for s in stops]; cs = np.array([lin(s[1]) for s in stops])
    img = np.stack([np.interp(Y, ys, cs[:, k]) for k in range(3)], 2)
    if cloud:
        col, k, sx, sy, th = cloud
        n = fbm(h, w, w / sx, h / sy, seed, 6) + .5 * fbm(h, w, w / sx / 3, h / sy, seed + 1, 5)
        a = np.clip((n - th) * .9, 0, 1) * k * np.clip((Y + .02) / .10, 0, 1)
        img = img * (1 - a[..., None]) + lin(col) * a[..., None]
    if sunp:
        x, y, r, c, glow, bands = sunp
        d = np.hypot(X - x, Y - y)
        g = np.exp(-(d / (r * 2.6)) ** 1.1)
        img = img + lin(glow) * g[..., None] * .8
        disc = np.clip((r - d) / (3.0 * TX / w * 2), 0, 1)
        b = fbm(h, w, w / 7, h / 46, seed + 5, 4)
        disc = disc * (1 - bands * np.clip(b * .9 + (y - Y) / r * .35, 0, .92))
        img = img * (1 - disc[..., None]) + lin(c) * disc[..., None]
    return img


def disc(img, w, h, x, y, r, c, glow, halo=.7, marks=.35, seed=9, bands=0.):
    """lua ou sol enorme encostado no horizonte: manchas largas e claridade em volta"""
    X, Y = ray(w, h); d = np.hypot(X - x, Y - y)
    img = img + lin(glow) * (halo * np.exp(-np.clip(d - r * .9, 0, None) / (r * .75)))[..., None]
    a = np.clip((r - d) / (3.0 * TX / w * 2), 0, 1)
    n = fbm(h, w, w / 13, h / 6, seed, 6)
    n2 = fbm(h, w, w / 60, h / 26, seed + 7, 5)
    k = 1 - marks * (.72 * np.clip(n * 1.1 + .30, 0, 1) + .28 * np.clip(n2 + .4, 0, 1)) - .16 * np.clip(d / r, 0, 1) ** 4
    a = a * (1 - bands * np.clip(fbm(h, w, w / 5, h / 40, seed + 3, 4) * .9 + (y - Y) / r * .45, 0, .9))
    return img * (1 - a[..., None]) + lin(c) * k[..., None] * a[..., None]


def stars(img, w, h, n, seed=2):
    X, Y = ray(w, h); g = np.random.default_rng(seed); f = np.zeros((h, w))
    ys = (g.random(n) ** 1.3 * h * .5).astype(int); xs = g.integers(0, w, n)
    f[ys, xs] = g.random(n) ** 3 * 1.6 + .10
    f = ndi.gaussian_filter(f, w / 2400) * 5
    milk = np.clip(fbm(h, w, w / 6, h / 4, seed + 1, 6) + .1, 0, 1)
    return img + (f * np.clip((Y - .03) / .12, 0, 1))[..., None] * lin("cfe0e4") + (milk * np.clip((Y - .05) / .2, 0, 1) * .045)[..., None] * lin("9fc4cc")


def fog(rgb, z, col, d0, d1, k=1.0, ground=None):
    f = np.clip((z - d0) / (d1 - d0), 0, 1) ** .8 * k
    f = f[..., None]
    c = col if isinstance(col, np.ndarray) else lin(col)
    return rgb * (1 - f) + c * f


def paint(rgb, a=None, r=2, sat=1.0, con=1.0, gain=1.0, grain=.05, seed=3, lift='1a1714'):
    """acabamento comum: tinta, contraste, papel"""
    h, w, _ = rgb.shape
    x = srgb(rgb * gain)
    x = kuwahara(x, r, a)
    l = x.mean(2, keepdims=True)
    x = l + (x - l) * sat
    x = np.clip((x - .3) * con + .3, 0, 1)
    b = fbm(h, w, w / 180, h / 120, seed, 3)
    x = x * (1 + grain * .6 * b[..., None])
    f = np.array([int(lift[i:i + 2], 16) / 255 for i in (0, 2, 4)])
    x = f + x * (1 - f)  # o escuro nunca fecha em preto
    return np.clip(x, 0, 1)


def bleed(x, a):
    """espalha a cor para fora do recorte, para nao dar borda escura"""
    m = a > .55
    i = ndi.distance_transform_edt(~m, return_distances=False, return_indices=True)
    f = x[i[0], i[1]]
    k = np.clip((a - .35) / .4, 0, 1)[..., None]
    return f * (1 - k) + x * k


def save(out, name, x, a=None, crop=None, q=88):
    im = np.uint8(x * 255 + .5)
    if a is not None:
        im = np.dstack([np.uint8(bleed(x, a) * 255 + .5), np.uint8(np.clip(a, 0, 1) * 255 + .5)])
    Image.fromarray(im).save(f"{out}/{name}.webp", quality=q, method=5, exact=False)
    print("gravou", name, im.shape, flush=True)


from scenes import SCENES  # noqa: E402  (tools/scenes.py: um por cenario)

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    out = a[1]; os.makedirs(out, exist_ok=True)
    k = float(a[2]) if len(a) > 2 else 1.0
    spp = int(a[3]) if len(a) > 3 else 48
    only = a[4].split(",") if len(a) > 4 else None
    for n in (SCENES if a[0] == "todos" else [a[0]]):
        SCENES[n](sys.modules["__main__"], out, int(W0 * k), int(H0 * k), spp, only)
