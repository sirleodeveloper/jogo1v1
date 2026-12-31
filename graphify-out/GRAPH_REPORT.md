# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1087 nodes · 2619 edges · 50 communities (37 shown, 13 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 100 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e76b2ad6`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- view/arena.gd
- build
- Um Golpe
- real/main.gd
- fighter_rig.gd
- rig.gd
- sys
- Um Golpe (nome provisório)
- build
- snap.sh
- t.sh
- export.sh
- release.sh
- arsenal.gd
- CLAUDE.md
- duel_sim.gd
- duel_view.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- real/arena.gd
- tufts.py
- kosode
- duel.gd
- gaiola.py
- cloth.py
- golpes.gd
- lugar.py
- _init
- Scene
- boot.gd
- clima.gd
- dress.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- corte.gd
- bot.gd
- ponte.gd
- _water
- flow.gd
- test_touch.gd
- Glb
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 26 edges
4. `_sword_part()` - 19 edges
5. `make()` - 19 edges
6. `_init()` - 18 edges
7. `label()` - 17 edges
8. `look_screen()` - 17 edges
9. `kosode()` - 16 edges
10. `menu()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_done()` --calls--> `encode()`  [EXTRACTED]
  ui/pad.gd → view/engrave.gd
- `read()` --calls--> `pack()`  [EXTRACTED]
  ui/touch.gd → sim/duel_sim.gd

## Import Cycles
- None detected.

## Communities (50 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "game/main.gd"
Cohesion: 0.07
Nodes (76): _loop(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification(), _process() (+68 more)

### Community 2 - "view/arena.gd"
Cohesion: 0.05
Nodes (49): _process(), _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet() (+41 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "real/main.gd"
Cohesion: 0.07
Nodes (38): play(), names(), _ok(), _photo(), _photos(), _ready(), _wait(), _ready() (+30 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.10
Nodes (37): add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds(), _cloth() (+29 more)

### Community 7 - "rig.gd"
Cohesion: 0.07
Nodes (23): _ready(), _sync(), can(), _falls(), feed(), _go(), _mat(), _pass() (+15 more)

### Community 8 - "sys"
Cohesion: 0.09
Nodes (4): place(), raios(), shade(), lay()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "build"
Cohesion: 0.10
Nodes (24): _air(), _blades(), build(), _dust_(), _field(), _flare(), _ground_(), _rain() (+16 more)

### Community 15 - "arsenal.gd"
Cohesion: 0.12
Nodes (21): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+13 more)

### Community 17 - "duel_sim.gd"
Cohesion: 0.14
Nodes (29): _ready(), _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades() (+21 more)

### Community 18 - "duel_view.gd"
Cohesion: 0.14
Nodes (23): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+15 more)

### Community 19 - "math"
Cohesion: 0.07
Nodes (25): bar(), blobs(), strokes(), capim(), colina(), sky(), _go(), _k() (+17 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "real/arena.gd"
Cohesion: 0.14
Nodes (19): contact(), _drag(), height(), _relief(), ripple(), _snowy(), _splash(), step() (+11 more)

### Community 26 - "tufts.py"
Cohesion: 0.15
Nodes (14): ajisai(), bed(), blade(), bloom(), cosmos(), higan(), iris(), leaf() (+6 more)

### Community 27 - "kosode"
Cohesion: 0.18
Nodes (12): compact(), norms(), simulate(), sst(), tris(), bodypart(), twist(), axis_t() (+4 more)

### Community 28 - "duel.gd"
Cohesion: 0.18
Nodes (11): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+3 more)

### Community 30 - "cloth.py"
Cohesion: 0.14
Nodes (11): caster(), charts(), closest_weights(), decimate(), lap(), read(), resample(), rim_smooth() (+3 more)

### Community 31 - "golpes.gd"
Cohesion: 0.23
Nodes (15): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+7 more)

### Community 32 - "lugar.py"
Cohesion: 0.06
Nodes (22): spread(), load(), noise(), nz(), over(), tex(), tint(), at() (+14 more)

### Community 33 - "_init"
Cohesion: 0.27
Nodes (13): pack(), _read_input(), step(), balance(), bd(), duel(), fresh(), _init() (+5 more)

### Community 35 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 36 - "clima.gd"
Cohesion: 0.30
Nodes (11): _hour(), _look_up(), _process(), _sun_open(), aim(), born(), go(), put() (+3 more)

### Community 37 - "dress.py"
Cohesion: 0.12
Nodes (21): mhclo(), ao(), hit(), join(), ribbon(), ringpath(), spline(), unit() (+13 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.33
Nodes (5): Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.09
Nodes (19): beam(), fn(), haze(), model(), noise(), pillar(), plain(), put() (+11 more)

### Community 41 - "numpy"
Cohesion: 0.14
Nodes (17): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+9 more)

### Community 42 - "corte.gd"
Cohesion: 0.24
Nodes (6): _mow(), cut(), fill(), _put(), step(), toss()

### Community 43 - "bot.gd"
Cohesion: 0.36
Nodes (7): _attack(), _choose_defense(), think(), distance(), reach_of(), threat(), _train_bot()

### Community 44 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 45 - "_water"
Cohesion: 0.29
Nodes (4): _back(), _bridge(), _quad(), _water()

### Community 46 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 47 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 49 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06894790602655772 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `numpy`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Should `view/arena.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0517503805175038 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05575065847234416 - nodes in this community are weakly interconnected._
- **Should `real/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07493061979648474 - nodes in this community are weakly interconnected._