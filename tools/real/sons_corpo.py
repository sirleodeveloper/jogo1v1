"""Sons 0.19: passo por tipo de movimento, espada no ar, corte por material, estocada, vozes e folego. Tudo CC0 (assets/audio/CREDITOS.md).
uso: python sons_corpo.py PASTA_GRAVACOES PASTA_AUDIO_ANTIGA SAIDA [familia...]   (a pasta de gravacoes sai de recorta.py)"""
from som import *

F = "foley_"; M = "Micro_Pack_CaptSubtle_Melon_"; BB = "BB_Retail_Therapy_Sample_Pack_"; KI = "kenney_impactsounds_Audio_"; KR = "kenney_rpgaudio_Audio_"; K = "Micro_Pack_Kitchen_Knives_"
B1 = "75_cc0_breaking_falling_hit_sfx_bfh1_"; W = "Micro_Pack_Organic_Wooshes_"
GO = [M + "Uncomfortable_Gooshy_Sounds_%d.wav" % i for i in (1, 2, 3)] + [M + "Unimaginably_Uncomfortable_Gooshy_Sounds_%d.wav" % i for i in (1, 2, 3, 4)]
SLAP = [M + "Slap_the_Melon_%d.wav" % i for i in (1, 2, 3)]
def f(k, n): return [F + "%s-%02d.wav" % (k, i + 1) for i in range(n)]
def at(l, i): return l[i % len(l)]
def baque(i, db, p=1.0, t=0.0):
    return [(KI + "impactPunch_heavy_00%d.ogg" % (i % 5), t, db, dict(pitch=1.2 * p, lo=70, hi=900, dur=0.22, fo=0.12)), (at(f("deep_hit", 3), i), t, db - 2, dict(pitch=p, lo=60, hi=1200, dur=0.22, fo=0.1))]

# ---------- passos: o mesmo chao pisado de quatro jeitos. corre = avanco e investida; recua = ponta do pe' que tateia e arrasta; salta = empurrao; pousa = o peso chega
CHAO = { # nome: (andar, correr, saltar, pousar, arrasto)
    "grama": (f("grass_walk", 4), f("grass_run", 4), f("grass_jump", 4), f("grass_land", 4), f("tall_grass", 4)),
    "seca": (f("grass_walk", 4), f("leaves_run", 4), f("grass_jump", 4), f("dirt_land", 3), f("tall_grass", 4)),
    "folhas": (f("leaves_walk", 4), f("leaves_run", 4), f("dirt_jump", 3), f("dirt_land", 3), f("step_leaves", 2)),
    "areia": (f("sand_walk", 4), f("sand_run", 4), f("sand_jump", 4), f("sand_land", 4), f("sand_walk", 4)),
    "pedra": (f("rock_walk", 4), f("rock_run", 4), f("pebble_jump", 4), f("pebble_land", 4), f("step_scrape", 2)),
    "neve": (f("snow_walk", 4), f("snow_run", 4), f("hard_snow_jump", 4), f("snow_land", 3), f("hard_snow_walk", 4)),
    "madeira": (f("wood_walk", 4), f("wood_run", 4), f("wood_run", 4), f("step_wood", 4), f("step_scrape", 2)),
    "lama": (f("mud_walk", 4), f("mud_run", 4), f("mud_pull", 5), f("mud_land", 4), f("mud_pull", 5)),
    "agua": (f("pool_walk", 4), f("pool_run", 4), f("splash", 3), f("water_land", 5), f("pool_walk", 4))}
