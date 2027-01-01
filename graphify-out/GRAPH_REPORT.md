# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1715 nodes · 4266 edges · 95 communities (77 shown, 18 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 202 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1fe3e63d`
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
- som.py
- tufts.py
- numpy
- build_scene.py
- obj
- sys
- lugar.py
- cv2
- cloth.py
- has
- sst
- animate
- Imagem realista: o que cada técnica pedida virou
- dress.py
- backdrop.py
- Jogo realista (ramo `realista`)
- build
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
- numpy
- plain
- scipy_ndimage
- real/arena.gd
- golpes.gd
- cabeca.py
- subprocess
- _init
- make
- exporta.py
- presa.gd
- boot.gd
- dev_app.gd
- trapos.gd
- build
- corte.gd
- start
- sakura
- real/fx.gd
- _ready
- pecas.gd
- grass.gd
- ponte.gd
- acacia
- _blade
- pad.gd
- touch.gd
- bot.gd
- flow.gd
- marks.gd
- _grip_arm
- test_modos.gd
- hud.gd
- test_touch.gd
- dev_bench.gd
- placas.gd
- engrave.gd
- _water
- Cabeca
- tour.gd
- contact

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 36 edges
3. `has()` - 35 edges
4. `unit()` - 34 edges
5. `sst()` - 29 edges
6. `build()` - 28 edges
7. `obj()` - 26 edges
8. `malha()` - 22 edges
9. `make()` - 22 edges
10. `stats()` - 21 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `Som do corpo e do lugar (0.19)` --references--> `cena()`  [INFERRED]
  design/render.md → tools/slim.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `fn()` --calls--> `sst()`  [INFERRED]
  tools/real/fundos_020.py → tools/real/cloth.py

## Import Cycles
- None detected.

## Communities (95 total, 18 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.07
Nodes (81): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+73 more)

### Community 2 - "telas.gd"
Cohesion: 0.13
Nodes (45): back(), _blade_off(), _blade_on(), _choose(), _done(), _dress(), _dye(), _fill() (+37 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "visual.gd"
Cohesion: 0.12
Nodes (29): _along(), bones(), fit(), hang(), _init(), _cam(), _ready(), _ready() (+21 more)

### Community 6 - "arsenal.gd"
Cohesion: 0.12
Nodes (20): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+12 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.12
Nodes (31): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+23 more)

### Community 8 - "real/main.gd"
Cohesion: 0.12
Nodes (24): has(), sound(), apply(), _beat(), _box(), _clear(), _cut(), fight() (+16 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.15
Nodes (9): coluna(), corda(), fn(), junta(), milho(), pano(), pau(), sobrado() (+1 more)

### Community 15 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (27): add_wound(), _arm(), _child(), _clear(), clear_wounds(), _cloth(), _euler(), _feet() (+19 more)

### Community 17 - "rig.gd"
Cohesion: 0.10
Nodes (25): height(), place(), add_wound(), bone_xf(), _cloth(), cloth_points(), cut_at(), _fingers() (+17 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.15
Nodes (29): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+21 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "som.py"
Cohesion: 0.15
Nodes (17): band(), j(), layer(), level(), load(), mix(), pick(), save() (+9 more)

### Community 26 - "tufts.py"
Cohesion: 0.12
Nodes (21): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+13 more)

### Community 27 - "numpy"
Cohesion: 0.10
Nodes (17): sst(), encolhe(), cheio(), curva(), escultura(), estiliza(), globo(), lacos() (+9 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "obj"
Cohesion: 0.13
Nodes (10): bamboo(), palmeira(), pillar(), poste(), trunk(), obj(), queimado(), galho() (+2 more)

### Community 31 - "lugar.py"
Cohesion: 0.15
Nodes (24): spread(), alto(), at(), campina(), capim(), leaves(), noise(), nz() (+16 more)

### Community 32 - "cv2"
Cohesion: 0.10
Nodes (12): png(), smooth(), spline(), stroke(), view(), faz(), fecha(), ground() (+4 more)

### Community 33 - "cloth.py"
Cohesion: 0.10
Nodes (18): ao(), closest_weights(), compact(), lap(), read(), rim_smooth(), simulate(), smooth() (+10 more)

### Community 34 - "has"
Cohesion: 0.13
Nodes (20): _back(), _cells(), _flare(), _ground_(), _rain(), _relief(), _tones(), _tufts() (+12 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "animate"
Cohesion: 0.14
Nodes (25): after(), empty(), freed(), _after_hit(), animate(), _blocking(), _carry(), _dodging() (+17 more)

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.06
Nodes (22): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+14 more)

### Community 38 - "dress.py"
Cohesion: 0.11
Nodes (18): mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only(), bone() (+10 more)

### Community 39 - "backdrop.py"
Cohesion: 0.14
Nodes (12): clara(), fn(), haze(), model(), noise(), pedras(), pico(), put() (+4 more)

### Community 41 - "build"
Cohesion: 0.14
Nodes (18): _air(), _beds(), _blades(), build(), _dust_(), _field(), _sky(), _suns() (+10 more)

### Community 42 - "view/arena.gd"
Cohesion: 0.13
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 43 - "clima.gd"
Cohesion: 0.16
Nodes (15): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+7 more)

### Community 44 - "pano.gd"
Cohesion: 0.18
Nodes (15): _ready(), can(), _falls(), feed(), _free_all(), _go(), mark(), _mat() (+7 more)

### Community 45 - "atualiza.gd"
Cohesion: 0.25
Nodes (15): _fetch(), _get_piece(), _init(), _json(), _places(), _ready(), _run(), _say() (+7 more)

### Community 46 - "duel.gd"
Cohesion: 0.24
Nodes (16): _air(), _bleed(), _breathe(), _cut_snd(), _event(), _open(), _pry(), _shuffle() (+8 more)

### Community 47 - "maos.py"
Cohesion: 0.07
Nodes (18): Mãos e punhos (0.15.1), norms(), aberta(), meu(), cabo(), Mao, molda(), norms_dedo() (+10 more)

### Community 49 - "caixas"
Cohesion: 0.15
Nodes (8): caixas(), casa(), casbah(), muro(), torre_r(), viga(), caixote(), celeiro()

### Community 50 - "lugar.py"
Cohesion: 0.14
Nodes (8): disc(), noise(), nz(), over(), tex(), tint(), cores(), tapete()

### Community 52 - "unit"
Cohesion: 0.14
Nodes (17): tube(), unit(), afina(), barba(), fio(), pele(), corre(), junta() (+9 more)

### Community 53 - "numpy"
Cohesion: 0.11
Nodes (24): bar(), blobs(), strokes(), strip(), decimate(), quatro(), barril(), lay() (+16 more)

### Community 54 - "plain"
Cohesion: 0.17
Nodes (7): plain(), scan(), skin(), spruce(), terrain(), turf(), agua_()

### Community 55 - "scipy_ndimage"
Cohesion: 0.14
Nodes (4): load(), acc(), at_(), back()

### Community 56 - "real/arena.gd"
Cohesion: 0.24
Nodes (15): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+7 more)

