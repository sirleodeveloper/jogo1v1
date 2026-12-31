"""Mangas da cota e da tunica na simulacao do pano (depois de gaiola.py, que faz a saia): python mangas.py assets/real cota_m tunica_m ...
Cada manga vira um tubo de 40 x 20 pontos do ombro 'a boca. A malha guarda o lugar de cada ponto nele; no .pano.bin entram as pecas 2 e 3 (1 fica vazia:
as duas primeiras sao tratadas como perna pelo pano.glsl)."""
import sys, json, struct, numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter, map_coordinates
W, H = 40, 20
sst = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1)); unit = lambda v: v / np.linalg.norm(v)
D = sys.argv[1]
for who in sys.argv[2:]:
    kit = who.split("_")[0]; GLB = "%s/%s.glb" % (D, who); PB = "%s/%s.pano.bin" % (D, who)
    raw = open(GLB, "rb").read(); n = struct.unpack("<I", raw[12:16])[0]; j = json.loads(raw[20:20 + n]); BIN = bytearray(raw[28 + n:28 + n + j["buffers"][0]["byteLength"]])
    def at_(i):
        a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; t = {5126: "f4", 5121: "u1", 5125: "u4", 5123: "u2"}[a["componentType"]]; k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]; return t, a["count"], k, v["byteOffset"] + a.get("byteOffset", 0)
    def acc(i): t, c, k, o = at_(i); return np.frombuffer(bytes(BIN), t, c * k, o).reshape(-1, k).copy()
    def back(i, x): t, c, k, o = at_(i); b = x.astype("<" + t).tobytes(); BIN[o:o + len(b)] = b
    prim = next(m for m in j["meshes"] if m["name"] == ("malha" if kit == "cota" else "kosode"))["primitives"][0]["attributes"]
    P, JO, WE, cu, u3 = (acc(prim[k]) for k in ("POSITION", "JOINTS_0", "WEIGHTS_0", "TEXCOORD_2", "TEXCOORD_3")); no = {x.get("name"): i for i, x in enumerate(j["nodes"])}; sk = j["skins"][0]["joints"]; nome = [j["nodes"][i]["name"] for i in sk]
    B = json.load(open("%s/%s.json" % (D, who)))["bones"]; J = lambda s: np.array(B[s])
    b = open(PB, "rb").read(); np_ = struct.unpack("<4i", b[:16])[2]; assert np_ == 1, "manga ja' feita"
    A0 = np.frombuffer(b[16:16 + 800 * 96], "<f4").reshape(-1, 24); names = b[16 + 800 * 96:].decode().split(","); pe = [(np.zeros((800, 24), "f4")), None, None]; pe[0][:, 3] = 1; pe[0][:, 15] = 1
    for l, (s, sg) in enumerate((("L", 1), ("R", -1))):
        a, m, h = J("UpArm" + s), J("LoArm" + s), J("Hand" + s); L1 = np.linalg.norm(m - a); L2 = np.linalg.norm(h - m); d1, d2 = unit(m - a), unit(h - m)
        arm = np.isin(JO, [nome.index(x + s) for x in ("UpArm", "UpTw", "LoArm", "LoTw", "Hand") if x + s in nome]); peso = (WE * arm).sum(1)
        r1, r2 = P - a, P - m; t1 = r1 @ d1; t2 = r2 @ d2; no2 = t2 > 0; t = np.where(no2, L1 + t2, np.minimum(t1, L1)); on = (peso > .35) & (P[:, 0] * sg > 0) & (t > .015)
        ax = np.where(no2[:, None], d2, d1); r = np.where(no2[:, None], r2, r1); f = np.cross(ax, [0, 1, 0]); f /= np.linalg.norm(f, axis=1, keepdims=True); up = np.cross(f, ax); up *= np.sign(up[:, 1:2]); ang = np.arctan2((r * f).sum(1), (r * up).sum(1)) / (2 * np.pi) % 1.
        T0, T1 = .015, t[on].max(); v = np.clip((t - T0) / (T1 - T0), 0, 1) * (H - 1); id_ = np.nonzero(on)[0]
        # cota: solta logo depois do ombro ate' a boca. tunica: solta no braco inteiro, o punho segura
        ini, fim = (.05, .14) if kit == "cota" else (.06, .22); solto = sst(ini, fim, t) * sst(.0, .5, (peso - .35) * 1.6)
        solto *= .62 # costura e forro seguram: a manga cede, mas nunca desfia
        cu[on] = np.stack([(2 + l) * (W + 1) + ang * W, v], 1)[on]
        K = np.stack([np.cos(ang * 2 * np.pi) * W / 6.28, np.sin(ang * 2 * np.pi) * W / 6.28, v], 1)[on]; Q = np.array([(np.cos(c / W * 6.28318) * W / 6.28, np.sin(c / W * 6.28318) * W / 6.28, q) for q in range(H) for c in range(W)])
        dd, i = cKDTree(K).query(Q, k=6); w = 1 / (dd + .05) ** 2; w /= w.sum(1, keepdims=True); i = id_[i]; R = np.einsum("ij,ijk->ik", w, P[i]); R = gaussian_filter(R.reshape(H, W, 3), (1.2, 1.6, 0), mode=("nearest", "wrap", "nearest")).reshape(-1, 3) # tubo liso: a ruga fina e' da malha, nao da gaiola
        full = np.zeros((800, len(nome)))
        for k in range(6):
            for c in range(4): np.add.at(full, (np.arange(800), JO[i[:, k], c]), w[:, k] * WE[i[:, k], c])
        full = gaussian_filter(full.reshape(H, W, -1), (1.2, 1.6, 0), mode=("nearest", "wrap", "nearest")).reshape(800, -1)
        # onde a gaiola ficou longe da malha (debaixo do braco) o pano obedece menos
        bom = gaussian_filter(1 - sst(1.2, 3.0, dd[:, 0]).reshape(H, W), (1.5, 1.5), mode=("nearest", "wrap")); u3[on, 0] = (solto * map_coordinates(bom, [v, ang * W], order=1, mode="grid-wrap"))[on]
        o = np.argsort(-full, 1)[:, :4]; ww = np.take_along_axis(full, o, 1); ww /= ww.sum(1, keepdims=True); tq = np.repeat(np.linspace(T0, T1, H), W)
        pin = 1 - sst(ini - .02, fim, tq)
        if kit == "tunica": pin = np.maximum(pin, .85 * sst(T1 - .07, T1 - .02, tq))
        RR = R.reshape(H, W, 3); path = np.zeros((H, W)); path[1:] = np.cumsum(np.linalg.norm(np.diff(RR, axis=0), axis=2), 0); top = int(np.argmax(np.median(pin.reshape(H, W), 1) < .6)); path = np.maximum(0, path - path[max(top - 1, 0)])
        for u in np.unique(o[ww > .001]):
            if nome[u] not in names: names.append(nome[u])
        ox = np.vectorize(lambda u: names.index(nome[u]) if nome[u] in names else 0)(o); e = np.zeros((800, 24), "f4"); e[:, :3] = R; e[:, 3] = pin; e[:, 4:8] = ox; e[:, 8:12] = ww; e[:, 12] = path.ravel(); e[:, 13] = max(top - 1, 0); e[:, 15] = 1; e[:, 16:20] = ox; e[:, 20:24] = ww; pe[1 + l] = e
        print(who, s, "pontos", on.sum(), "comprida %.2f" % T1, "longe %.1f" % dd[:, 0].max(), "linha", top - 1)
    assert len(names) <= 48; back(prim["TEXCOORD_2"], cu); back(prim["TEXCOORD_3"], u3)
    js = json.dumps(j).encode(); js += b" " * (-len(js) % 4)
    open(GLB, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(js) + len(BIN)) + struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(BIN), b"BIN\0") + bytes(BIN))
    open(PB, "wb").write(struct.pack("<4i", W, H, 4, 0) + A0.tobytes() + b"".join(x.astype("<f4").tobytes() for x in pe) + ",".join(names).encode())
