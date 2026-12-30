"""Prepara o .import das texturas 3D: comprimidas para video, com mipmap e normal marcada."""
import glob, os
for f in glob.glob("assets/real/tex/*.*") + glob.glob("assets/real/scene/*.*"):
    if f.endswith(".import") or f.endswith(".json"): continue
    n = f.rsplit(".", 1)[0].endswith("_n") and "chao" not in f
    p = f + ".import"
    if os.path.exists(p) and "compress/mode=2" in open(p).read(): continue
    open(p, "w").write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=true\ncompress/normal_map=%d\nmipmaps/generate=true\nroughness/mode=%d\ndetect_3d/compress_to=0\n' % (f, 1 if n else 2, 0))
