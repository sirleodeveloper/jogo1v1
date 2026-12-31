"""Cabelos e barbas dos pacotes livres do MakeHuman, encaixados em cada cabeca do jogo.
python pelo.py pasta_dos_pkl pasta_mhp pasta_packs saida   -> pelo_<corpo>.bin, pelo_tex.bin, pelo.json
Quem fez cada um esta' em CREDITOS.md."""
import sys, os, json, zlib, glob, pickle
import numpy as np, cv2
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from body import mhclo
from cloth import norms, caster
from mathutils import Vector
PK, MH, PACK, OUT = sys.argv[1:5]
A, Y, B2 = MH + "/hair/hair/", MH + "/sys/hair/", PACK + "/hair02/hair/"
C5, C6 = PACK + "/bodyparts05/clothes/", PACK + "/bodyparts06/clothes/"
HAIR = [("coque", "Coque", A + "rehmanpolanski_hair_bun_brown"), ("rabo", "Rabo de cavalo", Y + "ponytail01"), ("curto", "Curto", Y + "short02"), ("raspado", "Raspado do lado", Y + "short04"), ("cheio", "Curto cheio", Y + "short01"),
    ("bagunca", "Despenteado", A + "cortu_short_messy_hair"), ("repicado", "Repicado", A + "cortu_shaggy_green_hair"), ("chanel", "Chanel com franja", A + "toigo_inverted_bob_with_bangs"), ("longo", "Longo", Y + "long01"),
    ("jogado", "Jogado de lado", B2 + "elvs_keylth_hair"), ("tranca", "Trança", Y + "braid01"), ("trancado", "Coque trançado", A + "elvs_reverse_french_braid_bun"), ("alto", "Preso alto", B2 + "elvs_50s_updo"), ("crespo", "Crespo", Y + "afro01")]
BEARD = [("bigode", "Bigode", C5 + "rehmanpolanski_moustache_viking"), ("bigfino", "Bigode fino", C6 + "culturalibre_dal_moustache"), ("curta", "Barba curta", C6 + "grinsegold_full_beard"), ("cheia", "Barba cheia", C6 + "elvs_scruffy_beard1"), ("grossa", "Barba grossa", C5 + "wdg_scruffy_beard"),
    ("cavanhaque", "Cavanhaque", C5 + "culturalibre_faun_beard"), ("longa", "Barba longa", C5 + "rehmanpolanski_beard_viking")]
def image(d):
    m = [x for x in glob.glob(d + "/*.mhmat")]; f = None
    for x in m:
        for l in open(x, errors="ignore"):
            t = l.split(None, 1)
            if len(t) == 2 and t[0] == "diffuseTexture": f = os.path.join(d, os.path.basename(t[1].strip()))
    if not f or not os.path.exists(f): f = sorted([x for x in glob.glob(d + "/*.png") + glob.glob(d + "/*.jpg") if not any(k in x.lower() for k in ("norm", "bump", "spec", "thumb"))], key=os.path.getsize)[-1]
    a = cv2.imread(f, -1); a = a if a.ndim == 3 else cv2.cvtColor(a, cv2.COLOR_GRAY2BGR); a = np.dstack([a, np.full(a.shape[:2], 255, np.uint8)]) if a.shape[2] == 3 else a
    a = cv2.resize(a, (512, 512), interpolation=cv2.INTER_AREA); g = a[..., :3].astype(float).mean(2); on = a[..., 3] > 60; lo, hi = np.percentile(g[on], [3, 98]); g = np.clip((g - lo) / max(hi - lo, 12), 0, 1); g = np.clip(.06 + .62 * g ** (np.log(.38) / np.log(max(.05, min(.95, g[on].mean())))), 0, 1); g[~on] = g[on].mean()
    return cv2.imencode(".webp", np.dstack([g * 255] * 3 + [a[..., 3]]).astype(np.uint8), [64, 84])[1].tobytes(), round(100 * on.mean())
idx = {"cabelo": [], "barba": [], "corpo": {}}; tex = b""
for k, L in (("cabelo", HAIR), ("barba", BEARD)):
    for id_, nm, d in L: t, on = image(d); idx[k].append({"id": id_, "nome": nm, "tex": [len(tex), len(t)]}); tex += t; print(id_, os.path.basename(d), "opaco %d%%" % on)
open(OUT + "/pelo_tex.bin", "wb").write(tex)
for who in ("ronin", "samurai", "ronin_f"):
    b = pickle.load(open("%s/%s.pkl" % (PK, who), "rb")); V = b["V"]; BI = {x[0]: i for i, x in enumerate(b["BONES"])}; J = lambda n: b["pos"][BI[n]]; blob = b""; tab = {}
    BQ = [tuple(v for v, _ in q) for q in b["quads"]["body"]]; BF = np.array([(q[0], q[a], q[a + 1]) for q in BQ for a in (1, 2)]); skull = caster([(V, BF)])
    for k, L in (("cabelo", HAIR), ("barba", BEARD)):
        if k == "barba" and who == "ronin_f": continue
        for id_, nm, d in L:
            P, vt, F3, I = mhclo(V, d); u, inv = np.unique(F3.reshape(-1, 2), axis=0, return_inverse=True); F = inv.reshape(-1, 3); n = norms(P, F3[:, :, 0])[u[:, 0]]; P = P[u[:, 0]]; uv = (vt[u[:, 1]] * [1, -1] + [0, 1]).astype("<f4")
            # nada entra na cabeca: o fio que cairia dentro da pele sobe ate' 2 mm acima dela
            for i in range(len(P)):
                q, nn, _, dist = skull.find_nearest(Vector(P[i]))
                if q is not None and dist < .03 and (Vector(P[i]) - q).dot(nn) < .002: P[i] = np.array(q) + np.array(nn) * .002
            y = P[:, 1]; nk, hd = J("Neck")[1], J("Head")[1]
            low = np.clip((hd - .005 - y) / .11, 0, 1) if k == "cabelo" else 0 * y  # abaixo da nuca o cabelo comprido anda com o tronco
            W = np.zeros((len(P), 4), "<f4"); W[:, 0] = 1 - low; W[:, 1] = low * np.clip(1 - (hd - .09 - y) / .10, 0, 1); W[:, 2] = 1 - W[:, 0] - W[:, 1]
            c = np.array([0, J("Head")[1] + .06, J("Head")[2] + .01]); r = np.linalg.norm(P - c, axis=1); ao = np.clip(.45 + .55 * (r - np.percentile(r, 5)) / (np.percentile(r, 80) - np.percentile(r, 5) + 1e-6), .35, 1)
            sh = lambda a: np.frombuffer(a.astype("<f4").tobytes(), np.uint8).reshape(-1, 4).T.tobytes()  # bytes agrupados comprimem melhor
            raw = np.concatenate([P.ravel(), n.ravel(), uv.ravel(), ao, W.ravel()]).astype("<f4").tobytes() + F[:, ::-1].astype("<i4").tobytes(); z = zlib.compress(raw, 9); tab[id_] = [len(blob), len(z), len(P), len(F)]; blob += z
    idx["corpo"][who] = tab; idx["ossos"] = [BI["Head"], BI["Neck"], BI["Chest"], BI["Spine"]]; open(OUT + "/pelo_%s.bin" % who, "wb").write(blob); print(who, len(blob) // 1024, "KB", {k: v[3] for k, v in tab.items()})
json.dump(idx, open(OUT + "/pelo.json", "w"), ensure_ascii=False)
