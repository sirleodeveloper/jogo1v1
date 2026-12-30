# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- 14 files · ~9,425 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 50 file(s) not represented in the graph (top: .gd 24, .gdshader 13, .tscn 5)
- WARNING: 50 of 64 files seen (78%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 344 nodes · 823 edges · 22 communities (15 shown, 7 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 4 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `76f5a71e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- main.gd
- duel_sim.gd
- build
- Um Golpe
- fighter_rig.gd
- arena.gd
- duel_view.gd
- boot.gd
- brief.md
- arsenal.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- sword_mesh.gd
- CLAUDE.md
- touch.gd
- test_touch.gd
- hud.gd
- bars.gd
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 31 edges
2. `forge()` - 17 edges
3. `menu()` - 15 edges
4. `_fight_now()` - 14 edges
5. `_stage()` - 14 edges
6. `quick()` - 13 edges
7. `style_screen()` - 13 edges
8. `label()` - 13 edges
9. `animate()` - 13 edges
10. `_event()` - 13 edges

## Surprising Connections (you probably didn't know these)
- `_pause()` --calls--> `reset()`  [EXTRACTED]
  game/main.gd → ui/touch.gd
- `_fight_now()` --calls--> `start()`  [EXTRACTED]
  game/main.gd → view/duel_view.gd
- `forge()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `random_build()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_rig()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (22 total, 7 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.16
Nodes (18): boom(), filt(), metal(), music(), loopn(), norm(), pad(), pluck() (+10 more)

### Community 1 - "main.gd"
Cohesion: 0.12
Nodes (52): duck(), _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _btn() (+44 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.11
Nodes (41): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), _clash(), distance(), e_factor() (+33 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (21): build(), add(), cap(), cloth(), flow(), out(), radius(), ring() (+13 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (23): _process(), add_wound(), animate(), _arm(), _child(), clear_wounds(), _dress(), ease_io() (+15 more)

### Community 6 - "arena.gd"
Cohesion: 0.17
Nodes (20): _box(), build(), _cap(), _cards(), _cyl(), _fall(), _forest(), _ground() (+12 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.23
Nodes (16): _burst(), _buzz(), _camera(), _contact(), _dust(), _event(), _float(), _mid() (+8 more)

### Community 8 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 10 - "arsenal.gd"
Cohesion: 0.32
Nodes (8): _guard_look(), load_all(), default_look(), default_sword(), fix(), stats(), _ready(), _ready()

### Community 15 - "sword_mesh.gd"
Cohesion: 0.44
Nodes (7): _ball(), _blade(), _bow(), build(), _crescent(), _mi(), _tube()

### Community 17 - "touch.gd"
Cohesion: 0.31
Nodes (7): _draw(), _input(), layout(), _ready(), reset(), _sword(), _update()

### Community 18 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 19 - "hud.gd"
Cohesion: 0.40
Nodes (3): _bar(), _draw(), _ready()

### Community 21 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **7 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `build()` (e.g. with `hoodp()` and `.mesh()`) actually correct?**
  _`build()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.12406015037593984 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `fighter_rig.gd` to `arena.gd`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.1111111111111111 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `arena.gd` to `arsenal.gd`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.06382978723404255 - nodes in this community are weakly interconnected._