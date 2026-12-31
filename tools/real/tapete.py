"""Tapete: a cor do mato visto de longe, medida das proprias plantas, para o morro ao fundo ter a mesma cor dos tufos plantados nele."""
import cv2, numpy as np
from scipy.ndimage import gaussian_filter as gf
def cores(atlas):
    a = cv2.imread(atlas, -1).astype(np.float32) / 255; H, W = a.shape[:2]; T = W // 8; o = []; lin = lambda c: np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    for k in range(24):
        x, y, h = (k * T, 0, H // 2) if k < 8 else ((k - 8) % 8 * T, H // 2 + (k - 8) // 8 * T, T); c = a[y:y + h, x:x + T]; m = c[..., 3] > .4; r = np.where(m.any(1))[0]
        m[(r[0] + r[-1]) // 2:] = False; o.append(lin(c[..., 2::-1])[m].mean(0))  # so' a metade de cima: e' ela que se ve de longe
    return np.array(o)
def tapete(P, atlas, out):
    C = cores(atlas); H, W = 288, 384; A = np.zeros((H, W, 4), np.float32)
    for X, Y, Z, _, w, h, k, *_r in P:
        i, j = int((Z + 30) / 36 * H), int((X + 24) / 48 * W)
        if 0 <= i < H and 0 <= j < W: A[i, j] += np.array([*C[int(k)], 1.]) * w * h
    A = gf(A, (3.4, 2.6, 0)); a = np.clip(A[..., 3] * 34, 0, 1); c = A[..., :3] / np.maximum(A[..., 3:], 1e-5); s = np.where(c <= .0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - .055)
    cv2.imwrite(out, (np.clip(np.dstack([s[..., ::-1], a]), 0, 1) * 255 + .5).astype(np.uint8)); print("tapete", C.round(2)[:3].tolist())
