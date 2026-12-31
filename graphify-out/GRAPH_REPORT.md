# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1378 nodes · 3396 edges · 61 communities (47 shown, 14 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 165 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2fafed26`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- real/main.gd
- game/main.gd
- build_character.py
- Um Golpe
- fighter_rig.gd
- build
- duel.gd
- numpy
- Um Golpe (nome provisório)
- rig.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- arsenal.gd
- CLAUDE.md
- duel_sim.gd
- build
- _mount
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- build_scene.py
- build
- tufts.py
- real/arena.gd
- scenes.py
- clima.gd
- view/arena.gd
- lugares.gd
- lugar.py
- bot.gd
- boot.gd
- sst
- touch.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- Jogo realista (ramo `realista`)
- corte.gd
- pessoas.py
- sstep
- ponte.gd
- espadas.py
- _init
- dress.py
- math
- flow.gd
- sons_corte.py
- Glb
- unit
- nuvens
- marks.gd
- spread
- exporta.py
- test_touch.gd
- cabeca.py
- Glb
- traje_japao.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `unit()` - 27 edges
4. `build()` - 26 edges
5. `sst()` - 25 edges
6. `malha()` - 22 edges
7. `make()` - 20 edges
8. `_sword_part()` - 19 edges
9. `_init()` - 18 edges
10. `look_screen()` - 17 edges

## Surprising Connections (you probably didn't know these)
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `collar()` --calls--> `hit()`  [INFERRED]
  tools/real/traje_japao.py → tools/real/cloth.py
- `shade()` --calls--> `unit()`  [INFERRED]
  tools/real/dress.py → tools/real/cloth.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd

## Import Cycles
- None detected.

## Communities (61 total, 14 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "real/main.gd"
Cohesion: 0.05
Nodes (83): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep(), _ready() (+75 more)

### Community 2 - "game/main.gd"
Cohesion: 0.06
Nodes (80): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+72 more)

### Community 3 - "build_character.py"
Cohesion: 0.12
Nodes (12): carve(), crease(), edges(), facet(), folds(), load_obj(), near(), normals() (+4 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (67): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+59 more)

### Community 6 - "build"
Cohesion: 0.05
Nodes (44): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+36 more)

### Community 7 - "duel.gd"
Cohesion: 0.05
Nodes (46): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+38 more)

### Community 8 - "numpy"
Cohesion: 0.07
Nodes (18): bar(), blobs(), strokes(), exr(), load(), strip(), ao(), decimate() (+10 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.12), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "rig.gd"
Cohesion: 0.07
Nodes (36): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+28 more)

### Community 15 - "arsenal.gd"
Cohesion: 0.14
Nodes (18): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _initialize(), _initialize() (+10 more)

### Community 17 - "duel_sim.gd"
Cohesion: 0.16
Nodes (29): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+21 more)

### Community 18 - "build"
Cohesion: 0.12
Nodes (18): build(), add(), clip(), cloth(), cost(), flow(), join(), radius() (+10 more)

### Community 19 - "_mount"
Cohesion: 0.12
Nodes (12): _kd(), menu(), sky(), _mount(), neve(), sky(), sky(), _over() (+4 more)

### Community 24 - "build_scene.py"
Cohesion: 0.05
Nodes (36): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+28 more)

### Community 25 - "build"
Cohesion: 0.16
Nodes (14): _air(), _back(), _bridge(), build(), _dust_(), _flare(), _ground_(), _quad() (+6 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "real/arena.gd"
Cohesion: 0.18
Nodes (19): brush_(), contact(), _drag(), _drops(), height(), _legs(), _relief(), ripple() (+11 more)

### Community 28 - "scenes.py"
Cohesion: 0.15
Nodes (7): capim(), colina(), sky(), _go(), _k(), lirios(), ruinas()

### Community 29 - "clima.gd"
Cohesion: 0.15
Nodes (14): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+6 more)

