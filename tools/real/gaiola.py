"""Gaiola de pano: prepara a hakama, a saia e as mangas para a simulacao na placa de video.
python gaiola.py kimono_m corpo.pkl pasta_sim modelo.glb saida.bin
Grava no .glb, em cada vertice de pano, o lugar dele na gaiola (TEXCOORD_2 = coluna, linha; TEXCOORD_3.x = quanto obedece),
e na saida os pontos da gaiola: repouso, fixacao, ossos e pesos."""
import sys, os, json, struct, pickle
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import *
from scipy.spatial import cKDTree
W, H = 40, 20
who, bodyf, SIM, GLB, OUT = sys.argv[1:6]
kit = who.split("_")[0]
b = pickle.load(open(bodyf, "rb")); BI = {x[0]: i for i, x in enumerate(b["BONES"])}; J = lambda n: b["pos"][BI[n]]

raw = open(GLB, "rb").read(); n = struct.unpack("<I", raw[12:16])[0]; j = json.loads(raw[20:20 + n]); BIN = bytearray(raw[28 + n:28 + n + j["buffers"][0]["byteLength"]])
def acc(i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; t = {5126: "f4", 5121: "u1", 5125: "u4", 5123: "u2"}[a["componentType"]]; k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    return np.frombuffer(bytes(BIN), t, a["count"] * k, v["byteOffset"]).reshape(-1, k)
def put(a):
    while len(BIN) % 4: BIN.append(0)
    d = a.astype("<f4").tobytes(); j["bufferViews"].append({"buffer": 0, "byteOffset": len(BIN), "byteLength": len(d), "target": 34962}); BIN.extend(d)
    j["accessors"].append({"bufferView": len(j["bufferViews"]) - 1, "componentType": 5126, "count": len(a), "type": "VEC2"}); return len(j["accessors"]) - 1
prim = lambda name: next(m for m in j["meshes"] if m["name"] == name)["primitives"][0]
def encolhe(P):
    """o que a saia esconde encolhe para perto do osso da coxa: assim a perna nao fura a saia"""
    at = prim("hakama")["attributes"]; hem = np.load(GLB + ".saia.npy")[-1, :, 1].mean(); P = P.copy(); gr = {"manto": .088, "cota": .048}.get(kit, .036)
    for s, sg in (("L", 1), ("R", -1)):
        on = P[:, 0] * sg > 0; a, e = J("UpLeg" + s), J("LoLeg" + s); t = np.clip((P[on] - a) @ (e - a) / ((e - a) @ (e - a)), 0, 1)[:, None]; o = a + (e - a) * t; r = P[on] - o; ln = np.linalg.norm(r, axis=1, keepdims=True); y = P[on][:, 1]; k = sst(hem - .03, hem + .04, y)
        if kit == "manto": k = k * sst(1.0, .93, y)
        k = k[:, None]; P[on] = o + r * (1 - k + k * np.minimum(ln, gr + .15 * (ln - gr).clip(0)) / np.maximum(ln, 1e-4))
    a_ = j["accessors"][at["POSITION"]]; o_ = j["bufferViews"][a_["bufferView"]]["byteOffset"]; BIN[o_:o_ + P.size * 4] = P.astype("<f4").tobytes(); print("calca encolhida acima de", hem.round(3)); return P


patches = []  # repouso, fixo, ossos, pesos, linha de onde o pano pende

if kit in ("kimono", "armadura", "manto"):
    # ---------------------------------------------- hakama: a malha nasceu de uma grade 60 x 120 por perna
    at = prim("hakama")["attributes"]; P = acc(at["POSITION"]); JO = acc(at["JOINTS_0"]); WE = acc(at["WEIGHTS_0"])
    HP, HF = pickle.load(open(SIM + "/%s_hakama.pkl" % who, "rb")); grid = -np.ones(len(HP), int)
    # refaz a grade andando pelas faces a partir da barra (a ultima linha de cada perna esta' inteira e em ordem)
    QD = np.stack([HF[::2, 0], HF[::2, 1], HF[::2, 2], HF[1::2, 2]], 1)
    tp = np.nonzero(np.abs(HP[:, 1] - 1.045) < 1e-4)[0]; cut_ = int(tp[np.nonzero(np.diff(tp) > 1)[0][0] + 1])  # a segunda perna comeca na segunda linha de cima
    for l, end in enumerate((cut_, len(HP))):
        grid[end - 120:end] = l * 7200 + 59 * 120 + np.arange(120)
    for _ in range(400):
        was = (grid < 0).sum()
        for q in (QD, ):
            G = grid[q]; l = np.where(G.max(1) >= 7200, 1, 0); rev = l == 0; q_ = np.where(rev[:, None], q[:, ::-1], q); G = grid[q_]
            for k, (dj, di) in enumerate(((0, 0), (0, 1), (1, 1), (1, 0))):
                ok = G[:, k] >= 0; r0 = G[:, k] % 7200 // 120 - dj; c0 = (G[:, k] % 120 - di) % 120
                for m, (ej, ei) in enumerate(((0, 0), (0, 1), (1, 1), (1, 0))):
                    w = ok & (grid[q_[:, m]] < 0); grid[q_[w, m]] = l[w] * 7200 + (r0[w] + ej) * 120 + (c0[w] + ei) % 120
        if (grid < 0).sum() == was: break
    print("grade: sem lugar", (grid < 0).sum(), "repetidos", len(grid) - len(np.unique(grid)), "linhas", grid.min(), (grid % 7200 // 120).min())
    S = smooth(HP, HF, 1, k=.35); d, near = cKDTree(S).query(P); print("hakama: encaixe", d.max()); g = grid[near]; leg, row, col = g // 7200, g // 120 % 60, g % 120
    # ponto que passou do meio do corpo tinha ficado preso na outra perna: volta para a sua
    nm = [x["name"] for x in j["nodes"]]; swap = np.array([[nm.index(n[:-1] + s) if n[-1] in "LR" and (n[:-1] + s) in nm and n.startswith(("UpLeg", "LoLeg", "Foot", "Hk")) else i for i, n in enumerate(nm)] for s in "LR"])
    J3 = swap[leg[:, None], JO].astype("u1"); print("trocados de perna", ((J3 != JO) & (WE > .01)).any(1).sum()); JO = J3; a_ = j["accessors"][at["JOINTS_0"]]; o_ = j["bufferViews"][a_["bufferView"]]["byteOffset"]; BIN[o_:o_ + JO.size] = JO.tobytes()
    if kit == "manto": P = encolhe(P)
    rows = np.round(np.linspace(0, 59, H)).astype(int); cu = np.stack([leg * (W + 1) + col / 3., np.interp(row, rows, np.arange(H))], 1).astype("f4"); u3 = np.zeros((len(P), 2), "f4"); u3[:, 0] = 1
    at["TEXCOORD_2"], at["TEXCOORD_3"] = put(cu), put(u3)
    gg = np.stack([leg * 1000, row, col], 1).astype(float); T = cKDTree(gg)
    for l in range(2):
        Q = np.array([(l * 1000, r, c * 3) for r in rows for c in range(W)], float); dd, i = T.query(Q)
        y = P[i][:, 1]; pin = sst(.90, .97, y)
        if kit == "armadura": pin = np.maximum(pin, sst(.42, .385, y))
        if kit == "manto": pin = np.maximum(pin, np.maximum(sst(.33, .295, y), sst(.46, .56, y)))  # debaixo da tunica a calca acompanha a perna
        pin = np.maximum(pin, np.where(dd > 0, 1., 0)); pin = np.maximum(pin, sst(.022, .010, np.abs(P[i][:, 0])) * (y > J("UpLegL")[1] - .17))  # costura do gancho
        path = np.zeros((H, W)); R = P[i].reshape(H, W, 3); path[1:] = np.cumsum(np.linalg.norm(np.diff(R, axis=0), axis=2), 0)
        top = int(np.argmax(np.median(pin.reshape(H, W), 1) < .6)); path = np.maximum(0, path - path[max(top - 1, 0)])
        lg = sst(.97, .80, y); k = sst(.62, .42, y) * .88; s = "LR"[l]; no = {x["name"]: n for n, x in enumerate(j["nodes"])}  # alvo: coxa em cima, canela embaixo
        j2 = np.tile([no["Hips"], no["UpLeg" + s], no["LoLeg" + s], 0], (len(y), 1)); w2 = np.stack([1 - lg, lg * (1 - k), lg * k, 0 * y], 1); same = (pin > .99)[:, None]; j2 = np.where(same, JO[i], j2); w2 = np.where(same, WE[i], w2)
        patches.append((P[i], pin, JO[i], WE[i], path.ravel(), max(top - 1, 0), j2, w2)); print("perna", l, "falta", (dd > 0).sum(), "pende da linha", top - 1, "queda", path.max().round(3))

def grossa(Q):
    """quanto a perna vestida e' mais grossa que o cilindro da simulacao, na direcao de cada ponto da saia"""
    gap = np.min([cKDTree(acc(prim(m)["attributes"]["POSITION"])).query(Q)[0] for m in ("hakama",)], 0); c = []
    for s in "LR": a, e = J("UpLeg" + s), J("LoLeg" + s); t = np.clip((Q - a) @ (e - a) / ((e - a) @ (e - a)), 0, 1)[:, None]; c.append(np.linalg.norm(Q - a - (e - a) * t, axis=1))
    k = np.clip((np.min(c, 0) - gap + .010) / .080, 1, 2.2); print("coxa ate'", k.max().round(2)); return k


# ---------------------------------------------- saia: grade de 30 linhas x 80 colunas em volta das duas pernas (traje_mundo.py)
if os.path.exists(GLB + ".saia.npy"):
    PP_ = encolhe(acc(prim("hakama")["attributes"]["POSITION"])) if kit != "manto" else None; G = np.load(GLB + ".saia.npy"); nl, nc = G.shape[:2]; at = prim("malha" if kit == "cota" else "kosode")["attributes"]; P = acc(at["POSITION"]); JO = acc(at["JOINTS_0"]); WE = acc(at["WEIGHTS_0"]); l = len(patches)
    d, near = cKDTree(G.reshape(-1, 3)).query(P); on = d < 1e-4; print("saia: pontos", on.sum(), "de", nl * nc); row, col = near // nc, near % nc; rows = np.linspace(0, nl - 1, H)
    cu = np.zeros((len(P), 2), "f4"); u3 = np.zeros((len(P), 2), "f4"); cu[on] = np.stack([l * (W + 1) + col * W / nc, row * (H - 1) / (nl - 1)], 1)[on]; u3[on, 0] = 1; at["TEXCOORD_2"], at["TEXCOORD_3"] = put(cu), put(u3)
    first = np.zeros(nl * nc, int); id_ = np.nonzero(on)[0]; first[near[id_]] = id_; r = np.round(rows).astype(int); i = first.reshape(nl, nc)[r][:, ::nc // W].ravel(); y = P[i][:, 1]; pin = sst(.93, .985, y) if kit != "manto" else sst(.88, .95, y); RR = P[i].reshape(H, W, 3); path = np.zeros((H, W)); path[1:] = np.cumsum(np.linalg.norm(np.diff(RR, axis=0), axis=2), 0)
    top = int(np.argmax(np.median(pin.reshape(H, W), 1) < .6)); path = np.maximum(0, path - path[max(top - 1, 0)]); patches.append((P[i], pin, JO[i], WE[i], path.ravel(), max(top - 1, 0), JO[i], WE[i], np.where(np.abs(P[i][:, 0]) > .05, np.where(P[i][:, 0] > 0, 1, 2), 0), grossa(P[i]))); print("saia pende da linha", top - 1, "queda", path.max().round(3))

# ---------------------------------------------- mangas largas do ronin: angulo em volta do antebraco x distancia do cotovelo
if kit == "kimono":
    at = prim("kosode")["attributes"]; P = acc(at["POSITION"]); JO = acc(at["JOINTS_0"]); WE = acc(at["WEIGHTS_0"])
    cu = np.zeros((len(P), 2), "f4"); u3 = np.zeros((len(P), 2), "f4")
    for l, (s, sg) in enumerate((("L", 1), ("R", -1))):
        m, h = J("LoArm" + s), J("Hand" + s); ax = unit(h - m); f = unit(np.cross(ax, [0, 1, 0])) * sg; up = np.cross(f, ax) * sg; up = up if up[1] > 0 else -up
        r = P - m; t = r @ ax / np.linalg.norm(h - m); on = (P[:, 0] * sg > .24) & (t > -.05); t1 = t[on].max(); ang = np.arctan2(r @ f, r @ up) / (2 * np.pi) % 1.
        v = np.clip((t + .05) / (t1 + .05), 0, 1) * (H - 1); cu[on] = np.stack([(2 + l) * (W + 1) + ang * W, v], 1)[on]; u3[on, 0] = sst(.02, .22, t)[on]
        K = np.stack([np.cos(ang * 2 * np.pi) * W / 6.28, np.sin(ang * 2 * np.pi) * W / 6.28, v], 1)[on]; T = cKDTree(K); id_ = np.nonzero(on)[0]
        Q = np.array([(np.cos(c / W * 6.28318) * W / 6.28, np.sin(c / W * 6.28318) * W / 6.28, r_) for r_ in range(H) for c in range(W)]); dd, i = T.query(Q, k=6); w = 1 / (dd + .05) ** 2; w /= w.sum(1, keepdims=True); i = id_[i]
        R = np.einsum("ij,ijk->ik", w, P[i]); full = np.zeros((len(Q), 80)); 
        for k in range(6):
            for c in range(4): np.add.at(full, (np.arange(len(Q)), JO[i[:, k], c]), w[:, k] * WE[i[:, k], c])
        o = np.argsort(-full, 1)[:, :4]; ww = np.take_along_axis(full, o, 1); ww /= ww.sum(1, keepdims=True)
        tq = np.repeat(np.linspace(-.05, t1, H), W); pin = sst(.24, .04, tq); RR = R.reshape(H, W, 3); path = np.zeros((H, W)); path[1:] = np.cumsum(np.linalg.norm(np.diff(RR, axis=0), axis=2), 0)
        top = int(np.argmax(np.median(pin.reshape(H, W), 1) < .6)); path = np.maximum(0, path - path[max(top - 1, 0)]); patches.append((R, pin, o, ww, path.ravel(), max(top - 1, 0), o, ww)); print("manga", s, "fim", t1.round(2), "longe", dd[:, 0].max().round(2), "linha", top - 1)
    at["TEXCOORD_2"], at["TEXCOORD_3"] = put(cu), put(u3)

j["buffers"][0]["byteLength"] = len(BIN); js = json.dumps(j).encode(); js += b" " * (-len(js) % 4)
while len(BIN) % 4: BIN.append(0)
open(GLB, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(js) + len(BIN)) + struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(BIN), b"BIN\0") + bytes(BIN))
# ---------------------------------------------- por ponto: repouso xyz + fixo | 4 ossos | 4 pesos | queda, linha de apoio, perna que mora ali (saia: 1 E, 2 D), quanto a coxa engrossa
names = [x["name"] for x in j["nodes"]]; out = struct.pack("<4i", W, H, len(patches), 0)
A = np.zeros((len(patches) * W * H, 24), "<f4")
for k, (R, pin, jo, we, path, top, j2, w2, *saia) in enumerate(patches):
    a = A[k * W * H:(k + 1) * W * H]; a[:, :3] = R; a[:, 3] = pin; a[:, 4:8] = jo; a[:, 8:12] = we; a[:, 12] = path; a[:, 13] = top; a[:, 14], a[:, 15] = saia if saia else (0, 1); a[:, 16:20] = j2; a[:, 20:24] = w2
used = sorted(set(A[:, 4:8][A[:, 8:12] > .001].astype(int)) | set(A[:, 16:20][A[:, 20:24] > .001].astype(int))); print("ossos", [names[u] for u in used])
m = {u: i for i, u in enumerate(used)}; A[:, 4:8] = np.vectorize(lambda x: m.get(int(x), 0))(A[:, 4:8]); A[:, 16:20] = np.vectorize(lambda x: m.get(int(x), 0))(A[:, 16:20])
nb = ",".join(names[u] for u in used).encode(); open(OUT, "wb").write(out + A.tobytes() + nb); print(who, len(A), "pontos")
