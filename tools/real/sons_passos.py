"""Pisadas por terreno e som de cada lugar, com gravacoes CC0: python sons_passos.py PASTA_DAS_FONTES (Footfall, minetest_game, blanket; ver assets/audio/CREDITOS.md)"""
import sys, subprocess, glob, numpy as np
from scipy.signal import resample
SR = 44100; S = sys.argv[1]; O = "assets/audio/"; R = np.random.default_rng(15); U = R.uniform
FF = S + "/Footfall/resource_packs/FootfallSounds/sounds/footfall/"
def ler(f, ini=0, dur=None, ch=1):
    c = ["ffmpeg", "-loglevel", "error", "-ss", str(ini), "-i", f] + (["-t", str(dur)] if dur else []) + ["-ac", str(ch), "-ar", str(SR), "-f", "s16le", "-"]
    return np.frombuffer(subprocess.run(c, capture_output=True, check=True).stdout, "<i2").reshape(-1, ch).astype(float) / 32768
def filt(x, lo=0, hi=0, o=2):
    f = np.fft.rfftfreq(len(x), 1 / SR); g = np.ones_like(f)
    if lo: g /= np.sqrt(1 + (lo / np.maximum(f, 1e-3)) ** (2 * o))
    if hi: g /= np.sqrt(1 + (f / hi) ** (2 * o))
    return np.fft.irfft(np.fft.rfft(x, axis=0) * (g[:, None] if x.ndim > 1 else g), len(x), axis=0)
def grava(n, x, q, pico=None):
    if pico: x = x * pico / np.abs(x).max()
    x = x.reshape(len(x), -1); subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", str(x.shape[1]), "-i", "-", "-c:a", "libvorbis", "-q:a", str(q), O + n + ".ogg"], input=(np.clip(x, -1, 1) * 32767).astype("<i2").tobytes(), check=True)
T = lambda d: np.arange(int(d * SR)) / SR
def pe(k, i, tom=1., lo=0, hi=0):  # uma pisada gravada, no tom pedido, comecando no ataque
    l = sorted(glob.glob(FF + k + "/*.ogg")); x = ler(l[i % len(l)])[:, 0]; x = resample(x, int(len(x) / (tom * U(.95, 1.05)))); a = np.argmax(np.abs(x) > .06 * np.abs(x).max()); x = x[max(0, a - 60):]
    if lo or hi: x = filt(x, lo, hi)
    return x / np.abs(x).max()
def mix(n, d, *l, pico=.8):  # (som, atraso, volume)
    y = np.zeros(int(d * SR))
    for x, t, a in l: i = int(t * SR); m = min(len(x), len(y) - i); y[i:i + m] += x[:m] * a
    y = filt(y, 130, 0, 1); y = np.tanh(y / np.abs(y).max() * 1.4); k = int(.05 * SR); y[-k:] *= np.linspace(1, 0, k) ** 2; grava(n, y, 4, pico)
def baque(f, d): q = T(d * 5); return np.sin(2 * np.pi * f * (q - .3 * q * q)) * np.exp(-q / d) * np.minimum(q * 600, 1)
def bolhas(n, d, f0, f1):
    y = np.zeros(int(d * SR))
    for _ in range(n): r = U(.006, .024); q = T(r * 5); f = np.exp(U(np.log(f0), np.log(f1))); i = int(U(0, d * .7) * SR); g = np.sin(2 * np.pi * f * (q + q * q / r * .1)) * np.exp(-q / r) * U(.2, 1); m = min(len(g), len(y) - i); y[i:i + m] += g[:m]
    return y / np.abs(y).max()
W = [ler(S + "/minetest_game/mods/env_sounds/sounds/env_sounds_water.%d.ogg" % i)[:, 0] for i in (1, 2, 3, 4)]
def agua(d, sobe, lo, hi): w = W[R.integers(4)]; i = R.integers(len(w) - int(d * SR)); q = T(d); x = filt(w[i:i + len(q)], lo, hi) * np.minimum(q / sobe, 1) * np.clip(1 - q / d, 0, 1) ** 1.7; return x / np.abs(x).max()
for i in range(6):
    j = i * 3 + 1 # segunda camada: outra gravacao, para nenhuma pisada se repetir
    mix("step_grama_%d" % i, .42, (pe("grass", i), 0, .7), (pe("leaves", i, 1.25, 1500, 7000), .02, .22), (pe("soft", j, 1.9), 0, .30))
    mix("step_seca_%d" % i, .42, (pe("soft", i, 2.2), 0, .4), (pe("gravel", i, U(.9, 1.15), 900)[:int(.22 * SR)], .0, .40), (pe("leaves", j, 1.4, 2500), .03, .35))
    mix("step_folhas_%d" % i, .50, (pe("leaves", i, U(.82, 1.)), 0, .75), (pe("leaves", i + 1, U(1.1, 1.3), 1800), U(.05, .09), .4), (pe("soft", j, 1.8), 0, .35))
    mix("step_areia_%d" % i, .44, (pe("sand", i, U(.78, .9), 0, 5200), 0, .8), (pe("sand", j, .7, 0, 3000), .06, .35), (pe("soft", j, 1.7), .01, .3))
    mix("step_pedra_%d" % i, .30, (pe("concrete", i, U(1., 1.1)), 0, .8), (pe("wood", 5 + i % 3, 1.3), 0, .35), (pe("gravel", i, 1.35, 2200)[:int(.16 * SR)], .015, .22))
    mix("step_neve_%d" % i, .46, (pe("snow", i, U(.85, .95)), 0, .75), (pe("snow", j, 1.25, 700), .07, .55), (pe("sand", i, 1.1, 1800, 6500), .03, .22))
    mix("step_madeira_%d" % i, .55, (pe("plank", i, U(.92, 1.05)), 0, .8), (pe("wood", 5 + i % 3, U(1.25, 1.4), 250), 0, .8), (baque(U(190, 230), .06), 0, .5), (pe("wood", 5 + (i + 1) % 3, 1.9, 500), .07, .28))
    mix("step_lama_%d" % i, .50, (pe("mud", i, U(.75, 1.05)), .01, .7), (agua(.30, .012, 500, 4200), 0, .45), (bolhas(7, .22, 240, 800), .06, .30), (pe("soft", j, 1.7), 0, .4))
    mix("step_agua_%d" % i, .70, (agua(.42, .008, 350, 6500), 0, .85), (agua(.38, .10, 900, 7500), .20, .40), (bolhas(16, .45, 320, 1500), .05, .35), (baque(U(150, 180), .04), 0, .35))