### Community 57 - "golpes.gd"
Cohesion: 0.23
Nodes (14): add(), at(), dodge(), _at(), _blade(), hermite(), pose(), _quats() (+6 more)

### Community 59 - "subprocess"
Cohesion: 0.20
Nodes (9): place(), raios(), shade(), band(), estica(), load(), loop(), save() (+1 more)

### Community 60 - "_init"
Cohesion: 0.30
Nodes (13): pack(), _read_input(), step(), balance(), bd(), duel(), fresh(), _init() (+5 more)

### Community 61 - "make"
Cohesion: 0.16
Nodes (6): reflect(), _dress(), _with(), flat(), make(), _ready()

### Community 62 - "exporta.py"
Cohesion: 0.20
Nodes (6): fio(), fio_dir(), grava(), lods(), passo(), torce()

### Community 63 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 64 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 65 - "dev_app.gd"
Cohesion: 0.27
Nodes (10): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+2 more)

### Community 66 - "trapos.gd"
Cohesion: 0.29
Nodes (10): clear(), _draw(), _free(), _mat(), _move(), _new_mat(), _piece(), step() (+2 more)

### Community 67 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 68 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 69 - "start"
Cohesion: 0.20
Nodes (9): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _cast(), recast() (+1 more)

### Community 71 - "real/fx.gd"
Cohesion: 0.23
Nodes (8): _blood(), _sparks(), burst(), chaff(), _one(), _ready(), spat(), step()

### Community 72 - "_ready"
Cohesion: 0.22
Nodes (8): _ready(), animate(), hold_hit(), reset(), phase(), deep(), _initialize(), _initialize()

### Community 73 - "pecas.gd"
Cohesion: 0.35
Nodes (10): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+2 more)

### Community 74 - "grass.gd"
Cohesion: 0.27
Nodes (7): _ready(), wait(), build(), _ground(), tall(), thin(), _tuft()

### Community 75 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 77 - "_blade"
Cohesion: 0.27
Nodes (9): _blade(), _corner(), _grasp(), _hands(), maos(), _quats(), rearm(), _seat() (+1 more)

### Community 78 - "pad.gd"
Cohesion: 0.31
Nodes (7): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), encode()

### Community 79 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 80 - "bot.gd"
Cohesion: 0.39
Nodes (6): _attack(), _choose_defense(), think(), distance(), threat(), _train_bot()

### Community 81 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 82 - "marks.gd"
Cohesion: 0.39
Nodes (6): clear(), drag(), flush(), foot(), _row(), stamp()

### Community 83 - "_grip_arm"
Cohesion: 0.39
Nodes (8): _arm(), _clear(), _grip_arm(), _hold(), _inside(), _pole(), _strain(), _swivel()

### Community 84 - "test_modos.gd"
Cohesion: 0.57
Nodes (6): sword(), _check(), _fight(), _initialize(), _strike(), _wait()

### Community 85 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

### Community 86 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 87 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 88 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 89 - "engrave.gd"
Cohesion: 0.60
Nodes (5): any(), decode(), paint(), preset(), texture()

### Community 90 - "_water"
Cohesion: 0.50
Nodes (3): _bridge(), _quad(), _water()

### Community 92 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 93 - "contact"
Cohesion: 0.67
Nodes (3): _process(), contact(), part()

## Knowledge Gaps
- **18 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06788766788766788 - nodes in this community are weakly interconnected._
- **Why does `obj()` connect `obj` to `fundos_020.py`, `cloth.py`, `backdrop.py`, `caixas`, `numpy`, `plain`, `acacia`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Should `telas.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.12943262411347517 - nodes in this community are weakly interconnected._
- **Why does `Imagem realista: o que cada técnica pedida virou` connect `Imagem realista: o que cada técnica pedida virou` to `maos.py`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._