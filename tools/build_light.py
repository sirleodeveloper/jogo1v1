#!/usr/bin/env python3
"""Calcula a luz refletida e a oclusão dos cenários e grava em assets/light/*.bin.
Radiosidade em voxels de 15 cm: cada face recebe a luz do céu, do sol ou da lua e do fogo (com sombra) e a devolve com a cor do material,
por 4 rebatidas. O jogo só lê o resultado, então o custo no celular é o de uma textura.
Rode depois de mudar lâmpadas ou objetos. Precisa de numpy, scipy e godot."""
import json, os, subprocess, sys, tempfile, zlib
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy import ndimage as ndi

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
V = 0.15
LO = np.array([-16.5, -0.15, -16.5]); N = np.array([220, 56, 156])  # camada y=0 é o chão
ORG = np.array([-14, 0, -13.0]); SIZE = np.array([28, 6.3, 16.1]); CELLS = (80, 18, 46); AO = (700, 402)
D6 = np.array([[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]], float)


def sky(d, S):
    """luz do céu para um raio que escapou: mais clara no horizonte, mais fria no alto; para baixo, a névoa do chão"""
    y = np.clip(d[..., 1:2], -1, 1); hi, lo = np.array(S["sky"][0]), np.array(S["sky"][1])
    return np.where(y >= 0, lo + (hi - lo) * np.maximum(y, 0) ** .6, lo * .35)


def sphere(n):
    i = np.arange(n) + .5; y = 1 - 2 * i / n; a = np.pi * (1 + 5 ** .5) * i; r = np.sqrt(1 - y * y)
    return np.stack([np.cos(a) * r, y, np.sin(a) * r], 1)


def points(tri, step):
    """amostra os triângulos em pontos espaçados"""
    t = tri.reshape(-1, 3, 7); e1 = t[:, 1, :3] - t[:, 0, :3]; e2 = t[:, 2, :3] - t[:, 0, :3]
    n = np.maximum(3, (np.linalg.norm(np.cross(e1, e2), axis=1) * .5 / step ** 2)).astype(int) * 2
    k = np.repeat(np.arange(len(t)), n); r = np.random.default_rng(1).random((len(k), 2))
    f = r.sum(1) > 1; r[f] = 1 - r[f]
    return t[k, 0, :3] + e1[k] * r[:, :1] + e2[k] * r[:, 1:], t[k, 0, 3:6], t[k, 0, 6]


def cell(p):
    q = np.floor((p - LO) / V).astype(int); return q, np.all((q >= 0) & (q < N), 1)


def march(solid, o, d, far):
    """anda pelo volume até bater. devolve índice plano do voxel (-1 = escapou)"""
    hit = np.full(len(o), -1); live = np.arange(len(o)); st = V * .75; pos = o.copy(); t = 0.
    far = np.broadcast_to(far, len(o))
    flat = solid.ravel(); o_, d_ = pos, d * st
    while len(live):
        t += st; o_ = o_ + d_; q = np.floor((o_ - LO) / V).astype(np.int32)
        inside = ((q >= 0) & (q < N)).all(1) & (t < far[live])
        i = (q[:, 0] * N[1] + q[:, 1]) * N[2] + q[:, 2]; h = np.zeros(len(live), bool); h[inside] = flat[i[inside]]
        hit[live[h]] = i[h]; k = inside & ~h; live, o_, d_ = live[k], o_[k], d_[k]
    return hit


def direct(solid, lights, p, n, only=None):
    """luz direta das lâmpadas em p; mesma fórmula de queda do Godot"""
    out = np.zeros((len(p), 3))
    for l in lights:
        if only is not None and l["live"] != only: continue
        if l["sun"]:
            u = np.broadcast_to(-np.array(l["to"]) / np.linalg.norm(l["to"]), p.shape); r = np.full(len(p), 40.); k = np.ones(len(p))
        else:
            v = np.array(l["at"]) - p; r = np.linalg.norm(v, axis=1); u = v / r[:, None]
            k = np.maximum(1 - (r / l["r"]) ** 4, 0) ** 2 * np.maximum(r, .1) ** -l["fall"]
        if n is not None: k = k * np.maximum((u * n).sum(1), 0)
        g = np.where(k > 1e-4)[0]
        vis = march(solid, p[g], u[g], np.maximum(r[g] - .35, .01)) < 0
        out[g] += (k[g] * vis * l["e"])[:, None] * np.array(l["c"])
        if n is None: yield_dirs.append((g, u[g], (k[g] * vis * l["e"])[:, None] * np.array(l["c"])))
    return out


