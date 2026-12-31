# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 933 nodes · 2243 edges · 39 communities (28 shown, 11 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 85 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e9edf10f`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- numpy
- game/main.gd
- duel_sim.gd
- build
- Um Golpe
- real/main.gd
- build
- arsenal.gd
- duel_view.gd
- Um Golpe (nome provisório)
- real/arena.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- fighter_rig.gd
- CLAUDE.md
- cloth.py
- rig.gd
- scenes.py
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- build_scene.py
- view/arena.gd
- tufts.py
- boot.gd
- view/poses.gd
- clima.gd
- _solve
- marks.gd
- field.py
- leaves.gd
- flow.gd
- test_touch.gd
- contact
- Imagem realista: o que cada técnica pedida virou
- CREDITOS.md

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `_sword_part()` - 19 edges
4. `build()` - 18 edges
5. `_init()` - 18 edges
6. `label()` - 17 edges
7. `look_screen()` - 17 edges
8. `kosode()` - 16 edges
9. `menu()` - 16 edges
10. `build()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_done()` --calls--> `encode()`  [EXTRACTED]
  ui/pad.gd → view/engrave.gd
- `_ready()` --calls--> `theme()`  [EXTRACTED]
  real/main.gd → ui/kit.gd
- `_box()` --calls--> `label()`  [EXTRACTED]
  real/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (39 total, 11 thin omitted)

### Community 0 - "numpy"
Cohesion: 0.05
Nodes (42): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+34 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.06
Nodes (62): _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+54 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "real/main.gd"
Cohesion: 0.07
Nodes (36): names(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+28 more)

### Community 6 - "build"
Cohesion: 0.08
Nodes (33): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+25 more)

### Community 7 - "arsenal.gd"
Cohesion: 0.13
Nodes (18): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+10 more)

### Community 8 - "duel_view.gd"
Cohesion: 0.12
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "real/arena.gd"
Cohesion: 0.13
Nodes (17): _air(), _back(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+9 more)

### Community 15 - "fighter_rig.gd"
Cohesion: 0.15
Nodes (21): _ready(), add_wound(), animate(), clear_wounds(), _cloth(), ease_io(), _euler(), _feet() (+13 more)

### Community 17 - "cloth.py"
Cohesion: 0.05
Nodes (45): mhclo(), ao(), caster(), charts(), closest_weights(), compact(), decimate(), Glb (+37 more)

### Community 18 - "rig.gd"
Cohesion: 0.11
Nodes (12): height(), cloth(), _floor(), _foot_yaw(), _katana(), outfit(), _pelvis(), _plant() (+4 more)

### Community 19 - "scenes.py"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - "build_scene.py"
Cohesion: 0.06
Nodes (34): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+26 more)

### Community 25 - "view/arena.gd"
Cohesion: 0.13
Nodes (13): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+5 more)

### Community 26 - "tufts.py"
Cohesion: 0.19
Nodes (5): blade(), leafmat(), low(), Mesh, susuki()

### Community 27 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 28 - "view/poses.gd"
Cohesion: 0.24
Nodes (11): _carry(), ease_out(), _stance(), _swing(), _arc(), blade_q(), death(), mix() (+3 more)

### Community 29 - "clima.gd"
Cohesion: 0.35
Nodes (10): _hour(), _process(), _sun_open(), aim(), born(), go(), put(), skip() (+2 more)

### Community 30 - "_solve"
Cohesion: 0.29
Nodes (11): _arm(), _child(), _clear(), _foot_yaw(), _frame(), _ik(), _limb(), _pelvis() (+3 more)

### Community 31 - "marks.gd"
Cohesion: 0.29
Nodes (8): contact(), _drag(), clear(), drag(), flush(), foot(), _row(), stamp()

### Community 32 - "field.py"
Cohesion: 0.17
Nodes (5): noise(), nz(), over(), tex(), tint()

### Community 33 - "leaves.gd"
Cohesion: 0.32
Nodes (7): step(), thud(), _dust(), fill(), kick(), _put(), step()

### Community 34 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 35 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 36 - "contact"
Cohesion: 0.67
Nodes (3): _process(), contact(), part()

## Knowledge Gaps
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.051446321102698506 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `view/arena.gd` to `build`, `arsenal.gd`, `real/arena.gd`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0624048706240487 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05575065847234416 - nodes in this community are weakly interconnected._