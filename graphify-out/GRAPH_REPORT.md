# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 629 nodes · 1533 edges · 26 communities (17 shown, 9 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 66 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e56be955`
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
- pad.gd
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
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `_sword_part()` - 19 edges
4. `_init()` - 18 edges
5. `look_screen()` - 17 edges
6. `menu()` - 16 edges
7. `build()` - 16 edges
8. `build()` - 16 edges
9. `label()` - 15 edges
10. `training()` - 15 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_done()` --calls--> `encode()`  [EXTRACTED]
  ui/pad.gd → view/engrave.gd
- `menu()` --calls--> `entry()`  [EXTRACTED]
  game/main.gd → ui/kit.gd
- `menu()` --calls--> `rule()`  [EXTRACTED]
  game/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (26 total, 9 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.11
Nodes (28): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+20 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (59): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+51 more)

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
Cohesion: 0.06
Nodes (39): _process(), _ready(), wait(), build(), contact(), _dots(), _embers(), _fall() (+31 more)

### Community 6 - "duel_sim.gd"
Cohesion: 0.08
Nodes (52): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+44 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.16
Nodes (23): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+15 more)

### Community 8 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "build_scene.py"
Cohesion: 0.07
Nodes (28): arch_wall(), branch(), go(), column(), fbm(), fog(), G(), grass() (+20 more)

### Community 15 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 17 - "touch.gd"
Cohesion: 0.33
Nodes (7): _draw(), _input(), layout(), _ready(), stick(), _sword(), _update()

### Community 18 - "diary.gd"
Cohesion: 0.50
Nodes (7): heap(), mark(), _notification(), _process(), report(), start(), _system()

### Community 19 - "scenes.py"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 25 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.10740203193033382 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `arena.gd` to `fighter_rig.gd`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.061668289516390785 - nodes in this community are weakly interconnected._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08792792792792793 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.052313883299798795 - nodes in this community are weakly interconnected._