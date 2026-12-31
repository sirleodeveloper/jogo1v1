"""Mascara de onde o ceu aparece, para os raios de sol nascerem das frestas de verdade:
python raios.py saida.png mata.webp topo base [camada.webp x0 y0 x1 y1 ...]   (posicoes em fracao da foto inteira)
R = ceu aberto atras da mata (z = -34), G = aberto nas camadas de perto (z = -9)."""
import sys, numpy as np
from PIL import Image
W, H = 512, 160; out, mata, top, bot = sys.argv[1], sys.argv[2], float(sys.argv[3]), float(sys.argv[4]); far, near = np.ones((H, W)), np.ones((H, W))
def lay(m, f, x0, y0, x1, y1):
    X0, Y0, X1, Y1 = round(x0 * W), round(y0 * H), round(x1 * W), round(y1 * H); a = np.asarray(Image.open(f).convert("RGBA").split()[-1].resize((X1 - X0, Y1 - Y0), Image.BOX)) / 255.; m[Y0:Y1, X0:X1] *= 1 - a
lay(far, mata, 0, top, 1, bot); far[round(bot * H):] = 0
c = sys.argv[5:]
for i in range(0, len(c), 5): lay(near, c[i], *map(float, c[i + 1:i + 5]))
Image.fromarray((np.dstack([far, near, far * near]) * 255).astype(np.uint8)).save(out); print(out, far[:40].mean().round(3), near.mean().round(3))