yield_dirs = []


def bake(job):
    d, name = job
    tri = np.fromfile(f"{d}/{name}.tri", np.float32).reshape(-1, 7); S = json.load(open(f"{d}/{name}.json"))
    P, C, W = points(tri, .055); rng = np.random.default_rng(2)
    q, ok = cell(P); ok &= (W > .9) | (rng.random(len(W)) < .10)
    q, C1 = q[ok], C[ok]; size = int(N.prod())
    i = (q[:, 0] * N[1] + q[:, 1]) * N[2] + q[:, 2]; cnt = np.bincount(i, minlength=size)
    alb = np.stack([np.bincount(i, C1[:, k], size) for k in range(3)], 1) / np.maximum(cnt, 1)[:, None]
    solid = (cnt > 0).reshape(N); alb = alb.reshape(*N, 3)
    z = LO[2] + (np.arange(N[2]) + .5) * V; solid[:, 0, :] = True
    g = np.array(S["ground"]); near = np.abs(z) < 1.8
    if S["water"]: fl = np.where((z > -4.2)[:, None], g[:2].mean(0), [.012, .016, .018])
    else: fl = np.where(near[:, None], g[0] * .8 + g[2] * .2, g[1] * .7 + g[2] * .3)
    alb[:, 0, :] = fl * .9
    ids = np.flatnonzero(solid.ravel()); slot = np.full(size, -1); slot[ids] = np.arange(len(ids))
    c = np.stack(np.unravel_index(ids, N), 1); center = LO + (c + .5) * V; A = alb.reshape(-1, 3)[ids]
    pad = np.pad(solid, 1); face = np.stack([~pad[tuple((c + 1 + D6[k].astype(int)).T)] for k in range(6)], 1)
    fv, fk = np.nonzero(face); fp = center[fv] + D6[fk] * V * .52; fn = D6[fk]
    E0 = direct(solid, S["lights"], fp, fn)
    rays = sphere(48); hv, hc = [], []
    for k in range(6):
        m = np.where(fk == k)[0]; dirs = rays[rays @ D6[k] > .08]; w = dirs @ D6[k]; w /= w.sum()
        o = np.repeat(fp[m], len(dirs), 0); dd = np.tile(dirs, (len(m), 1))
        h = march(solid, o, dd, 14.).reshape(len(m), -1); hv.append((m, dirs, w, np.where(h >= 0, slot[h], -1)))
    face_i = np.full((len(ids), 6), -1); face_i[fv, fk] = np.arange(len(fv))

    def radiance(B, hit, dirs):
        """luz que sai do voxel atingido na direção de quem olha"""
        R = np.zeros(hit.shape + (3,)); ww = np.maximum(-dirs @ D6.T, 0) ** 2
        H = np.where(hit >= 0, hit, 0); tot = np.zeros(hit.shape)
        for k in range(6):
            fi = face_i[H, k]; w = np.broadcast_to(ww[:, k], hit.shape) * (fi >= 0); R += B[fi] * w[..., None]; tot += w
        R /= np.maximum(tot, 1e-6)[..., None]; R = np.where((hit < 0)[..., None], sky(dirs, S)[None], R)
        return R
    E = E0.copy(); own = A[fv]
    for b in range(4):
        B = own * E; E = E0.copy()
        for m, dirs, w, h in hv: E[m] += (radiance(B, h, dirs) * w[None, :, None]).sum(1)
    B = own * E
    # sondas
    ax = [ORG[k] + (np.arange(CELLS[k]) + .5) * SIZE[k] / CELLS[k] for k in range(3)]
    G = np.stack(np.meshgrid(*ax, indexing="ij"), -1).reshape(-1, 3); q, _ = cell(G)
    q[:, 1] = np.maximum(q[:, 1], 1); inside = solid[tuple(q.T)]
    dirs = sphere(72); out = np.zeros((len(G), 6, 4)); W6 = np.maximum(dirs @ D6.T, 0); W6 /= W6.sum(0)
    for a in range(0, len(G), 12000):
        s = slice(a, a + 12000); n = len(G[s]); o = np.repeat(G[s], len(dirs), 0); dd = np.tile(dirs, (n, 1))
        h = march(solid, o, dd, 16.).reshape(n, -1); hit = np.where(h >= 0, slot[h], -1); R = radiance(B, hit, dirs)
        out[s, :, :3] = np.einsum("nrc,rk->nkc", R, W6)
        dist = np.linalg.norm(center[np.maximum(hit, 0)] - G[s][:, None], axis=2); op = np.where(hit < 0, 1, np.clip(dist / 1.3, 0, 1))
        out[s, :, 3] = op @ W6
    yield_dirs.clear(); direct(solid, S["lights"], G, None, only=False)
    for g_, u, e in yield_dirs:
        for k in range(6): out[g_, k, :3] += e * np.maximum(u @ D6[k], 0)[:, None]
    out = out.reshape(*CELLS, 6, 4); bad = inside.reshape(CELLS)
    idx = ndi.distance_transform_edt(bad, return_distances=False, return_indices=True); out = out[tuple(idx)]
    out[..., :3] = ndi.gaussian_filter(out[..., :3], (.6, .5, .6, 0, 0)); out[..., 3] = ndi.gaussian_filter(out[..., 3], (.5, .5, .5, 0))
    mx = float(np.percentile(out[..., :3], 99.8)); out[..., :3] = np.sqrt(np.clip(out[..., :3] / mx, 0, 1))
    vol = (out * 255 + .5).astype(np.uint8).transpose(3, 2, 1, 0, 4)  # face, z, y, x, rgba
    # oclusão fina no chão: quanto mais baixa e perto a peça, mais escuro
    cs = SIZE[0] / AO[0]; occ = np.ones((AO[1], AO[0])); PP, _, WW = points(tri, .03)
    for h0, h1, sg, k in ((0, .10, .05, .55), (.0, .35, .14, .55), (.1, .9, .38, .50), (.3, 2.2, .85, .40)):
        m = (PP[:, 1] >= h0 - .02) & (PP[:, 1] < h1) & (WW > .9); ix = np.floor((PP[m][:, [2, 0]] - ORG[[2, 0]]) / cs).astype(int)
        kk = np.all((ix >= 0) & (ix < AO[::-1]), 1); mm = np.zeros((AO[1], AO[0])); mm[tuple(ix[kk].T)] = 1
        mm = ndi.binary_closing(mm, iterations=2, border_value=0).astype(float)
        occ *= 1 - k * np.clip(ndi.gaussian_filter(mm, sg / cs) * 1.6, 0, 1)
    raw = vol.tobytes() + (occ * 255).astype(np.uint8).tobytes()
    os.makedirs(f"{ROOT}/assets/light", exist_ok=True)
    with open(f"{ROOT}/assets/light/{name}.bin", "wb") as f: f.write(np.float32(mx).tobytes() + zlib.compress(raw, 9))
    return f"{name}: {len(fp)} faces, luz direta média {E0.mean():.3f}, refletida {(E - E0).mean():.3f}, max {mx:.2f}, chao AO min {occ.min():.2f}, {os.path.getsize(f'{ROOT}/assets/light/{name}.bin') // 1024} KB"


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(["godot", "--headless", "--path", ROOT, "-s", "tools/dev/light_dump.gd", "--", d], check=True, capture_output=True, timeout=60)
        with ProcessPoolExecutor(4) as ex:
            for r in ex.map(bake, [(d, n) for n in ("campo", "castelo", "vila", "floresta", "ruinas")]): print(r, flush=True)
