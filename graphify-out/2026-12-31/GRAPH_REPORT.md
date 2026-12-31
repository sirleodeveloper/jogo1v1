# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 42 files · ~46,384 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 121 file(s) not represented in the graph (top: .gd 59, .gdshader 32, .tscn 18)
- WARNING: 121 of 163 files seen (74%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 791 nodes · 1913 edges · 41 communities (24 shown, 17 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 85 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e9edf10f`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- duel_sim.gd
- main.gd
- build
- Um Golpe
- fighter_rig.gd
- arena.gd
- build
- duel_view.gd
- Um Golpe (nome provisório)
- numpy
- snap.sh
- t.sh
- export.sh
- release.sh
- boot.gd
- CLAUDE.md
- cloth.py
- diary.gd
- scenes.py
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- test_touch.gd
- tufts.py
- make
- grass.gd
- Scene
- backdrop.py
- tex.py
- field.py
- sys
- mocap.py
- bpy
- fx.gd
- Imagem realista: o que cada técnica pedida virou
- sakura
- CREDITOS.md

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `_sword_part()` - 19 edges
4. `_init()` - 18 edges
5. `look_screen()` - 17 edges
6. `kosode()` - 16 edges
7. `menu()` - 16 edges
8. `build()` - 16 edges
9. `build()` - 16 edges
10. `default_look()` - 15 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_random_look()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_init()` --calls--> `default_look()`  [EXTRACTED]
  tools/dev/test_sim.gd → sim/arsenal.gd
- `bd()` --calls--> `default_sword()`  [EXTRACTED]
  tools/dev/test_sim.gd → sim/arsenal.gd
- `_init()` --calls--> `default_sword()`  [EXTRACTED]
  tools/dev/test_sim.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (41 total, 17 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.27
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "duel_sim.gd"
Cohesion: 0.06
Nodes (62): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+54 more)

### Community 2 - "main.gd"
Cohesion: 0.09
Nodes (66): _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _beside(), _btn() (+58 more)

### Community 3 - "build"
Cohesion: 0.05
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (59): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+51 more)

### Community 6 - "arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 7 - "build"
Cohesion: 0.14
Nodes (23): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+15 more)

### Community 8 - "duel_view.gd"
Cohesion: 0.22
Nodes (19): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+11 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "numpy"
Cohesion: 0.16
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 15 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 17 - "cloth.py"
Cohesion: 0.06
Nodes (46): mhclo(), ao(), caster(), charts(), closest_weights(), compact(), decimate(), Glb (+38 more)

### Community 18 - "diary.gd"
Cohesion: 0.50
Nodes (7): heap(), mark(), _notification(), _process(), report(), start(), _system()

### Community 19 - "scenes.py"
Cohesion: 0.07
Nodes (26): bar(), blobs(), strokes(), beam(), capim(), colina(), sky(), _go() (+18 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 26 - "tufts.py"
Cohesion: 0.19
Nodes (5): blade(), leafmat(), low(), Mesh, susuki()

### Community 27 - "make"
Cohesion: 0.16
Nodes (6): reflect(), _dress(), _with(), flat(), make(), _ready()

### Community 28 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 30 - "backdrop.py"
Cohesion: 0.19
Nodes (7): fn(), haze(), model(), noise(), plain(), scan(), terrain()

### Community 31 - "tex.py"
Cohesion: 0.24
Nodes (5): view(), ground(), pack(), rgba(), skin()

### Community 32 - "field.py"
Cohesion: 0.17
Nodes (5): noise(), nz(), over(), tex(), tint()

### Community 37 - "fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

## Knowledge Gaps
- **17 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.034) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.061088485746019994 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `numpy`, `.__init__`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08792792792792793 - nodes in this community are weakly interconnected._
- **Why does `nuvens()` connect `scenes.py` to `numpy`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05456095481670929 - nodes in this community are weakly interconnected._