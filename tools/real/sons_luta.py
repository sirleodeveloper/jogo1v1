"""Sons da luta montados com gravacoes reais CC0 (lista em assets/audio/CREDITOS.md).
uso: python sons_luta.py PASTA_GRAVACOES PASTA_PISADAS_ANTIGAS SAIDA [familia...]
Cada som e' uma pilha de camadas: (arquivo, em_s, dB, opcoes). dB = nivel dos 20 ms mais fortes da camada, entao a mistura nao depende do volume da gravacao."""
import glob, os, subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt, resample_poly
R = 44100
RAW, OLD, OUT = sys.argv[1:4]
ONLY = sys.argv[4:]
rng = np.random.default_rng(18)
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


M = "Micro_Pack_CaptSubtle_Melon_"; W = "Micro_Pack_Organic_Wooshes_"; K = "Micro_Pack_Kitchen_Knives_"; BB = "BB_Retail_Therapy_Sample_Pack_"
KI = "kenney_impactsounds_Audio_"; KR = "kenney_rpgaudio_Audio_"; SL = "40_cc0_water_splash_slime_sfx_"; MUD = "25_CC0_mud_sfx_mud_"; B1 = "75_cc0_breaking_falling_hit_sfx_bfh1_"; V2 = "100_cc0_sfx_2_sfx100v2_"
GO = [M + "Uncomfortable_Gooshy_Sounds_%d.wav" % i for i in (1, 2, 3)] + [M + "Unimaginably_Uncomfortable_Gooshy_Sounds_%d.wav" % i for i in (1, 2, 3, 4)]

# ---------- espada no ar: curto, seco, sem assobio. Leve e' fino e rapido; pesada empurra o ar.
if want("whoosh"):
    src = [W + "Swish_1.wav", W + "Swish_3.wav", W + "Swish_6.wav", W + "Classic_Swish_2.wav", W + "Swish_2.wav"]
    for w, (p, air, low, rms) in enumerate([(1.12, -9, -60, -23.0), (0.86, -11, -14, -21.5), (0.62, -14, -6, -20.0)]):
        for i in range(5):
            s = src[i]; q = p * j(0.95, 1.05); d = 0.18 / p + 0.07
            L = [(s, 0.0, 0, dict(pitch=q, lo=160, hi=5200, dur=d, fi=d * 0.34, fo=d * 0.6, bend=-0.25)),
                 ("whooshes_whoosh_fast_soft.wav", 0.0, air, dict(pitch=q * 0.9, lo=900, hi=7000, dur=d, fi=d * 0.4, fo=d * 0.55))]
            if low > -50: L.append((W + "Twirl_Smol_3.wav", 0.0, low, dict(pitch=0.9, start=0.30, lo=110, hi=700, dur=d * 1.25, fi=0.05, fo=d * 0.7)))
            save("whoosh_%d_%d" % (w, i), mix(L), rms, 1.2)
# ---------- corpo que se joga: pano e couro, nunca vento de desenho
if want("dodge"):
    for i in range(5):
        L = [(BB + "Course_Fabric_%d.wav" % (i % 4 + 1), 0.0, -3, dict(lo=180, hi=3800, dur=0.34, seg=i % 2, fi=0.02, fo=0.16, pitch=j(1.0, 1.2))),
             (["sfx_fast_cloth_swish.wav", "sfx_fast_cloth_whoosh.wav"][i % 2], 0.03, -5, dict(pitch=j(0.62, 0.78), lo=220, hi=3000, dur=0.26, fi=0.03, fo=0.14)),
             (KR + ["cloth1.ogg", "cloth2.ogg", "cloth3.ogg", "cloth4.ogg", "clothBelt.ogg"][i], 0.06, -4, dict(lo=200, hi=5000, dur=0.35, fi=0.01, fo=0.15, pitch=j(0.9, 1.05)))]
        save("dodge_%d" % i, mix(L), -23, 1.2)
# ---------- corte de raspao/ferida: o fio entra (sch), a carne abre (molhado), o corpo recebe (baque medio)
SLI = [KR + "knifeSlice.ogg", KR + "knifeSlice2.ogg"] + ["warfork_cc0_sounds_weapons_blade_hitflsh%d.ogg" % i for i in (1, 2, 3)]
SLAP = [M + "Slap_the_Melon_%d.wav" % i for i in (1, 2, 3)]
def thud(i, db, pitch=1.0, at=0.0): # o baque precisa existir no alto-falante do celular: medio, nao so' grave
    return [(KI + "impactPunch_heavy_00%d.ogg" % (i % 5), at, db, dict(pitch=1.25 * pitch, lo=70, hi=900, dur=0.20, fo=0.10)),
            (KI + "impactPunch_medium_00%d.ogg" % (i % 5), at, db - 3, dict(pitch=pitch, lo=160, hi=1600, dur=0.14, fo=0.07))]
