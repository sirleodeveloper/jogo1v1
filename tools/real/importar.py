"""Como cada imagem dos lugares entra no jogo: python importar.py  (rodar depois do primeiro godot --import, e importar de novo)
_raios: sem perda. Com transparencia ou 4 canais: ASTC 4x4. So' cor (sem alfa): ETC2, metade do tamanho."""
import glob, re
from PIL import Image
for f in sorted(glob.glob("/home/user/jogo1v1/assets/real/lugar/*.import")):
    i = f[:-7]; im = Image.open(i); s = o = open(f).read(); a = im.mode in ("RGBA", "LA")
    v = {"compress/mode": 0 if "_raios" in i else 2, "compress/high_quality": "true" if a else "false", "mipmaps/generate": "true", "compress/normal_map": 2, "detect_3d/compress_to": 0, "process/fix_alpha_border": "false"}
    for k, x in v.items(): s = re.sub(re.escape(k) + "=.*", f"{k}={x}", s)
    if s != o: open(f, "w").write(s); print(i.split("/")[-1], im.size, im.mode)
