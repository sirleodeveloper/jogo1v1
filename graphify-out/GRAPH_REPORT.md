# Graph Report - jogo1v1  (2027-01-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1866 nodes · 4658 edges · 98 communities (78 shown, 20 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 208 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `3c68234e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- telas.gd
- build
- Um Golpe
- rig.gd
- arsenal.gd
- fighter_rig.gd
- view/arena.gd
- Um Golpe (nome provisório)
- fundos_020.py
- snap.sh
- t.sh
- export.sh
- release.sh
- duel_sim.gd
- CLAUDE.md
- build
- duel_view.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- real/main.gd
- tufts.py
- pessoas.py
- build_scene.py
- visual.gd
- view/poses.gd
- dress
- make
- cloth.py
- corte.gd
- sst
- pano.gd
- Imagem realista: o que cada técnica pedida virou
- thud
- backdrop.py
- Jogo realista (ramo `realista`)
- atualiza.gd
- pecas.gd
- duel.gd
- has
- clima.gd
- pad.gd
- maos.py
- real/arena.gd
- caixas
- reacao.gd
- Glb
- unit
- _init
- correntes.py
- gaiola.py
- bot.gd
- Scene
- cabeca.py
- presa.gd
- boot.gd
- trapos.gd
- build
- touch.gd
- real/fx.gd
- rosto.gd
- _solve
- abertura.gd
- numpy
- start
- golpes.gd
- ponte.gd
- dev_app.gd
- lugar.py
- test_modos.gd
- hud.gd
- obj
- sakura
- test_touch.gd
- dev_bench.gd
- rostos.py
- plain
- placas.gd
- view/fx.gd
- fundo.gd
- leaves.gd
- sonda.gd
- test_abertura.gd
- _ready
- dev_lugar.gd
- dev_shot.gd
- subprocess
- fios.gd
- tour.gd
- acacia

