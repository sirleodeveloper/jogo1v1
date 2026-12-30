# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 496 nodes · 1204 edges · 26 communities (18 shown, 8 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 52 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e3b1dc63`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- main.gd
- duel_sim.gd
- build
- Um Golpe
- fighter_rig.gd
- duel_view.gd
- arsenal.gd
- sword_mesh.gd
- Um Golpe (nome provisório)
- build_character.py
- snap.sh
- t.sh
- export.sh
- release.sh
- boot.gd
- CLAUDE.md
- .mesh
- build_scene.py
- shots.sh
- scenes.py
- touch.gd
- test_touch.gd
- unit
- radius

## God Nodes (most connected - your core abstractions)
1. `build()` - 38 edges
2. `animate()` - 22 edges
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

## Communities (26 total, 8 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "main.gd"
Cohesion: 0.10
Nodes (57): _loop(), play(), refresh(), set_ambience(), set_music(), _back(), _btn(), _clear_ui() (+49 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.09
Nodes (40): _advance_passive(), attack_from_dir(), can_combine(), _clash(), e_factor(), _enter(), _enter_block(), evades() (+32 more)

### Community 3 - "build"
Cohesion: 0.13
Nodes (18): build(), cap(), clip(), cloak(), wf(), cloth(), cowl(), dome() (+10 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "fighter_rig.gd"
Cohesion: 0.11
Nodes (35): add_wound(), animate(), _arm(), _carry(), _child(), clear_wounds(), _cloth(), ease_io() (+27 more)

### Community 6 - "duel_view.gd"
Cohesion: 0.10
Nodes (34): _attack(), _choose_defense(), think(), distance(), threat(), _ready(), shot(), wait() (+26 more)

### Community 7 - "arsenal.gd"
Cohesion: 0.11
Nodes (22): _process(), _guard_look(), load_all(), _same(), default_look(), default_sword(), fix(), stats() (+14 more)

### Community 8 - "sword_mesh.gd"
Cohesion: 0.15
Nodes (16): _dress(), setup(), _with(), flat(), make(), _ball(), _blade(), _bow() (+8 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.25
Nodes (7): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Roupas, Um Golpe (nome provisório)

### Community 10 - "build_character.py"
Cohesion: 0.15
Nodes (5): facet(), load_obj(), normals(), rot(), target()

### Community 15 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 18 - ".mesh"
Cohesion: 0.20
Nodes (4): folds(), Glb, occlusion(), split()

### Community 19 - "build_scene.py"
Cohesion: 0.07
Nodes (29): arch_wall(), bleed(), column(), fbm(), fog(), G(), grass(), kuwahara() (+21 more)

### Community 21 - "scenes.py"
Cohesion: 0.13
Nodes (9): capim(), colina(), _go(), _k(), lirios(), ruinas(), torii(), sky() (+1 more)

### Community 22 - "touch.gd"
Cohesion: 0.31
Nodes (6): _draw(), _input(), layout(), _ready(), _sword(), _update()

### Community 23 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 24 - "unit"
Cohesion: 0.33
Nodes (6): add(), flow(), skull_r(), sleeve(), wv(), unit()

## Knowledge Gaps
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `build_character.py`, `.mesh`, `unit`, `radius`?**
  _High betweenness centrality (0.037) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `build()` (e.g. with `hoodp()` and `.mesh()`) actually correct?**
  _`build()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10336538461538461 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `sword_mesh.gd` to `fighter_rig.gd`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.09468599033816426 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.12666666666666668 - nodes in this community are weakly interconnected._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10975609756097561 - nodes in this community are weakly interconnected._