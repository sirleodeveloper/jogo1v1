# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- 17 files · ~13,372 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 59 file(s) not represented in the graph (top: .gd 29, .gdshader 15, .tscn 6)
- WARNING: 59 of 76 files seen (78%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 402 nodes · 954 edges · 21 communities (15 shown, 6 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 5 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `4550e60c`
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
- hud.gd
- tour.gd
- shots.sh

## God Nodes (most connected - your core abstractions)
1. `build()` - 38 edges
2. `forge()` - 17 edges
3. `make()` - 17 edges
4. `menu()` - 15 edges
5. `build()` - 15 edges
6. `_fight_now()` - 14 edges
7. `_stage()` - 14 edges
8. `quick()` - 13 edges
9. `style_screen()` - 13 edges
10. `label()` - 13 edges

## Surprising Connections (you probably didn't know these)
- `_pause()` --calls--> `reset()`  [EXTRACTED]
  game/main.gd → ui/touch.gd
- `_fight_now()` --calls--> `start()`  [EXTRACTED]
  game/main.gd → view/duel_view.gd
- `forge()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `options()` --calls--> `set_full()`  [EXTRACTED]
  game/main.gd → view/arena.gd
- `random_build()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (21 total, 6 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.06
Nodes (33): boom(), filt(), metal(), music(), birds(), fire(), loopn(), owl() (+25 more)

### Community 1 - "main.gd"
Cohesion: 0.11
Nodes (54): duck(), _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _btn() (+46 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.10
Nodes (42): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+34 more)

### Community 3 - "build"
Cohesion: 0.08
Nodes (27): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cowl() (+19 more)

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
Cohesion: 0.19
Nodes (20): spark(), _burst(), _buzz(), _camera(), _contact(), _dust(), _event(), _float() (+12 more)

### Community 8 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.29
Nodes (6): Armas e corpo, Efeitos, Fôlego, Luz e ambiente, Roupas, Um Golpe (nome provisório)

### Community 10 - "sword_mesh.gd"
Cohesion: 0.44
Nodes (7): _ball(), _blade(), _bow(), build(), _crescent(), _mi(), _tube()

### Community 15 - "touch.gd"
Cohesion: 0.31
Nodes (7): _draw(), _input(), layout(), _ready(), reset(), _sword(), _update()

### Community 17 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 18 - "hud.gd"
Cohesion: 0.40
Nodes (3): _bar(), _draw(), _ready()

### Community 19 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.032) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `build()` (e.g. with `hoodp()` and `.mesh()`) actually correct?**
  _`build()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.0649692712906058 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `fighter_rig.gd` to `arena.gd`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10893707033315705 - nodes in this community are weakly interconnected._
- **Why does `make()` connect `arena.gd` to `fighter_rig.gd`, `duel_view.gd`, `sword_mesh.gd`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10453283996299723 - nodes in this community are weakly interconnected._