"""Recorta os fundos feitos por backdrop.py e mede o que o jogo precisa: python fundos.py pasta_dos_fundos [lugares...]
Grava assets/real/lugar/<lugar>_longe.bin, _perto*.bin (WebP que real/foto.gd abre), _raios.png, fundos.json (faixas, recortes, sombra do sol), verde.json e agua_onda.png."""
import sys, os, json, subprocess, numpy as np, cv2
from PIL import Image
I = sys.argv[1]; R = "/home/user/jogo1v1/assets/real/"; L = R + "lugar/"; T = os.path.dirname(os.path.abspath(__file__)); K = 17.6; SO = sys.argv[2:]; O = json.load(open(L + "fundos.json")) if SO else {}
four = lambda im: im.resize([(v + 3) // 4 * 4 for v in im.size], Image.LANCZOS)
def shade(a, r, K=17.6):  # o mesmo recorte grosso de sol.py: quando a arvore tapa o sol
    x0, y0, x1, y1 = r; w, h = 48, 40; g = np.asarray(a.resize((w, h), Image.BOX)) / 255.; X = lambda u: (-1.12 + 2.24 * u) * K; Y = lambda v: 1.6 + (.32 - .70 * v) * K
    return {"x0": X(x0), "x1": X(x1), "y1": Y(y0), "y0": Y(y1), "w": w, "h": h, "a": [int(round(v * 9)) for v in g.ravel()]}
def raios(id_, band, near): subprocess.run([sys.executable, T + "/raios.py", L + id_ + "_raios.png", *near[0], str(band[0]), str(band[1]), *[str(v) for n in near[1:] for v in n]], check=True)
def place(id_, far, close, q=90, um=False):  # um: a camada de perto e' uma peca so'
    a = Image.open(f"{I}/{far}.webp").convert("RGBA"); al = np.asarray(a)[..., 3]; ys = np.where((al > 24).any(1))[0]; t, b = max(0, (ys[0] - 6) // 4 * 4), min(a.height, (ys[-1] + 4) // 4 * 4); band = [t / a.height, b / a.height]
    four(a.crop((0, t, a.width, b))).save(L + id_ + "_longe.bin", "WEBP", quality=q, exact=True); near = []; files = [[L + id_ + "_longe.bin"]]
    if close:
        a = Image.open(f"{I}/{close}.webp").convert("RGBA"); al = np.asarray(a)[..., 3] > 24; col = al.any(0); mid = np.where(~col[a.width // 4:a.width * 3 // 4])[0] + a.width // 4; cut = int(np.median(mid)) if not um else 0
        for n, (p, s) in enumerate(((0, a.width),) if um else ((0, cut), (cut, a.width))):
            m = al[:, p:s]; xs, ys = np.where(m.any(0))[0], np.where(m.any(1))[0]; x0, x1, y0, y1 = p + max(0, xs[0] - 4), min(a.width, p + xs[-1] + 5), max(0, ys[0] - 4), min(a.height, ys[-1] + 5)
            x1 = x0 + (x1 - x0) // 4 * 4; y1 = y0 + (y1 - y0) // 4 * 4; c = a.crop((x0, y0, x1, y1)); f = f"{L}{id_}_perto{n}.bin"; c.save(f, "WEBP", quality=q, exact=True); r = [x0 / a.width, y0 / a.height, x1 / a.width, y1 / a.height]
            near.append({"tex": f"res://assets/real/lugar/{id_}_perto{n}.bin", "rect": r, "tree": [-1, 2], "root": .93, "sol": shade(c.split()[3], r, 22.1 if um else K)}); files.append([f, *r])
    raios(id_, band, files); O[id_] = {"tex": f"res://assets/real/lugar/{id_}_longe.bin", "band": band, "near": near}; print(id_, band, [n["rect"] for n in near])
for id_, f, c in (("campo", "mata", "perto"), ("sakura", "sakura_longe", "sakura_perto"), ("neve", "neve_longe", "neve_perto"), ("mata", "verde_longe", "verde_perto"), ("agua", "montanha", "agua_perto"), ("ponte", "ponte_longe", "ponte_perto"), ("chuva", "chuva_longe", "chuva_perto"),
        *((i, i + "_longe", i + "_perto") for i in ("deserto", "savana", "fiorde", "castelo", "porto", "coliseu", "queimada", "milharal"))):
    if SO and id_ not in SO: continue
    if os.path.exists(f"{I}/{f}.webp") and os.path.exists(f"{I}/{c}.webp"): place(id_, f, c, um=id_ == "agua")
    else: print("falta", id_)
json.dump(O, open(L + "fundos.json", "w"), separators=(",", ":"))
# onda: soma de muitas ondas de rumo parecido, sem emenda. RG = inclinacao, B = altura (para as lufadas)
N = 512; g = np.random.default_rng(4); kx, ky = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N); k = np.hypot(kx, ky); k[0, 0] = 1; ang = np.arctan2(ky, kx)
amp = np.where((k > 2) & (k < 90), k ** -2.1 * (.25 + np.cos(ang - 1.1) ** 2), 0); F = (g.standard_normal((N, N)) + 1j * g.standard_normal((N, N))) * amp; sx, sy = np.fft.ifft2(1j * kx * F).real, np.fft.ifft2(1j * ky * F).real; hh = np.fft.ifft2(F).real
n = lambda a, s: np.clip(.5 + a / a.std() * s, 0, 1); cv2.imwrite(L + "agua_onda.png", (np.dstack([n(hh, .2), n(sy, .16), n(sx, .16)]) * 255).astype(np.uint8))
