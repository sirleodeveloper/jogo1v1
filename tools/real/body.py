"""Corpo, pesos, olhos, cabelo e sobrancelha do MakeHuman (CC0) em metros, com as maos ja fechadas no cabo.
Reaproveita tools/build_character.py ate' a parte da pele."""
import os, sys, re
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))


def load(data, sex="male", mix=(("african", .05), ("asian", .75), ("caucasian", .20)), face=.7, old=.35, faces=None):
    src = open(os.path.join(HERE, "..", "build_character.py")).read()
    src = src[:src.index("    # --- pele ---")] + "    return locals()\n"
    src = src.replace('DATA, OUT = sys.argv[1], sys.argv[2]\nos.makedirs(OUT, exist_ok=True)', "DATA = _DATA")
    src = re.sub(r'\(\("african", \.15\).*?\)\):', repr(mix) + ":", src)
    # idade: mistura jovem e velho
    src = src.replace('target(V, "macrodetails/%s-%s-young" % (e, sex), k)', 'target(V, "macrodetails/%s-%s-young" % (e, sex), k * ' + str(1 - old) + '); target(V, "macrodetails/%s-%s-old" % (e, sex), k * ' + str(old) + ')')
    src = src.replace("target(V, n[1:].replace(\"#\", side) if side != \"_\" else n, k)", "target(V, n[1:].replace('#', side) if side != '_' else n, k * %g)" % face)
    ns = {"__name__": "corpo", "_DATA": data}
    exec(compile(src, "build_character", "exec"), ns)
    if faces: ns["FACE"] = faces  # rosto proprio (pessoas.py)
    L = ns["build"](sex)
    quads = {}
    cur = None
    for l in open(os.path.join(data, "3dobjs/base.obj")):
        t = l.split()
        if t and t[0] == "g":
            cur = quads.setdefault(t[1], [])
        elif t and t[0] == "f":
            cur.append([tuple(int(x) - 1 for x in q.split("/")[:2]) for q in t[1:]])
    raw = L["conv"]
    return dict(V=L["V"], VT=ns["VT"], quads=quads, W=ns["W"], pos=L["pos"], BONES=ns["BONES"], grips={s: (raw(L["grips"][s][0]), L["grips"][s][1]) for s in "LR"}, topY=L["topY"], chinY=L["chinY"], H=L["H"])


def mhclo(V, folder, name=None):
    """encaixa uma peca do MakeHuman no corpo; devolve vertices, uv e faces (v, vt)"""
    f = [x for x in os.listdir(folder) if x.endswith(".mhclo")][0]
    sc, rows, on, obj = [1, 1, 1], [], False, None
    for l in open(os.path.join(folder, f), errors="ignore"):
        t = l.split()
        if not t or t[0] == "#":
            continue
        if t[0] == "obj_file":
            obj = t[1]
        if t[0] in ("x_scale", "y_scale", "z_scale"):
            k = "xyz".index(t[0][0]); a, b, d = int(t[1]), int(t[2]), float(t[3])
            sc[k] = abs(V[a][k] - V[b][k]) / d
        if t[0] == "verts":
            on = True; continue
        if t[0] == "delete_verts":
            break
        if on:
            try:
                v = [float(x) for x in t]
            except ValueError:
                continue
            rows.append(v if len(v) >= 9 else [v[0], v[0], v[0], 1, 0, 0, 0, 0, 0])
    A = np.array([r[:9] for r in rows]); I = A[:, :3].astype(int)
    P = (V[I] * A[:, 3:6, None]).sum(1) + A[:, 6:9] * np.array(sc)
    vt, F = [], []
    for l in open(os.path.join(folder, obj)):
        t = l.split()
        if t and t[0] == "vt":
            vt.append([float(x) for x in t[1:3]])
        elif t and t[0] == "f":
            c = [tuple(int(x or 1) - 1 for x in (q.split("/") + ["1"])[:2]) for q in t[1:]]
            for k in range(1, len(c) - 1):
                F.append((c[0], c[k], c[k + 1]))
    return P, np.array(vt), np.array(F), I
