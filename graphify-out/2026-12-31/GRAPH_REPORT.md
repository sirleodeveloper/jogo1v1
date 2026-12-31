# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 63 files · ~97,861 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 156 file(s) not represented in the graph (top: .gd 80, .gdshader 38, .tscn 24)
- WARNING: 156 of 219 files seen (71%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1402 nodes · 3455 edges · 61 communities (46 shown, 15 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 171 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `14aaa042`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- pad.gd
- build
- Um Golpe
- fighter_rig.gd
- real/arena.gd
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
- real/main.gd
- build_scene.py
- thud
- visual.gd
- dress
- Scene
- make
- telas.gd
- sst
- clima.gd
- cloth.py
- duel.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- build
- pessoas.py
- boot.gd
- lugares.gd
- _dress
- view/fx.gd
- numpy
- corte.gd
- ponte.gd
- lugar.py
- Glb
- unit
- atualiza.gd
- exporta.py
- flow.gd
- cabeca.py
- dev_bench.gd
- test_telas.gd
- sakura

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `sst()` - 28 edges
4. `unit()` - 28 edges
5. `build()` - 25 edges
6. `malha()` - 22 edges
7. `make()` - 20 edges
8. `_sword_part()` - 19 edges
9. `_init()` - 18 edges
10. `obj()` - 18 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_opt()` --calls--> `play()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `fight()` --calls--> `set_ambience()`  [EXTRACTED]
  real/main.gd → game/audio.gd

## Import Cycles
- None detected.

## Communities (61 total, 15 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 2 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (63): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+55 more)

### Community 6 - "real/arena.gd"
Cohesion: 0.21
Nodes (24): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+16 more)

### Community 7 - "telas.gd"
Cohesion: 0.26
Nodes (19): back(), _config(), _head(), _home(), open(), _soon(), _tap(), _train() (+11 more)

### Community 8 - "numpy"
Cohesion: 0.06
Nodes (8): load(), load(), put(), tang(), tsuba(), acc(), encolhe(), grossa()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "duel_sim.gd"
Cohesion: 0.05
Nodes (69): _ready(), animate(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine() (+61 more)

### Community 15 - "rig.gd"
Cohesion: 0.06
Nodes (41): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), _ready(), _at() (+33 more)

### Community 17 - "dress.py"
Cohesion: 0.10
Nodes (19): load(), mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only() (+11 more)

### Community 18 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "duel_view.gd"
Cohesion: 0.20
Nodes (20): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+12 more)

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
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 30 - "visual.gd"
Cohesion: 0.25
Nodes (17): _ready(), _wait(), _ready(), setup(), _springs(), _look(), base(), beards() (+9 more)

### Community 31 - "dress"
Cohesion: 0.22
Nodes (17): cloth(), _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa() (+9 more)

### Community 33 - "make"
Cohesion: 0.14
Nodes (12): _process(), contact(), reflect(), build(), _ground(), part(), tall(), thin() (+4 more)

### Community 34 - "telas.gd"
Cohesion: 0.24
Nodes (15): _blade_off(), _blade_on(), _dress(), _dye(), _fill(), _num(), _pick(), _place_blade() (+7 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "clima.gd"
Cohesion: 0.16
Nodes (13): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+5 more)

### Community 37 - "cloth.py"
Cohesion: 0.09
Nodes (20): ao(), closest_weights(), compact(), decimate(), lap(), norms(), read(), rim_smooth() (+12 more)

### Community 38 - "duel.gd"
Cohesion: 0.10
Nodes (21): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _blood(), _cast() (+13 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 42 - "pessoas.py"
Cohesion: 0.10
Nodes (15): cheio(), curva(), escultura(), estiliza(), globo(), lacos(), malha(), mapa() (+7 more)

### Community 43 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 44 - "lugares.gd"
Cohesion: 0.29
Nodes (7): astc(), tex(), atlas(), info(), now(), tint(), trim()

### Community 45 - "_dress"
Cohesion: 0.22
Nodes (4): _ready(), wait(), _dress(), _with()

### Community 46 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 47 - "numpy"
Cohesion: 0.08
Nodes (21): bar(), blobs(), strokes(), exr(), strip(), place(), raios(), shade() (+13 more)

### Community 48 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 49 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 50 - "lugar.py"
Cohesion: 0.07
Nodes (34): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+26 more)

### Community 52 - "unit"
Cohesion: 0.14
Nodes (18): sst(), tube(), unit(), afina(), barba(), fio(), pele(), corre() (+10 more)

### Community 53 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 56 - "exporta.py"
Cohesion: 0.20
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 57 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 60 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 61 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

## Knowledge Gaps
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Are the 4 inferred relationships involving `sst()` (e.g. with `blusa()` and `bota()`) actually correct?**
  _`sst()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05575065847234416 - nodes in this community are weakly interconnected._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05880665519219736 - nodes in this community are weakly interconnected._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.059800664451827246 - nodes in this community are weakly interconnected._