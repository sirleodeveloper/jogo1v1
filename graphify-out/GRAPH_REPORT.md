# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 384 nodes · 919 edges · 20 communities (14 shown, 6 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 4 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1bd4d7b8`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- main.gd
- duel_sim.gd
- build
- Um Golpe
- arena.gd
- fighter_rig.gd
- duel_view.gd
- boot.gd
- Um Golpe (nome provisório)
- sword_mesh.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- touch.gd
- CLAUDE.md
- test_touch.gd
- bars.gd
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 31 edges
2. `forge()` - 17 edges
3. `make()` - 17 edges
4. `menu()` - 15 edges
5. `build()` - 15 edges
6. `_stage()` - 14 edges
7. `_fight_now()` - 14 edges
8. `label()` - 13 edges
9. `style_screen()` - 13 edges
10. `quick()` - 13 edges

## Surprising Connections (you probably didn't know these)
- `_pause()` --calls--> `reset()`  [EXTRACTED]
  game/main.gd → ui/touch.gd
- `_refresh_rig()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_sword()` --calls--> `build()`  [EXTRACTED]
  game/main.gd → view/sword_mesh.gd
- `options()` --calls--> `set_full()`  [EXTRACTED]
  game/main.gd → view/arena.gd
- `forge()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (20 total, 6 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.08
Nodes (24): boom(), filt(), metal(), music(), loopn(), norm(), pad(), pluck() (+16 more)

### Community 1 - "main.gd"
Cohesion: 0.12
Nodes (52): duck(), _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _btn() (+44 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.09
Nodes (46): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+38 more)

### Community 3 - "build"
Cohesion: 0.08
Nodes (21): build(), add(), cap(), cloth(), flow(), out(), radius(), ring() (+13 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "arena.gd"
Cohesion: 0.10
Nodes (30): _box(), build(), _cap(), _cards(), _cyl(), _fall(), _fixture(), _forest() (+22 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.10
Nodes (30): _process(), _guard_look(), load_all(), default_look(), default_sword(), fix(), stats(), _ready() (+22 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.18
Nodes (19): spark(), _burst(), _buzz(), _camera(), _contact(), _dust(), _event(), _float() (+11 more)

### Community 8 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.50
Nodes (3): Fôlego, Luz e ambiente, Um Golpe (nome provisório)

### Community 10 - "sword_mesh.gd"
Cohesion: 0.44
Nodes (7): _ball(), _blade(), _bow(), build(), _crescent(), _mi(), _tube()

### Community 15 - "touch.gd"
Cohesion: 0.31
Nodes (7): _draw(), _input(), layout(), _ready(), reset(), _sword(), _update()

### Community 17 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 19 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `build()` (e.g. with `hoodp()` and `.mesh()`) actually correct?**
  _`build()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.08148148148148149 - nodes in this community are weakly interconnected._
- **Why does `make()` connect `arena.gd` to `fighter_rig.gd`, `duel_view.gd`, `sword_mesh.gd`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.12220205686630368 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `fighter_rig.gd` to `arena.gd`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08665269042627533 - nodes in this community are weakly interconnected._