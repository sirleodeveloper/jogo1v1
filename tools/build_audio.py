#!/usr/bin/env python3
"""Sons e musicas originais, sintetizados aqui (nenhuma amostra externa). Uso: build_audio.py <assets/audio>"""
import numpy as np, sys, subprocess, os
from concurrent.futures import ProcessPoolExecutor
OUT = sys.argv[1]; SR = 44100
R = np.random.default_rng(11)
T = lambda d: np.arange(int(d * SR)) / SR
noise = lambda d: R.standard_normal(int(d * SR))


def filt(x, lo, hi, order=2):
    f = np.fft.rfftfreq(len(x), 1 / SR); X = np.fft.rfft(x)
    g = np.ones_like(f)
    if lo: g *= 1 / np.sqrt(1 + (lo / np.maximum(f, 1e-3)) ** (2 * order))
    if hi: g *= 1 / np.sqrt(1 + (f / hi) ** (2 * order))
    return np.fft.irfft(X * g, len(x))


def norm(x, p=.89): return x / (np.abs(x).max() + 1e-9) * p


def verb(x, d=1.2, wet=.2, tail=True):
    n = int(d * SR); ir = R.standard_normal(n) * np.exp(-np.arange(n) / SR * 5.5 / d); ir = filt(ir, 200, 5000)
    ir /= np.sqrt((ir ** 2).sum()); L = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, L) * np.fft.rfft(ir, L), L) * wet; y[:len(x)] += x
    return y if tail else y[:len(x)]


def save(name, x, q=4):
    x = np.clip(x, -1, 1); st = x.ndim == 2
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2" if st else "1", "-i", "-", "-c:a", "libvorbis", "-q:a", str(q), f"{OUT}/{name}.ogg"], input=(x * 32767).astype("<i2").tobytes(), check=True)


def whoosh(d, f0, f1, g):
    t = T(d); n = noise(d); out = np.zeros_like(t); env = np.sin(np.pi * np.clip(t / d, 0, 1) ** .7) ** 2.2
    k = 7
    for i in range(k):
        c = f0 * (f1 / f0) ** (i / (k - 1)); w = np.exp(-((t / d - (i + .5) / k) / .16) ** 2)
        out += filt(n, c * .6, c * 1.7) * w
    return norm(out * env, g)


def metal(d, base, parts, decay, bright=1.):
    t = T(d); x = np.zeros_like(t)
    for r, a in parts:
        f = base * r * (1 + R.normal(0, .002)); x += a * np.sin(2 * np.pi * f * t + R.random() * 6) * np.exp(-t * decay * (.5 + r * .22))
    hit = filt(noise(d), 1800, 12000) * np.exp(-t * 70) * bright
    return x * np.minimum(1, t * 900) + hit * 1.6


P = [(1, .5), (1.41, .8), (2.09, 1.), (2.56, .7), (3.43, .8), (4.21, .5), (5.37, .45), (6.8, .3), (8.3, .2)]


def boom(d, f, k=9, sweep=1.6):
    t = T(d); return np.sin(2 * np.pi * (f * t + f * sweep / 30 * (1 - np.exp(-t * 30)))) * np.exp(-t * k)


def pad(x, n): return np.pad(x, (0, max(0, n - len(x))))[:max(n, len(x))]