# --- lugares: laco de ~26 s em estereo, emendado com sobreposicao ---
B = S + "/blanket/data/resources/sounds/"
def laco(n, dur, camadas, vol=.16, q=2):
    N = int(dur * SR); X = int(3 * SR); y = np.zeros((N, 2))
    for f, ini, a, lo, hi in camadas:
        x = f(N + X) if callable(f) else ler(B + f + ".ogg", ini, dur + 3.05, 2)
        if len(x) < N + X: x = np.pad(x, ((0, N + X - len(x)), (0, 0)), mode="wrap") # gravacao curta: repete
        x = filt(x[:N + X], max(lo, 170), hi); x /= x.std() + 1e-9; r = np.linspace(0, 1, X)[:, None]; z = x[:N].copy(); z[:X] = z[:X] * np.sqrt(r) + x[N:N + X] * np.sqrt(1 - r); y += z * a
    y *= vol / y.std(); grava(n, np.tanh(y * 1.1) / 1.1, q)
def grilo(f, passo, dens):  # inseto: trilo agudo, cada um no seu lado
    def g(n):
        y = np.zeros((n, 2))
        for _ in range(5):
            t = U(0, 2); ff = f * U(.94, 1.06); p = U(.15, .85); d = U(.10, .16)
            while t < n / SR - 1: k = T(d); s = np.sin(2 * np.pi * ff * k) * (np.sin(2 * np.pi * 38 * k) > 0) * np.sin(np.pi * k / d); i = int(t * SR); y[i:i + len(k)] += s[:, None] * [1 - p, p]; t += passo * U(.8, 1.3) if R.random() < dens else U(1.5, 4)
        return y
    return g
def corvo(n):  # grasnado longe, duas vezes por laco
    y = np.zeros((n, 2))
    for t0 in (n / SR * .22, n / SR * .66):
        for k in range(3): q = T(.26); f = 520 * U(.92, 1.05) * (1 - .25 * q / .26); s = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * (1 + .6 * R.standard_normal(len(q))) * np.sin(np.pi * q / .26) ** .7; i = int((t0 + k * .42) * SR); y[i:i + len(q)] += s[:, None] * [.7, .4]
    return filt(y, 500, 1900)
def pingos(n):
    y = np.zeros((n, 2))
    for _ in range(40): r = U(.008, .02); q = T(r * 6); s = np.sin(2 * np.pi * U(700, 1900) * (q + q * q * 6)) * np.exp(-q / r); i = R.integers(n - len(q)); p = U(.1, .9); y[i:i + len(q)] += s[:, None] * [1 - p, p] * U(.3, 1)
    return y
laco("amb_campo", 26, [("wind", 0, 1., 0, 1800), ("birds", 20, .45, 900, 0), (grilo(4300, .5, .8), 0, .10, 0, 0)])
laco("amb_deserto", 26, [("wind", 4, 1., 0, 700), ("wind", 1, .28, 1400, 5000)], .15)
laco("amb_savana", 26, [("wind", 2, .55, 0, 1200), ("birds", 70, .35, 1400, 0), (grilo(5200, .28, .93), 0, .42, 0, 0), (grilo(3400, .7, .7), 0, .16, 0, 0)], .13)
laco("amb_fiorde", 28, [("waves", 10, 1., 0, 3500), ("wind", 3, .7, 120, 1600)])
laco("amb_castelo", 26, [("wind", 5, 1., 250, 1500), ("wind", 0, .7, 0, 350), (corvo, 0, .16, 0, 0)], .14)
laco("amb_mata", 28, [("birds", 40, .8, 700, 0), ("wind", 2, .8, 0, 1100), ("stream", 30, .22, 600, 5000)], .13)
laco("amb_sakura", 28, [("birds", 100, .8, 900, 0), ("stream", 60, .5, 400, 6000), ("wind", 6, .45, 0, 900)], .13)
laco("amb_neve", 26, [("wind", 1, 1., 380, 1900), ("wind", 6, .8, 0, 400)], .16)
laco("amb_garganta", 26, [("wind", 3, 1., 0, 600), ("wind", 0, .45, 700, 2600), ("stream", 90, .45, 0, 1400)], .17)
laco("amb_lago", 28, [("stream", 20, .30, 300, 2600), (pingos, 0, .35, 0, 0), ("wind", 4, .6, 0, 700), ("summer-night", 2, .14, 1500, 0)], .11)
