"""Descobre o pedaco de cada planta que nenhuma camera do jogo ve (tapado pelas da frente) e grava em assets/real/oculta.bin:
um byte por planta e por nivel de imagem (0..3), base escondida em 1/255 da altura do recorte; 255 = nunca aparece. Rodar depois de field.py e recorte.py."""
import cv2, json, numpy as np, sys
from multiprocessing import Pool
R = "assets/real/"; ID = sys.argv[1] if len(sys.argv) > 1 else ""; A_ = {"mata": "verde", "chuva": "verde", "savana": "verde", "fiorde": "verde", "castelo": "verde", "porto": "verde", "milharal": "milho", "sakura": "flor"}.get(ID); B, AT, JS = (R + "lugar/" + ID + "_", R + "lugar/%s.png" % A_, R + "lugar/%s.json" % A_) if A_ else (R + ("lugar/" + ID + "_" if ID else ""), R + "tex/planta.png", R + "planta.json")
P = np.fromfile(B + "capim.bin", np.float32).reshape(-1, 10); J = json.load(open(JS)); GR = [.45, .70, .88, 1.01]
at = cv2.imread(AT, -1)[..., 3]; H, W = at.shape; TX = []
for k in range(24):
    if k < 8: x, y, h = k * W // 8, 0, H // 2
    else: j = k - 8; x, y, h = (j % 8) * W // 8, H // 2 + (j // 8) * H // 4, H // 4
    TX.append(cv2.resize(at[y:y + h, x:x + W // 8], (128, 256 if k < 8 else 128), interpolation=cv2.INTER_AREA))
VW, VH = 1000, 450
def view(a):
    cam, tgt, fov, lv, seed = a; g = np.random.default_rng(seed); cam = np.array(cam, float); f = np.array(tgt) - cam; f /= np.linalg.norm(f)
    r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r); u = np.cross(r, f); s = VH / 2 / np.tan(np.radians(fov / 2))
    full = np.zeros((VH, VW), bool); low = np.ones(len(P), np.float32) * 9; amt = np.zeros(len(P), np.int32)
    d = (P[:, :3] - cam) @ f; ph = g.uniform(0, 6.28)
    for i in np.argsort(d):
        x, y, z, yaw, w, h, kind, _, _, rank = P[i]; k = int(kind)
        if d[i] < .3 or rank >= GR[lv]: continue
        ax = np.array([np.cos(yaw), 0, -np.sin(yaw)]) * w; sway = .22 * h * (np.sin(ph + x * .9 + i) * .6 + .4) * (.3 if k > 19 else 1)
        q = np.array([[x, y, z] - ax / 2 + [sway, h, 0], [x, y, z] + ax / 2 + [sway, h, 0], [x, y, z] + ax / 2, [x, y, z] - ax / 2]) - cam
        dd = np.maximum(q @ f, .2); sc = np.stack([VW / 2 + q @ r / dd * s, VH / 2 - q @ u / dd * s], 1).astype(np.float32)
        lo = np.floor(sc.min(0)).astype(int); hi = np.ceil(sc.max(0)).astype(int) + 1; lo = np.maximum(lo, 0); hi = np.minimum(hi, [VW, VH])
        if (hi <= lo).any(): continue
        t = TX[k]; th, tw = t.shape; M = cv2.getPerspectiveTransform(sc - lo.astype(np.float32), np.float32([[0, 0], [tw, 0], [tw, th], [0, th]]))
        n = hi - lo; o = cv2.warpPerspective(t, M, (int(n[0]), int(n[1])), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP)
        F = full[lo[1]:hi[1], lo[0]:hi[0]]; see = (o > 70) & ~F; rows = np.where(see.sum(1) > 2)[0]
        if len(rows):
            amt[i] = see.sum(); b = sc[2:, 1].mean() - lo[1]; tp = sc[:2, 1].mean() - lo[1]; low[i] = np.clip((b - rows[-1] - 1) / max(b - tp, 1), 0, 1)
        F |= o > 130
    return low, amt
if __name__ == "__main__":
    V = [((x + o, 1.40 + z * .028, z), (x, 1.12, 0), 32) for z in (4.4, 6.0, 7.8, 9.6) for x in np.arange(-4.4, 4.5, 1.1) for o in (0,)] + [((x, 1.25, 4.6), (-.15, 1.1, 0), 30) for x in (-.1, .15, .4)] + [((x + o, 1.35, 5.2), (x, .96, 0), 32) for x in (-3, 0, 3) for o in (-.55, .55)]
    out = np.full((len(P), 4), 255, np.uint8)
    with Pool(3) as p:
        for lv in range(4):
            res = p.map(view, [(*v, lv, i * 7 + lv) for i, v in enumerate(V)]); low = np.min([r[0] for r in res], 0); amt = np.max([r[1] for r in res], 0)
            dead = (amt < 40) | (low > 1); tops = np.array([J["tops"][int(k)] for k in P[:, 6]]); cut = np.clip((low - .07) / tops, 0, .9); cut[cut < .06] = 0
            out[:, lv] = np.where(dead, 255, (cut * 254).astype(int)); use = P[:, 9] < GR[lv]; a = (P[:, 4] * P[:, 5])[use]
            print("nivel", lv, "plantas", use.sum(), "somem", (dead & use).sum(), "area que sobra %.2f" % ((np.where(dead, 0, 1 - cut)[use] * a).sum() / a.sum()), flush=True)
    out.tofile(B + "oculta.bin")
