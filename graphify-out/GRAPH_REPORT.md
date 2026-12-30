# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 439 nodes · 1100 edges · 20 communities (14 shown, 6 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 5 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `4550e60c`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- main.gd
- arena.gd
- build
- Um Golpe
- duel_sim.gd
- fighter_rig.gd
- sword_mesh.gd
- duel_view.gd
- Um Golpe (nome provisório)
- boot.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- touch.gd
- CLAUDE.md
- test_touch.gd
- tour.gd
- shots.sh

## God Nodes (most connected - your core abstractions)
1. `build()` - 38 edges
2. `animate()` - 18 edges
3. `build()` - 18 edges
4. `forge()` - 17 edges
5. `make()` - 17 edges
6. `_village()` - 17 edges
7. `_castle()` - 17 edges
8. `_box()` - 16 edges
9. `menu()` - 15 edges
10. `_mat()` - 15 edges

## Surprising Connections (you probably didn't know these)
- `_refresh_rig()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_sword()` --calls--> `build()`  [EXTRACTED]
  game/main.gd → view/sword_mesh.gd
- `options()` --calls--> `set_full()`  [EXTRACTED]
  game/main.gd → view/arena.gd
- `forge()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `style_screen()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (20 total, 6 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.07
Nodes (30): boom(), filt(), metal(), music(), birds(), fire(), loopn(), owl() (+22 more)

### Community 1 - "main.gd"
Cohesion: 0.11
Nodes (55): duck(), _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _btn() (+47 more)

### Community 2 - "arena.gd"
Cohesion: 0.12
Nodes (43): _arch(), _banner(), _barrel(), _box(), build(), _cards(), _castle(), _crate() (+35 more)

### Community 3 - "build"
Cohesion: 0.07
Nodes (30): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cowl() (+22 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "duel_sim.gd"
Cohesion: 0.08
Nodes (47): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+39 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.08
Nodes (42): _process(), _guard_look(), load_all(), default_look(), default_sword(), fix(), stats(), _ready() (+34 more)

### Community 7 - "sword_mesh.gd"
Cohesion: 0.14
Nodes (14): _dress(), setup(), _with(), flat(), _ball(), _blade(), _bow(), _box() (+6 more)

### Community 8 - "duel_view.gd"
Cohesion: 0.22
Nodes (17): spark(), _blood(), _burst(), _buzz(), _camera(), _dust(), _event(), _float() (+9 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.29
Nodes (6): Armas e corpo, Efeitos, Fôlego, Luz e ambiente, Roupas, Um Golpe (nome provisório)

### Community 10 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 15 - "touch.gd"
Cohesion: 0.31
Nodes (6): _draw(), _input(), layout(), _ready(), _sword(), _update()

### Community 17 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 18 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.027) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `build()` (e.g. with `hoodp()` and `.mesh()`) actually correct?**
  _`build()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.073224043715847 - nodes in this community are weakly interconnected._
- **Why does `make()` connect `arena.gd` to `fighter_rig.gd`, `sword_mesh.gd`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10999471179270227 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `sword_mesh.gd` to `arena.gd`, `fighter_rig.gd`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **Should `arena.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.11554748941318814 - nodes in this community are weakly interconnected._