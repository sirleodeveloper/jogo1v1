"""Tira do pacote o que o APK instalado ja' tem igual: python slim.py build/pack.pck
A lista do APK (caminho, tamanho, md5) mora em tools/apk_base.json. Saiu APK novo: refazer: python slim.py --base app.apk
Lugares de EXTRA saem para build/extra.pck (o GitHub nao aceita arquivo de mais de 100 MB) e o pacote principal leva extras.json, que diz onde baixar (real/extras.gd).
O pacote abre por cima do APK (load_resource_pack), entao o que falta nele vem de la'."""
import glob, hashlib, json, os, struct, sys, zipfile
# imagens grandes vao comprimidas, sem perda (real/foto.gd abre): atlas de planta, chao, tecido e couro
FOLHAS = ("verde", "milho", "flor", "planta", "dobra"); FINS = ("_chao_n", "_chao_c", "_chao_s", "_m", "_n"); TRAMA = ("linen", "wool", "leather", "hessian", "malha"); NUM = (".pano.bin", "_terreno.bin", "_capim.bin", "_folhas.bin", "_oculta.bin", "/fundos.json", "/maos.json", "/sons.bin") # Foto.bytes abre
EXTRA = ("porto", "coliseu", "queimada", "milharal"); ATLAS = ("milho",); ONDE = "https://raw.githubusercontent.com/sirleodeveloper/jogo1v1/downloads/"
def fora(k):  # vai no segundo pacote? (os numeros dos fundos, a foto do mapa e os sons ficam no principal)
    f = k.split("/")[-1]; return ("real/lugar/" in k or "/imported/" in k) and (f.split("_")[0] in EXTRA or f.split(".")[0].removesuffix("_l") in ATLAS)
def cena(d):
    """.scn do Godot vem em blocos de 4 KB, cada um comprimido sozinho; aqui o mesmo conteudo vai em blocos de 1 MB (o motor le qualquer tamanho)"""
    import zstandard as z
    m, bs, tot = struct.unpack_from("<3I", d, 4); n = tot // bs + 1; at = 16 + 4 * n; raw = b""; assert d[:4] == b"RSCC" and m == 2
    for i, s in enumerate(struct.unpack_from("<%dI" % n, d, 16)): w = bs if i < n - 1 else tot % bs; raw += z.ZstdDecompressor().decompress(d[at:at + s], max_output_size=w) if w else b""; at += s
    bs = 1 << 20; n = tot // bs + 1; c = [z.ZstdCompressor(level=22).compress(raw[i * bs:(i + 1) * bs]) for i in range(n)]; assert len(raw) == tot
    return d[:8] + struct.pack("<2I%dI" % n, bs, tot, *map(len, c)) + b"".join(c) + b"RSCC"
B = os.path.join(os.path.dirname(os.path.abspath(__file__)), "apk_base.json")
if sys.argv[1] == "--base":
    z = zipfile.ZipFile(sys.argv[2]); json.dump({i.filename[7:]: [i.file_size, hashlib.md5(z.read(i)).hexdigest()] for i in z.infolist() if i.filename.startswith("assets/")}, open(B, "w"), indent=0, sort_keys=True); sys.exit()
p = sys.argv[1]; base = json.load(open(B)); d = open(p, "rb").read()
magic, ver, _, _, _, flags, start, at = struct.unpack("<4s5IQQ", d[:40]); assert magic == b"GDPC" and ver in (3, 4) and flags == 2, "formato de pacote novo: rever slim.py"
n, = struct.unpack("<I", d[at:at + 4]); at += 4; keep, cut = [], 0
for _ in range(n):
    l, = struct.unpack("<I", d[at:at + 4]); name = d[at + 4:at + 4 + l]; at += 4 + l; of, sz = struct.unpack("<QQ", d[at:at + 16]); md = d[at + 16:at + 32]; fl, = struct.unpack("<I", d[at + 32:at + 36]); at += 36
    k = name.rstrip(b"\0").decode().removeprefix("res://"); body = d[start + of:start + of + sz]; assert hashlib.md5(body).digest() == md, k
    if base.get(k) == [sz, md.hex()] and not k.endswith("version.json"): cut += sz; continue
    f = k.split("/")[-1].split(".png-")[0] if k.endswith(".ctex") and "/imported/" in k else ""
    if f in FOLHAS or f.endswith(FINS[:3]) or (f.endswith("_land") and not fora(k)) or (f.endswith(FINS[3:]) and f[:-2] in TRAMA): f, = [r[r.index("real/") + 5:-4] for r in glob.glob("assets/real/*/%s.png" % f)]
    else: f = None
    if f:
        import brotli
        assert body[:4] == b"GST2"; w, h, m, t = struct.unpack("<HHII", body[40:52]); raw = body[52:]; z = brotli.compress(raw, quality=11, lgwin=24)
        name = ("assets/real/%s.astc.bin" % f).encode(); name += b"\0" * (-len(name) % 4); body = struct.pack("<4I", w, h, t, len(raw)) + z; md = hashlib.md5(body).digest()
    elif k.endswith(NUM):
        import brotli
        z = brotli.compress(body, quality=11, lgwin=24)
        if len(z) < len(body) * .97: name = ("res://" if name.startswith(b"res://") else "").encode() + k.encode() + b".br"; name += b"\0" * (-len(name) % 4); body = struct.pack("<I", len(body)) + z; md = hashlib.md5(body).digest()
    elif k.endswith(".scn") and body[:4] == b"RSCC": body = cena(body); md = hashlib.md5(body).digest()
    keep.append((name, body, md, fl))
def grava(p, keep):
    o = bytearray(d[:start]); tab = bytearray(struct.pack("<I", len(keep)))
    for name, body, md, fl in keep:
        o += b"\0" * (-(len(o) - start) % 32); tab += struct.pack("<I", len(name)) + name + struct.pack("<QQ", len(o) - start, len(body)) + md + struct.pack("<I", fl); o += body
    o += b"\0" * (-len(o) % 32); o[32:40] = struct.pack("<Q", len(o)); o += tab; open(p, "wb").write(o); print("%s: %d de %d arquivos, %.1f MiB" % (p, len(keep), n, len(o) / 2**20)); return bytes(o)
pre = b"res://" if keep[0][0].startswith(b"res://") else b""; sai = [fora(k[0].rstrip(b"\0").decode()) for k in keep]; E = [k for k, s in zip(keep, sai) if s]; keep = [k for k, s in zip(keep, sai) if not s]
if E:
    x = grava(os.path.join(os.path.dirname(p), "extra.pck"), sorted(E)); sha = hashlib.sha256(x).hexdigest(); body = json.dumps([{"url": ONDE + "extra-%s.pck" % sha[:16], "sha256": sha, "size": len(x), "places": EXTRA}]).encode()
    name = pre + b"extras.json"; name += b"\0" * (-len(name) % 4); keep.append((name, body, hashlib.md5(body).digest(), 0))
grava(p, keep); print("saiu %.1f MiB que o APK ja' tem" % (cut / 2**20))