TOM = {"madeira": 0.85}
if want("passo"):
    couro = f("step_leather", 4) + f("step_cloth", 4)
    for c, (an, co, sa, po, ar) in CHAO.items():
        t = TOM.get(c, 1.0)
        for i in range(6): # pisada rapida: curta, inteira, com a sola e a roupa juntas
            L = [(at(co, i), 0.0, 0, dict(pitch=t * j(0.90, 1.08), lo=90, hi=6000, dur=0.30, fo=0.14)), (at(an, i * 3 + 1), 0.015, -7, dict(pitch=t * j(0.8, 0.95), lo=200, hi=4500, dur=0.24, fo=0.12)),
                 (at(f("thump", 3), i), 0.0, -5, dict(pitch=j(1.0, 1.3), lo=80, hi=700, dur=0.14, fo=0.08)), (at(couro, i), 0.03, -14, dict(pitch=j(0.9, 1.1), lo=400, hi=5000, dur=0.2, fi=0.01, fo=0.1))]
            save("corre_%s_%d" % (c, i), mix(L, 0.05), -16.5, 1.2, q=2)
        for i in range(5): # recuo: a ponta encosta leve, o pe' arrasta e so' entao o calcanhar assenta
            L = [(at(an, i), 0.0, -7, dict(pitch=t * j(1.08, 1.25), lo=250, hi=5000, dur=0.14, fi=0.012, fo=0.08)), (at(ar, i * 3 + 1), 0.05, -3, dict(pitch=t * j(0.85, 1.0), lo=300, hi=4200, dur=0.26, fi=0.06, fo=0.13)),
                 (at(an, i + 2), 0.19, -4, dict(pitch=t * j(0.82, 0.95), lo=100, hi=1800, dur=0.16, fi=0.008, fo=0.1))]
            save("recua_%s_%d" % (c, i), mix(L, 0.05), -19.5, 1.1, q=2)
        for i in range(3): # empurrao da esquiva: a sola torce e solta o chao
            L = [(at(sa, i), 0.0, 0, dict(pitch=t * j(0.95, 1.1), lo=120, hi=6000, dur=0.34, fo=0.14)), (at(co, i + 1), 0.0, -3, dict(pitch=t * j(0.78, 0.9), lo=90, hi=3500, dur=0.22, fo=0.1)), (at(ar, i), 0.03, -8, dict(pitch=t, lo=350, hi=5000, dur=0.24, fi=0.02, fo=0.14))]
            save("salta_%s_%d" % (c, i), mix(L, 0.05), -16, 1.2, q=2)
        for i in range(4): # o corpo chega: dois pes quase juntos e o peso por cima
            L = [(at(po, i), 0.0, 0, dict(pitch=t * j(0.88, 1.0), lo=70, hi=5500, dur=0.42, fo=0.2)), (at(f("thump", 3), i), 0.0, -3, dict(pitch=j(0.9, 1.1), lo=70, hi=700, dur=0.18, fo=0.1)),
                 (at(co, i + 2), j(0.06, 0.10), -5, dict(pitch=t * j(0.85, 1.0), lo=120, hi=4500, dur=0.28, fo=0.14)), (at(couro, i + 4), 0.02, -12, dict(pitch=0.9, lo=300, hi=4500, dur=0.26, fi=0.01, fo=0.14))]
            save("pousa_%s_%d" % (c, i), mix(L, 0.06), -14.5, 1.3, q=2)
# ---------- esquiva: o corpo que passa no ar. Recuo e' curto; de lado a roupa inteira gira
if want("esquiva"):
    for i in range(5):
        L = [(BB + "Course_Fabric_%d.wav" % (i % 4 + 1), 0.0, -2, dict(lo=180, hi=4200, dur=0.30, seg=i % 2, fi=0.02, fo=0.15, pitch=j(1.05, 1.2))), ("ca_cloth_%d.wav" % i, 0.05, -5, dict(pitch=j(0.9, 1.05), lo=250, hi=5000, dur=0.24, fo=0.1)),
             ("ca_gearLight_%d.wav" % i, 0.12, -11, dict(pitch=j(0.9, 1.1), lo=500, hi=6000, dur=0.2, fo=0.1))]
        save("dodge_%d" % i, mix(L), -21, 1.2)
        L = [("foley_cloth_sweep-%02d.wav" % (i % 3 + 1), 0.0, -1, dict(lo=200, hi=4500, dur=0.42, fi=0.03, fo=0.2, pitch=j(0.9, 1.1))), ("ca_whoosh_%d.wav" % (1 + i % 3), 0.0, -4, dict(pitch=j(0.95, 1.15), lo=180, hi=2600, dur=0.36, fi=0.03, fo=0.16)),
             ("sfx_fast_cloth_swish.wav", 0.05, -6, dict(pitch=j(0.6, 0.75), lo=250, hi=3600, dur=0.3, fi=0.04, fo=0.16)), ("ca_leather_%d.wav" % (i % 3), 0.16, -9, dict(pitch=j(0.9, 1.05), lo=300, hi=4500, dur=0.24, fo=0.12))]
        save("gira_%d" % i, mix(L), -20, 1.2)
