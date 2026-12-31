"""Golpe que acerta o CORPO (nunca soa a metal) e a chuva gravada: python sons_corte.py gravacao_de_chuva.ogg
carne_* e carnef_* = tecido e carne, ferida e golpe fatal; placa_* e placaf_* = armadura de laminas de couro laqueado.
Chuva: "Rain", de alex36917 (freesound 524605, CC BY), na edicao de Porrumentzio para o Blanket."""
import sys, subprocess, importlib.util, io, contextlib, numpy as np
src = open("tools/real/sons_chao.py").read().split("for i in range(5):")[0]
exec(src)
def read(f, ch=1):
    x = np.frombuffer(subprocess.run(["ffmpeg", "-loglevel", "error", "-i", f, "-ac", str(ch), "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout, "<f4").astype(float); return x.reshape(-1, ch).T if ch > 1 else x
def body(y, f, a, t=0., hi=420):  # so' o baque grave da gravacao; o que tinia fica de fora
    x = filt(read(O + f + ".ogg"), 40, hi, 3)[: int(.5 * SR)]; x *= np.exp(-np.arange(len(x)) / SR / .11); add(y, x / np.abs(x).max(), t, a)
def rip(y, t, d, a):  # fio passando no pano e na carne: sopro que desce de tom, com a trama estalando
    q = T(d); e = np.minimum(q / .004, 1) * np.exp(-q / (d * .42)); hi_ = std(filt(nz(len(q)), 1800, 7000, 1)); lo_ = std(filt(nz(len(q)), 500, 2400, 1)); k = q / d; add(y, (hi_ * (1 - k) + lo_ * k) * e, t, a); grains(y, int(d * 520), t, t + d * .8, 1600, 6500, .0008, .003, a * 1.1, 1.3)
def wet(y, t, d, a): hiss(y, t, d, 260, 1700, a, .12); bub(y, int(d * 130), t, t + d, 220, 900, a * .55)
def plate(y, t, a, f0):  # lamina de couro laqueado: estalo seco, sem cauda
    for m, g, d in ((1, 1., .016), (1.63, .7, .011), (2.74, .5, .007), (4.3, .3, .004)): q = T(d * 7); add(y, np.sin(2 * np.pi * f0 * m * U(.97, 1.03) * q) * np.exp(-q / d) * np.minimum(q * 4000, 1), t, a * g)
    hiss(y, t, .016, 900, 5200, a * .22, .05)
for i in range(4):
    y = np.zeros(int(.60 * SR)); body(y, "hit_%d" % (i % 3), .95, hi=U(300, 420)); rip(y, 0, U(.10, .14), .20); wet(y, .035, .13, .22); save("carne_%d" % i, y, .85)
    y = np.zeros(int(.95 * SR)); body(y, "fatal_%d" % (i % 3), 1.1, hi=U(260, 360)); thump(y, U(52, 62), .06, .7); rip(y, 0, U(.20, .26), .26); wet(y, .05, .26, .30); wet(y, .34, .30, .12); save("carnef_%d" % i, y, .92)
    y = np.zeros(int(.70 * SR)); body(y, "hit_%d" % (i % 3), .9); f = U(260, 340); plate(y, 0, .95, f)
    for _ in range(7): plate(y, U(.012, .16), U(.12, .34), U(420, 980))
    rip(y, .02, .09, .10); save("placa_%d" % i, y, .85)
    y = np.zeros(int(.95 * SR)); body(y, "fatal_%d" % (i % 3), 1.1); plate(y, 0, 1.1, U(210, 270)); plate(y, .022, .8, U(300, 420))
    for _ in range(12): plate(y, U(.02, .30), U(.12, .36), U(380, 980))
    rip(y, .02, .20, .18); wet(y, .07, .26, .24); save("placaf_%d" % i, y, .92)
if len(sys.argv) > 1:
    x = read(sys.argv[1], 2); w = SR // 2; e = np.array([np.sqrt((x[:, k * w:(k + 1) * w] ** 2).mean()) for k in range(x.shape[1] // w)]); L = 84  # 42 s mais firmes da gravacao
    s = min(range(len(e) - L), key=lambda k: e[k:k + L].std() / e[k:k + L].mean() - .002 * e[k:k + L].mean() / e.mean()); print("trecho", s / 2, "s, variacao", round(float(e[s:s + L].std() / e[s:s + L].mean()), 2)); y = x[:, s * w:(s + L) * w].copy()
    z = x[:, (s * w + 23 * SR) % (x.shape[1] - L * w):][:, :L * w][::-1]
    out = []
    for c in range(2): out.append(filt(y[c], 110, 0, 1) + .55 * filt(z[c], 500, 9000, 1))
    y = np.array(out); n = y.shape[1]; y = np.array([c - .55 * filt(c, 5200, 0, 1) for c in y]); y /= y.std()  # menos chiado de radio
    ond = 1 + .16 * std(filt(nz(n), .03, .25)); y *= ond  # a chuva aperta e afrouxa
    for hz, lo, hi_, d0, d1, a in ((34, 1100, 4200, .0015, .005, .75), (13, 500, 1900, .004, .011, .95)):  # goteira perto: folha, chapeu, lama
        for t in U(0, n / SR - .2, int(hz * n / SR)):
            d = U(d0, d1); q = T(d * 6); g = std(filt(nz(len(q)), U(lo, (lo + hi_) / 2), U((lo + hi_) / 2, hi_))) * np.exp(-q / d) * np.minimum(q * 3000, 1) * a * R.lognormal(-.3, .7); pan = R.random()
            for c in (0, 1): add(y[c], g, t, np.sqrt(pan if c else 1 - pan))
    for t in U(0, n / SR - .3, int(2.2 * n / SR)):  # pingo que cai na poca
        z = np.zeros(int(.12 * SR)); bub(z, 1, 0, .01, 420, 1100, .9); pan = U(.2, .8)
        for c in (0, 1): add(y[c], z, t, np.sqrt(pan if c else 1 - pan))
    k = 4 * SR; f = np.linspace(0, 1, k); q = y[:, :-k].copy(); q[:, :k] = q[:, :k] * np.sqrt(f) + y[:, -k:] * np.sqrt(1 - f)
    q /= q.std() * 7.5; q = np.tanh(q * 1.3) / 1.3; q *= .8 / np.abs(q).max()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "3", O + "amb_chuva.ogg"], input=(q.T * 32767).astype("<i2").tobytes(), check=True)
