# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 975 nodes · 2334 edges · 47 communities (34 shown, 13 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 85 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `13c93b92`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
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
- dress.py
- view/arena.gd
- scenes.py
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- build_scene.py
- marks.gd
- tufts.py
- rig.gd
- cloth.py
- gaiola.py
- golpes.gd
- boot.gd
- field.py
- clima.gd
- view/poses.gd
- _solve
- setup
- kosode
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- tex.py
- flow.gd
- sys
- contact
- Glb

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `_sword_part()` - 19 edges
4. `build()` - 19 edges
5. `_init()` - 18 edges
6. `label()` - 17 edges
7. `look_screen()` - 17 edges
8. `kosode()` - 16 edges
9. `menu()` - 16 edges
10. `default_sword()` - 16 edges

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

## Communities (47 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.27
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.05
Nodes (68): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+60 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "real/main.gd"
Cohesion: 0.05
Nodes (47): _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one(), _parts() (+39 more)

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
Cohesion: 0.12
Nodes (17): _air(), _back(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+9 more)

### Community 15 - "fighter_rig.gd"
Cohesion: 0.15
Nodes (21): _ready(), add_wound(), animate(), clear_wounds(), _cloth(), ease_io(), _euler(), _feet() (+13 more)

### Community 17 - "dress.py"
Cohesion: 0.14
Nodes (19): mhclo(), ao(), join(), ribbon(), spline(), unit(), add(), belt() (+11 more)

### Community 18 - "view/arena.gd"
Cohesion: 0.13
Nodes (13): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+5 more)

### Community 19 - "scenes.py"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - "build_scene.py"
Cohesion: 0.06
Nodes (34): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+26 more)

### Community 25 - "marks.gd"
Cohesion: 0.16
Nodes (15): contact(), _drag(), step(), thud(), _dust(), fill(), kick(), _put() (+7 more)

### Community 26 - "tufts.py"
Cohesion: 0.27
Nodes (4): blade(), low(), Mesh, susuki()

### Community 27 - "rig.gd"
Cohesion: 0.17
Nodes (10): height(), _relief(), _cloth(), _floor(), _foot_yaw(), _pelvis(), _plant(), _sleeve() (+2 more)

### Community 28 - "cloth.py"
Cohesion: 0.14
Nodes (13): bar(), blobs(), strokes(), caster(), charts(), closest_weights(), decimate(), hit() (+5 more)

### Community 30 - "golpes.gd"
Cohesion: 0.29
Nodes (11): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+3 more)

### Community 31 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 32 - "field.py"
Cohesion: 0.17
Nodes (5): noise(), nz(), over(), tex(), tint()

### Community 33 - "clima.gd"
Cohesion: 0.30
Nodes (11): _hour(), _process(), _sun_open(), aim(), born(), go(), names(), put() (+3 more)

### Community 34 - "view/poses.gd"
Cohesion: 0.24
Nodes (11): _carry(), ease_out(), _stance(), _swing(), _arc(), blade_q(), death(), mix() (+3 more)

### Community 35 - "_solve"
Cohesion: 0.29
Nodes (11): _arm(), _child(), _clear(), _foot_yaw(), _frame(), _ik(), _limb(), _pelvis() (+3 more)

### Community 36 - "setup"
Cohesion: 0.24
Nodes (5): _katana(), setup(), _springs(), _dress(), _with()

### Community 37 - "kosode"
Cohesion: 0.17
Nodes (14): compact(), norms(), read(), simulate(), smooth(), sst(), tris(), bodypart() (+6 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.40
Nodes (4): Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.16
Nodes (10): beam(), fn(), haze(), model(), noise(), plain(), scan(), terrain() (+2 more)

### Community 41 - "tex.py"
Cohesion: 0.18
Nodes (6): strip(), view(), ground(), pack(), rgba(), skin()

### Community 42 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 43 - "sys"
Cohesion: 0.12
Nodes (3): exr(), shot(), leafmat()

### Community 44 - "contact"
Cohesion: 0.67
Nodes (3): _process(), contact(), part()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `cloth.py`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `view/arena.gd` to `build`, `arsenal.gd`, `real/arena.gd`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05389942788316772 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05575065847234416 - nodes in this community are weakly interconnected._
- **Should `real/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05352112676056338 - nodes in this community are weakly interconnected._