# ---------- espada no ar: massa de ar (grave), corpo do assobio (medio) e o fio (agudo, baixinho). Cada peso tem a sua proporcao; a estocada e' um sopro curto e reto
if want("ar"):
    meio = ["ca_swingKnife_0.wav", "fb_slash_1.wav", "fb_slash_3.wav", W + "Swish_3.wav", "fb_whoosh_1.wav", W + "Classic_Swish_2.wav"]
    massa = ["ca_swingHeavy_1.wav", "ca_swingHeavy_2.wav", "ca_swingRifle_1.wav"]
    fio = ["af_swing%d.ogg" % i for i in (1, 2, 3, 4, 5, 8)]
    for w, (p, d, gm, gf, rms) in enumerate([(1.18, 0.20, -13, -13, -20.5), (0.92, 0.27, -5, -15, -18.5), (0.70, 0.38, 0, -18, -16.5)]):
        for i in range(6):
            q = p * j(0.94, 1.06); e = d * j(0.92, 1.1)
            L = [(at(meio, i), 0.0, 0, dict(pitch=q, lo=220, hi=4200, dur=e, fi=e * 0.38, fo=e * 0.5, bend=-0.22)), (at(massa, i + w), 0.0, gm, dict(pitch=q * 1.05, lo=110, hi=1100, dur=e * 1.15, fi=e * 0.35, fo=e * 0.6)),
                 (at(fio, i + w), e * 0.10, gf, dict(pitch=min(1.0, q), lo=2500, hi=9000, dur=e * 0.8, fi=e * 0.3, fo=e * 0.4))]
            save("whoosh_%d_%d" % (w, i), mix(L, 0.05), rms, 1.4)
        for i in range(3):
            e = d * 0.66
            L = [(at(meio, i + 1), 0.0, -2, dict(pitch=p * 1.15, lo=300, hi=4800, dur=e, fi=e * 0.55, fo=e * 0.3, bend=0.25)), (at(massa, i), 0.0, gm - 2, dict(pitch=p * 1.2, lo=130, hi=1000, dur=e * 1.1, fi=e * 0.5, fo=e * 0.4)),
                 (at(fio, i * 2), e * 0.2, gf, dict(pitch=p, lo=2500, hi=9000, dur=e * 0.7, fi=e * 0.4, fo=e * 0.25)), ("ca_cloth_%d.wav" % (2 + i), e * 0.5, -12, dict(lo=300, hi=4500, dur=0.18, fo=0.09))]
            save("estoca_%d_%d" % (w, i), mix(L, 0.05), rms + 0.5, 1.4)
# ---------- corte: pano, pele, os dois, e o golpe que mata
pano = ["sfx_paper_rip.wav"] + ["motion_paper_tear-%02d.wav" % i for i in (1, 2, 3, 4)] + ["motion_tape_pull-01.wav"]
fat = ["rp_flesh_cut_%d.wav" % i for i in range(4)] + ["rp_fleshslice_0.wav", "rp_bloodyblade_0.wav"]
fundo = ["rp_hfleshslice_0.wav", "rp_hbloodyblade_0.wav", "rp_hmeatysplosh_0.wav", "rp_flesh_tear_0.wav", "rp_flesh_tear_1.wav", "rp_swordhit_0.wav"]
def rasga(i, db, t=0.0, p=0.72): # fio que abre a trama: rasgo curto, fibra grossa, o pano que estala
    return [(at(pano, i), t, db, dict(pitch=p * j(0.92, 1.08), lo=350, hi=6000, dur=0.20, seg=0, fo=0.09)), (BB + "Scratchy_Fabric_%d.wav" % (1 + i % 3), t, db - 3, dict(pitch=j(0.95, 1.1), lo=250, hi=3800, dur=0.22, seg=i % 2, fo=0.1)),
            ("sfx_fast_cloth_swish.wav", t + 0.05, db - 6, dict(pitch=j(0.7, 0.9), lo=300, hi=3600, dur=0.2, fi=0.02, fo=0.1))]
def fatia(i, db, t=0.0, p=1.0): # pele: risco fino e molhado, sem baque
    return [(at(fat, i), t, db, dict(pitch=p * j(0.94, 1.06), lo=500, hi=8000, dur=0.24, fo=0.12)), (at(f("sticky", 5), i), t + 0.02, db - 7, dict(pitch=p * j(0.6, 0.75), lo=600, hi=6000, dur=0.2, fo=0.1)),
            (at(f("ooze", 5), i), t + 0.05, db - 6, dict(pitch=p * j(0.7, 0.85), lo=300, hi=4200, dur=0.3, fi=0.01, fo=0.16))]
