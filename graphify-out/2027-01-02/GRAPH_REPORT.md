# Graph Report - jogo1v1  (2027-01-02)

## Corpus Check
- 76 files · ~127,566 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 176 file(s) not represented in the graph (top: .gd 96, .gdshader 38, .tscn 25)
- WARNING: 176 of 252 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1746 nodes · 4396 edges · 81 communities (65 shown, 16 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 206 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1aa4f2e4`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- telas.gd
- build
- Um Golpe
- visual.gd
- arsenal.gd
- duel_view.gd
- real/main.gd
- Um Golpe (nome provisório)
- fundos_020.py
- snap.sh
- t.sh
- export.sh
- release.sh
- fighter_rig.gd
- CLAUDE.md
- rig.gd
- duel_sim.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- subprocess
- tufts.py
- numpy
- build_scene.py
- obj
- norms
- audio.gd
- setup
- cloth.py
- lugares.gd
- sst
- gaiola.py
- Imagem realista: o que cada técnica pedida virou
- dress.py
- backdrop.py
- Jogo realista (ramo `realista`)
- has
- view/arena.gd
- clima.gd
- pano.gd
- atualiza.gd
- duel.gd
- maos.py
- Scene
- caixas
- lugar.py
- Glb
- unit
- atos.gd
- plain
- numpy
- real/arena.gd
- golpes.gd
- cabeca.py
- cut_at
- _init
- build
- exporta.py
- test_telas.gd
- boot.gd
- _paint_cuts
- scene
- corte.gd
- sakura
- _ready
- pecas.gd
- ponte.gd
- acacia
- _blade
- touch.gd
- flow.gd
- test_modos.gd
- test_touch.gd
- placas.gd
- correntes.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `unit()` - 37 edges
3. `animate()` - 36 edges
4. `has()` - 35 edges
5. `sst()` - 31 edges
6. `build()` - 27 edges
7. `obj()` - 26 edges
8. `malha()` - 22 edges
9. `make()` - 22 edges
10. `norms()` - 21 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `Som do corpo e do lugar (0.19)` --references--> `cena()`  [INFERRED]
  design/render.md → tools/slim.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_open()` --calls--> `bytes()`  [EXTRACTED]
  game/audio.gd → real/foto.gd

## Import Cycles
- None detected.

## Communities (81 total, 16 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.07
Nodes (77): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+69 more)

### Community 2 - "telas.gd"
Cohesion: 0.13
Nodes (41): back(), _blade_off(), _blade_on(), _choose(), _done(), _dress(), _dye(), _graphics() (+33 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "visual.gd"
Cohesion: 0.21
Nodes (19): _cam(), _ready(), _ready(), _wait(), _ready(), dress(), rearm(), _fill() (+11 more)

### Community 6 - "arsenal.gd"
Cohesion: 0.12
Nodes (20): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+12 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.12
Nodes (31): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+23 more)

