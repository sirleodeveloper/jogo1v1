"""Mosaico de cota de malha: argolas rebitadas 4 em 1. python malha.py assets/real/tex"""
import sys, cv2, numpy as np
N = 512; S = 2; M = N * S; K = 12; H = np.zeros((M, M)); y, x = np.mgrid[0:M, 0:M] / M * K
for lin in range(K * 2 + 2):
    for col in range(-1, K + 1):
        cx, cy = col + .5 * (lin % 2) + .5, lin * .5; r = np.hypot((x - cx + K / 2) % K - K / 2, ((y - cy + K / 2) % K - K / 2) * 1.12); d = np.clip(1 - ((r - .50) / .135) ** 2, 0, 1) ** .5
        lado = .5 + .5 * np.sin(np.arctan2((y - cy + K / 2) % K - K / 2, (x - cx + K / 2) % K - K / 2) + (.0 if lin % 2 else np.pi)); H = np.maximum(H, d * (.55 + .45 * lado) * (d > 0))
g = lambda a, s: cv2.GaussianBlur(np.tile(a, (3, 3)), (0, 0), s)[M:2 * M, M:2 * M]; H = g(H, 1.6); gx = (np.roll(H, -1, 1) - np.roll(H, 1, 1)) * 9; gy = (np.roll(H, -1, 0) - np.roll(H, 1, 0)) * 9; n = np.dstack([-gx, gy, np.ones_like(H)]); n /= np.linalg.norm(n, axis=2, keepdims=True); f = lambda a: cv2.resize(a, (N, N), interpolation=cv2.INTER_AREA)
cv2.imwrite(sys.argv[1] + "/malha_n.png", (f(n)[..., ::-1] * .5 + .5) * 255); v = np.clip(.12 + .75 * H, 0, 1); cv2.imwrite(sys.argv[1] + "/malha_m.png", np.dstack([f(np.clip(H * 1.4 + .12, 0, 1)), f(.62 - .20 * H), f(v)]) * 255)
