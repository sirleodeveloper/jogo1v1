"""Capim-dos-pampas japones (susuki): 4 tufos num atlas. RGB = cor, A = recorte; segundo arquivo = quanto a luz atravessa."""
import cv2, numpy as np, sys
O = sys.argv[1]; W, H, S = 512, 1024, 3
out = []
def poly(im, C, w, col):
    t = np.gradient(C, axis=0); n = np.stack([-t[:, 1], t[:, 0]], 1); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-6); a = C + n * w[:, None]; b = C - n * w[:, None]
    m = len(C)
    for i in range(m - 1):
        q = np.array([a[i], a[i + 1], b[i + 1], b[i]]); cv2.fillConvexPoly(im, np.round(q * 16).astype(np.int32), [float(x) for x in col[i]] + [1.], cv2.LINE_AA, 4)
for v in range(4):
    g = np.random.default_rng(20 + v); im = np.zeros((H * S // 2 * 2 // 2, W * S // 2, 4), np.float32); h, w = im.shape[:2]; sc = w / W
    P = lambda x, y: np.stack([(W / 2 + (x - W / 2) * .70) * sc, h - y * sc], -1)
    items = []
    for i in range(46):  # folhas longas que arqueiam
        x0 = W / 2 + g.normal(0, 34); L = g.uniform(330, 760) * (1 if v < 3 else .8); a = g.normal(0, .26); bend = np.sign(a + g.normal(0, .1)) * g.uniform(.25, 1.15); s = np.linspace(0, 1, 26); th = a + bend * s ** 2.2
        x = x0 + np.cumsum(np.sin(th)) * L / 26; y = np.cumsum(np.cos(th)) * L / 26; c0 = np.array([[74, 122, 138], [92, 142, 160], [70, 108, 118], [110, 158, 176]][g.integers(4)], float) / 255 * g.uniform(.65, 1.05)
        items.append((g.random(), 0, P(x, y), sc * g.uniform(1.8, 3.6) * (1 - s ** 3) + .3, c0 * (.42 + .75 * s[:, None])))
    for i in range([9, 7, 11, 5][v]):  # hastes com pluma
        x0 = W / 2 + g.normal(0, 26); L = g.uniform(640, 860); a = g.normal(0, .15); bend = (.10 + g.uniform(.0, .22)) * (1 if g.random() < .8 else -1); s = np.linspace(0, 1, 30); th = a + bend * s ** 1.5; x = x0 + np.cumsum(np.sin(th)) * L / 30; y = np.cumsum(np.cos(th)) * L / 30; C = P(x, y); c = np.array([96, 140, 158]) / 255 * g.uniform(.7, 1.)
        items.append((g.random() + .4, 0, C, np.full(30, sc * 1.3), np.tile(c, (30, 1)) * (.5 + .6 * s[:, None]))); items.append((g.random() + .6, 1, (x[-1], y[-1], th[-1], np.sign(bend)), g.uniform(120, 185), np.array([168, 196, 214]) / 255 * g.uniform(.82, 1.08)))
    for z, k, a, b, c in sorted(items, key=lambda q: q[0]):
        if k == 0: poly(im, a, b, c); continue
        x, y, th, sg = a; L = b
        for j in range(17):  # espiguetas em leque, com pelos finos
            t0 = j / 16; bx, by = x - np.sin(th) * L * .55 * (1 - t0) , y - np.cos(th) * L * .55 * (1 - t0); sp = g.normal(0, .20) + sg * .15; l = L * g.uniform(.55, .80); s = np.linspace(0, 1, 16); an = th + sp * (1 - .4 * s) + sg * (.25 + .75 * t0) * s ** 1.6
            px = bx + np.cumsum(np.sin(an)) * l / 16; py = by + np.cumsum(np.cos(an)) * l / 16; Q = P(px, py); poly(im, Q, np.full(16, sc * .8), np.tile(c * .8, (16, 1)))
            for m in range(120):
                u = g.random() ** .8 * 15; i0 = int(u); f = u - i0; q = Q[i0] * (1 - f) + Q[min(15, i0 + 1)] * f; d = an[i0] + g.normal(0, .60); hl = g.uniform(6, 17) * sc * (1 - .4 * u / 15); e = q + [np.sin(d) * hl, -np.cos(d) * hl]; cc = c * g.uniform(.8, 1.25)
                cv2.line(im, tuple(np.round(q * 16).astype(int)), tuple(np.round(e * 16).astype(int)), [float(v_) for v_ in cc] + [1.], 1, cv2.LINE_AA, 4)
    out.append(cv2.resize(im, (W, H), interpolation=cv2.INTER_AREA))
A = np.hstack(out); al = A[..., 3]; rgb = A[..., :3] / np.maximum(al, 1e-3)[..., None]
B = A.copy()  # sangra a cor para fora do recorte
for r in (2, 6, 20, 60):
    b = cv2.GaussianBlur(A, (0, 0), r); f = b[..., :3] / np.maximum(b[..., 3:], 1e-4); rgb = np.where((al < .02)[..., None] & (b[..., 3:] > 1e-3) & (B[..., 3:] < .02), f, rgb); B = np.maximum(B, b * (b[..., 3:] > 1e-3))
cv2.imwrite(O + "/susuki.png", np.dstack([np.clip(rgb, 0, 1) * 255, np.clip(al * 1.05, 0, 1) * 255]).astype(np.uint8))
