"""Ambientes novos, feitos por codigo: python sons.py. amb_chuva (chuva na copa, pingos nas folhas e nas pocas) e amb_ponte (vento da garganta + corda e madeira rangendo)."""
import subprocess, numpy as np
SR = 44100; D = 34; N = D * SR; R = np.random.default_rng(9); O = "assets/audio/"
def filt(x, lo=0, hi=0, o=2):
    f = np.fft.rfftfreq(len(x), 1 / SR); g = np.ones_like(f)
    if lo: g /= np.sqrt(1 + (lo / np.maximum(f, 1e-3)) ** (2 * o))
    if hi: g /= np.sqrt(1 + (f / hi) ** (2 * o))
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))
nz = lambda n=N: R.standard_normal(n); std = lambda x: x / x.std(); slow = lambda k: std(filt(nz(), .02, .25)) * k + 1
def loop(x, s=3): n = s * SR; w = np.linspace(0, 1, n); y = x[:-n].copy(); y[:n] = y[:n] * np.sqrt(w) + x[-n:] * np.sqrt(1 - w); return y
def save(n, x, p): x = loop(x); x = np.tanh(x / np.abs(x).max() * 1.6); x *= p / np.abs(x).max(); subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "2", O + n + ".ogg"], input=(x * 32767).astype("<i2").tobytes(), check=True)
def drops(rate, f0, f1, dec, amp):  # pingo = estalo curto com um tom que cai
    y = np.zeros(N + SR)
    for t in np.sort(R.uniform(0, D, int(rate * D))):
        n = int(SR * dec * 5); q = np.arange(n) / SR; f = np.exp(R.uniform(np.log(f0), np.log(f1))); i = int(t * SR); y[i:i + n] += np.sin(2 * np.pi * f * (q + .25 * q * q / dec)) * np.exp(-q / dec) * np.minimum(q * 3000, 1) * amp * R.lognormal(0, .7)
    return y[:N]
chuva = std(filt(nz(), 700, 5200, 1)) * .50 * slow(.10) + std(filt(nz(), 120, 700, 1)) * .30 * slow(.14) + drops(260, 1500, 5200, .0030, .55) + drops(45, 700, 1900, .008, .75) + drops(5, 420, 900, .028, .8)
save("amb_chuva", chuva, .62)
v = np.frombuffer(subprocess.run(["ffmpeg", "-loglevel", "error", "-i", O + "amb_colina.ogg", "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout, "<f4").astype(float)
v = np.tile(v, 2)[:N]; g = std(filt(v, 60, 1400)) * .9 + std(filt(nz(), 180, 420)) * .28 * np.clip(slow(.7), 0, 3)
def range_(d, f):  # atrito que agarra e solta: pulsos irregulares passando pela madeira
    n = int(d * SR); q = np.arange(n) / n; hz = f * (1 + .5 * np.sin(np.pi * q)) * (1 + .06 * std(filt(nz(n), 2, 30))); p = np.diff(np.floor(np.cumsum(hz) / SR), prepend=0) * R.lognormal(0, .4, n); y = np.zeros(n)
    for c, b, a in ((380, .010, 1.), (840, .006, .6), (1500, .003, .35)): k = np.arange(int(b * 6 * SR)) / SR; y += np.convolve(p, np.sin(2 * np.pi * c * k) * np.exp(-k / b))[:n] * a
    return y * np.sin(np.pi * q) ** .7
t = 1.5
while t < D - 2: x = range_(R.uniform(.35, 1.1), R.uniform(28, 75)); i = int(t * SR); m = min(len(x), N - i); g[i:i + m] += x[:m] / np.abs(x).max() * R.uniform(.35, 1.0); t += R.uniform(1.6, 4.6)
save("amb_ponte", g, .62)