if want("corte"):
    for i in range(6):
        save("cpano_%d" % i, mix(rasga(i, 0) + [(at(f("slap", 5), i), 0.0, -9, dict(pitch=0.8, lo=200, hi=2500, dur=0.08, fo=0.05))], 0.05), -13.5, 1.3)
        save("cpele_%d" % i, mix(fatia(i, 0) + [(SLAP[i % 3], 0.008, -6, dict(pitch=j(0.9, 1.05), lo=250, hi=3500, dur=0.12, fo=0.06))], 0.06), -11.5, 1.5)
        save("cambos_%d" % i, mix(rasga(i + 2, -3) + fatia(i + 1, 0, 0.035, 0.94) + [(SLAP[i % 3], 0.045, -3, dict(pitch=j(0.7, 0.82), lo=180, hi=3800, dur=0.16, fo=0.07)), (at(["cs_knife_flesh_1.ogg", "cs_knife_flesh_2.ogg"], i), 0.03, -4, dict(pitch=j(0.85, 1.0), lo=80, hi=5000, dur=0.26, fo=0.12))] + baque(i, -4, 1.0, 0.035), 0.08), -9.0, 1.7)
        L = rasga(i + 1, -6) + [(at(fundo, i), 0.02, 0, dict(pitch=j(0.84, 0.95), lo=70, hi=7500, dur=0.6, fo=0.3)), (at(fundo, i + 2), 0.05, -5, dict(pitch=j(0.72, 0.82), lo=250, hi=5500, dur=0.55, fi=0.01, fo=0.3)), (M + "Hammer_Strike.wav", 0.03, -3, dict(pitch=j(0.75, 0.9), lo=90, hi=4200, dur=0.26, fo=0.12)),
             (at(f("splinter", 3) + f("fracture", 4), i), 0.055, -9, dict(pitch=j(0.5, 0.62), lo=250, hi=3800, dur=0.2, fo=0.1)), (GO[i % 7], 0.18, -7, dict(pitch=j(0.75, 0.9), lo=220, hi=3600, dur=0.7, seg=i % 3, fi=0.05, fo=0.4))] + baque(i + 1, 0, 0.82, 0.025)
        save("cfundo_%d" % i, mix(L, 0.12), -6.0, 2.0)
# ---------- estocada: o pano estoura, a ponta entra, o corpo fecha em volta do ferro. Depois: a ponta sai nas costas, ou o osso segura
if want("fura"):
    ponta = ["ca_stab_0.wav", "ca_stab_2.wav", "rp_flesh_stab_0.wav", "rp_flesh_stab_1.wav", "cs_knife_flesh_1.ogg", "cs_knife_flesh_2.ogg"]
    for i in range(6):
        ferro = [(K + "Big_Knife_Scrape_%d.wav" % (1 + i % 4), 0.03, -17, dict(pitch=0.5, lo=800, hi=4500, dur=0.26, fi=0.04, fo=0.16))]
        L = [(at(["cs_knife_flesh_1.ogg", "cs_knife_flesh_2.ogg"], i), 0.0, 0, dict(pitch=j(0.78, 0.92), lo=60, hi=5500, dur=0.3, fo=0.14)), (at(ponta, i), 0.0, -2, dict(pitch=j(0.8, 0.95), lo=150, hi=6000, dur=0.34, fo=0.16)),
             (at(["rp_bloodyblade_0.wav", "rp_fleshslice_0.wav"], i), 0.03, -4, dict(pitch=j(0.72, 0.86), lo=350, hi=5000, dur=0.42, fi=0.02, fo=0.2, bend=-0.25)), (at(f("mud_pull", 5), i), 0.07, -6, dict(pitch=j(0.62, 0.75), lo=180, hi=3200, dur=0.36, fi=0.03, fo=0.18)),
             (GO[(i + 2) % 7], 0.10, -9, dict(pitch=j(0.85, 1.0), lo=250, hi=3600, dur=0.4, seg=i % 3, fi=0.04, fo=0.2))] + ferro + baque(i, -2, 0.9)
        est = [(at(pano, i), 0.0, -5, dict(pitch=j(0.85, 1.0), lo=500, hi=6500, dur=0.09, seg=0, fo=0.04)), (at(f("slap", 5), i), 0.0, -7, dict(pitch=0.7, lo=180, hi=2800, dur=0.07, fo=0.04))]
        save("fura_%d" % i, mix(est + L if i < 4 else L, 0.10), -6.0, 1.9)
    for i in range(4): # a ponta aparece do outro lado: pano que estica e cede, pingo
        L = [(at(pano, i + 2), 0.0, -2, dict(pitch=j(0.6, 0.72), lo=300, hi=4200, dur=0.16, seg=0, fi=0.01, fo=0.07)), (at(f("mud_pop", 5), i), 0.02, -1, dict(pitch=j(0.6, 0.75), lo=180, hi=3500, dur=0.2, fo=0.1)), (at(fat, i + 3), 0.03, -4, dict(pitch=0.8, lo=500, hi=5500, dur=0.22, fo=0.12)),
             ("foley_water_drop-%02d.wav" % (1 + i % 2), 0.22, -12, dict(pitch=j(0.55, 0.7), lo=300, hi=3500, dur=0.2, fo=0.12))]
        save("vara_%d" % i, mix(L, 0.08), -12, 1.5)
    for i in range(5): # o aco para no osso e fica: estalo, grave curto, a lamina vibra dentro do corpo
        L = [(at(f("fracture", 4) + f("crack", 3), i), 0.0, 0, dict(pitch=j(0.5, 0.62), lo=200, hi=4500, dur=0.2, fo=0.09)), (at(f("splinter", 3), i), 0.01, -5, dict(pitch=j(0.55, 0.7), lo=300, hi=4500, dur=0.18, fo=0.09)), ("ca_chop_1.wav", 0.0, -2, dict(pitch=j(0.72, 0.86), lo=110, hi=2600, dur=0.2, fo=0.1)),
             ("fb_dagger_hit.wav", 0.0, -5, dict(pitch=j(0.7, 0.85), lo=100, hi=2600, dur=0.3, fo=0.16)), (K + "Big_Knife_Tap_3.wav", 0.01, -15, dict(pitch=j(0.34, 0.42), lo=350, hi=2600, dur=0.34, fo=0.24)), (GO[4 + i % 3], 0.06, -9, dict(pitch=0.85, lo=250, hi=3000, dur=0.3, seg=i % 2, fi=0.02, fo=0.15))]
        save("osso_%d" % i, mix(L, 0.08), -7.5, 1.8)