def sfx():
    for i, (d, a, b, g) in enumerate([(.24, 1500, 3800, .55), (.32, 900, 2400, .65), (.46, 420, 1300, .8)]): save(f"whoosh_{i}", whoosh(d, a, b, g))
    for i, b in enumerate([720, 610, 830]): save(f"clang_{i}", norm(verb(metal(.9, b, P, 9), .9, .14), .8))
    save("parry", norm(verb(metal(1.6, 1180, P, 4.2, 1.4), 1.6, .25), .85))
    x = metal(.5, 430, P, 20, .8); x += boom(.5, 95, 14) * 1.4; save("block", norm(x, .8))
    x = metal(.9, 300, P, 12, 1.5) + boom(.9, 60, 7) * 2 + filt(noise(.9), 200, 2500) * np.exp(-T(.9) * 14); save("guard_break", norm(verb(x, 1., .2), .9))
    t = T(.35); save("hit", norm(filt(noise(.35), 700, 6500) * np.exp(-t * 26) + boom(.35, 120, 18) * 1.2, .8))
    t = T(1.6); x = filt(noise(1.6), 500, 7000) * np.exp(-t * 17) * 1.1 + boom(1.6, 48, 3.2, 3.) * 1.5 + pad(whoosh(.3, 3000, 700, .5), len(t)); save("fatal", norm(verb(x, 1.8, .22), .95))
    for i in range(3):
        t = T(.13); save(f"step_{i}", norm(filt(noise(.13), 90, 900 + 250 * i) * np.exp(-t * 42) * np.minimum(1, t * 300), .5))
    save("dodge", whoosh(.26, 500, 1100, .5))
    save("fall", norm(boom(.5, 62, 11) * 1.4 + filt(noise(.5), 60, 700) * np.exp(-T(.5) * 13), .85))
    t = T(.7); save("draw", norm(filt(noise(.7), 2500, 9000) * np.clip(t / .35, 0, 1) ** 2 * np.exp(-np.maximum(0, t - .35) * 16) + pad(metal(.35, 1500, P, 12, .2) * .12, len(t)), .5))
    t = T(.09); save("ui_tap", norm(np.sin(2 * np.pi * 620 * t) * np.exp(-t * 55) + filt(noise(.09), 800, 4000) * np.exp(-t * 90) * .5, .4))
    x = pluck(392, .5) + np.r_[np.zeros(int(.08 * SR)), pluck(587, .5)][:int(.5 * SR)]; save("ui_ok", norm(x, .5))
    x = np.zeros(int(2.2 * SR))
    for i, f in enumerate([293.7, 440, 587.3, 740]): a = pluck(f, 1.8); s = int(i * .11 * SR); x[s:s + len(a)] += a
    save("win", norm(verb(x, 1.5, .25), .8))
    x = np.zeros(int(2.4 * SR))
    for i, f in enumerate([293.7, 261.6, 220]): a = pluck(f, 1.9); s = int(i * .2 * SR); x[s:s + len(a)] += a
    save("lose", norm(verb(x, 1.5, .3), .75))
    x = boom(1.3, 74, 5, 2.) + filt(noise(1.3), 100, 1500) * np.exp(-T(1.3) * 45) * .5; save("drum", norm(verb(x, 1.4, .2), .9))
    t = T(.5); x = filt(noise(.5), 500, 2600) * (np.sin(np.pi * t / .5) ** 2) * (1 + .3 * np.sin(2 * np.pi * 8 * t)); save("tired", norm(x, .35))


def pluck(f, d, bright=.5, damp=.996):
    n = int(d * SR); N = SR / f; L = int(N); fr = N - L
    b = R.uniform(-1, 1, L + 2); k = max(1, int((1 - bright) * 6)); b = np.convolve(np.tile(b, 3), np.ones(k) / k, "same")[L + 2:2 * (L + 2)]
    out = np.zeros(n + L + 2); out[:L + 2] = b; i = L + 2; dm = damp ** (110 / max(f, 80) * 1.0)
    dm = min(dm, .9995)
    while i < len(out):
        m = min(L, len(out) - i); idx = np.arange(i, i + m) - L
        out[i:i + m] = dm * ((1 - fr) * .5 * (out[idx] + out[idx - 1]) + fr * .5 * (out[idx - 1] + out[idx - 2])); i += m
    out = out[L + 2:]
    out *= np.minimum(1, np.arange(n) / 60) * np.minimum(1, (n - np.arange(n)) / 2500)
    return filt(out, 70, 6500)


NOTE = {n: i for i, n in enumerate(["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"])}
hz = lambda s: 440 * 2 ** ((NOTE[s[:-1]] + 12 * (int(s[-1]) + 1) - 69) / 12)
_c = {}


