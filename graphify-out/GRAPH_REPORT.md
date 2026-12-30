# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 543 nodes · 1353 edges · 21 communities (15 shown, 6 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 52 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c430d2aa`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- fighter_rig.gd
- main.gd
- build
- Um Golpe
- duel_sim.gd
- duel_view.gd
- sword_mesh.gd
- boot.gd
- Um Golpe (nome provisório)
- build_scene.py
- snap.sh
- t.sh
- export.sh
- release.sh
- touch.gd
- CLAUDE.md
- test_touch.gd
- tour.gd
- math
- shots.sh

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 29 edges
3. `forge()` - 17 edges
4. `_stage()` - 15 edges
5. `menu()` - 15 edges
6. `stats()` - 15 edges
7. `label()` - 14 edges
8. `_btn()` - 14 edges
9. `_fight_now()` - 14 edges
10. `build()` - 14 edges

## Surprising Connections (you probably didn't know these)
- `_refresh_rig()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_sword()` --calls--> `build()`  [EXTRACTED]
  game/main.gd → view/sword_mesh.gd
- `forge()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `style_screen()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_random_look()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (21 total, 6 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.17
Nodes (28): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+20 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.05
Nodes (66): _process(), _guard_look(), load_all(), _same(), default_look(), default_sword(), fix(), stats() (+58 more)

### Community 2 - "main.gd"
Cohesion: 0.09
Nodes (65): _loop(), play(), refresh(), set_ambience(), set_music(), mark(), _notification(), report() (+57 more)

### Community 3 - "build"
Cohesion: 0.05
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "duel_sim.gd"
Cohesion: 0.08
Nodes (52): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+44 more)

### Community 6 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 7 - "sword_mesh.gd"
Cohesion: 0.15
Nodes (16): _dress(), setup(), _with(), flat(), make(), _ball(), _blade(), _bow() (+8 more)

### Community 8 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "build_scene.py"
Cohesion: 0.09
Nodes (19): arch_wall(), bleed(), column(), fog(), G(), grass(), lily(), lin() (+11 more)

### Community 15 - "touch.gd"
Cohesion: 0.27
Nodes (9): pack(), _draw(), _input(), layout(), read(), _ready(), stick(), _sword() (+1 more)

### Community 17 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 18 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 19 - "math"
Cohesion: 0.07
Nodes (12): bar(), blobs(), strokes(), capim(), colina(), _go(), _k(), lirios() (+4 more)

## Knowledge Gaps
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.035) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05274725274725275 - nodes in this community are weakly interconnected._
- **Why does `animate()` connect `fighter_rig.gd` to `duel_view.gd`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08885597926693817 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `sword_mesh.gd` to `fighter_rig.gd`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.052313883299798795 - nodes in this community are weakly interconnected._