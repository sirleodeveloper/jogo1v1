#!/usr/bin/env python3
"""Atualiza o mapa do Graphify incluindo GDScript, que ele ainda nao le sozinho.
Le funcoes, preloads, chamadas e cenas (tudo EXTRACTED, direto do codigo) e junta ao graph.json."""
import json, re, subprocess, glob, os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
subprocess.run(["graphify", "update", "."], check=True, stdout=subprocess.DEVNULL)
G = "graphify-out/graph.json"
g = json.load(open(G))
# refaz do zero a parte do GDScript
g["nodes"] = [n for n in g["nodes"] if not str(n.get("source_file", "")).endswith((".gd", ".gdshader"))]
keep = {n["id"] for n in g["nodes"]}
g["links"] = [l for l in g["links"] if l["source"] in keep and l["target"] in keep]
files = [f for f in glob.glob("**/*.gd", recursive=True)]
ident = lambda *p: re.sub(r"[^a-z0-9]+", "_", "_".join(p).lower()).strip("_")
nodes, links, funcs, src = {}, {}, {}, {}


def node(i, label, f, line, call=False):
    nodes[i] = {"id": i, "label": label, "norm_label": label.lower(), "file_type": "code", "source_file": f, "source_location": f"L{line}", "_origin": "ast", **({"_callable": True} if call else {})}


def link(a, b, rel, f, line):
    links.setdefault((a, b, rel), {"source": a, "target": b, "relation": rel, "confidence": "EXTRACTED", "confidence_score": 1.0, "source_file": f, "source_location": f"L{line}", "weight": 1.0, "_origin": "ast"})


for f in files:
    src[f] = open(f).read().split("\n")
    node(ident(f[:-3]), os.path.basename(f), f, 1)
    for n, l in enumerate(src[f], 1):
        m = re.match(r"\t?(?:static )?func (\w+)\(", l)
        if m:
            i = ident(f[:-3], m[1]); funcs[(f, m[1])] = i
            node(i, m[1] + "()", f, n, True); link(ident(f[:-3]), i, "contains", f, n)
for f in files:
    alias, cur = {}, ident(f[:-3])
    for n, l in enumerate(src[f], 1):
        m = re.match(r"\t?(?:static )?func (\w+)\(", l)
        if m: cur = funcs[(f, m[1])]; continue
        for p in re.findall(r"res://([\w/]+\.(?:gd|tscn))", l):
            q = p[:-5] + ".gd" if p.endswith("tscn") else p
            if q in src and q != f:
                link(ident(f[:-3]), ident(q[:-3]), "imports", f, n)
                a = re.match(r"(?:static )?(?:const|var) (\w+)", l)
                if a: alias[a[1]] = q
        for p in re.findall(r'make\("(\w+)"', l):
            i = ident("shaders", p); node(i, p + ".gdshader", f"shaders/{p}.gdshader", 1); link(cur, i, "references", f, n)
        for o, c in re.findall(r"(?:(\w+)\.)?(\w+)\(", l):
            t = funcs.get((alias.get(o), c)) if o in alias else funcs.get((f, c)) if o in ("", "self") else None
            if o and not t and o not in alias:
                hit = [k for k in funcs if k[1] == c and k[0] in alias.values()]
                t = funcs[hit[0]] if len(hit) == 1 else None
            if t and t != cur: link(cur, t, "calls", f, n)
ids = {n["id"] for n in g["nodes"]}
g["nodes"] += [n for i, n in nodes.items() if i not in ids]
have = {(l["source"], l["target"], l["relation"]) for l in g["links"]}
g["links"] += [l for k, l in links.items() if k not in have]
json.dump(g, open(G, "w"), ensure_ascii=False)
subprocess.run(["graphify", "cluster-only", ".", "--no-label"], check=True, stdout=subprocess.DEVNULL)
g = json.load(open(G)); print(len(g["nodes"]), "itens", len(g["links"]), "ligacoes")
