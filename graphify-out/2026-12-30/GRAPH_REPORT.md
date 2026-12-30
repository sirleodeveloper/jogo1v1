# Graph Report - jogo1v1  (2026-12-30)

## Corpus Check
- 19 files · ~22,506 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 56 file(s) not represented in the graph (top: .gd 31, .gdshader 10, .tscn 7)
- WARNING: 56 of 75 files seen (75%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 507 nodes · 1236 edges · 21 communities (15 shown, 6 thin omitted)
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
- duel_view.gd
- arsenal.gd
- sword_mesh.gd
- Um Golpe (nome provisório)
- tour.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- boot.gd
- CLAUDE.md
- build_scene.py
- shots.sh
- touch.gd
- test_touch.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 39 edges
2. `animate()` - 22 edges
3. `forge()` - 17 edges
4. `menu()` - 15 edges
5. `_fight_now()` - 14 edges
6. `_stage()` - 14 edges
7. `build()` - 14 edges
8. `filt()` - 13 edges
9. `look_screen()` - 13 edges
10. `quick()` - 13 edges

## Surprising Connections (you probably didn't know these)
- `_fight_now()` --calls--> `start()`  [EXTRACTED]
  game/main.gd → view/duel_view.gd
- `forge()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_random_look()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_rig()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_sword()` --calls--> `build()`  [EXTRACTED]
  game/main.gd → view/sword_mesh.gd

## Import Cycles
- None detected.

## Communities (21 total, 6 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.16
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
Nodes (35): add_wound(), animate(), _arm(), _carry(), _child(), clear_wounds(), _cloth(), ease_io() (+27 more)

### Community 6 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 7 - "arsenal.gd"
Cohesion: 0.11
Nodes (22): _process(), _guard_look(), load_all(), _same(), default_look(), default_sword(), fix(), stats() (+14 more)

### Community 8 - "sword_mesh.gd"
Cohesion: 0.15
Nodes (16): _dress(), setup(), _with(), flat(), make(), _ball(), _blade(), _bow() (+8 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 15 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 19 - "build_scene.py"
Cohesion: 0.05
Nodes (38): arch_wall(), bleed(), column(), fbm(), fog(), G(), grass(), kuwahara() (+30 more)

### Community 22 - "touch.gd"
Cohesion: 0.31
Nodes (6): _draw(), _input(), layout(), _ready(), _sword(), _update()

### Community 23 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

## Knowledge Gaps
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `build_scene.py`?**
  _High betweenness centrality (0.038) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10336538461538461 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `sword_mesh.gd` to `fighter_rig.gd`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0859538784067086 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.0525879917184265 - nodes in this community are weakly interconnected._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.10975609756097561 - nodes in this community are weakly interconnected._