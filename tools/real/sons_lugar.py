"""Camadas de ambiente 0.19: cada lugar soma vento, mata, agua ou chuva em alturas proprias (game/audio.gd), com voltas de tamanhos diferentes: a mistura nunca se repete igual.
uso: python sons_lugar.py PASTA_GRAVACOES PASTA_AUDIO_ANTIGA SAIDA [camada...]"""
import glob, os, subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt
RAW, OLD, OUT = sys.argv[1:4]; ONLY = sys.argv[4:]
R = 44100


def load(n, at, d):
    f = os.path.join(OLD, n[4:]) if n.startswith("old:") else os.path.join(RAW, n)
    b = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(at), "-t", str(d), "-i", f, "-ac", "2", "-ar", str(R), "-f", "f32le", "-"], capture_output=True).stdout
    return np.frombuffer(b, np.float32).reshape(-1, 2).astype(float)


def band(x, lo=0, hi=0, o=2):
    if lo: x = sosfilt(butter(o, lo, "high", fs=R, output="sos"), x, axis=0)
    if hi: x = sosfilt(butter(o, hi, "low", fs=R, output="sos"), x, axis=0)
    return x


def slow(x, p):
    i = np.arange(0, len(x) - 1, p); k = np.arange(len(x))
    return np.stack([np.interp(i, k, x[:, c]) for c in (0, 1)], 1)


def loop(x, d, c=3.0):
    """volta sem emenda: o fim se dissolve no comeco"""
    n, k = int(d * R), int(c * R); assert len(x) >= n + k, (len(x) / R, d + c)
    y = x[:n].copy(); t = np.linspace(0, np.pi / 2, k)[:, None]
    y[:k] = x[:k] * np.sin(t) + x[n: n + k] * np.cos(t)
    return y


def save(name, x, db, rate=32000, q=3):
    m = band(x, 150, 7000); w = R // 2
    e = np.sqrt((m[: len(m) // w * w].reshape(-1, w, 2) ** 2).mean((1, 2))); x = x / np.median(e) * 10 ** (db / 20) # o nivel do meio, na faixa que o celular toca
    x = np.tanh(x * 1.1) / 1.1
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "2", "-i", "-", "-map_metadata", "-1", "-ar", str(rate), "-c:a", "libvorbis", "-q:a", str(q), os.path.join(OUT, name + ".ogg")], input=x.astype(np.float32).tobytes(), check=True)


N = "nature_"
CAMADAS = { # nome: (gravacao, comeco, volta, grave, agudo, tom, nivel)
    "amb_prado": ("grass_wind", 4, 31, 120, 7500, 1.0, -24), # vento que corre no capim
    "amb_vasto": ("floris", 2, 29, 90, 5000, 0.92, -24), # vento seco e largo, campo sem arvore
    "amb_frio": ("winter_wind", 12, 37, 120, 5500, 0.94, -24), # vento gelado de altura
    "amb_copa": ("miguel_wind", 20, 35, 110, 5200, 0.9, -25), # a copa la' em cima respira
    "amb_onda": ("normandy_waves", 8, 33, 90, 2600, 0.85, -25), # mar longe, la' embaixo
    "amb_vale": ("thingvellir_falls", 10, 23, 70, 1100, 0.78, -25), # agua no fundo da garganta
    "amb_margem": ("vistula", 6, 34, 120, 4200, 0.95, -25), # agua mansa batendo na beira
    "chuva_mata": ("illinois_rain", 2, 31, 150, 9000, 1.0, -24), # chuva fina que as folhas seguram
    "chuva_forte": ("steady_downpour", 15, 37, 110, 10000, 1.0, -22), # pancada
    "chuva_perto": ("umbrella", 1, 20, 250, 8000, 0.95, -24)} # gota grossa batendo perto
for k, (f, at, d, lo, hi, p, db) in CAMADAS.items():
    if ONLY and k not in ONLY: continue
    x = load(N + f + ".ogg", at, (d + 3.2) * p + 0.5)
    save(k, loop(band(slow(x, p), lo, hi), d), db, 32000 if k.startswith("amb") else 44100, 2 if k.startswith("amb") else 3)
if not ONLY or "amb_menu" in ONLY: # fundo do menu: o resto de uma nota de aco esticada, escura, e um tambor muito longe
    rng = np.random.default_rng(19); D = 40.0; C = 3.0; n = int((D + C) * R); o = np.zeros((n, 2)); w = 32768
    def estica(f, at, d, p, db, lo, hi): # cada janela guarda as frequencias e sorteia as fases: a batida some, fica so' o corpo da nota
        x = slow(load(f, at, d), p); y = np.zeros((n + w, 2)); win = np.sin(np.pi * np.arange(w) / w) ** 2; h = w // 4; m = n // h
        for c in (0, 1):
            for i in range(m):
                a = int((i / m) * max(0, len(x) - w)) if i < m / 2 else int((1 - i / m) * max(0, len(x) - w))
                s = np.zeros(w); q = x[a: a + w, c]; s[: len(q)] = q
                S = np.abs(np.fft.rfft(s * win)) * np.exp(2j * np.pi * rng.random(w // 2 + 1)); y[i * h: i * h + w, c] += np.fft.irfft(S) * win
        y = band(y[:n], lo, hi, 2); return y / np.sqrt((y ** 2).mean()) * 10 ** (db / 20)
    t = np.arange(n) / R
    o += estica("old:parry_0.ogg", 0.03, 1.2, 0.25, -27, 120, 900) * (0.65 + 0.35 * np.sin(2 * np.pi * t / 20.0))[:, None]
    o += estica("old:parry_2.ogg", 0.03, 1.2, 0.167, -30, 110, 700) * (0.6 + 0.4 * np.sin(2 * np.pi * t / 13.3333 + 1.0))[:, None]
    o += band(load(N + "thunder.ogg", 20, D + C + 1)[:n], 90, 420) * 0.5
    for at, v in ((5.0, 1.0), (6.1, 0.55), (22.5, 0.9), (31.0, 0.6)):
        d = band(slow(load("old:drum.ogg", 0, 3), 0.7), 70, 900); i = int(at * R); d = d / np.abs(d).max() * 0.11 * v; o[i: i + len(d)] += d[: n - i]
    save("amb_menu", loop(o, D), -27, 32000, 3)
if not ONLY or "trovao" in ONLY: # longe: rola baixo por muitos segundos
    for i, (f, at, d) in enumerate([("quebec_storm", 0, 0), ("thunder", 0, 0), ("storm_onset", 0, 0)]):
        x = load(N + f + ".ogg", 0, 95); m = band(x, 60, 500).mean(1); e = np.sqrt((m[: len(m) // R * R].reshape(-1, R) ** 2).mean(1)); a = max(0, int(e[:-6].argmax()) - 1)
        y = band(x[a * R: (a + 8) * R], 55, 1500); k = len(y); y *= np.minimum(1, np.arange(k) / (0.6 * R))[:, None] * np.minimum(1, np.arange(k)[::-1] / (3.0 * R))[:, None] ** 1.5
        y = y / np.abs(y).max() * 0.8; save_n = np.median(np.abs(y)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "2", "-i", "-", "-map_metadata", "-1", "-ar", "24000", "-ac", "1", "-c:a", "libvorbis", "-q:a", "2", os.path.join(OUT, "longe_%d.ogg" % i)], input=y.astype(np.float32).tobytes(), check=True)
