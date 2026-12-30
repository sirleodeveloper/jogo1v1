#!/usr/bin/env python3
"""Monta os sons do jogo a partir de gravações reais (CC0, mais um taiko CC-BY). Fontes e autores em assets/audio/CREDITOS.md.
Uso: build_audio.py <pasta com as gravações> <assets/audio>. A música do menu é composta e tocada aqui, por código."""
import glob, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np
SRC, OUT = sys.argv[1], sys.argv[2]; SR = 44100
R = np.random.default_rng(5)
C = f"{SRC}/oga/effect/150-combat-sound-effects/150gameeffectsounds/01_combat_melee/"
M = f"{SRC}/oga/effect-8/medieval-sound-effects-weapon-impacts/medieval_sfx_weapon_on_weapon_"
A = f"{SRC}/oga/effect-11/fantasy-weapons-and-apparel-sfx-library/weapons-apparel/sfx/"
B = f"{SRC}/oga/effect-12/swish-bamboo-stick-weapon-swhoshes/swoshes/swosh-"
V = f"{SRC}/oga/effect-12/15-vocal-male-strainhurtpainjump-sounds/slightscreams/slightscream-"
F = f"{SRC}/issen/audio/sfx/"
K = f"{SRC}/kenney"


def rd(p, ch=1):
    g = sorted(glob.glob(p, recursive=True))
    if not g: raise SystemExit("falta " + p)
    x = np.frombuffer(subprocess.run(["ffmpeg", "-loglevel", "error", "-i", g[0], "-ac", str(ch), "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout, "<f4").astype(float)
    return x.reshape(-1, 2) if ch == 2 else x


def filt(x, lo=0, hi=0, o=2):
    f = np.fft.rfftfreq(len(x), 1 / SR); g = np.ones_like(f)
    if lo: g /= np.sqrt(1 + (lo / np.maximum(f, 1e-3)) ** (2 * o))
    if hi: g /= np.sqrt(1 + (f / hi) ** (2 * o))
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))


def cut(x, a, b, fin=.002, fout=.05):
    y = x[int(max(0, a) * SR):int(b * SR)].copy(); i, o = int(fin * SR) + 1, min(len(y), int(fout * SR) + 1)
    y[:i] *= np.linspace(0, 1, i); y[-o:] *= np.linspace(1, 0, o) ** 1.5; return y


def head(x, th=.12):  # tira o silêncio antes do som: o golpe tem que soar no quadro certo
    i = int(np.argmax(np.abs(x) > th * np.abs(x).max())); return x[max(0, i - 60):]


def pitch(x, k): return np.interp(np.arange(0, len(x) - 1, k), np.arange(len(x)), x)
def norm(x, p=.9): return x / (np.abs(x).max() + 1e-9) * p


def mix(*l):  # (som, volume, atraso)
    n = max(int(d * SR) + len(x) for x, _, d in l); y = np.zeros(n)
    for x, v, d in l: i = int(d * SR); y[i:i + len(x)] += x * v
    return y


def air(x, wet=.10, d=.9, hi=3200):  # ar livre: pouca volta, sem brilho de salão
    n = int(d * SR); ir = filt(R.standard_normal(n) * np.exp(-np.arange(n) / SR * 6.5 / d), 250, hi); ir /= np.sqrt((ir ** 2).sum())
    L = len(x) + n; y = np.fft.irfft(np.fft.rfft(x, L) * np.fft.rfft(ir, L), L) * wet; y[:len(x)] += x; return y


def soft(x, k=1.6): return np.tanh(x * k) / np.tanh(k)  # segura o pico sem estalar


def save(n, x, q=4, p=.9):
    x = norm(x, p); st = x.ndim == 2
    o = min(len(x), 800); w = np.linspace(1, 0, o)
    if not n.startswith(("amb_", "music_")): x[-o:] *= w[:, None] if st else w
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2" if st else "1", "-i", "-", "-c:a", "libvorbis", "-q:a", str(q), f"{OUT}/{n}.ogg"], input=(x * 32767).astype("<i2").tobytes(), check=True)


def rustle(d, k=9): t = np.arange(int(d * SR)) / SR; return filt(R.standard_normal(len(t)), 900, 5200) * np.exp(-t * k) * (0.5 + .5 * np.abs(filt(R.standard_normal(len(t)), 0, 40)) * 12)
def loop(x, f=3.0):  # emenda o fim no começo
    n = int(f * SR); w = np.linspace(0, 1, n); w = w[:, None] if x.ndim == 2 else w
    y = x[:-n].copy(); y[:n] = y[:n] * np.sqrt(w) + x[-n:] * np.sqrt(1 - w); return y


def steel():
    nk = rd(M + "1*/Norse Sword Katana Blade on Blade.wav"); sk = rd(M + "1*/Sabre Katana Blade on Blade.wav"); sn = rd(M + "1*/Sabre Norse Sword Blade on Blade.wav")
    body = [norm(filt(head(rd(C + f"impact_punch_medium_00{i}*")), 60, 420)) for i in range(5)]
    hits = [(nk, 2.86, .95), (sk, 1.82, .8), (nk, 13.86, .95), (sk, 9.49, .78), (sn, 11.48, .95), (nk, 18.13, .7)]
    for i, (x, a, d) in enumerate(hits):
        h = norm(filt(cut(x, a - .004, a + d, fout=.35), 220, 11000))
        save(f"clang_{i}", soft(air(mix((h, 1, 0), (body[i % 5], .40, 0)), .09)))
    hl = rd(M + "2*/Spear Sabre Blade on Hilt.wav"); ah = rd(M + "1*/Axe Sabre Blade on Hilt.wav")
    for i, (x, a, d) in enumerate([(hl, 1.38, .5), (ah, 1.08, .5), (hl, 3.03, .5), (ah, 2.08, .5)]):  # guarda: seco, pesado, no cabo
        h = norm(filt(cut(x, a - .004, a + d, fout=.3), 160, 7500))
        save(f"block_{i}", soft(air(mix((h, .85, 0), (norm(filt(head(rd(C + f'impact_punch_heavy_00{i}*')), 50, 500)), .75, 0)), .07), 1.9))
    un = [rd(A + f"seax-unsheathe-0{i}.wav") for i in (1, 3)]; dr = rd(F + "sword_draw__freesound_395364.mp3")
    for i, (x, a) in enumerate([(sk, 4.25), (sk, 12.28), (sn, 14.23)]):  # aparada: o ferro escorrega e canta
        h = norm(filt(cut(x, a - .004, a + 1.3, fout=.8), 350, 13000)); s = norm(filt(cut(dr, .2 + .1 * i, .75 + .1 * i, fout=.3), 1200, 12000))
        save(f"parry_{i}", soft(air(mix((h, 1, 0), (s, .42, .03), (body[i], .25, 0)), .14, 1.3)))
    h = norm(cut(ah, 2.655, 3.35, fout=.4)); g = norm(cut(sk, 5.735, 6.5, fout=.4))
    save("guard_break", soft(air(mix((h, 1, 0), (g, .7, .05), (norm(head(rd(C + "impact_punch_heavy_000*"))), .9, 0)), .12), 2))
    x = rd(F + "sword_draw__freesound_320521.mp3"); save("draw", air(cut(x, .0, 1.4, fout=.6), .1), p=.7)
    x = rd(A + "seax-sheathe-05.wav"); save("sheathe", air(head(x), .06), p=.7)
    k = [rd(f"{SRC}/oga/effect-9/metal-impact-sounds/clink{n}.wav") for n in ("1_0", "2", "3")]  # espada na terra: baque, tilinta curto, mato
    low = lambda i, q: norm(filt(pitch(head(k[i]), q), 300, 6000))
    save("sword_drop", air(mix((norm(filt(body[2], 60, 300)), .8, 0), (low(2, .62), .7, 0), (low(0, .7), .42, .11), (low(1, .8), .22, .19), (rustle(.3), .25, 0)), .06), p=.75)


def wind():
    t = norm(filt(head(rd(F + "sword_slash__freesound_370204.mp3"), .05), 1500, 9000)); f = [norm(head(rd(F + f"whoosh_fast__freesound_{n}.mp3"), .06)) for n in (394877, 523230)]
    sets = {0: ([15, 17, 21], 1.12, .30, .24), 1: ([10, 11, 16], 1.0, .24, .32), 2: ([3, 5, 13], .84, .16, .46)}  # leve corta fino; pesada empurra o ar
    for w, (ids, k, hiss, body) in sets.items():
        for i, n in enumerate(ids):
            a = norm(filt(pitch(head(rd(B + f"{n:02d}.flac"), .05), k), 90, 6500)); d = len(a) / SR
            b = pitch(f[i % 2], k); b = cut(b, 0, min(len(b) / SR, d + .15), fout=.12); u = cut(pitch(t, k), 0, min(.32, d), .02, .1)
            save(f"whoosh_{w}_{i}", air(mix((a, 1, 0), (b, body, 0), (u, hiss, .02)), .05), p=.85)
    for i in range(3):
        c = norm(head(rd(f"{K}/**/cloth_{i + 1}.ogg"))); s = norm(filt(head(rd(A + f"boots-leather-jump-0{i + 1}.wav")), 60, 2500))
        save(f"dodge_{i}", mix((c, .7, 0), (s, .55, .04), (rustle(.35, 12), .30, .03)), p=.75)
    for i in range(4):
        s = norm(filt(cut(head(rd(A + f"boots-leather-step-0{i + 1}.wav")), 0, .35, fout=.15), 50, 3200)); save(f"step_{i}", mix((s, 1, 0), (rustle(.16, 26), .30, .01)), p=.75)


def flesh():
    kn = [norm(head(rd(C + f"knife_slice{n}*"))) for n in ("_", "2_")]; sl = norm(head(rd(F + "sword_slash__freesound_441666.mp3")))
    wet = [norm(filt(head(rd(f"{SRC}/oga/effect-8/fleshy-bone-breaksnap-sfx/wet_breaks/Wet Break {i}.wav")), 80, 5200)) for i in range(1, 11)]
    med = [norm(head(rd(C + f"impact_punch_medium_00{i}*"))) for i in range(5)]; hv = [norm(head(rd(C + f"impact_punch_heavy_00{i}*"))) for i in range(5)]
    for i in range(3):
        save(f"hit_{i}", soft(air(mix((kn[i % 2], .55, 0), (med[i], .9, .005), (wet[[2, 4, 8][i]], .40, .02)), .05), 1.8))
        save(f"fatal_{i}", soft(air(mix((cut(sl, 0, .6, fout=.3), .45, 0), (kn[(i + 1) % 2], .55, .01), (hv[i], 1, .01), (wet[[0, 3, 7][i]], .70, .03), (pitch(wet[[6, 1, 5][i]], .8), .35, .20)), .08), 2))
        # corpo no chão: joelho, depois o peso todo
        lk = norm(head(rd(f"{K}/**/drop_leather.ogg")))
        save(f"knee_{i}", mix((filt(med[i + 1], 40, 700), .9, 0), (filt(lk, 80, 2500), .35, .01), (rustle(.3, 13), .25, 0)), p=.7)
        save(f"body_{i}", soft(mix((filt(pitch(hv[i + 1], .80), 35, 600), 1, 0), (filt(med[i], 50, 900), .6, .07), (norm(head(rd(f"{K}/**/cloth_{i + 1}.ogg"))), .30, .02), (rustle(.6, 7), .40, 0)), 1.7), p=.85)


def voice():
    v = lambda n: norm(filt(head(rd(V + f"{n:02d}.flac")), 90, 6000))
    for i, n in enumerate([1, 3, 8, 11]): save(f"effort_{i}", pitch(v(n), .94), p=.7)
    for i, n in enumerate([4, 7, 9, 13]): save(f"hurt_{i}", air(pitch(v(n), .92), .05), p=.85)
    P = f"{SRC}/oga/effect-9/pain-sounds-by-emopreben/painsounds/Painsounds v2 - Track "
    for i, n in enumerate([3, 4, 6]): save(f"death_{i}", air(pitch(norm(filt(head(rd(P + f"{n} *")), 80, 5000)), .90), .07), p=.85)
    b = rd(f"{SRC}/oga/effect-10/breathing-tired/breathing tired.wav"); save("tired", cut(filt(b, 150, 6000), 0, 2.4, .08, .5), p=.6)


def misc():
    tk = rd(F + "taiko__freesound_95624.mp3"); on = [2.56, 4.72, 6.86]
    h = [norm(filt(cut(tk, a - .01, a + 2.0, fout=1.2), 30, 1800)) for a in on]
    dr = norm(filt(rd(f"{SRC}/oga/effect-4/droning-sound-effects/drone56.wav")[SR * 20:SR * 28], 30, 700))
    env = lambda x, a, b: x * np.minimum(1, np.arange(len(x)) / SR / a) * np.minimum(1, (len(x) - np.arange(len(x))) / SR / b)
    save("drum", air(h[0], .2, 2.2, 1200), p=.8)
    save("win", mix((air(h[1], .3, 3, 1200), 1, 0), (air(pitch(h[0], .8), .3, 3, 900), .8, .9), (env(dr, 1.5, 3), .25, 0)), p=.8)
    save("lose", mix((air(pitch(h[2], .66), .4, 3, 700), 1, 0), (env(pitch(dr, .7)[:SR * 6], 1, 3.5), .30, 0)), p=.8)
    w = norm(filt(rd(f"{SRC}/oga/effect-11/hit-sounds/hits/Hits/Wood Hits 1.wav"), 150, 2600)); save("ui_tap", cut(w, .305, .42, fout=.08), p=.45)
    save("ui_ok", mix((cut(w, .915, 1.10, fout=.12), .8, 0), (filt(cut(h[0], 0, .5, fout=.35), 40, 600), .5, 0)), p=.6)


def ambience():
    wi = [norm(rd(f"{SRC}/oga/effect-12/wind1/wind{i}.wav")) for i in range(1, 6)]; mt = norm(rd(F + "wind_amb__freesound_454092.mp3")); hw = norm(rd(F + "wind_amb__freesound_117611.mp3"))
    n = 40 * SR; fit = lambda x: np.tile(loop(x, 2.0) if len(x) > 6 * SR else x, n // max(1, len(x) - 2 * SR) + 2)[:n]
    crow = norm(filt(rd(f"{SRC}/oga/effect-11/crows-singing/Crows.ogg"), 500, 5000)); caw = norm(rd(f"{SRC}/oga/effect-10/crow-caw/crow_caw.wav"))
    far = lambda x: filt(air(x, .5, 1.8, 2200), 400, 2600)
    waves = [norm(rd(f"{SRC}/oga/effect-12/water-waves/wave_0{i}*")) for i in range(1, 5)]
    lap = np.zeros(n + 5 * SR); t = 0.
    while t < 40: x = waves[R.integers(4)]; i = int(t * SR); lap[i:i + len(x)] += filt(x, 120, 2600) * R.uniform(.4, 1); t += R.uniform(1.3, 2.8)
    lap = lap[:n]; fire = norm(rd(f"{SRC}/oga/effect-11/fire-crackling/fire-1_0.ogg")); fire = fit(np.tile(fire, 4))
    r = filt(R.standard_normal(n), 1800, 7000); g = np.abs(filt(R.standard_normal(n), .05, .5)); grass = r * (g / g.max()) ** 1.3  # mato ao vento
    grass = norm(grass); w = lambda i, lo, hi: filt(fit(wi[i]), lo, hi)
    def at(x, *ts):
        y = np.zeros(n)
        for q in ts: i = int(q * SR); m = min(len(x), n - i); y[i:i + m] += x[:m]
        return y
    S = {"lirios": w(0, 60, 1800) + lap * .30 + grass * .10 + at(far(caw), 9, 27) * .10, "colina": fit(mt) * .9 + grass * .28, "torii": lap * .8 + w(2, 60, 900) * .45,
         "capim": w(3, 50, 2200) + grass * .40 + at(far(crow[:3 * SR]), 6, 30) * .12, "ruinas": fit(hw) * .6 + w(4, 40, 500) * .7 + fire * .12 + at(far(caw), 14, 33) * .08}
    for k, x in S.items(): save("amb_" + k, loop(x, 3), 2, .7)


def music():  # menu: nota grave parada, koto esparso, sopro distante, um tambor de vez em quando
    D = 84; n = D * SR; t = np.arange(n) / SR; tail = 6 * SR; L = np.zeros(n + tail); W = np.zeros(n + tail)
    f0 = 73.42; sc = [0, 1, 5, 7, 8]; note = lambda d: f0 * 2 ** ((sc[d % 5] + 12 * (d // 5)) / 12)
    def koto(f, v, d=4.5):
        N = int(SR / f); b = filt(R.standard_normal(N * 4), 0, 3800)[:N]; m = int(d * SR); y = np.empty(m); buf = b.copy(); s = .9965
        for i in range(0, m, N):
            y[i:i + N] = buf[:len(y[i:i + N])]; buf = s * (.5 * buf + .5 * np.roll(buf, 1))
        y *= np.minimum(1, np.arange(m) / 40); y[-SR:] *= np.linspace(1, 0, SR); return norm(filt(y, 60, 4200), v)
    def shaku(f, d, v):
        q = np.arange(int(d * SR)) / SR; e = np.minimum(1, q / .5) * np.minimum(1, (d - q) / 1.1); vb = 1 + .006 * np.sin(2 * np.pi * 4.6 * q) * np.clip(q - 1, 0, 1) - .03 * np.exp(-q * 7)
        p = 2 * np.pi * np.cumsum(f * vb) / SR; br = filt(R.standard_normal(len(q)), f * .9, f * 3.2)
        return (np.sin(p) + .22 * np.sin(2 * p) + .10 * np.sin(3 * p) + br * .16) * e * v
    def put(b, x, s): i = int(s * SR); b[i:i + len(x)] += x[:len(b) - i]
    ph = [(1, [(0, 5), (1.1, 8), (2.4, 7), (4.6, 6)]), (11, [(0, 5), (1.4, 7), (3.4, 5)]), (22, [(0, 8), (.9, 10), (2.2, 8), (4.0, 7), (5.6, 5)]), (35, [(0, 6), (1.6, 5)]),
          (45, [(0, 10), (1.0, 11), (2.6, 10), (4.4, 8)]), (56, [(0, 7), (1.2, 6), (2.8, 5)]), (68, [(0, 5), (1.8, 3), (4.0, 0)])]
    for s, l in ph:
        for a, d in l: put(L, koto(note(d) * 1.0, .55 * R.uniform(.75, 1)), s + a + R.uniform(0, .05))
    for s, d, l, v in [(16, 13, 3.6, .15), (19.4, 12, 4.6, .13), (38, 15, 3.0, .13), (40.8, 13, 5.2, .15), (62, 12, 3.2, .13), (65, 10, 5.5, .15)]: put(W, shaku(note(d), l, v), s)
    tk = rd(F + "taiko__freesound_95624.mp3"); h = norm(filt(cut(tk, 2.55, 4.5, fout=1.2), 30, 900)); dm = np.zeros(n + tail)
    for s, v in [(0, .5), (31, .34), (32.1, .5), (53.5, .30), (54.4, .46), (78, .32)]: put(dm, h, s) if v > .45 else put(dm, h * .6, s)
    dr = rd(f"{SRC}/oga/effect-4/droning-sound-effects/drone56.wav")[:n]; dr = np.pad(norm(filt(dr, 35, 500)), (0, n - len(dr))) if len(dr) < n else norm(filt(dr, 35, 500))
    ped = sum(a * np.sin(2 * np.pi * f0 / 2 * k * t * (1 + e)) for k, a, e in [(1, 1, 0), (2, .5, .0006), (3, .22, -.0005), (4, .10, .0009)]) * (.7 + .3 * np.sin(2 * np.pi * t / 21))
    wn = norm(rd(f"{SRC}/oga/effect-12/wind1/wind2.wav")); wn = np.tile(wn, 2)[:n]
    out = []
    for c in (0, 1):
        x = np.zeros(n + tail); x += L * (1, .8)[c]; x += W * (.8, 1)[c]; x += dm * .8; y = air(x, .55, 4.0, 2600)[:n + tail]
        z = y[:n].copy(); z[:tail] += y[n:]; out.append(z + dr * .10 + ped * .10 + np.roll(filt(wn, 80, 1200), c * 9000) * .05)
    save("music_menu", np.stack(out, 1), 4, .85)


if __name__ == "__main__":
    with ThreadPoolExecutor(4) as ex:
        for f in [ex.submit(j) for j in (steel, wind, flesh, voice, misc, ambience, music)]: f.result()
