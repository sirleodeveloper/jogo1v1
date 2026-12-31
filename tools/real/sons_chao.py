"""Pisadas por tipo de chao, mato que farfalha, corte, rajada, trovao e respingo, feitos por codigo: python sons_chao.py [novos: so' areia e pedra]"""
import sys, subprocess, numpy as np
SR = 44100; O = "assets/audio/"; R = np.random.default_rng(21)
def filt(x, lo=0, hi=0, o=2):
    f = np.fft.rfftfreq(len(x), 1 / SR); g = np.ones_like(f)
    if lo: g /= np.sqrt(1 + (lo / np.maximum(f, 1e-3)) ** (2 * o))
    if hi: g /= np.sqrt(1 + (f / hi) ** (2 * o))
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))
nz = lambda n: R.standard_normal(int(n)); U = R.uniform; std = lambda x: x / max(x.std(), 1e-9)
def T(d): return np.arange(int(d * SR)) / SR
def add(y, x, t, a=1.):
    i = int(t * SR); m = min(len(x), len(y) - i)
    if m > 0: y[i:i + m] += x[:m] * a
def grains(y, n, t0, t1, lo, hi, d0, d1, amp, skew=1.):  # estalinhos: cada haste que raspa ou quebra
    for _ in range(int(n)):
        d = U(d0, d1); q = T(d * 5); g = std(filt(nz(len(q)), U(lo, (lo + hi) / 2), U((lo + hi) / 2, hi))) * np.exp(-q / d) * np.minimum(q * 2500, 1); add(y, g, t0 + (t1 - t0) * R.random() ** skew, amp * R.lognormal(-.3, .6))
def thump(y, f, d, a, t=0.): q = T(d * 5); add(y, np.sin(2 * np.pi * f * (q - .18 * q * q / d * .3)) * np.exp(-q / d) * np.minimum(q * 700, 1), t, a)
def hiss(y, t, d, lo, hi, a, rise=.25): q = T(d); e = np.minimum(q / (d * rise), 1) * np.clip((d - q) / (d * (1 - rise)), 0, 1) ** 1.6; add(y, std(filt(nz(len(q)), lo, hi, 1)) * e, t, a)
def bub(y, n, t0, t1, f0, f1, a):  # bolha: tom que sobe depressa
    for _ in range(int(n)): d = U(.006, .022); q = T(d * 5); f = np.exp(U(np.log(f0), np.log(f1))); add(y, np.sin(2 * np.pi * f * (q + q * q / d * .10)) * np.exp(-q / d) * np.minimum(q * 1500, 1), U(t0, t1), a * R.lognormal(0, .5))
def save(n, y, p=.75):
    y = filt(y, 45); y = np.tanh(y / np.abs(y).max() * 1.5); k = int(.012 * SR); y[-k:] *= np.linspace(1, 0, k); y *= p / np.abs(y).max()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "3", O + n + ".ogg"], input=(y * 32767).astype("<i2").tobytes(), check=True)