## God Nodes (most connected - your core abstractions)
1. `has()` - 43 edges
2. `build()` - 41 edges
3. `unit()` - 37 edges
4. `animate()` - 36 edges
5. `sst()` - 31 edges
6. `build()` - 28 edges
7. `obj()` - 26 edges
8. `norms()` - 23 edges
9. `make()` - 23 edges
10. `malha()` - 22 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe` --references--> `bigode()`  [INFERRED]
  design/render.md → tools/real/correntes.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `Som do corpo e do lugar (0.19)` --references--> `cena()`  [INFERRED]
  design/render.md → tools/slim.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd

## Import Cycles
- None detected.

## Communities (98 total, 20 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.07
Nodes (80): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+72 more)

### Community 2 - "telas.gd"
Cohesion: 0.07
Nodes (74): _area(), back(), _blade_off(), _blade_on(), _cards(), _chips(), _dress(), _dyes() (+66 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "rig.gd"
Cohesion: 0.09
Nodes (34): height(), add_wound(), _arm(), bone_xf(), _clear(), _cloth(), cloth_points(), _corner() (+26 more)

### Community 6 - "arsenal.gd"
Cohesion: 0.11
Nodes (23): load_all(), animate(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats() (+15 more)

### Community 7 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (25): add_wound(), _after_hit(), animate(), clear_wounds(), _cloth(), _euler(), fall_at(), _feet() (+17 more)

### Community 8 - "view/arena.gd"
Cohesion: 0.11
Nodes (17): _process(), _ready(), build(), contact(), _dots(), _embers(), _fall(), info() (+9 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.15
Nodes (9): coluna(), corda(), fn(), junta(), milho(), pano(), pau(), sobrado() (+1 more)

### Community 15 - "duel_sim.gd"
Cohesion: 0.16
Nodes (26): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+18 more)

### Community 17 - "build"
Cohesion: 0.12
Nodes (20): _air(), _beds(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+12 more)

### Community 18 - "duel_view.gd"
Cohesion: 0.15
Nodes (27): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+19 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "real/main.gd"
Cohesion: 0.16
Nodes (23): has(), sound(), apply(), _beat(), _box(), _clear(), _cut(), _govern() (+15 more)

### Community 26 - "tufts.py"
Cohesion: 0.12
Nodes (21): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+13 more)

### Community 27 - "pessoas.py"
Cohesion: 0.07
Nodes (18): cheio(), curva(), globo(), malha(), mapa(), olho_pintado(), olhos(), pinta() (+10 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "visual.gd"
Cohesion: 0.20
Nodes (18): _jobs(), _ready(), _cam(), _ready(), _ready(), _wait(), _ready(), fight() (+10 more)

### Community 30 - "view/poses.gd"
Cohesion: 0.16
Nodes (20): after(), at(), dodge(), empty(), freed(), _dodging(), _winning(), _blocking() (+12 more)

### Community 31 - "dress"
Cohesion: 0.15
Nodes (20): _along(), bones(), fit(), hang(), _init(), place(), _alive(), dress() (+12 more)

### Community 32 - "make"
Cohesion: 0.14
Nodes (10): _dress(), _with(), build(), _ground(), tall(), thin(), _tuft(), flat() (+2 more)

### Community 33 - "cloth.py"
Cohesion: 0.10
Nodes (19): ao(), closest_weights(), compact(), decimate(), lap(), read(), rim_smooth(), simulate() (+11 more)

### Community 34 - "corte.gd"
Cohesion: 0.15
Nodes (15): brush_(), _drops(), _legs(), _mow(), _stir(), clear(), cut(), _init() (+7 more)

### Community 35 - "sst"
Cohesion: 0.05
Nodes (41): load(), mhclo(), caster(), charts(), hit(), join(), resample(), ribbon() (+33 more)

### Community 36 - "pano.gd"
Cohesion: 0.18
Nodes (15): _ready(), can(), _falls(), feed(), _free_all(), _go(), mark(), _mat() (+7 more)

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.06
Nodes (23): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+15 more)

### Community 38 - "thud"
Cohesion: 0.19
Nodes (16): contact(), _drag(), ripple(), _snowy(), _splash(), step(), thud(), _wade() (+8 more)

### Community 39 - "backdrop.py"
Cohesion: 0.14
Nodes (12): clara(), fn(), haze(), model(), noise(), pedras(), pico(), put() (+4 more)

### Community 41 - "atualiza.gd"
Cohesion: 0.25
Nodes (15): _fetch(), _get_piece(), _init(), _json(), _places(), _ready(), _run(), _say() (+7 more)

### Community 42 - "pecas.gd"
Cohesion: 0.19
Nodes (16): _arrays(), _band(), _faces(), _fit(), hair(), _load(), _open(), pessoa() (+8 more)

### Community 43 - "duel.gd"
Cohesion: 0.24
Nodes (15): _air(), _bleed(), _breathe(), _cut_snd(), _event(), _open(), _pry(), _shuffle() (+7 more)

### Community 44 - "has"
Cohesion: 0.23
Nodes (13): astc(), has(), img(), atlas(), now(), tint(), trim(), wet() (+5 more)

### Community 45 - "clima.gd"
Cohesion: 0.20
Nodes (11): _hour(), aim(), born(), draw(), go(), put(), skip(), state() (+3 more)

### Community 46 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 47 - "maos.py"
Cohesion: 0.08
Nodes (16): Mãos e punhos (0.15.1), aberta(), meu(), cabo(), Mao, molda(), norms_dedo(), pega() (+8 more)

### Community 48 - "real/arena.gd"
Cohesion: 0.22
Nodes (10): _back(), _bridge(), _cells(), _look_up(), _process(), _quad(), _sun_open(), _water() (+2 more)

### Community 49 - "caixas"
Cohesion: 0.15
Nodes (8): caixas(), casa(), casbah(), muro(), torre_r(), viga(), caixote(), celeiro()

### Community 50 - "reacao.gd"
Cohesion: 0.23
Nodes (11): add(), apply(), hit(), _mola(), _side(), _free(), _life(), _init() (+3 more)

### Community 52 - "unit"
Cohesion: 0.09
Nodes (25): sst(), unit(), fio(), grava(), lods(), passo(), quatro(), torce() (+17 more)

### Community 53 - "_init"
Cohesion: 0.32
Nodes (12): setup(), _start_round(), step(), balance(), bd(), duel(), fresh(), _init() (+4 more)

### Community 54 - "correntes.py"
Cohesion: 0.10
Nodes (18): 0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe, barba(), bigode(), cabelo(), cauda(), crua(), crua_de(), grava4() (+10 more)

### Community 55 - "gaiola.py"
Cohesion: 0.25
Nodes (3): acc(), encolhe(), grossa()

### Community 56 - "bot.gd"
Cohesion: 0.24
Nodes (10): _attack(), _choose_defense(), think(), distance(), grazes(), reach_of(), threat(), _ready() (+2 more)

### Community 59 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 60 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 61 - "trapos.gd"
Cohesion: 0.29
Nodes (10): clear(), _draw(), _free(), _mat(), _move(), _new_mat(), _piece(), step() (+2 more)

### Community 62 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 63 - "touch.gd"
Cohesion: 0.22
Nodes (10): pack(), _ready(), _draw(), _input(), layout(), read(), _ready(), stick() (+2 more)

### Community 64 - "real/fx.gd"
Cohesion: 0.23
Nodes (8): _blood(), _sparks(), burst(), chaff(), _one(), _ready(), spat(), step()

### Community 65 - "rosto.gd"
Cohesion: 0.21
Nodes (8): hold_hit(), struck(), _blink(), flinch(), _gaze(), hurt(), _mood(), step()

### Community 66 - "_solve"
Cohesion: 0.26
Nodes (12): _arm(), _child(), _clear(), _foot_yaw(), _frame(), _ik(), _limb(), _pelvis() (+4 more)

### Community 67 - "abertura.gd"
Cohesion: 0.31
Nodes (5): _at(), _draw(), _line(), _sword(), _trail()

### Community 68 - "numpy"
Cohesion: 0.06
Nodes (17): bar(), blobs(), strokes(), exr(), load(), strip(), barril(), place() (+9 more)

### Community 69 - "start"
Cohesion: 0.22
Nodes (9): breeze_at(), probe(), twins(), _ready(), _ready(), _cast(), recast(), start() (+1 more)

### Community 70 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 71 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 72 - "dev_app.gd"
Cohesion: 0.42
Nodes (7): _ok(), _photo(), _photos(), _ready(), _wait(), setup(), _initialize()

### Community 73 - "lugar.py"
Cohesion: 0.09
Nodes (19): spread(), disc(), noise(), nz(), over(), tex(), tint(), alto() (+11 more)

### Community 74 - "test_modos.gd"
Cohesion: 0.57
Nodes (6): sword(), _check(), _fight(), _initialize(), _strike(), _wait()

### Community 75 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

### Community 76 - "obj"
Cohesion: 0.13
Nodes (10): bamboo(), palmeira(), pillar(), poste(), trunk(), obj(), queimado(), galho() (+2 more)

### Community 78 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 79 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 80 - "rostos.py"
Cohesion: 0.12
Nodes (15): norms(), fecha(), lacos(), selecao(), alvo(), boca(), bordas(), formas() (+7 more)

### Community 81 - "plain"
Cohesion: 0.17
Nodes (7): plain(), scan(), skin(), spruce(), terrain(), turf(), agua_()

### Community 82 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 83 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 84 - "fundo.gd"
Cohesion: 0.60
Nodes (3): _leaf(), _process(), _ready()

### Community 85 - "leaves.gd"
Cohesion: 0.70
Nodes (4): fill(), _put(), step(), toss()

### Community 87 - "test_abertura.gd"
Cohesion: 0.70
Nodes (4): _check(), _find(), _initialize(), _tap()

### Community 88 - "_ready"
Cohesion: 0.50
Nodes (3): _ready(), reset(), phase()

### Community 89 - "dev_lugar.gd"
Cohesion: 0.83
Nodes (3): _best(), _parts(), _ready()

### Community 90 - "dev_shot.gd"
Cohesion: 0.67
Nodes (3): _process(), _ready(), _shoot()

### Community 91 - "subprocess"
Cohesion: 0.06
Nodes (52): nz(), band(), j(), layer(), level(), load(), mix(), pick() (+44 more)

### Community 94 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **20 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06916354556803996 - nodes in this community are weakly interconnected._
- **Why does `ruinas()` connect `math` to `numpy`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `telas.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0689873417721519 - nodes in this community are weakly interconnected._
- **Why does `bigode()` connect `correntes.py` to `unit`, `numpy`, `rostos.py`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._