if want("puxa"):
    for i in range(5): # a carne nao solta: chupa, estica, a lamina raspa no osso
        L = [(at(f("mud_pull", 5), i), 0.0, 0, dict(pitch=j(0.5, 0.62), lo=160, hi=3600, dur=0.5, fi=0.05, fo=0.16, bend=0.3)), (at(f("ooze", 5), i), 0.06, -3, dict(pitch=j(0.6, 0.75), lo=250, hi=4200, dur=0.45, fi=0.04, fo=0.16)), (GO[i % 7], 0.04, -5, dict(pitch=j(0.75, 0.9), bend=0.3, lo=240, hi=3800, dur=0.5, seg=i % 3, fi=0.05, fo=0.18)),
             (at(f("step_leather", 4), i), 0.12, -10, dict(pitch=0.6, lo=250, hi=3000, dur=0.3, fi=0.03, fo=0.14)), (K + at(["Serrated_Knife_Scrape_1.wav", "Big_Knife_Scrape_3.wav", "Serrated_Knife_Scrape_2.wav", "Big_Knife_Scrape_9.wav"], i), 0.10, -14, dict(pitch=0.36, lo=450, hi=3200, dur=0.4, fi=0.08, fo=0.18))]
        save("puxa_%d" % i, mix(L, 0.06), -10.5, 1.7)
    for i in range(4): # torce e faz forca: o osso range
        L = [(at(f("splinter", 3), i), 0.05, -3, dict(pitch=j(0.38, 0.48), lo=200, hi=3200, dur=0.34, fi=0.03, fo=0.14)), (at(f("mud_pull", 5), i + 2), 0.0, 0, dict(pitch=j(0.45, 0.55), lo=150, hi=3200, dur=0.5, fi=0.04, fo=0.2)), (at(f("sticky", 5), i), 0.16, -6, dict(pitch=j(0.45, 0.55), lo=400, hi=4500, dur=0.3, fi=0.02, fo=0.14)),
             (M + "Rough_Up_the_Melon.wav", 0.02, -5, dict(pitch=0.66, lo=300, hi=3600, dur=0.46, seg=i, fi=0.05, fo=0.2))]
        save("torce_%d" % i, mix(L, 0.06), -9.5, 1.8)
    for i in range(5): # sai: o aco corre pela carne, o corpo solta de uma vez, o sangue vem atras, a lamina fica soando
        L = [(at(["rp_bloodyblade_0.wav", "rp_fleshslice_0.wav"], i), 0.0, -2, dict(pitch=j(0.9, 1.05), lo=400, hi=7000, dur=0.34, fi=0.03, fo=0.12, bend=0.35)), (at(["rp_hmeatysplosh_0.wav", "rp_meatysplosh_0.wav"], i), 0.17, 0, dict(pitch=j(0.82, 0.95), lo=90, hi=5000, dur=0.6, fo=0.3)), (at(f("mud_pop", 5), i), 0.16, -2, dict(pitch=j(0.5, 0.62), lo=150, hi=3600, dur=0.2, fo=0.09)),
             (at(f("spray", 5), i), 0.22, -9, dict(pitch=j(0.6, 0.75), lo=500, hi=5500, dur=0.4, fi=0.02, fo=0.24)), (K + "Big_Knife_Unsheath_1.wav", 0.02, -12, dict(pitch=j(0.72, 0.85), lo=1400, hi=6500, seg=0, dur=0.55, fi=0.03, fo=0.4))] + baque(i, -6, 0.9, 0.17)
        save("arranca_%d" % i, mix(L, 0.10), -7.5, 1.8)