def track(name, bpm, bars, chords, pick, melody, perc, pad_a, swell=.0):
    """pick: corda/tempo em colcheias; mistura em laco perfeito (a cauda volta para o inicio)"""
    beat = 60 / bpm; ln = int(bars * 4 * beat * SR); mix = np.zeros((ln, 2))
    def put(x, t, g, pan):
        s = int((t + R.normal(0, .004)) * SR) % ln; i = (np.arange(len(x)) + s) % ln
        np.add.at(mix[:, 0], i, x * g * np.cos(pan)); np.add.at(mix[:, 1], i, x * g * np.sin(pan))
    def pl(n, d, b):
        k = (n, round(d, 2), b)
        if k not in _c: _c[k] = pluck(hz(n), d, b)
        return _c[k]
    for b in range(bars):
        ch = chords[b % len(chords)]
        for e, st in enumerate(pick[b % len(pick)]):
            if st is None: continue
            for q in (st if isinstance(st, tuple) else (st,)):
                put(pl(ch[q % len(ch)], 2.4, .45), (b * 4 + e * .5) * beat, .30 if q else .42, .65 + .05 * q)
        if pad_a:
            t = T(4.6 * beat); env = np.sin(np.pi * np.clip(t / t[-1], 0, 1)) ** .8; x = np.zeros_like(t)
            for n in ch[1:4]:
                f = hz(n)
                for dt in (-.12, .1): x += np.sin(2 * np.pi * (f + dt * 3) * t + .6 * np.sin(2 * np.pi * f * t)) * .3
            put(filt(x * env, 120, 1500), b * 4 * beat, pad_a, .9)
    for (t, n, d) in melody: put(pl(n, min(3., d * beat + 1.2), .7), t * beat, .40, .95)
    if perc:
        lowd = boom(.7, 66, 8, 1.8) + filt(noise(.7), 80, 900) * np.exp(-T(.7) * 40) * .4
        rim = filt(noise(.12), 900, 5000) * np.exp(-T(.12) * 60); shk = filt(noise(.07), 4500, 12000) * np.sin(np.pi * T(.07) / .07)
        for b in range(bars):
            for e, c in enumerate(perc[b % len(perc)]):
                t = (b * 4 + e * .25) * beat
                if c in "Bb": put(lowd, t, .55 if c == "B" else .32, .785)
                if c == "r": put(rim, t, .22, .6)
                if c in "s": put(shk, t, .08, 1.0)
    w = verb(np.r_[mix.mean(1), mix.mean(1)], 2.2, .18, False)[ln:] - mix.mean(1); mix += w[:, None]
    save(name, norm(np.tanh(mix * 1.1), .8), 4)


