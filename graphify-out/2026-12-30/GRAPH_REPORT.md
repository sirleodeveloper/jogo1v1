# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- 22 files · ~26,531 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 76 file(s) not represented in the graph (top: .gd 40, .gdshader 16, .tscn 11)
- WARNING: 76 of 98 files seen (78%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 632 nodes · 1544 edges · 26 communities (17 shown, 9 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 66 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `17edffef`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- fighter_rig.gd
- main.gd
- build
- Um Golpe
- arena.gd
- duel_sim.gd
- duel_view.gd
- build
- Um Golpe (nome provisório)
- build_scene.py
- snap.sh
- t.sh
- export.sh
- release.sh
- boot.gd
- CLAUDE.md
- touch.gd
- diary.gd
- scenes.py
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- test_touch.gd
- hud.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `_sword_part()` - 19 edges
4. `_init()` - 18 edges
5. `look_screen()` - 17 edges
6. `menu()` - 16 edges
7. `build()` - 16 edges
8. `build()` - 16 edges
9. `default_look()` - 15 edges
10. `default_sword()` - 15 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_random_look()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_rig()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_sword_part()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `setup()` --calls--> `stats()`  [EXTRACTED]
  view/fighter_rig.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (26 total, 9 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.19
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.11
Nodes (37): add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds(), _cloth() (+29 more)

### Community 2 - "main.gd"
Cohesion: 0.09
Nodes (66): _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _beside(), _btn() (+58 more)

### Community 3 - "build"
Cohesion: 0.05
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "arena.gd"
Cohesion: 0.09
Nodes (24): _process(), _ready(), wait(), build(), contact(), _dots(), _embers(), _fall() (+16 more)

### Community 6 - "duel_sim.gd"
Cohesion: 0.06
Nodes (70): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _attack() (+62 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.12
Nodes (26): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+18 more)

### Community 8 - "build"
Cohesion: 0.10
Nodes (26): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+18 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "build_scene.py"
Cohesion: 0.05
Nodes (37): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+29 more)

### Community 15 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 17 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 18 - "diary.gd"
Cohesion: 0.50
Nodes (7): heap(), mark(), _notification(), _process(), report(), start(), _system()

### Community 19 - "scenes.py"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 25 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

## Knowledge Gaps
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `build_scene.py`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10520487264673312 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `arena.gd` to `duel_sim.gd`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08792792792792793 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.051251956181533644 - nodes in this community are weakly interconnected._
- **Should `arena.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08717948717948718 - nodes in this community are weakly interconnected._