# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1419 nodes · 3477 edges · 72 communities (59 shown, 13 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 171 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `14aaa042`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- real/main.gd
- game/main.gd
- build
- Um Golpe
- fighter_rig.gd
- rig.gd
- arsenal.gd
- os
- Um Golpe (nome provisório)
- duel_sim.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- dress.py
- view/arena.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- duel_view.gd
- tufts.py
- _init
- build_scene.py
- real/arena.gd
- clima.gd
- duel.gd
- Scene
- pano.gd
- make
- sst
- pad.gd
- cloth.py
- cv2
- backdrop.py
- Jogo realista (ramo `realista`)
- field.py
- pessoas.py
- lugares.gd
- boot.gd
- fundos.py
- corte.gd
- sys
- bot.gd
- build
- lugar.py
- Glb
- unit
- real/fx.gd
- ponte.gd
- touch.gd
- numpy
- _ground_
- cabeca.py
- norms
- espadas.py
- flow.gd
- marks.gd
- dev_app.gd
- sakura
- arms_real.gd
- _dress
- test_touch.gd
- dev_bench.gd
- view/fx.gd
- tour.gd
- contact

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `sst()` - 28 edges
4. `unit()` - 28 edges
5. `build()` - 26 edges
6. `malha()` - 22 edges
7. `make()` - 20 edges
8. `_sword_part()` - 19 edges
9. `obj()` - 18 edges
10. `_init()` - 18 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_ready()` --calls--> `setup()`  [EXTRACTED]
  real/dev_lugar.gd → sim/bot.gd
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `shade()` --calls--> `unit()`  [INFERRED]
  tools/real/dress.py → tools/real/cloth.py

## Import Cycles
- None detected.

## Communities (72 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "real/main.gd"
Cohesion: 0.05
Nodes (85): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep(), _ready() (+77 more)

### Community 2 - "game/main.gd"
Cohesion: 0.07
Nodes (77): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+69 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.09
Nodes (42): add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds(), _cloth() (+34 more)

### Community 6 - "rig.gd"
Cohesion: 0.08
Nodes (31): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+23 more)

### Community 7 - "arsenal.gd"
Cohesion: 0.14
Nodes (17): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+9 more)

### Community 8 - "os"
Cohesion: 0.10
Nodes (3): acc(), grossa(), shot()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "duel_sim.gd"
Cohesion: 0.15
Nodes (28): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+20 more)

### Community 15 - "build"
Cohesion: 0.13
Nodes (17): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+9 more)

### Community 17 - "dress.py"
Cohesion: 0.11
Nodes (18): mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only(), bone() (+10 more)

### Community 18 - "view/arena.gd"
Cohesion: 0.15
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "duel_view.gd"
Cohesion: 0.19
Nodes (21): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+13 more)

### Community 26 - "tufts.py"
Cohesion: 0.09
Nodes (28): Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo, Pano (`real/pano.gd`, `real/shaders/pano.glsl`) (+20 more)

### Community 27 - "_init"
Cohesion: 0.21
Nodes (18): _choose_defense(), think(), distance(), pack(), reach_of(), step(), threat(), balance() (+10 more)

### Community 28 - "build_scene.py"
Cohesion: 0.13
Nodes (14): bleed(), disc(), fbm(), fog(), kuwahara(), paint(), puffs(), ray() (+6 more)

### Community 29 - "real/arena.gd"
Cohesion: 0.20
Nodes (17): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _sky(), _snowy() (+9 more)

### Community 30 - "clima.gd"
Cohesion: 0.18
Nodes (14): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+6 more)

### Community 31 - "duel.gd"
Cohesion: 0.16
Nodes (15): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _blood(), _cast() (+7 more)

### Community 32 - "Scene"
Cohesion: 0.13
Nodes (5): G(), lin(), mat(), Scene, tex()

### Community 33 - "pano.gd"
Cohesion: 0.18
Nodes (13): _ready(), _sync(), _falls(), feed(), _go(), mark(), _mat(), _notification() (+5 more)

### Community 34 - "make"
Cohesion: 0.19
Nodes (9): reflect(), build(), _ground(), tall(), thin(), _tuft(), flat(), make() (+1 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 37 - "cloth.py"
Cohesion: 0.12
Nodes (16): ao(), closest_weights(), compact(), decimate(), lap(), read(), rim_smooth(), simulate() (+8 more)

### Community 38 - "cv2"
Cohesion: 0.22
Nodes (7): faz(), fecha(), ground(), pack(), rgba(), skin(), tom()

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (32): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+24 more)

### Community 41 - "field.py"
Cohesion: 0.16
Nodes (7): disc(), noise(), nz(), over(), tint(), cores(), tapete()

### Community 42 - "pessoas.py"
Cohesion: 0.09
Nodes (19): load(), sst(), encolhe(), fita(), cheio(), curva(), escultura(), estiliza() (+11 more)

### Community 43 - "lugares.gd"
Cohesion: 0.22
Nodes (10): astc(), img(), atlas(), info(), now(), tint(), trim(), cloth() (+2 more)

### Community 44 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 45 - "fundos.py"
Cohesion: 0.23
Nodes (8): place(), raios(), shade(), drops(), filt(), loop(), range_(), save()

### Community 46 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 47 - "sys"
Cohesion: 0.08
Nodes (4): exr(), load(), view(), lay()

### Community 48 - "bot.gd"
Cohesion: 0.18
Nodes (4): _ready(), _attack(), _ready(), wait()

### Community 49 - "build"
Cohesion: 0.39
Nodes (10): _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge(), _mi() (+2 more)

### Community 50 - "lugar.py"
Cohesion: 0.12
Nodes (26): spread(), at(), campina(), capim(), leaves(), noise(), nz(), put() (+18 more)

### Community 52 - "unit"
Cohesion: 0.14
Nodes (16): tube(), unit(), afina(), barba(), fio(), pele(), corre(), junta() (+8 more)

### Community 53 - "real/fx.gd"
Cohesion: 0.27
Nodes (6): chaff(), _one(), _ready(), rope(), spat(), step()

### Community 54 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 55 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 56 - "numpy"
Cohesion: 0.11
Nodes (15): bar(), blobs(), strokes(), strip(), fio(), fio_dir(), grava(), lods() (+7 more)

### Community 57 - "_ground_"
Cohesion: 0.22
Nodes (6): _ground_(), height(), _relief(), _tones(), _tufts(), _pelvis()

### Community 59 - "norms"
Cohesion: 0.22
Nodes (4): norms(), bodypart(), Cabeca, fecha()

### Community 60 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 61 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 62 - "marks.gd"
Cohesion: 0.39
Nodes (6): clear(), drag(), flush(), foot(), _row(), stamp()

### Community 63 - "dev_app.gd"
Cohesion: 0.62
Nodes (6): _ok(), _photo(), _photos(), _ready(), _wait(), setup()

### Community 65 - "arms_real.gd"
Cohesion: 0.33
Nodes (5): _ready(), animate(), phase(), _initialize(), seg()

### Community 66 - "_dress"
Cohesion: 0.29
Nodes (3): _dress(), setup(), _with()

### Community 67 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 68 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 69 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 70 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 71 - "contact"
Cohesion: 0.67
Nodes (3): _process(), contact(), part()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.032) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `real/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05006662859318484 - nodes in this community are weakly interconnected._
- **Are the 4 inferred relationships involving `sst()` (e.g. with `blusa()` and `bota()`) actually correct?**
  _`sst()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06791510611735331 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.09485815602836879 - nodes in this community are weakly interconnected._