if want("carne"):
    for i in range(5):
        L = [(SLI[i % 5], 0.0, -4, dict(pitch=j(0.9, 1.05), start=0.08 if i < 2 else 0.05, lo=900, hi=8500, dur=0.17, fo=0.08)),
             (SLAP[i % 3], 0.018, -3, dict(pitch=j(0.72, 0.85), lo=180, hi=4200, dur=0.16, fo=0.06)),
             (GO[(i * 2 + 3) % 7], 0.05, -7, dict(pitch=j(0.9, 1.1), lo=350, hi=4500, dur=0.30, seg=i % 3, fi=0.01, fo=0.16))] + thud(i, -3, 1.0, 0.016)
        save("carne_%d" % i, mix(L, 0.10), -9.0, 1.6)
if want("carnef"): # golpe final de corte: mais fundo, mais longo, o osso responde
    for i in range(5):
        L = [(SLI[(i + 2) % 5], 0.0, -4, dict(pitch=j(0.78, 0.9), start=0.05, lo=700, hi=8500, dur=0.24, fo=0.10)),
             (M + "Hammer_Strike.wav", 0.02, 0, dict(pitch=j(0.78, 0.95), lo=90, hi=5200, dur=0.26, fo=0.12)),
             (SLAP[(i + 1) % 3], 0.03, -4, dict(pitch=j(0.58, 0.68), lo=160, hi=3800, dur=0.2, fo=0.08)),
             (B1 + "wood_breaking_0%d.ogg" % (3 + i % 2), 0.045, -11, dict(pitch=j(0.55, 0.68), lo=250, hi=3600, dur=0.16, fo=0.08)),
             (M + "Rip_and_Tear_%d.wav" % (1 + i % 2), 0.07, -4, dict(pitch=j(0.72, 0.85), lo=300, hi=5200, dur=0.5, seg=i % 2, fi=0.01, fo=0.25)),
             (GO[3 + i % 4], 0.16, -5, dict(pitch=j(0.78, 0.92), lo=220, hi=3800, dur=0.6, seg=(i + 1) % 3, fi=0.04, fo=0.35))] + thud(i + 1, 0, 0.82, 0.02)
        save("carnef_%d" % i, mix(L, 0.12), -6.0, 2.0)
if want("fura"): # estocada: a ponta estoura o pano, o corpo fecha em volta do ferro e ele escorrega para dentro
    for i in range(4):
        L = [("sfx_paper_rip.wav", 0.0, -8, dict(pitch=j(0.8, 0.95), start=0.06, lo=500, hi=6000, dur=0.07, fo=0.03)),
             (M + "Hammer_Strike.wav", 0.008, -1, dict(pitch=j(0.62, 0.74), lo=90, hi=3200, dur=0.22, fo=0.12)),
             (SL + "slime_%s.ogg" % ["15", "09", "04", "16"][i], 0.02, -2, dict(pitch=j(0.72, 0.85), lo=180, hi=4200, dur=0.34, fo=0.14)),
             (GO[2 + i % 5], 0.05, -3, dict(pitch=j(0.95, 1.1), bend=-0.35, lo=240, hi=4200, dur=0.42, seg=i % 3, fi=0.02, fo=0.2)),
             (K + "Big_Knife_Scrape_%d.wav" % (1 + i), 0.03, -17, dict(pitch=0.55, lo=900, hi=5000, dur=0.28, fi=0.03, fo=0.15))] + thud(i + 2, -1, 0.9, 0.006)
        save("fura_%d" % i, mix(L, 0.10), -6.0, 2.0)