def music(which):
    if which == "menu":
        A = [["D2", "A2", "D3", "F#3", "A3", "E4"], ["B1", "F#2", "B2", "D3", "F#3", "C#4"], ["G2", "D3", "G3", "B3", "D4", "F#4"], ["A2", "E3", "A3", "B3", "E4", "A4"]]
        pk = [[0, 2, 3, 4, 5, 4, 3, 2], [0, 2, 3, 5, 4, 3, 2, 3], [0, 1, 3, 4, 5, 3, 4, 2], [0, 2, 4, 3, 5, 4, 3, 1]]
        m = [(16, "F#4", 2), (18, "E4", 1), (19, "D4", 1), (20, "F#4", 3), (24, "B4", 2), (26, "A4", 1), (27, "F#4", 1), (28, "E4", 4), (32, "D4", 1), (33, "E4", 1), (34, "F#4", 2), (36, "A4", 2), (38, "F#4", 2), (40, "G4", 1.5), (41.5, "F#4", .5), (42, "E4", 2), (44, "E4", 4)]
        track("music_menu", 84, 16, A, pk, m, None, .05)
    if which == "duel_a":
        A = [["D2", "A2", "D3", "F3", "A3"], ["D2", "A2", "D3", "E3", "A3"], ["A#1", "F2", "A#2", "D3", "F3"], ["C2", "G2", "C3", "E3", "G3"]]
        pk = [[(0, 1), None, 2, 0, None, 3, 2, 1], [(0, 1), None, 2, 0, 3, None, 4, 2]]
        m = [(32, "D4", 1), (33, "F4", 1), (34, "E4", 1), (35, "C4", 1), (36, "D4", 3), (40, "F4", 1), (41, "D4", 1), (42, "A#3", 2), (44, "C4", 1), (45, "E4", 1), (46, "G4", 2), (48, "A4", 2), (50, "G4", 1), (51, "F4", 1), (52, "E4", 2), (54, "D4", 2)]
        track("music_duel_a", 116, 16, A, pk, m, ["B..sr.s.b.B.r.s.", "B..sr.s.b.bsr.rs"], .05)
    if which == "duel_b":
        A = [["E2", "B2", "E3", "G3", "B3"], ["C2", "G2", "E3", "G3", "C4"], ["G2", "D3", "G3", "B3", "D4"], ["D2", "A2", "D3", "F#3", "A3"]]
        pk = [[0, 2, None, (0, 3), 2, None, 4, 3], [0, None, 2, (0, 3), None, 2, 3, 4]]
        m = [(16, "B4", 1.5), (17.5, "A4", .5), (18, "G4", 2), (20, "E4", 3), (24, "D4", 1), (25, "G4", 1), (26, "B4", 2), (28, "A4", 3), (40, "E4", 1), (41, "G4", 1), (42, "A4", 1), (43, "B4", 1), (44, "C5", 2), (46, "B4", 2), (48, "G4", 3), (52, "F#4", 2), (54, "D4", 2)]
        track("music_duel_b", 104, 16, A, pk, m, ["B.s.r.sb..B.r.s.", "B.s.r.sb.bB.r.rr"], .05)
    if which == "amb":
        d = 14.; t = T(d); n = int(d * SR); f = 1 / d
        def loopn(lo, hi): return filt(noise(d), lo, hi)
        lfo = lambda k, ph: .6 + .4 * np.sin(2 * np.pi * f * k * t + ph)
        def put(x, s, c, k):
            a = int(s * SR) % n; m = min(len(c), n - a); x[a:a + m] += c[:m] * k; x[:len(c) - m] += c[m:] * k
        def birds(x, m, k, lo, hi):
            for _ in range(m):
                s = R.uniform(0, d); f0 = R.uniform(lo, hi)
                for j in range(R.integers(2, 6)):
                    tt = T(.09); put(x, s + j * .13, np.sin(2 * np.pi * (f0 * tt + 500 * np.sin(tt * 40) / 40 * 3)) * np.sin(np.pi * tt / .09), k)
        def fire(k):
            x = loopn(120, 700) * lfo(3, .4) * .22
            for _ in range(150):
                q = T(.03); put(x, R.uniform(0, d), filt(noise(.03), 900, 7000) * np.exp(-q * R.uniform(120, 400)), R.uniform(.1, .7) ** 2)
            return x * k
        def owl(x, s, k):
            for j, (a, l) in enumerate(((0, .22), (.42, .16), (.62, .55))):
                tt = T(l); put(x, s + a, np.sin(2 * np.pi * (395 * tt - 12 * tt ** 2)) * np.sin(np.pi * tt / l) ** 1.3, k)
        wind = lambda: loopn(150, 900) * lfo(1, 0) * lfo(3, 1)
        x = wind() * .35 + fire(.8); birds(x, 5, .10, 2200, 3200)
        for s in (3.1, 3.55, 9.8):  # martelo na bigorna, longe
            q = T(.5); put(x, s, filt(sum(np.sin(2 * np.pi * h * q) for h in (1240, 2310, 3370)) * np.exp(-q * 11), 600, 3000), .05)
        save("amb_vila", norm(x, .45), 3)
        x = wind() * .5 + loopn(2500, 7000) * lfo(2, 2) * .10; birds(x, 14, .25, 2300, 3900); save("amb_floresta", norm(x, .5), 3)
        x = wind() * .30 + fire(1.); owl(x, 6.5, .06); save("amb_castelo", norm(x, .45), 3)
        x = loopn(80, 700) * lfo(2, 0) ** 2 * .8 + loopn(800, 4000) * lfo(2, .7) ** 4 * .30 + fire(.5); owl(x, 2.2, .12); owl(x, 9.4, .08); save("amb_ruinas", norm(x, .45), 3)
        x = wind() * .8 + loopn(1500, 6000) * lfo(1, 1) * lfo(2, 0) * .16; birds(x, 5, .10, 2800, 4300)
        for _ in range(26):  # grilos na relva
            s = R.uniform(0, d)
            for j in range(6): q = T(.03); put(x, s + j * .055, np.sin(2 * np.pi * 4300 * q) * np.sin(np.pi * q / .03), .035)
        save("amb_campo", norm(x, .5), 3)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor(4) as ex:
        fs = [ex.submit(sfx)] + [ex.submit(music, w) for w in ("menu", "duel_a", "duel_b", "amb")]
        [f.result() for f in fs]
