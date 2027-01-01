"""Junta os sons curtos (assets/sons/*.ogg) num bloco so': assets/real/sons.bin. Sem perda: cada arquivo entra inteiro, e o bloco inteiro e' que se comprime na atualizacao (tools/slim.py).
Formato: u32 tamanho do indice, indice JSON {nome: [onde, tamanho]}, arquivos. uso: python3 tools/real/junta_sons.py"""
import glob, json, os, struct
B = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
L = sorted(glob.glob(B + "/assets/sons/*.ogg")); ix, o = {}, b""
for f in L:
    d = open(f, "rb").read(); ix[os.path.basename(f)[:-4]] = [len(o), len(d)]; o += d
j = json.dumps(ix, separators=(",", ":")).encode()
open(B + "/assets/real/sons.bin", "wb").write(struct.pack("<I", len(j)) + j + o); print(len(L), "sons,", (len(o) + len(j)) // 1024, "KB")