if want("osso"): # o aco para no osso: estalo seco, grave curto, resto de tinido abafado dentro do corpo
    for i in range(4):
        L = [(B1 + "wood_breaking_0%d.ogg" % (1 + i), 0.0, -3, dict(pitch=j(0.5, 0.62), lo=220, hi=4200, dur=0.16, fo=0.06)),
             (KI + "impactWood_heavy_00%d.ogg" % i, 0.0, 0, dict(pitch=1.7, lo=110, hi=1500, dur=0.14, fo=0.07)),
             (M + "Knock_the_Melon_2.wav", 0.0, -3, dict(pitch=j(1.1, 1.3), lo=110, hi=1800, dur=0.18, fo=0.08)),
             (K + "Big_Knife_Tap_3.wav", 0.004, -17, dict(pitch=0.42, lo=500, hi=3200, dur=0.20, fo=0.14)),
             (GO[4 + i % 3], 0.05, -9, dict(pitch=0.85, lo=250, hi=3000, dur=0.24, seg=i % 2, fi=0.02, fo=0.12))]
        save("osso_%d" % i, mix(L, 0.08), -7.5, 1.9)
if want("puxa"): # o corpo segura a lamina: chupado, couro rangendo, raspada no osso
    for i in range(4):
        L = [(GO[i % 3], 0.0, -2, dict(pitch=j(0.75, 0.88), bend=0.3, lo=230, hi=4200, dur=0.58, seg=i % 2, fi=0.05, fo=0.18)),
             (GO[3 + i % 4], 0.10, -3, dict(pitch=j(0.8, 0.95), bend=0.25, lo=260, hi=3600, dur=0.46, seg=i % 3, fi=0.06, fo=0.16)),
             (M + "Rough_Up_the_Melon.wav", 0.04, -7, dict(pitch=0.7, lo=300, hi=3600, dur=0.5, seg=i, fi=0.05, fo=0.2)),
             (K + ["Serrated_Knife_Scrape_1.wav", "Big_Knife_Scrape_3.wav", "Serrated_Knife_Scrape_2.wav", "Big_Knife_Scrape_9.wav"][i], 0.08, -15, dict(pitch=0.36, lo=450, hi=3400, dur=0.42, fi=0.08, fo=0.18))]
        save("puxa_%d" % i, mix(L, 0.06), -11.0, 1.7)
