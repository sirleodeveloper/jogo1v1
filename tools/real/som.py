"""Base dos sons em camadas: abre gravacoes, recorta, empilha, nivela e grava. Usada por sons_luta.py e sons_corpo.py."""
import glob, os, subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt, resample_poly
R = 44100
RAW, OLD, OUT = sys.argv[1:4]
ONLY = sys.argv[4:]
rng = np.random.default_rng(19)
_c = {}


def load(name):
    if name not in _c:
        base = OLD if name.startswith("old:") else RAW
        f = sorted(glob.glob(os.path.join(base, name.replace("old:", ""))))
        assert len(f) >= 1, name
        b = subprocess.run(["ffmpeg", "-v", "error", "-i", f[0], "-ac", "1", "-ar", str(R), "-f", "f32le", "-"], capture_output=True).stdout
        x = np.frombuffer(b, np.float32).astype(float)
        e = np.convolve(x * x, np.ones(220) / 220, "same")
        a = np.argmax(e > e.max() * 0.004) # o som comeca sem silencio antes
        _c[name] = x[max(0, a - 90):]
    return _c[name]


def band(x, lo=0, hi=0, o=2):
    if lo: x = sosfilt(butter(o, lo, "high", fs=R, output="sos"), x)
    if hi: x = sosfilt(butter(o, hi, "low", fs=R, output="sos"), x)
    return x


def level(x, n=882):
    e = np.sqrt(np.convolve(x * x, np.ones(n) / n, "same"))
    return e.max() + 1e-9


def pick(x, dur, k, lo=250, hi=5000):
    """o k-esimo melhor trecho de uma gravacao longa, comecando no ataque"""
    m = band(x, lo, hi); n = 441
    e = np.sqrt(np.mean(m[: len(m) // n * n].reshape(-1, n) ** 2, 1))
    w = int(dur * 100); s = np.convolve(e, np.ones(w), "valid") if len(e) > w else e[:1]
    for _ in range(k + 1):
        i = int(s.argmax()); s[max(0, i - w * 2 // 3): i + w * 2 // 3] = -1
    return x[i * n:]


def layer(name, db, pitch=1.0, lo=0, hi=0, start=0.0, dur=0.0, fi=0.001, fo=0.03, seg=None, rev=False, bend=0.0):
    x = load(name)
    if seg is not None: x = pick(x, dur, seg)
    x = x[int(start * R):]
    n = int((dur or 9) * R * pitch * (1 + abs(bend))) + 10
    x = x[:n]
    t = np.arange(int(len(x) / pitch)) / R
    sp = pitch * (1 + bend * (t / max(t[-1], 1e-6) - 0.5)) # bend: o tom sobe ou desce ao longo do som
    x = np.interp(np.cumsum(sp) - sp[0], np.arange(len(x)), x, right=0)
    if dur: x = x[: int(dur * R)]
    if rev: x = x[::-1]
    x = band(x, lo, hi)
    x = x * np.minimum(1, np.arange(len(x)) / max(1, fi * R)) * np.minimum(1, np.arange(len(x))[::-1] / max(1, fo * R)) ** 1.5
    return x / level(x) * 10 ** (db / 20)


def mix(L, tail=0.0):
    o = np.zeros(int(4 * R))
    for l in L:
        at = int(l[1] * R); x = layer(l[0], l[2], **(l[3] if len(l) > 3 else {}))
        o[at: at + len(x)] += x[: len(o) - at]
    if tail: # o lugar devolve um pouco: ar livre, sem eco de sala
        n = int(0.22 * R); h = rng.normal(0, 1, n) * np.exp(-np.arange(n) / (0.05 * R)); h = band(h, 300, 3200); h /= np.sqrt((h * h).sum())
        w = np.fft.irfft(np.fft.rfft(o, 2 * len(o)) * np.fft.rfft(h, 2 * len(o)))[: len(o)]
        o += np.roll(w, int(0.012 * R)) * tail
    return o


def save(name, x, rms, drive=1.0, n=2205, q=3):
    x = band(x, 45)
    x = x / level(band(x, 190, 7000), n) * 10 ** (rms / 20) # 50 ms mais fortes no nivel pedido, medidos na faixa que o alto-falante do celular reproduz
    x = np.tanh(x * drive) / drive if drive else x # segura o pico sem estalar
    pk = np.abs(x).max()
    if pk > 0.97: x *= 0.97 / pk
    e = np.convolve(x * x, np.ones(441) / 441, "same") ** 0.5
    end = np.where(e > 10 ** (-58 / 20))[0][-1] + 1
    x = x[:end]; k = min(len(x), int(0.03 * R)); x[-k:] *= np.linspace(1, 0, k)
    f = os.path.join(OUT, name + ".ogg")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-c:a", "libvorbis", "-q:a", str(q), f], input=x.astype(np.float32).tobytes(), check=True)


def want(k): return not ONLY or k in ONLY
def j(a, b): return float(rng.uniform(a, b))
