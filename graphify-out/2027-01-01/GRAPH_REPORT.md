# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- 72 files · ~111,304 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 166 file(s) not represented in the graph (top: .gd 88, .gdshader 38, .tscn 25)
- WARNING: 166 of 238 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1629 nodes · 4061 edges · 73 communities (58 shown, 15 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 181 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `9f1bc13c`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- arsenal.gd
- game/main.gd
- build
- Um Golpe
- fighter_rig.gd
- rig.gd
- duel.gd
- pano.gd
- Um Golpe (nome provisório)
- real/main.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- duel_sim.gd
- duel_view.gd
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
- view/arena.gd
- sys
- animate
- thud
- sys
- real/arena.gd
- sst
- _ready
- dev_app.gd
- _init
- backdrop.py
- Jogo realista (ramo `realista`)
- has
- cloth.py
- dress.py
- dress
- pad.gd
- grass.gd
- maos.py
- Scene
- build
- lugar.py
- Glb
- unit
- exporta.py
- boot.gd
- corte.gd
- setup
- view/fx.gd
- cabeca.py
- ponte.gd
- touch.gd
- _paint_cuts
- golpes.gd
- flow.gd
- test_touch.gd
- _corner
- bot.gd
- atos.gd
- hud.gd
- placas.gd
- sakura
- trail.gd
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 36 edges
3. `unit()` - 34 edges
4. `has()` - 31 edges
5. `sst()` - 28 edges
6. `build()` - 27 edges
7. `make()` - 22 edges
8. `malha()` - 22 edges
9. `stats()` - 19 edges
10. `_sword_part()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `Som do corpo e do lugar (0.19)` --references--> `cena()`  [INFERRED]
  design/render.md → tools/slim.py
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd

## Import Cycles
- None detected.

## Communities (73 total, 15 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "arsenal.gd"
Cohesion: 0.13
Nodes (18): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+10 more)

### Community 2 - "game/main.gd"
Cohesion: 0.07
Nodes (79): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+71 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (28): add_wound(), _arm(), _child(), _clear(), clear_wounds(), _cloth(), _euler(), _feet() (+20 more)

### Community 6 - "rig.gd"
Cohesion: 0.15
Nodes (16): height(), _arm(), _clear(), _cloth(), _floor(), _foot_yaw(), _grip_arm(), ground_at() (+8 more)

### Community 7 - "duel.gd"
Cohesion: 0.05
Nodes (60): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+52 more)

### Community 8 - "pano.gd"
Cohesion: 0.16
Nodes (15): _ready(), can(), _falls(), feed(), _free_all(), _go(), mark(), _mat() (+7 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "real/main.gd"
Cohesion: 0.05
Nodes (85): has(), room(), _get_piece(), _init(), _json(), _ready(), _run(), _say() (+77 more)

### Community 15 - "build"
Cohesion: 0.19
Nodes (28): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+20 more)

### Community 17 - "duel_sim.gd"
Cohesion: 0.15
Nodes (29): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+21 more)

### Community 18 - "duel_view.gd"
Cohesion: 0.16
Nodes (25): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+17 more)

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
Cohesion: 0.08
Nodes (33): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+25 more)

### Community 27 - "numpy"
Cohesion: 0.07
Nodes (31): bar(), blobs(), strokes(), strip(), png(), smooth(), spline(), stroke() (+23 more)

### Community 28 - "build_scene.py"
Cohesion: 0.11
Nodes (17): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+9 more)

### Community 29 - "view/arena.gd"
Cohesion: 0.14
Nodes (14): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+6 more)

### Community 30 - "sys"
Cohesion: 0.06
Nodes (7): exr(), load(), place(), raios(), shade(), shot(), lay()

### Community 31 - "animate"
Cohesion: 0.14
Nodes (25): after(), empty(), freed(), _after_hit(), animate(), _blocking(), _carry(), _dodging() (+17 more)

### Community 32 - "thud"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 33 - "sys"
Cohesion: 0.07
Nodes (12): Som do corpo e do lugar (0.19), load(), put(), tang(), tsuba(), acc(), encolhe(), grossa() (+4 more)

### Community 34 - "real/arena.gd"
Cohesion: 0.18
Nodes (13): _hour(), _look_up(), _process(), _sun_open(), aim(), born(), draw(), go() (+5 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "_ready"
Cohesion: 0.18
Nodes (10): _ready(), animate(), hold_hit(), reset(), phase(), _initialize(), seg(), deep() (+2 more)

### Community 37 - "dev_app.gd"
Cohesion: 0.27
Nodes (10): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+2 more)

### Community 38 - "_init"
Cohesion: 0.42
Nodes (9): balance(), bd(), duel(), fresh(), _init(), levels(), ok(), play() (+1 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (32): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+24 more)

### Community 41 - "has"
Cohesion: 0.22
Nodes (11): astc(), img(), tex(), atlas(), now(), tint(), trim(), wet() (+3 more)

### Community 42 - "cloth.py"
Cohesion: 0.11
Nodes (18): closest_weights(), compact(), decimate(), lap(), norms(), read(), rim_smooth(), simulate() (+10 more)

### Community 43 - "dress.py"
Cohesion: 0.10
Nodes (18): load(), mhclo(), join(), resample(), ribbon(), belt(), body_only(), bone() (+10 more)

### Community 44 - "dress"
Cohesion: 0.24
Nodes (15): cloth(), _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa() (+7 more)

### Community 45 - "pad.gd"
Cohesion: 0.31
Nodes (7): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), encode()

### Community 46 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 47 - "maos.py"
Cohesion: 0.08
Nodes (16): Mãos e punhos (0.15.1), aberta(), meu(), cabo(), Mao, molda(), norms_dedo(), pega() (+8 more)

### Community 49 - "build"
Cohesion: 0.15
Nodes (19): any(), decode(), paint(), preset(), texture(), _dress(), setup(), _with() (+11 more)

### Community 50 - "lugar.py"
Cohesion: 0.10
Nodes (17): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+9 more)

### Community 52 - "unit"
Cohesion: 0.11
Nodes (21): ao(), sst(), tube(), unit(), afina(), barba(), fio(), pele() (+13 more)

### Community 53 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 54 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 55 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 56 - "setup"
Cohesion: 0.29
Nodes (10): _along(), bones(), fit(), hang(), _init(), molde(), setup(), _springs() (+2 more)

### Community 57 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 59 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 60 - "touch.gd"
Cohesion: 0.27
Nodes (9): pack(), _draw(), _input(), layout(), read(), _ready(), stick(), _sword() (+1 more)

### Community 61 - "_paint_cuts"
Cohesion: 0.22
Nodes (11): place(), add_wound(), bone_xf(), cloth_points(), cut_at(), _paint_cuts(), scratch(), _seat_cut() (+3 more)

### Community 62 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 63 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 64 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 65 - "_corner"
Cohesion: 0.24
Nodes (10): _corner(), _fingers(), _grasp(), _hands(), maos(), _quats(), _seat(), _sleeve() (+2 more)

### Community 66 - "bot.gd"
Cohesion: 0.40
Nodes (9): _attack(), _choose_defense(), think(), distance(), grazes(), reach_of(), threat(), _tick() (+1 more)

### Community 67 - "atos.gd"
Cohesion: 0.38
Nodes (6): add(), at(), dodge(), _dodging(), _free(), _life()

### Community 68 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

### Community 69 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 72 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `arsenal.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.13306451612903225 - nodes in this community are weakly interconnected._
- **Why does `unit()` connect `unit` to `numpy`, `sst`, `cloth.py`, `dress.py`, `maos.py`, `Glb`, `exporta.py`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0702247191011236 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `build_scene.py`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._