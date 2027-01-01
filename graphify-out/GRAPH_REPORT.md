# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1645 nodes · 4078 edges · 82 communities (65 shown, 17 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 181 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `9f1bc13c`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- duel.gd
- build
- Um Golpe
- view/arena.gd
- fighter_rig.gd
- duel_view.gd
- arsenal.gd
- Um Golpe (nome provisório)
- duel_sim.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- build
- real/main.gd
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
- animate
- sys
- thud
- rig.gd
- gaiola.py
- real/arena.gd
- sst
- fino.gd
- Imagem realista: o que cada técnica pedida virou
- audio.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- pano.gd
- cloth.py
- visual.gd
- has
- telas.gd
- dress
- maos.py
- Scene
- _init
- lugar.py
- Glb
- unit
- exporta.py
- bot.gd
- boot.gd
- corte.gd
- setup
- cabeca.py
- grass.gd
- _paint_cuts
- golpes.gd
- ponte.gd
- arms_real.gd
- touch.gd
- _back
- atualiza.gd
- dev_app.gd
- _corner
- flow.gd
- sakura
- atos.gd
- hud.gd
- test_touch.gd
- placas.gd
- test_telas.gd
- Cabeca
- _ready
- dev_lugar.gd
- tour.gd
- stress.gd
- traje_japao.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 36 edges
3. `unit()` - 34 edges
4. `has()` - 31 edges
5. `sst()` - 28 edges
6. `build()` - 28 edges
7. `malha()` - 22 edges
8. `make()` - 22 edges
9. `_sword_part()` - 19 edges
10. `stats()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `Som do corpo e do lugar (0.19)` --references--> `cena()`  [INFERRED]
  design/render.md → tools/slim.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `disc()` --indirect_call--> `T()`  [INFERRED]
  tools/real/field.py → tools/real/sons_chao.py

## Import Cycles
- None detected.

## Communities (82 total, 17 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.22
Nodes (23): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+15 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (69): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+61 more)

### Community 2 - "duel.gd"
Cohesion: 0.06
Nodes (60): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+52 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "view/arena.gd"
Cohesion: 0.09
Nodes (18): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+10 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (28): add_wound(), _arm(), _child(), _clear(), clear_wounds(), _cloth(), _euler(), _feet() (+20 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.12
Nodes (30): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+22 more)

### Community 8 - "arsenal.gd"
Cohesion: 0.14
Nodes (18): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+10 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "duel_sim.gd"
Cohesion: 0.15
Nodes (28): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+20 more)

### Community 15 - "build"
Cohesion: 0.12
Nodes (21): _air(), _beds(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+13 more)

### Community 17 - "build"
Cohesion: 0.14
Nodes (23): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+15 more)

### Community 18 - "real/main.gd"
Cohesion: 0.11
Nodes (17): has(), apply(), _beat(), _box(), _govern(), keep(), _notification(), _opt() (+9 more)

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
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "numpy"
Cohesion: 0.10
Nodes (19): bar(), blobs(), strokes(), cheio(), curva(), escultura(), estiliza(), globo() (+11 more)

### Community 28 - "build_scene.py"
Cohesion: 0.11
Nodes (17): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+9 more)

### Community 29 - "animate"
Cohesion: 0.15
Nodes (24): after(), empty(), freed(), _after_hit(), animate(), _blocking(), _carry(), _dodging() (+16 more)

### Community 30 - "sys"
Cohesion: 0.04
Nodes (20): exr(), load(), strip(), load(), put(), tang(), tsuba(), place() (+12 more)

### Community 31 - "thud"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 32 - "rig.gd"
Cohesion: 0.15
Nodes (16): height(), _arm(), _clear(), _cloth(), _floor(), _foot_yaw(), _grip_arm(), ground_at() (+8 more)

### Community 33 - "gaiola.py"
Cohesion: 0.18
Nodes (6): acc(), encolhe(), grossa(), acc(), at_(), back()

### Community 34 - "real/arena.gd"
Cohesion: 0.18
Nodes (14): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+6 more)

### Community 35 - "sst"
Cohesion: 0.06
Nodes (39): load(), mhclo(), caster(), charts(), hit(), join(), norms(), resample() (+31 more)

### Community 36 - "fino.gd"
Cohesion: 0.28
Nodes (19): _config(), _head(), _home(), _look(), open(), _soon(), _tap(), _train() (+11 more)

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.11
Nodes (17): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+9 more)

### Community 38 - "audio.gd"
Cohesion: 0.19
Nodes (17): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+9 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "pano.gd"
Cohesion: 0.18
Nodes (15): _ready(), can(), _falls(), feed(), _free_all(), _go(), mark(), _mat() (+7 more)

### Community 42 - "cloth.py"
Cohesion: 0.10
Nodes (18): ao(), closest_weights(), compact(), decimate(), lap(), read(), rim_smooth(), simulate() (+10 more)

### Community 43 - "visual.gd"
Cohesion: 0.27
Nodes (14): _ready(), _wait(), _ready(), base(), beards(), build(), fix(), hairs() (+6 more)

### Community 44 - "has"
Cohesion: 0.23
Nodes (13): astc(), has(), img(), atlas(), now(), tint(), trim(), wet() (+5 more)

### Community 45 - "telas.gd"
Cohesion: 0.24
Nodes (15): _blade_off(), _blade_on(), _dress(), _dye(), _fill(), _num(), _pick(), _place_blade() (+7 more)

### Community 46 - "dress"
Cohesion: 0.23
Nodes (13): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+5 more)

### Community 47 - "maos.py"
Cohesion: 0.08
Nodes (15): aberta(), meu(), cabo(), Mao, molda(), norms_dedo(), pega(), _pega() (+7 more)

### Community 49 - "_init"
Cohesion: 0.30
Nodes (12): pack(), step(), balance(), bd(), duel(), fresh(), _init(), levels() (+4 more)

### Community 50 - "lugar.py"
Cohesion: 0.10
Nodes (17): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+9 more)

### Community 52 - "unit"
Cohesion: 0.13
Nodes (20): sst(), unit(), shade(), twist(), afina(), barba(), fio(), pele() (+12 more)

### Community 53 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 54 - "bot.gd"
Cohesion: 0.25
Nodes (10): _cam(), _ready(), _attack(), _choose_defense(), think(), distance(), grazes(), reach_of() (+2 more)

### Community 55 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 56 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 57 - "setup"
Cohesion: 0.27
Nodes (11): _along(), bones(), fit(), hang(), _init(), _hands(), molde(), setup() (+3 more)

### Community 59 - "grass.gd"
Cohesion: 0.25
Nodes (8): _process(), contact(), build(), _ground(), part(), tall(), thin(), _tuft()

### Community 60 - "_paint_cuts"
Cohesion: 0.22
Nodes (11): place(), add_wound(), bone_xf(), cloth_points(), cut_at(), _paint_cuts(), scratch(), _seat_cut() (+3 more)

### Community 61 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 62 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 63 - "arms_real.gd"
Cohesion: 0.24
Nodes (7): animate(), hold_hit(), _initialize(), seg(), deep(), _initialize(), _initialize()

### Community 64 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 65 - "_back"
Cohesion: 0.28
Nodes (6): _back(), _bridge(), _cells(), _quad(), _water(), tex()

### Community 66 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 67 - "dev_app.gd"
Cohesion: 0.42
Nodes (7): _ok(), _photo(), _photos(), _ready(), _wait(), setup(), _initialize()

### Community 68 - "_corner"
Cohesion: 0.25
Nodes (9): _corner(), _fingers(), _grasp(), maos(), _quats(), _seat(), _sleeve(), _slot() (+1 more)

### Community 69 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 71 - "atos.gd"
Cohesion: 0.38
Nodes (6): add(), at(), dodge(), _dodging(), _free(), _life()

### Community 72 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

### Community 73 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 74 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 75 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 77 - "_ready"
Cohesion: 0.50
Nodes (3): _ready(), reset(), phase()

### Community 78 - "dev_lugar.gd"
Cohesion: 0.83
Nodes (3): _best(), _parts(), _ready()

### Community 79 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **17 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.018) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08441558441558442 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `build_scene.py`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `duel.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05517503805175038 - nodes in this community are weakly interconnected._
- **Why does `unit()` connect `unit` to `numpy`, `sst`, `cloth.py`, `maos.py`, `Glb`, `exporta.py`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._