### Community 8 - "real/main.gd"
Cohesion: 0.12
Nodes (24): has(), room(), sound(), apply(), _beat(), _box(), _clear(), _cut() (+16 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.15
Nodes (10): bar(), barril(), corda(), fn(), junta(), milho(), pano(), pau() (+2 more)

### Community 15 - "fighter_rig.gd"
Cohesion: 0.08
Nodes (52): after(), empty(), freed(), add_wound(), _after_hit(), animate(), _arm(), _blocking() (+44 more)

### Community 17 - "rig.gd"
Cohesion: 0.14
Nodes (17): height(), _arm(), _clear(), _cloth(), _floor(), _foot_yaw(), _grip_arm(), ground_at() (+9 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.15
Nodes (29): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+21 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "subprocess"
Cohesion: 0.06
Nodes (52): nz(), band(), j(), layer(), level(), load(), mix(), pick() (+44 more)

### Community 26 - "tufts.py"
Cohesion: 0.12
Nodes (21): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+13 more)

### Community 27 - "numpy"
Cohesion: 0.09
Nodes (18): cheio(), curva(), globo(), malha(), mapa(), olho_pintado(), olhos(), pinta() (+10 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "obj"
Cohesion: 0.12
Nodes (11): bamboo(), palmeira(), pillar(), poste(), trunk(), obj(), coluna(), queimado() (+3 more)

### Community 30 - "norms"
Cohesion: 0.16
Nodes (10): norms(), norms_dedo(), fecha(), lacos(), alvo(), boca(), bordas(), formas() (+2 more)

### Community 31 - "audio.gd"
Cohesion: 0.27
Nodes (10): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+2 more)

### Community 32 - "setup"
Cohesion: 0.29
Nodes (10): _along(), bones(), fit(), hang(), _init(), molde(), setup(), _springs() (+2 more)

### Community 33 - "cloth.py"
Cohesion: 0.10
Nodes (18): closest_weights(), compact(), decimate(), lap(), read(), rim_smooth(), simulate(), smooth() (+10 more)

### Community 34 - "lugares.gd"
Cohesion: 0.22
Nodes (12): astc(), img(), atlas(), now(), tint(), trim(), wet(), cloth() (+4 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "gaiola.py"
Cohesion: 0.25
Nodes (3): acc(), encolhe(), grossa()

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.05
Nodes (30): 0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe, Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`) (+22 more)

### Community 38 - "dress.py"
Cohesion: 0.07
Nodes (17): load(), mhclo(), join(), resample(), ribbon(), belt(), body_only(), bone() (+9 more)

### Community 39 - "backdrop.py"
Cohesion: 0.14
Nodes (12): clara(), fn(), haze(), model(), noise(), pedras(), pico(), put() (+4 more)

### Community 41 - "has"
Cohesion: 0.22
Nodes (23): _air(), _back(), _beds(), _blades(), _bridge(), build(), _dust_(), _field() (+15 more)

### Community 42 - "view/arena.gd"
Cohesion: 0.11
Nodes (16): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+8 more)

### Community 43 - "clima.gd"
Cohesion: 0.18
Nodes (14): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+6 more)

### Community 44 - "pano.gd"
Cohesion: 0.11
Nodes (25): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+17 more)

### Community 45 - "atualiza.gd"
Cohesion: 0.25
Nodes (15): _fetch(), _get_piece(), _init(), _json(), _places(), _ready(), _run(), _say() (+7 more)

### Community 46 - "duel.gd"
Cohesion: 0.05
Nodes (61): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+53 more)

### Community 47 - "maos.py"
Cohesion: 0.11
Nodes (8): aberta(), meu(), cabo(), Mao, molda(), sdf(), f(), uma()

### Community 49 - "caixas"
Cohesion: 0.15
Nodes (8): caixas(), casa(), casbah(), muro(), torre_r(), viga(), caixote(), celeiro()

### Community 50 - "lugar.py"
Cohesion: 0.09
Nodes (19): spread(), disc(), noise(), nz(), over(), tex(), tint(), alto() (+11 more)

### Community 52 - "unit"
Cohesion: 0.12
Nodes (21): ao(), sst(), unit(), shade(), afina(), barba(), fio(), pele() (+13 more)

### Community 53 - "atos.gd"
Cohesion: 0.38
Nodes (6): add(), at(), dodge(), _dodging(), _free(), _life()

### Community 54 - "plain"
Cohesion: 0.17
Nodes (7): plain(), scan(), skin(), spruce(), terrain(), turf(), agua_()

### Community 55 - "numpy"
Cohesion: 0.06
Nodes (17): blobs(), strokes(), exr(), load(), strip(), place(), raios(), shade() (+9 more)

### Community 56 - "real/arena.gd"
Cohesion: 0.12
Nodes (26): brush_(), _cells(), contact(), _drag(), _drops(), _legs(), _relief(), ripple() (+18 more)

### Community 57 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 59 - "cut_at"
Cohesion: 0.33
Nodes (6): place(), bone_xf(), cut_at(), seat_exit(), torn_at(), wound_world()

### Community 60 - "_init"
Cohesion: 0.16
Nodes (19): _attack(), _choose_defense(), think(), distance(), grazes(), pack(), reach_of(), threat() (+11 more)

### Community 61 - "build"
Cohesion: 0.07
Nodes (35): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+27 more)

### Community 62 - "exporta.py"
Cohesion: 0.19
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 63 - "test_telas.gd"
Cohesion: 0.67
Nodes (5): _buttons(), _check(), _initialize(), _names(), _wait()

### Community 64 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 65 - "_paint_cuts"
Cohesion: 0.60
Nodes (5): add_wound(), cloth_points(), _paint_cuts(), scratch(), _seat_cut()

### Community 67 - "scene"
Cohesion: 0.67
Nodes (3): _process(), scene(), _want()

### Community 68 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 72 - "_ready"
Cohesion: 0.22
Nodes (8): _ready(), animate(), hold_hit(), reset(), phase(), deep(), _initialize(), _initialize()

### Community 73 - "pecas.gd"
Cohesion: 0.32
Nodes (11): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+3 more)

### Community 75 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 77 - "_blade"
Cohesion: 0.24
Nodes (10): _corner(), _fingers(), _grasp(), _hands(), maos(), _quats(), _seat(), _sleeve() (+2 more)

### Community 79 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 81 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 84 - "test_modos.gd"
Cohesion: 0.57
Nodes (6): sword(), _check(), _fight(), _initialize(), _strike(), _wait()

### Community 86 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 88 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 91 - "correntes.py"
Cohesion: 0.09
Nodes (21): barba(), cabelo(), cauda(), crua(), grava4(), leque(), longe(), monta() (+13 more)

## Knowledge Gaps
- **16 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `obj()` connect `obj` to `fundos_020.py`, `cloth.py`, `backdrop.py`, `caixas`, `plain`, `numpy`, `acacia`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06741573033707865 - nodes in this community are weakly interconnected._
- **Why does `solta()` connect `Imagem realista: o que cada técnica pedida virou` to `maos.py`, `unit`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `telas.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.1321353065539112 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._