if want("sangue"):
    for i in range(6): # respingo que cai no chao
        L = [(at(f("splash", 3) + f("mud_flick", 5), i + 1), 0.0, -2, dict(pitch=j(0.6, 0.75), lo=250, hi=4200, dur=0.34, fo=0.18)), (at(f("mud_drop", 5), i), 0.08, -3, dict(pitch=j(0.7, 0.85), lo=200, hi=3200, dur=0.3, fo=0.16)), (at(f("water_drop", 2), i), j(0.16, 0.26), -8, dict(pitch=j(0.5, 0.65), lo=250, hi=3200, dur=0.24, fo=0.14))]
        save("sangue_%d" % i, mix(L, 0.05), -17, 1.3)
    for i in range(5): # o coracao empurra: jato baixo e curto
        L = [(at(f("spray", 5), i), 0.0, 0, dict(pitch=j(0.45, 0.6), lo=300, hi=3600, dur=0.34, fi=0.04, fo=0.2)), (at(f("bubble", 3), i), 0.05, -6, dict(pitch=j(0.5, 0.65), lo=200, hi=2200, dur=0.3, fi=0.02, fo=0.16)), (at(f("mud_drop", 5), i), 0.2, -4, dict(pitch=0.75, lo=200, hi=2600, dur=0.24, fo=0.14))]
        save("jorro_%d" % i, mix(L), -20, 1.1, q=2)
# ---------- vozes: curtas, fechadas, sem grito de desenho. Homem e mulher com gravacao propria
def voz(nome, l, rms, dur, lo=110, hi=7500, fo=0.10, ar=None):
    for i, (a, p) in enumerate(l):
        L = [(a, 0.0, 0, dict(pitch=p, lo=lo, hi=hi, dur=dur, fi=0.004, fo=fo))]
        if ar: L.append((at(ar, i), 0.04, -11, dict(pitch=j(0.95, 1.1), lo=500, hi=6000, dur=dur, fi=0.03, fo=fo)))
        save("%s_%d" % (nome, i), mix(L, 0.05), rms, 1.2)
if want("voz"):
    am, af = ["ar_m_0.wav", "ar_m_3.wav"], ["ar_f_0.wav", "ar_f_2.wav"]
    o = "old:%s.ogg"
    voz("esforco_m", [(o % "effort_0", 1.0), (o % "effort_1", 1.0), (o % "effort_2", 1.0), (o % "effort_3", 1.0), ("rp_death_voice_0.wav", 1.05), ("mb_effort_1.wav", 0.82)], -20, 0.34, ar=am)
    voz("esforco_f", [("fa_effort_0.wav", 0.92), ("fa_effort_1.wav", 0.80), ("wf_female_jump_2.ogg", 0.80), ("wf_female_jump_1.ogg", 0.78), ("wf_female_dash_1.ogg", 0.90), ("wf_female_wj_2.ogg", 0.95)], -20, 0.34, lo=160, ar=af)
    voz("dor_m", [(o % "hurt_0", 1.0), (o % "hurt_1", 1.0), (o % "hurt_2", 1.0), (o % "hurt_3", 1.0), ("rp_death_voice_1.wav", 1.0), ("mb_hurt_5.wav", 0.80), ("md_heavy_0.wav", 0.66)], -16, 0.6, ar=am)
    voz("dor_f", [("fa_hurt_0.wav", 0.95), ("fa_hurt_1.wav", 0.78), ("fa_heavy_0.wav", 0.92), ("fa_heavy_1.wav", 0.80), ("wf_female_pain100.ogg", 0.86), ("wf_female_pain50.ogg", 0.92), ("wf_female_dash_2.ogg", 0.84)], -16, 0.6, lo=160, ar=af)
    # queda: ninguem geme. O ar e' posto para fora do peito num sopro curto, grave e abafado (0.20: as gravacoes de morte iam a 900 Hz)
    for s, a, p0 in (("m", "ar_m_%d.wav", 0.60), ("f", "ar_f_%d.wav", 0.66)):
        for i in range(4):
            L = [(at(["ss_r_sigh.wav", "ss_r_puff_b.wav"], i), 0.0, 0, dict(pitch=p0 * j(0.95, 1.05), lo=90, hi=1500, dur=0.50, fi=0.006, fo=0.34)), (a % at((0, 3, 2, 1), i), 0.02, -5, dict(pitch=p0 * 0.95, lo=90, hi=1300, dur=0.46, fi=0.02, fo=0.32)),
                 (KI + "impactSoft_medium_00%d.ogg" % i, 0.0, -9, dict(pitch=0.9, lo=60, hi=420, dur=0.16, fo=0.1)), (at(f("cloth_drop", 3), i), 0.03, -14, dict(pitch=0.8, lo=150, hi=2200, dur=0.3, fo=0.2))]
            save("morre_%s_%d" % (s, i), mix(L, 0.04), -21, 1.1, q=2)
    for s, a, g in (("m", "ar_m_%d.wav", ["ss_r7_breath_a.wav", "ss_r7_breath_b.wav"]), ("f", "ar_f_%d.wav", ["ar_f_1.wav", "ar_f_3.wav"])):
        p0 = 1.0 if s == "m" else 1.0
        for i in range(4): # raspao: so' o ar que entra pelos dentes
            L = [(at(g, i), 0.0, 0, dict(pitch=j(1.05, 1.25), lo=300, hi=6500, dur=0.24, fi=0.015, fo=0.1)), (at(f("hiss", 2), i), 0.0, -14, dict(pitch=0.8, lo=1500, hi=6500, dur=0.18, fi=0.03, fo=0.1))]
            save("susto_%s_%d" % (s, i), mix(L), -20, 1.1, q=2)
        n = 5 if s == "m" else 4
        for i in range(6): # um folego inteiro: puxa e solta
            save("folego_%s_%d" % (s, i), mix([(a % (i % n), 0.0, 0, dict(pitch=p0 * (j(0.96, 1.04) if i < n else 0.9), lo=180, hi=7000, dur=1.5, fi=0.05, fo=0.2))]), -23, 1.0, q=3)
        for i in range(3): # alivio: um sopro so', comprido
            L = [(at(["ss_r_sigh.wav", "ss_r_puff_b.wav"], i), 0.0, -2, dict(pitch=(0.82 if s == "m" else 1.05) * j(0.95, 1.05), lo=250, hi=5500, dur=1.1, fi=0.06, fo=0.5)), (a % ((i + 1) % n), 0.0, -3, dict(pitch=0.82 if s == "m" else 0.95, lo=250, hi=5000, dur=1.0, fi=0.1, fo=0.5))]
            save("alivio_%s_%d" % (s, i), mix(L), -23, 1.0)