if want("arranca"): # a lamina sai: desliza, o corpo solta de uma vez, o sangue vem atras, o aco fica soando baixinho
    for i in range(4):
        L = [(GO[i % 7], 0.0, -6, dict(pitch=0.85, bend=0.6, lo=260, hi=4200, dur=0.20, seg=0, fi=0.03, fo=0.05)),
             (M + "Rip_and_Tear_%d.wav" % (1 + i % 2), 0.04, -3, dict(pitch=j(0.85, 1.0), lo=300, hi=6000, dur=0.34, seg=0, fi=0.01, fo=0.12)),
             (M + "Peel_Sticker_%d.wav" % (1 + i % 2), 0.10, -7, dict(pitch=j(0.5, 0.6), lo=300, hi=4200, dur=0.22, seg=i // 2, fo=0.1)),
             (SLAP[i % 3], 0.17, 0, dict(pitch=j(0.62, 0.72), lo=170, hi=4000, dur=0.18, fo=0.07)),
             (SL + "splash_%s.ogg" % ["04", "02", "08", "13"][i], 0.20, -4, dict(pitch=j(0.62, 0.75), lo=250, hi=3800, dur=0.55, fo=0.3)),
             (K + "Big_Knife_Unsheath_1.wav", 0.02, -12, dict(pitch=0.8, lo=1500, hi=7000, seg=0, dur=0.5, fi=0.02, fo=0.35))] + thud(i, -4, 0.9, 0.17)
        save("arranca_%d" % i, mix(L, 0.10), -7.5, 1.9)
if want("sangue"): # respingo que cai: gotas grossas, sem brilho
    for i in range(5):
        L = [(SL + "slime_%s.ogg" % ["13", "06", "03", "05", "08"][i], 0.0, -3, dict(pitch=j(0.6, 0.72), lo=250, hi=3600, dur=0.4, fo=0.2)),
             (SL + "splash_%s.ogg" % ["09", "10", "03", "12", "02"][i], 0.09, -4, dict(pitch=j(0.55, 0.7), lo=250, hi=3200, dur=0.36, fo=0.2))]
        save("sangue_%d" % i, mix(L), -17, 1.3)
if want("rasgo"):
    for i in range(4):
        L = [("sfx_paper_rip.wav", 0.0, -3, dict(pitch=j(0.55, 0.7), start=0.05, lo=350, hi=5200, dur=0.20, fo=0.08)),
             (M + "Peel_Sticker_%d.wav" % (1 + i % 2), 0.02, -3, dict(pitch=j(0.6, 0.75), lo=450, hi=5500, dur=0.24, seg=i, fo=0.1)),
             (BB + "Scratchy_Fabric_%d.wav" % (1 + i % 3), 0.0, -4, dict(pitch=1.0, lo=250, hi=3600, dur=0.26, seg=i % 2, fo=0.12))]
        save("rasgo_%d" % i, mix(L), -16, 1.3)
if want("placa"): # aco encontra malha ou couro duro: estalo de metal curto em cima do mesmo baque
    for i in range(4):
        m = [B1 + "metal_hit_02.ogg", B1 + "metal_hit_04.ogg", V2 + "metal_hit_01.ogg", B1 + "metal_hit_03.ogg"][i]
        L = [(m, 0.0, -4, dict(pitch=j(0.8, 0.95), lo=250, hi=5200, dur=0.26, fo=0.16)), (BB + "Shaking_Box_of_Screws_%d.wav" % (1 + i), 0.02, -13, dict(pitch=1.2, lo=1500, hi=6500, dur=0.2, seg=0, fo=0.1)),
             (SLAP[i % 3], 0.02, -7, dict(pitch=0.75, lo=180, hi=3600, dur=0.16, fo=0.06))] + thud(i, 0, 0.95, 0.004)
        save("placa_%d" % i, mix(L, 0.10), -9.5, 1.5)
        L = [(m, 0.0, -5, dict(pitch=j(0.62, 0.74), lo=200, hi=4800, dur=0.34, fo=0.2)), (BB + "Shaking_Box_of_Screws_%d.wav" % (4 + i), 0.02, -11, dict(pitch=1.0, lo=1200, hi=6000, dur=0.3, seg=0, fo=0.16)),
             (M + "Hammer_Strike.wav", 0.02, -1, dict(pitch=0.8, lo=90, hi=4200, dur=0.26, fo=0.12)), (M + "Rip_and_Tear_%d.wav" % (1 + i % 2), 0.09, -6, dict(pitch=0.78, lo=300, hi=4600, dur=0.45, seg=i % 2, fi=0.01, fo=0.22)),
             (GO[3 + i], 0.18, -7, dict(pitch=0.85, lo=240, hi=3600, dur=0.5, seg=i % 2, fi=0.04, fo=0.3))] + thud(i + 1, 1, 0.8, 0.006)
        save("placaf_%d" % i, mix(L, 0.12), -7.5, 1.8)
if want("body"): # peso morto: joelho, ou o corpo inteiro em duas batidas com o pano por cima
    for i in range(4):
        L = [(KI + "impactSoft_medium_00%d.ogg" % i, 0.0, 0, dict(pitch=1.5, lo=70, hi=900, dur=0.2, fo=0.1)), (KR + "dropLeather.ogg", 0.0, -6, dict(pitch=j(0.8, 1.0), lo=150, hi=3000, dur=0.26, fo=0.12)),
             (BB + "Course_Fabric_%d.wav" % (1 + i), 0.02, -9, dict(lo=180, hi=3000, dur=0.25, seg=0, fi=0.01, fo=0.12))]
        save("knee_%d" % i, mix(L, 0.06), -14, 1.4)
        L = [(KI + "impactSoft_heavy_00%d.ogg" % i, 0.0, 0, dict(pitch=1.7, lo=60, hi=800, dur=0.26, fo=0.12)), (BB + "Good_Thunk_%d.wav" % (1 + i % 3), 0.0, -5, dict(pitch=0.9, lo=90, hi=1500, dur=0.2, fo=0.1)),
             (KR + "dropLeather.ogg", 0.01, -7, dict(pitch=j(0.62, 0.75), lo=130, hi=2600, dur=0.36, fo=0.16)), (KI + "impactSoft_medium_00%d.ogg" % ((i + 1) % 5), j(0.10, 0.15), -6, dict(pitch=1.3, lo=70, hi=900, dur=0.2, fo=0.1)),
             (BB + "Course_Fabric_%d.wav" % (1 + (i + 1) % 4), 0.05, -9, dict(lo=180, hi=2800, dur=0.4, seg=1, fi=0.02, fo=0.22))]
        save("body_%d" % i, mix(L, 0.08), -11, 1.5)
# ---------- pisadas: calcanhar que assenta, sola que rola sobre o chao, ponta que solta. Cada uma com tomadas diferentes nas tres partes.
def steps(name, heel, roll, toe, n=8, h=(0, 1600), g=(-7, 250, 3800), sole=0.10, soft=0.006):
    for i in range(n):
        gap = j(0.085, 0.135); hp = j(0.88, 1.12)
        a, b, c = heel[i % len(heel)], roll[(i * 3 + i // len(roll)) % len(roll)], toe[(i * 5 + 1) % len(toe)]
        L = [(a, 0.0, j(-1.5, 1.0) + h[0], dict(pitch=hp, lo=120, hi=h[1] * j(0.8, 1.2), dur=0.13, fi=soft, fo=0.08)),
             (b, 0.012, g[0] + j(-2, 1.5), dict(pitch=j(0.86, 1.08), lo=g[1], hi=g[2] * j(0.8, 1.2), dur=gap + sole, fi=0.022, fo=0.09)),
             (c, gap, j(-8, -5) + h[0], dict(pitch=hp * j(1.05, 1.25), lo=110, hi=h[1] * 1.3, dur=0.11, fi=0.010, fo=0.07)),
             (b, gap * 0.95, g[0] - j(3, 6), dict(pitch=j(1.0, 1.2), start=0.04, lo=g[1] * 1.3, hi=g[2], dur=0.12, fi=0.03, fo=0.07))]
        save("%s_%d" % (name, i), mix(L, 0.05), -18, 1.1, q=2)
def many(p, r): return [p % i for i in r]
if want("step"):
    gr, co, ca, wo, sn = [many(KI + "footstep_" + k + "_00%d.ogg", r) for k, r in [("grass", range(5)), ("concrete", range(5)), ("carpet", (0, 1, 3)), ("wood", range(5)), ("snow", range(5))]]
    rp = many(KR + "footstep0%d.ogg", range(10)); cr = [V2 + "footstep_01.ogg", V2 + "footstep_02.ogg"]
    def old(k): return many("old:step_" + k + "_%d.ogg", range(6))
    steps("step_grama", gr + ca, old("grama") + old("seca")[:3], gr, h=(0, 900), g=(-9, 300, 3200))
    steps("step_seca", gr, old("seca") + cr, gr + rp[:3], h=(-1, 900), g=(-5, 350, 4200))
    steps("step_folhas", gr + ca, old("folhas") + cr, gr, h=(-1, 800), g=(-4, 400, 4600), sole=0.14)
    steps("step_areia", ca + gr, old("areia"), ca, h=(-2, 700), g=(-3, 250, 3000), sole=0.14, soft=0.012)
    steps("step_pedra", co + rp[:4], old("pedra") + rp[4:], co + rp[6:], h=(0, 1900), g=(-9, 350, 4200))
    steps("step_neve", ca, sn + old("neve"), sn, h=(-5, 600), g=(0, 180, 2600), sole=0.16, soft=0.014)
    steps("step_madeira", wo + many(V2 + "footstep_wood_0%d.ogg", (1, 3, 4)), many(V2 + "footstep_wood_0%d.ogg", (2, 4)) + rp[:4], wo + many(V2 + "footstep_wood_0%d.ogg", (1, 3)), h=(0, 1300), g=(-10, 200, 2400))
    steps("step_lama", gr, many(MUD + "%02d.ogg", (3, 5, 13, 14, 6, 15, 12, 25)), many(MUD + "%02d.ogg", (4, 13, 25, 6)), h=(-3, 800), g=(-1, 180, 2600), sole=0.12, soft=0.01)
    steps("step_agua", many(SL + "splash_%s.ogg", ("10", "09")), many(SL + "splash_%s.ogg", ("02", "11", "13", "05", "14")) + many(V2 + "footstep_wet_0%d.ogg", (1, 2, 3)), many(SL + "splash_%s.ogg", ("09", "10")), h=(-5, 1100), g=(0, 300, 3600), sole=0.18, soft=0.012)
if want("roupa"): # pano e cinto que mexem ao andar: quase nao se percebe, mas o passo deixa de ser so' o pe'
    for i in range(6):
        L = [(KR + ["cloth1.ogg", "cloth2.ogg", "cloth3.ogg", "cloth4.ogg", "handleSmallLeather.ogg", "handleSmallLeather2.ogg"][i], 0.0, 0, dict(pitch=j(0.9, 1.1), lo=300, hi=4200, dur=0.26, fi=0.03, fo=0.14))]
        save("roupa_%d" % i, mix(L), -24, 1.0, q=2)
