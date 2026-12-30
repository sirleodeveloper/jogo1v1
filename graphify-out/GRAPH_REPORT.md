# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 515 nodes · 1266 edges · 25 communities (17 shown, 8 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 52 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `42fceacb`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- main.gd
- duel_sim.gd
- build
- Um Golpe
- fighter_rig.gd
- arsenal.gd
- duel_view.gd
- sword_mesh.gd
- Um Golpe (nome provisório)
- .__init__
- snap.sh
- t.sh
- export.sh
- release.sh
- numpy
- CLAUDE.md
- boot.gd
- Scene
- math
- shots.sh
- touch.gd
- test_touch.gd
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 39 edges
2. `animate()` - 25 edges
3. `forge()` - 17 edges
4. `menu()` - 15 edges
5. `_stage()` - 14 edges
6. `_fight_now()` - 14 edges
7. `build()` - 14 edges
8. `filt()` - 13 edges
9. `label()` - 13 edges
10. `style_screen()` - 13 edges

## Surprising Connections (you probably didn't know these)
- `_refresh_rig()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_sword()` --calls--> `build()`  [EXTRACTED]
  game/main.gd → view/sword_mesh.gd
- `_process()` --calls--> `animate()`  [EXTRACTED]
  game/main.gd → view/fighter_rig.gd
- `forge()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `style_screen()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (25 total, 8 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.19
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "main.gd"
Cohesion: 0.10
Nodes (57): _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _btn(), _clear_ui() (+49 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.09
Nodes (46): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+38 more)

### Community 3 - "build"
Cohesion: 0.05
Nodes (41): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cowl() (+33 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "fighter_rig.gd"
Cohesion: 0.11
Nodes (36): add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds(), _cloth() (+28 more)

### Community 6 - "arsenal.gd"
Cohesion: 0.10
Nodes (26): _process(), _guard_look(), load_all(), _same(), default_look(), default_sword(), fix(), stats() (+18 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 8 - "sword_mesh.gd"
Cohesion: 0.15
Nodes (16): _dress(), setup(), _with(), flat(), make(), _ball(), _blade(), _bow() (+8 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - ".__init__"
Cohesion: 0.18
Nodes (12): arch_wall(), column(), grass(), lily(), M, pagoda(), pampas(), pine() (+4 more)

### Community 15 - "numpy"
Cohesion: 0.20
Nodes (12): bleed(), fbm(), fog(), kuwahara(), lin(), mat(), paint(), ray() (+4 more)

### Community 17 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 19 - "math"
Cohesion: 0.11
Nodes (12): bar(), blobs(), strokes(), capim(), colina(), _go(), _k(), lirios() (+4 more)

### Community 21 - "touch.gd"
Cohesion: 0.31
Nodes (6): _draw(), _input(), layout(), _ready(), _sword(), _update()

### Community 23 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 24 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.037) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10336538461538461 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `sword_mesh.gd` to `fighter_rig.gd`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0859538784067086 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `numpy`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.0525879917184265 - nodes in this community are weakly interconnected._