def velhos():
    for i in range(5):
        y = np.zeros(int(.42 * SR)); thump(y, U(75, 95), .030, .9); hiss(y, 0, U(.16, .24), 1400, 6500, .20); grains(y, 34, 0, .20, 1500, 7500, .002, .007, .16, 1.5); hiss(y, .13, .20, 2200, 8000, .07); save("step_grama_%d" % i, y)
        y = np.zeros(int(.50 * SR)); thump(y, U(62, 80), .040, 1.); hiss(y, 0, .11, 250, 1900, .42, .1); bub(y, 9, .02, .16, 260, 900, .22); hiss(y, U(.17, .22), .13, 500, 2600, .22, .6); bub(y, 14, .18, .36, 500, 1900, .10); grains(y, 14, .03, .30, 1800, 6000, .001, .003, .10); save("step_lama_%d" % i, y)
        y = np.zeros(int(.62 * SR)); hiss(y, 0, U(.28, .38), 450, 4800, .42, .12); thump(y, U(95, 130), .035, .6); bub(y, 26, .02, .34, 380, 1700, .17); grains(y, 40, .08, .50, 2200, 7500, .001, .003, .10); save("step_agua_%d" % i, y)
        y = np.zeros(int(.44 * SR)); thump(y, U(70, 88), .030, .55); hiss(y, 0, .20, 500, 3200, .26, .35); grains(y, 110, 0, .22, 700, 4600, .0015, .005, .19, .9); save("step_neve_%d" % i, y)
        y = np.zeros(int(.50 * SR)); f = U(120, 150)
        for m, a, d in ((1, 1., .055), (2.31, .55, .032), (4.1, .30, .018), (6.7, .16, .010)): thump(y, f * m * U(.97, 1.03), d, a)
        hiss(y, 0, .05, 900, 4200, .16, .05); q = T(.16); add(y, std(filt(np.where(R.random(len(q)) < .010, nz(len(q)), 0.), 500, 2400)) * np.sin(np.pi * q / .16), .10, .05); save("step_madeira_%d" % i, y)
        y = np.zeros(int(.60 * SR)); hiss(y, 0, U(.34, .5), 1700, 7500, .26, .4); grains(y, 46, .02, .42, 2000, 9000, .0015, .006, .15); save("mato_%d" % i, y, .6)
    for i in range(4): y = np.zeros(int(.34 * SR)); hiss(y, 0, .13, 2600, 9500, .30, .3); grains(y, 60, .02, .12, 2400, 9500, .0008, .003, .32); grains(y, 14, .12, .28, 1800, 6500, .002, .005, .10); save("corte_%d" % i, y, .7)
    for i in range(3):
        d = U(3.2, 4.2); q = T(d); e = np.sin(np.pi * (q / d) ** .8) ** 1.6; w = 1 + .25 * std(filt(nz(len(q)), .5, 4)); y = std(filt(nz(len(q)), 140, 700, 1)) * .55 * e * w + std(filt(nz(len(q)), 1500, 6000, 1)) * .30 * e ** 1.7 * w; save("rajada_%d" % i, y, .7)
        d = U(5., 6.5); q = T(d); y = np.zeros(len(q))
        for _ in range(9): t = d * .55 * R.random() ** 1.6; k = T(d - t); add(y, std(filt(nz(len(k)), 28, U(70, 190), 1)) * np.exp(-k / U(.5, 1.5)) * np.minimum(k * U(3, 14), 1), t, U(.4, 1.)); 
        save("trovao_%d" % i, y * np.clip((d - q) / 1.2, 0, 1), .85)
        y = np.zeros(int(.50 * SR)); hiss(y, 0, .09, 500, 3800, .32, .08); bub(y, 8, .01, .10, 280, 800, .20); grains(y, 26, .10, .44, 900, 4200, .0015, .004, .17); save("sangue_%d" % i, y, .7)
def novos():
    global R; R = np.random.default_rng(77)
    for i in range(5):
        y = np.zeros(int(.46 * SR)); thump(y, U(62, 78), .034, .55); hiss(y, 0, U(.18, .26), 900, 5200, .24, .3); grains(y, 150, 0, .26, 1600, 7000, .0008, .0025, .11, .8); hiss(y, .16, .22, 2600, 8000, .07, .5); save("step_areia_%d" % i, y)
        y = np.zeros(int(.40 * SR)); f = U(165, 215)
        for m, a, d in ((1, .8, .026), (2.7, .45, .012), (5.3, .22, .007)): thump(y, f * m * U(.96, 1.04), d, a)
        hiss(y, 0, .035, 700, 3600, .30, .04); hiss(y, .05, U(.10, .16), 1500, 5500, .07, .4); grains(y, 16, .01, .20, 2000, 8000, .0008, .003, .13, 1.4); save("step_pedra_%d" % i, y)
if len(sys.argv) < 2: velhos()
novos()
print("ok")
