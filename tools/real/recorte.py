"""Mede onde cada planta do atlas tem folha e grava o contorno (5 alturas) em assets/real/planta.json."""
import cv2, json, sys, numpy as np
R = "assets/real/"; IN, OUT = (sys.argv[1:] + ["tex/planta.png", "planta.json"][len(sys.argv) - 1:])[:2]; a = cv2.imread(R + IN, -1)[..., 3]; H, W = a.shape; trim, tops = [], []
for k in range(24):
    if k < 8: x, y, h = k * W // 8, 0, H // 2
    else: j = k - 8; x, y, h = (j % 8) * W // 8, H // 2 + (j // 8) * H // 4, H // 4
    t = cv2.dilate((a[y:y + h, x:x + W // 8] > 40).astype(np.uint8), np.ones((9, 9)))[::-1]; w = t.shape[1]
    ys = np.where(t.any(1))[0]; top = min(1., (ys[-1] + 6) / h); tops.append(round(top, 4)); band = []
    for b in range(4):
        i = np.where(t[int(b * top * h / 4):max(int((b + 1) * top * h / 4), 1)].any(0))[0]; band.append((i[0] / w, (i[-1] + 1) / w) if len(i) else (.45, .55))
    for r in range(5):
        n = [band[i] for i in (r - 1, r) if 0 <= i < 4]; trim.append([round(min(v[0] for v in n), 4), round(max(v[1] for v in n), 4)])
json.dump({"trim": trim, "tops": tops}, open(R + OUT, "w"))
area = [t * np.mean([(trim[k * 5 + r][1] - trim[k * 5 + r][0] + trim[k * 5 + r + 1][1] - trim[k * 5 + r + 1][0]) / 2 for r in range(4)]) for k, t in enumerate(tops)]
print("area que sobra: altas %.2f, baixas %.2f" % (np.mean(area[:8]), np.mean(area[8:])))
