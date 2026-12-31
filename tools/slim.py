"""Tira do pacote o que o APK instalado ja' tem igual: python slim.py build/pack.pck
A lista do APK (caminho, tamanho, md5) mora em tools/apk_base.json. Se um dia sair APK novo, refazer: python slim.py --base app.apk
O pacote abre por cima do APK (load_resource_pack), entao o que falta nele vem de la'."""
import hashlib, json, os, struct, sys, zipfile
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
    keep.append((name, body, md, fl))
o = bytearray(d[:start]); tab = bytearray(struct.pack("<I", len(keep)))
for name, body, md, fl in keep:
    o += b"\0" * (-(len(o) - start) % 32); tab += struct.pack("<I", len(name)) + name + struct.pack("<QQ", len(o) - start, len(body)) + md + struct.pack("<I", fl); o += body
o += b"\0" * (-len(o) % 32); o[32:40] = struct.pack("<Q", len(o)); o += tab
open(p, "wb").write(o); print("pacote: %d de %d arquivos, %.1f MiB (saiu %.1f)" % (len(keep), n, len(o) / 2**20, cut / 2**20))
