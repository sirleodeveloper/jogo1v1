# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1409 nodes · 3448 edges · 65 communities (50 shown, 15 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 170 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7f644bba`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- build
- build
- Um Golpe
- fighter_rig.gd
- build
- telas.gd
- numpy
- Um Golpe (nome provisório)
- duel_sim.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- rig.gd
- CLAUDE.md
- arsenal.gd
- view/arena.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- duel_view.gd
- tufts.py
- real/main.gd
- build_scene.py
- thud
- visual.gd
- dress
- Scene
- pano.gd
- _init
- sst
- clima.gd
- cloth.py
- real/fx.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- duel.gd
- pessoas.py
- boot.gd
- real/arena.gd
- gaiola.py
- bot.gd
- numpy
- corte.gd
- ponte.gd
- lugar.py
- Glb
- unit
- atualiza.gd
- dev_app.gd
- touch.gd
- exporta.py
- flow.gd
- cabeca.py
- test_touch.gd
- dev_bench.gd
- test_telas.gd
- tour.gd
- sakura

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
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_done()` --calls--> `encode()`  [EXTRACTED]
  ui/pad.gd → view/engrave.gd

## Import Cycles
- None detected.

## Communities (65 total, 15 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "game/main.gd"
Cohesion: 0.07
Nodes (77): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+69 more)

### Community 2 - "build"
Cohesion: 0.07
Nodes (35): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+27 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.09
Nodes (43): _ready(), add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds() (+35 more)

### Community 6 - "build"
Cohesion: 0.09
Nodes (27): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+19 more)

### Community 7 - "telas.gd"
Cohesion: 0.15
Nodes (35): back(), _blade_off(), _blade_on(), _config(), _dress(), _dye(), _fill(), _head() (+27 more)

### Community 8 - "numpy"
Cohesion: 0.05
Nodes (13): exr(), load(), load(), load(), put(), tang(), tsuba(), view() (+5 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "duel_sim.gd"
Cohesion: 0.14
Nodes (30): _ready(), animate(), _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block() (+22 more)

### Community 15 - "rig.gd"
Cohesion: 0.10
Nodes (22): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+14 more)

### Community 17 - "arsenal.gd"
Cohesion: 0.14
Nodes (18): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+10 more)

### Community 18 - "view/arena.gd"
Cohesion: 0.11
Nodes (16): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+8 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 26 - "tufts.py"
Cohesion: 0.09
Nodes (28): Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo, Pano (`real/pano.gd`, `real/shaders/pano.glsl`) (+20 more)

### Community 27 - "real/main.gd"
Cohesion: 0.16
Nodes (20): apply(), _beat(), _box(), _clear(), _cut(), fight(), _govern(), keep() (+12 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "thud"
Cohesion: 0.16
Nodes (18): brush_(), _drops(), _legs(), ripple(), _snowy(), _splash(), step(), thud() (+10 more)

### Community 30 - "visual.gd"
Cohesion: 0.24
Nodes (17): _ready(), _wait(), _ready(), setup(), base(), beards(), build(), fix() (+9 more)

### Community 31 - "dress"
Cohesion: 0.19
Nodes (15): cloth(), _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa() (+7 more)

### Community 33 - "pano.gd"
Cohesion: 0.19
Nodes (13): _ready(), can(), _falls(), feed(), _go(), mark(), _mat(), _notification() (+5 more)

### Community 34 - "_init"
Cohesion: 0.24
Nodes (14): pack(), _read_input(), step(), balance(), bd(), duel(), fresh(), _init() (+6 more)

### Community 35 - "sst"
Cohesion: 0.07
Nodes (33): mhclo(), caster(), hit(), resample(), ribbon(), ringpath(), add(), belt() (+25 more)

### Community 36 - "clima.gd"
Cohesion: 0.21
Nodes (9): _hour(), aim(), born(), draw(), go(), put(), skip(), state() (+1 more)

### Community 37 - "cloth.py"
Cohesion: 0.11
Nodes (19): charts(), closest_weights(), compact(), lap(), norms(), read(), rim_smooth(), simulate() (+11 more)

### Community 38 - "real/fx.gd"
Cohesion: 0.18
Nodes (11): _blood(), _event(), _snd(), _sparks(), burst(), chaff(), _one(), _ready() (+3 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (34): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+26 more)

### Community 41 - "duel.gd"
Cohesion: 0.23
Nodes (10): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _cast(), recast() (+2 more)

### Community 42 - "pessoas.py"
Cohesion: 0.11
Nodes (17): sst(), twist(), cheio(), curva(), escultura(), estiliza(), globo(), lacos() (+9 more)

### Community 43 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 44 - "real/arena.gd"
Cohesion: 0.23
Nodes (11): contact(), _drag(), height(), _look_up(), _process(), _relief(), _sky(), _sun_open() (+3 more)

### Community 45 - "gaiola.py"
Cohesion: 0.25
Nodes (3): acc(), encolhe(), grossa()

### Community 46 - "bot.gd"
Cohesion: 0.24
Nodes (7): _attack(), _choose_defense(), think(), distance(), reach_of(), threat(), _train_bot()

### Community 47 - "numpy"
Cohesion: 0.10
Nodes (16): bar(), blobs(), strokes(), strip(), ao(), decimate(), join(), place() (+8 more)

### Community 48 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 49 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 50 - "lugar.py"
Cohesion: 0.07
Nodes (34): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+26 more)

### Community 52 - "unit"
Cohesion: 0.11
Nodes (19): tube(), unit(), shade(), afina(), barba(), fio(), pele(), Cabeca (+11 more)

### Community 53 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 54 - "dev_app.gd"
Cohesion: 0.42
Nodes (7): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), setup()

### Community 55 - "touch.gd"
Cohesion: 0.33
Nodes (7): _draw(), _input(), layout(), _ready(), stick(), _sword(), _update()

### Community 56 - "exporta.py"
Cohesion: 0.23
Nodes (6): fio(), fio_dir(), grava(), lods(), quatro(), torce()

### Community 57 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 59 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 60 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 61 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 63 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.027) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06791510611735331 - nodes in this community are weakly interconnected._
- **Why does `nuvens()` connect `math` to `numpy`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `sst()` (e.g. with `blusa()` and `bota()`) actually correct?**
  _`sst()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.0693815987933635 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._