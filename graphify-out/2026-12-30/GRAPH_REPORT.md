# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- 19 files · ~21,066 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 52 file(s) not represented in the graph (top: .gd 28, .gdshader 10, .tscn 6)
- WARNING: 52 of 71 files seen (73%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 504 nodes · 1305 edges · 22 communities (16 shown, 6 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 52 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e3b1dc63`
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
- build_scene.py
- shots.sh
- scenes.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 38 edges
2. `animate()` - 18 edges
3. `forge()` - 17 edges
4. `_castle()` - 17 edges
5. `_village()` - 17 edges
6. `make()` - 17 edges
7. `_box()` - 16 edges
8. `build()` - 16 edges
9. `menu()` - 15 edges
10. `_cyl()` - 15 edges

## Surprising Connections (you probably didn't know these)
- `_fight_now()` --calls--> `start()`  [EXTRACTED]
  game/main.gd → view/duel_view.gd
- `options()` --calls--> `set_full()`  [EXTRACTED]
  game/main.gd → view/arena.gd
- `_random_look()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_sword()` --calls--> `build()`  [EXTRACTED]
  game/main.gd → view/sword_mesh.gd
- `_watch()` --calls--> `store()`  [EXTRACTED]
  view/duel_view.gd → game/save.gd

## Import Cycles
- None detected.

## Communities (22 total, 6 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.14
Nodes (24): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+16 more)

### Community 1 - "main.gd"
Cohesion: 0.11
Nodes (56): duck(), _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _btn() (+48 more)

### Community 2 - "arena.gd"
Cohesion: 0.18
Nodes (43): _arch(), _banner(), _barrel(), _box(), build(), _cards(), _castle(), _crate() (+35 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (34): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cowl() (+26 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "duel_sim.gd"
Cohesion: 0.09
Nodes (46): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+38 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.09
Nodes (38): _process(), _guard_look(), load_all(), default_look(), default_sword(), fix(), _ready(), _ready() (+30 more)

### Community 7 - "sword_mesh.gd"
Cohesion: 0.18
Nodes (13): _dress(), setup(), _with(), flat(), _ball(), _blade(), _bow(), _box() (+5 more)

### Community 8 - "duel_view.gd"
Cohesion: 0.14
Nodes (22): spark(), _blood(), _burst(), _buzz(), _camera(), _dust(), _event(), _float() (+14 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.25
Nodes (7): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Roupas, Um Golpe (nome provisório)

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

### Community 19 - "build_scene.py"
Cohesion: 0.07
Nodes (26): arch_wall(), bleed(), column(), fbm(), fog(), G(), grass(), kuwahara() (+18 more)

### Community 21 - "scenes.py"
Cohesion: 0.13
Nodes (9): capim(), colina(), _go(), _k(), lirios(), ruinas(), torii(), sky() (+1 more)

## Knowledge Gaps
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.036) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `build()` (e.g. with `hoodp()` and `.mesh()`) actually correct?**
  _`build()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.13526570048309178 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `sword_mesh.gd` to `arena.gd`, `fighter_rig.gd`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.1080389144905274 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05649717514124294 - nodes in this community are weakly interconnected._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0859538784067086 - nodes in this community are weakly interconnected._