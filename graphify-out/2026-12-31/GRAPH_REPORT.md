# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 61 files · ~96,635 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 156 file(s) not represented in the graph (top: .gd 80, .gdshader 38, .tscn 24)
- WARNING: 156 of 217 files seen (72%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1385 nodes · 3413 edges · 64 communities (51 shown, 13 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 170 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7f644bba`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- real/main.gd
- game/main.gd
- build
- Um Golpe
- fighter_rig.gd
- view/arena.gd
- duel.gd
- numpy
- Um Golpe (nome provisório)
- pecas.gd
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
- build
- tufts.py
- real/arena.gd
- build_scene.py
- clima.gd
- pano.gd
- lugares.gd
- lin
- bot.gd
- boot.gd
- sst
- touch.gd
- cloth.py
- rig.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- corte.gd
- pessoas.py
- build
- ponte.gd
- gaiola.py
- _init
- dress.py
- quality.gd
- flow.gd
- lugar.py
- Glb
- unit
- grass.gd
- golpes.gd
- pad.gd
- exporta.py
- test_touch.gd
- cabeca.py
- dev_app.gd
- view/mats.gd
- placas.gd
- _dress
- engrave.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `sst()` - 28 edges
4. `unit()` - 28 edges
5. `build()` - 25 edges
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
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `fight()` --calls--> `set_ambience()`  [EXTRACTED]
  real/main.gd → game/audio.gd

## Import Cycles
- None detected.

## Communities (64 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "real/main.gd"
Cohesion: 0.05
Nodes (84): play(), _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep() (+76 more)

### Community 2 - "game/main.gd"
Cohesion: 0.07
Nodes (77): _loop(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification(), _process() (+69 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.09
Nodes (45): _process(), contact(), add_wound(), animate(), _arm(), _carry(), _child(), _clear() (+37 more)

### Community 6 - "view/arena.gd"
Cohesion: 0.14
Nodes (14): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+6 more)

### Community 7 - "duel.gd"
Cohesion: 0.10
Nodes (21): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _blood(), _cast() (+13 more)

### Community 8 - "numpy"
Cohesion: 0.06
Nodes (22): exr(), load(), strip(), decimate(), load(), put(), tang(), tsuba() (+14 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "pecas.gd"
Cohesion: 0.25
Nodes (15): cloth(), _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa() (+7 more)

### Community 15 - "arsenal.gd"
Cohesion: 0.12
Nodes (21): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+13 more)

### Community 17 - "duel_sim.gd"
Cohesion: 0.14
Nodes (30): _ready(), animate(), _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block() (+22 more)

### Community 18 - "duel_view.gd"
Cohesion: 0.15
Nodes (24): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+16 more)

### Community 19 - "math"
Cohesion: 0.07
Nodes (25): bar(), blobs(), strokes(), capim(), colina(), sky(), _go(), _k() (+17 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "build"
Cohesion: 0.21
Nodes (24): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+16 more)

### Community 26 - "tufts.py"
Cohesion: 0.09
Nodes (28): Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo, Pano (`real/pano.gd`, `real/shaders/pano.glsl`) (+20 more)

### Community 27 - "real/arena.gd"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 28 - "build_scene.py"
Cohesion: 0.13
Nodes (14): bleed(), disc(), fbm(), fog(), kuwahara(), paint(), puffs(), ray() (+6 more)

### Community 29 - "clima.gd"
Cohesion: 0.24
Nodes (12): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), go() (+4 more)

### Community 30 - "pano.gd"
Cohesion: 0.19
Nodes (13): _ready(), can(), _falls(), feed(), _go(), mark(), _mat(), _notification() (+5 more)

### Community 31 - "lugares.gd"
Cohesion: 0.43
Nodes (5): atlas(), info(), now(), tint(), trim()

### Community 32 - "lin"
Cohesion: 0.15
Nodes (4): G(), lin(), mat(), Scene

### Community 33 - "bot.gd"
Cohesion: 0.20
Nodes (12): _attack(), _choose_defense(), think(), distance(), pack(), reach_of(), threat(), _ready() (+4 more)

### Community 34 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "touch.gd"
Cohesion: 0.33
Nodes (7): _draw(), _input(), layout(), _ready(), stick(), _sword(), _update()

### Community 37 - "cloth.py"
Cohesion: 0.11
Nodes (22): ao(), closest_weights(), compact(), lap(), norms(), read(), rim_smooth(), simulate() (+14 more)

### Community 38 - "rig.gd"
Cohesion: 0.17
Nodes (8): _cloth(), _floor(), _foot_yaw(), _pelvis(), _plant(), _sleeve(), _solve(), _swing()

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 42 - "pessoas.py"
Cohesion: 0.08
Nodes (13): cheio(), curva(), globo(), lacos(), malha(), mapa(), olho_pintado(), olhos() (+5 more)

### Community 43 - "build"
Cohesion: 0.39
Nodes (10): _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge(), _mi() (+2 more)

### Community 44 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 45 - "gaiola.py"
Cohesion: 0.25
Nodes (3): acc(), encolhe(), grossa()

### Community 46 - "_init"
Cohesion: 0.36
Nodes (11): _read_input(), step(), balance(), bd(), duel(), fresh(), _init(), levels() (+3 more)

### Community 47 - "dress.py"
Cohesion: 0.09
Nodes (17): load(), mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only() (+9 more)

### Community 48 - "quality.gd"
Cohesion: 0.29
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 49 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 50 - "lugar.py"
Cohesion: 0.07
Nodes (34): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+26 more)

### Community 52 - "unit"
Cohesion: 0.11
Nodes (19): tube(), unit(), afina(), barba(), fio(), pele(), Cabeca, corre() (+11 more)

### Community 53 - "grass.gd"
Cohesion: 0.27
Nodes (7): _ready(), wait(), build(), _ground(), tall(), thin(), _tuft()

### Community 54 - "golpes.gd"
Cohesion: 0.42
Nodes (9): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+1 more)

### Community 55 - "pad.gd"
Cohesion: 0.31
Nodes (7): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), encode()

### Community 56 - "exporta.py"
Cohesion: 0.23
Nodes (6): fio(), fio_dir(), grava(), lods(), quatro(), torce()

### Community 57 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 59 - "dev_app.gd"
Cohesion: 0.42
Nodes (7): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), setup()

### Community 61 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 62 - "_dress"
Cohesion: 0.33
Nodes (3): _dress(), setup(), _with()

### Community 63 - "engrave.gd"
Cohesion: 0.60
Nodes (5): any(), decode(), paint(), preset(), texture()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `real/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05350877192982456 - nodes in this community are weakly interconnected._
- **Why does `casca()` connect `sst` to `cloth.py`, `dress.py`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `sst()` (e.g. with `blusa()` and `bota()`) actually correct?**
  _`sst()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06791510611735331 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `_dress` to `fighter_rig.gd`, `view/arena.gd`, `view/mats.gd`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._