# ---------- corpo e espada no chao
if want("queda"):
    for i in range(5):
        L = [("ca_bodyfall_%d.wav" % i, 0.0, 0, dict(pitch=j(0.85, 0.98), lo=60, hi=4500, dur=0.7, fo=0.3)), (KI + "impactSoft_heavy_00%d.ogg" % (i % 5), 0.0, -2, dict(pitch=1.5, lo=60, hi=900, dur=0.26, fo=0.12)), (at(f("tumble", 4), i), 0.08, -7, dict(pitch=j(0.8, 0.95), lo=120, hi=3500, dur=0.5, fo=0.25)),
             (at(f("cloth_drop", 3), i), 0.04, -7, dict(lo=200, hi=4000, dur=0.4, fo=0.2))]
        save("body_%d" % i, mix(L, 0.08), -11, 1.5)
        L = [(KI + "impactSoft_medium_00%d.ogg" % i, 0.0, 0, dict(pitch=1.4, lo=70, hi=1000, dur=0.2, fo=0.1)), (at(f("thump", 3), i), 0.0, -3, dict(pitch=j(0.9, 1.1), lo=70, hi=900, dur=0.2, fo=0.1)), ("ca_leather_%d.wav" % (i % 3), 0.01, -8, dict(pitch=0.85, lo=250, hi=4000, dur=0.24, fo=0.12))]
        save("knee_%d" % i, mix(L, 0.06), -14, 1.4)
    for i in range(6):
        L = [(at(["ca_cloth_%d.wav" % k for k in range(7)] + f("step_cloth", 4), i * 2), 0.0, 0, dict(pitch=j(0.85, 1.0), lo=250, hi=5000, dur=0.26, fi=0.02, fo=0.13)), (at(f("step_leather", 4), i), 0.03, -8, dict(pitch=j(0.9, 1.1), lo=300, hi=4500, dur=0.2, fi=0.02, fo=0.1))]
        save("roupa_%d" % i, mix(L), -24, 1.0, q=2)
    for i in range(5): # cota de malha: aneis que caem um pouco depois do pe'
        L = [(at(f("step_armor", 4), i), 0.0, 0, dict(pitch=j(0.85, 1.0), lo=400, hi=6000, dur=0.26, fi=0.01, fo=0.14)), ("ca_gearHeavy_%d.wav" % (i % 4), 0.03, -4, dict(pitch=j(0.85, 1.0), lo=300, hi=6500, dur=0.3, fo=0.16))]
        save("malha_%d" % i, mix(L), -23, 1.0, q=2)
