# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1261 nodes · 3085 edges · 51 communities (39 shown, 12 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 127 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1e9e3101`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- real/main.gd
- duel_sim.gd
- build
- Um Golpe
- game/main.gd
- duel.gd
- rig.gd
- numpy
- Um Golpe (nome provisório)
- build
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- arsenal.gd
- duel_view.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- build_scene.py
- fighter_rig.gd
- tufts.py
- view/arena.gd
- animate
- real/arena.gd
- clima.gd
- boot.gd
- lugar.py
- corte.gd
- ponte.gd
- _water
- flow.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- Jogo realista (ramo `realista`)
- lin
- os
- marks.gd
- _ground_
- contact
- _ready
- dress.py
- sons_corte.py
- espadas.py
- Glb

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 26 edges
4. `make()` - 20 edges
5. `_sword_part()` - 19 edges
6. `_init()` - 18 edges
7. `look_screen()` - 17 edges
8. `stats()` - 17 edges
9. `kosode()` - 16 edges
10. `menu()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `disc()` --indirect_call--> `T()`  [INFERRED]
  tools/real/field.py → tools/real/sons_chao.py
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_done()` --calls--> `encode()`  [EXTRACTED]
  ui/pad.gd → view/engrave.gd

## Import Cycles
- None detected.

## Communities (51 total, 12 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "real/main.gd"
Cohesion: 0.06
Nodes (79): play(), _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep() (+71 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.05
Nodes (68): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+60 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "game/main.gd"
Cohesion: 0.08
Nodes (72): _loop(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification(), _process() (+64 more)

### Community 6 - "duel.gd"
Cohesion: 0.05
Nodes (46): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+38 more)

### Community 7 - "rig.gd"
Cohesion: 0.06
Nodes (37): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+29 more)

### Community 8 - "numpy"
Cohesion: 0.07
Nodes (20): bar(), blobs(), strokes(), exr(), load(), strip(), place(), raios() (+12 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.11), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "build"
Cohesion: 0.08
Nodes (33): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+25 more)

### Community 15 - "build"
Cohesion: 0.10
Nodes (24): _air(), _blades(), build(), _dust_(), _field(), _flare(), _look_up(), _rain() (+16 more)

### Community 17 - "arsenal.gd"
Cohesion: 0.13
Nodes (19): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+11 more)

### Community 18 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - "build_scene.py"
Cohesion: 0.06
Nodes (26): arch_wall(), bleed(), branch(), go(), column(), G(), grass(), kuwahara() (+18 more)

### Community 25 - "fighter_rig.gd"
Cohesion: 0.15
Nodes (23): add_wound(), _arm(), _child(), _clear(), clear_wounds(), ease_io(), _euler(), _feet() (+15 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "view/arena.gd"
Cohesion: 0.13
Nodes (13): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+5 more)

### Community 28 - "animate"
Cohesion: 0.18
Nodes (18): animate(), _carry(), _cloth(), ease_out(), _life(), _place_hat(), _self_shade(), _spring() (+10 more)

### Community 29 - "real/arena.gd"
Cohesion: 0.24
Nodes (15): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+7 more)

### Community 30 - "clima.gd"
Cohesion: 0.22
Nodes (11): _hour(), _process(), _sun_open(), _weather(), aim(), born(), go(), put() (+3 more)

### Community 31 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 32 - "lugar.py"
Cohesion: 0.09
Nodes (18): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+10 more)

### Community 33 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 34 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 35 - "_water"
Cohesion: 0.29
Nodes (4): _back(), _bridge(), _quad(), _water()

### Community 36 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 37 - "cloth.py"
Cohesion: 0.11
Nodes (21): charts(), closest_weights(), compact(), decimate(), lap(), norms(), read(), resample() (+13 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.25
Nodes (7): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`), Personalização (`real/visual.gd`, `real/pecas.gd`)

### Community 39 - "backdrop.py"
Cohesion: 0.09
Nodes (21): bamboo(), bar(), beam(), fn(), haze(), model(), noise(), pillar() (+13 more)

### Community 41 - "lin"
Cohesion: 0.33
Nodes (8): disc(), fbm(), fog(), lin(), ray(), ridges(), sky(), stars()

### Community 42 - "os"
Cohesion: 0.12
Nodes (3): mhclo(), caster(), image()

### Community 43 - "marks.gd"
Cohesion: 0.39
Nodes (6): clear(), drag(), flush(), foot(), _row(), stamp()

### Community 44 - "_ground_"
Cohesion: 0.33
Nodes (4): _ground_(), height(), _relief(), _pelvis()

### Community 45 - "contact"
Cohesion: 0.67
Nodes (3): _process(), contact(), part()

### Community 48 - "dress.py"
Cohesion: 0.11
Nodes (21): ao(), hit(), join(), ribbon(), ringpath(), spline(), tube(), unit() (+13 more)

### Community 50 - "sons_corte.py"
Cohesion: 0.19
Nodes (13): add(), bub(), filt(), grains(), hiss(), save(), T(), thump() (+5 more)

### Community 53 - "espadas.py"
Cohesion: 0.12
Nodes (4): load(), put(), tang(), tsuba()

## Knowledge Gaps
- **12 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `real/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05567765567765568 - nodes in this community are weakly interconnected._
- **Why does `lin()` connect `lin` to `numpy`, `build_scene.py`, `lugar.py`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05220883534136546 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07828967178560675 - nodes in this community are weakly interconnected._