### Community 30 - "view/arena.gd"
Cohesion: 0.18
Nodes (8): _process(), _ready(), contact(), light(), _lin(), _pale(), reflect(), part()

### Community 31 - "lugares.gd"
Cohesion: 0.19
Nodes (10): _blades(), _field(), _tones(), _tuft(), _tufts(), grown(), atlas(), info() (+2 more)

### Community 32 - "lugar.py"
Cohesion: 0.11
Nodes (8): noise(), nz(), over(), tint(), noise(), nz(), cores(), tapete()

### Community 33 - "bot.gd"
Cohesion: 0.22
Nodes (10): _ready(), animate(), _attack(), _choose_defense(), think(), distance(), phase(), reach_of() (+2 more)

### Community 34 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 35 - "sst"
Cohesion: 0.10
Nodes (22): caster(), charts(), hit(), ringpath(), sst(), add(), borda(), casca() (+14 more)

### Community 36 - "touch.gd"
Cohesion: 0.22
Nodes (10): pack(), _ready(), _draw(), _input(), layout(), read(), _ready(), stick() (+2 more)

### Community 37 - "cloth.py"
Cohesion: 0.12
Nodes (17): closest_weights(), compact(), lap(), norms(), read(), rim_smooth(), simulate(), smooth() (+9 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.22
Nodes (8): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo, Pano (`real/pano.gd`, `real/shaders/pano.glsl`), Personalização (`real/visual.gd`, `real/pecas.gd`)

### Community 39 - "backdrop.py"
Cohesion: 0.10
Nodes (18): bamboo(), bar(), beam(), fn(), haze(), model(), noise(), pillar() (+10 more)

### Community 41 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 42 - "pessoas.py"
Cohesion: 0.08
Nodes (21): load(), cheio(), curva(), escultura(), estiliza(), globo(), lacos(), malha() (+13 more)

### Community 43 - "sstep"
Cohesion: 0.21
Nodes (12): cap(), cloak(), wf(), cowl(), dome(), grid(), longd(), out() (+4 more)

### Community 44 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 45 - "espadas.py"
Cohesion: 0.10
Nodes (7): load(), put(), tang(), tsuba(), acc(), encolhe(), grossa()

### Community 46 - "_init"
Cohesion: 0.49
Nodes (9): balance(), bd(), duel(), fresh(), _init(), levels(), ok(), play() (+1 more)

### Community 47 - "dress.py"
Cohesion: 0.07
Nodes (17): mhclo(), join(), resample(), ribbon(), belt(), body_only(), bone(), bow() (+9 more)

### Community 48 - "math"
Cohesion: 0.29
Nodes (3): put(), spruce(), stand()

### Community 49 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 50 - "sons_corte.py"
Cohesion: 0.18
Nodes (14): disc(), add(), bub(), filt(), grains(), hiss(), save(), T() (+6 more)

### Community 52 - "unit"
Cohesion: 0.13
Nodes (15): tube(), unit(), barba(), fio(), pele(), Cabeca, corre(), junta() (+7 more)

### Community 53 - "nuvens"
Cohesion: 0.67
Nodes (3): nuvens(), spire(), f()

### Community 54 - "marks.gd"
Cohesion: 0.39
Nodes (6): clear(), drag(), flush(), foot(), _row(), stamp()

### Community 55 - "spread"
Cohesion: 0.43
Nodes (7): spread(), at(), campina(), leaves(), put(), sow(), tap()

### Community 56 - "exporta.py"
Cohesion: 0.23
Nodes (6): fio(), fio_dir(), grava(), lods(), quatro(), torce()

### Community 57 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

## Knowledge Gaps
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `build_character.py`, `numpy`, `sstep`, `spread`, `Glb`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `real/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.054553264604811 - nodes in this community are weakly interconnected._
- **Why does `lin()` connect `build_scene.py` to `numpy`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06360100663463739 - nodes in this community are weakly interconnected._
- **Should `build_character.py` be split into smaller, more focused modules?**
  _Cohesion score 0.1225071225071225 - nodes in this community are weakly interconnected._