# ---------- menu: pincel no papel (o traco vermelho), madeira abafada, pano dobrado e aco na bainha
if want("menu"):
    for i in range(4):
        L = [("motion_paper_scrape-%02d.wav" % (1 + i % 3), 0.0, 0, dict(pitch=j(0.75, 0.9), lo=350, hi=5000, dur=0.22, fi=0.012, fo=0.13)), ("game_soft-%d.wav" % (1 + i), 0.0, -3, dict(pitch=0.9, lo=120, hi=1600, dur=0.14, fo=0.08))]
        save("m_toque_%d" % i, mix(L, 0.10), -19, 1.1)
        L = [("motion_blanket-03.wav", 0.0, 0, dict(pitch=j(1.0, 1.2), lo=250, hi=4500, dur=0.34, seg=0, fi=0.02, fo=0.18)), ("ca_cloth_%d.wav" % i, 0.05, -4, dict(pitch=j(0.9, 1.1), lo=300, hi=5000, dur=0.26, fo=0.13))]
        save("m_pano_%d" % i, mix(L, 0.06), -20, 1.1)
        L = [("ca_drawBlade_%d.wav" % (i % 3), 0.0, 0, dict(pitch=j(0.72, 0.86), lo=400, hi=6000, dur=0.42, fi=0.01, fo=0.22)), (at(f("step_leather", 4), i), 0.0, -7, dict(pitch=0.8, lo=250, hi=3500, dur=0.22, fo=0.1)), ("foley_ring-%02d.wav" % (1 + i), 0.10, -18, dict(pitch=0.5, lo=500, hi=4000, dur=0.6, fi=0.03, fo=0.45))]
        save("m_aco_%d" % i, mix(L, 0.10), -19, 1.1)
    for i in range(3):
        L = [("motion_page_turn-01.wav", 0.0, -1, dict(pitch=j(0.72, 0.85), lo=300, hi=5000, dur=0.42, fi=0.02, fo=0.2)), ("game_soft-%d.wav" % (1 + i), 0.02, 0, dict(pitch=0.7, lo=100, hi=1300, dur=0.2, fo=0.12)), ("motion_sketchbook-02.wav", 0.05, -7, dict(pitch=0.7, lo=400, hi=4000, dur=0.3, seg=i, fi=0.02, fo=0.18))]
        save("m_abre_%d" % i, mix(L, 0.12), -18, 1.1)
        L = [("motion_page_turn-01.wav", 0.0, -2, dict(pitch=j(0.9, 1.0), lo=300, hi=4200, dur=0.34, fi=0.02, fo=0.16, rev=True)), ("game_soft-%d.wav" % (2 + i), 0.16, 0, dict(pitch=0.6, lo=100, hi=1000, dur=0.2, fo=0.12))]
        save("m_volta_%d" % i, mix(L, 0.10), -19, 1.1)
    L = [("old:draw.ogg", 0.0, -2, dict(pitch=0.9, lo=300, hi=8000, dur=1.1, fo=0.5)), ("old:drum.ogg", 0.30, 0, dict(pitch=0.8, lo=60, hi=1500, dur=1.5, fo=0.8)), ("motion_paper_scrape-01.wav", 0.0, -8, dict(pitch=0.6, lo=300, hi=4000, dur=0.4, fi=0.02, fo=0.2))]
    save("m_luta", mix(L, 0.14), -13, 1.3)
# ---------- coisas do lugar, soltas e raras: galho, pedrinha, corda da ponte, agua, neve que escorrega, folha
if want("lugar"):
    fam = {"d_galho": [(at(f("splinter", 3), i), 0.0, 0, dict(pitch=0.5, lo=200, hi=3000, dur=0.4, fi=0.02, fo=0.25)) for i in range(3)],
           "d_pedra": [(at(f("stone_roll", 3), i), 0.0, 0, dict(pitch=j(0.85, 1.0), lo=250, hi=4500, dur=1.1, fi=0.02, fo=0.5)) for i in range(3)],
           "d_corda": [(at(f("wood_shift", 4) + f("hinge", 2), i), 0.0, 0, dict(pitch=j(0.45, 0.6), lo=140, hi=2200, dur=0.9, fi=0.06, fo=0.4)) for i in range(4)],
           "d_agua": [(at(f("bubble", 3) + f("water_drop", 2), i), 0.0, 0, dict(pitch=j(0.6, 0.8), lo=200, hi=3000, dur=0.6, fi=0.01, fo=0.3)) for i in range(4)],
           "d_neve": [(at(f("snow_land", 3), i), 0.0, 0, dict(pitch=0.6, lo=120, hi=2200, dur=0.7, fi=0.03, fo=0.35)) for i in range(3)],
           "d_folha": [(at(f("step_leaves", 2) + f("tall_grass", 4), i), 0.0, 0, dict(pitch=j(0.7, 0.9), lo=400, hi=4500, dur=0.7, fi=0.12, fo=0.35)) for i in range(4)],
           "pingo": [(at(f("water_land", 5) + f("water_drop", 2), i), 0.0, 0, dict(pitch=j(0.9, 1.3), lo=500, hi=6500, dur=0.22, fo=0.12)) for i in range(7)]}
    for k, l in fam.items():
        for i, x in enumerate(l): save("%s_%d" % (k, i), mix([x], 0.3 if k != "pingo" else 0.1), -22, 1.0, q=2)
