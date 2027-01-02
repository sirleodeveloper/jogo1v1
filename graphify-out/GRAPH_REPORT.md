# Graph Report - jogo1v1  (2027-01-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1805 nodes · 4506 edges · 93 communities (76 shown, 17 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 206 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1aa4f2e4`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- numpy
- build
- Um Golpe
- fighter_rig.gd
- telas.gd
- arsenal.gd
- rig.gd
- Um Golpe (nome provisório)
- fundos_020.py
- snap.sh
- t.sh
- export.sh
- release.sh
- visual.gd
- CLAUDE.md
- duel_view.gd
- build
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- som.py
- tufts.py
- numpy
- lin
- obj
- vida.py
- duel_sim.gd
- real/main.gd
- cloth.py
- make
- sst
- gaiola.py
- Imagem realista: o que cada técnica pedida virou
- dress.py
- backdrop.py
- Jogo realista (ramo `realista`)
- real/arena.gd
- thud
- view/arena.gd
- subprocess
- view/poses.gd
- duel.gd
- maos.py
- atualiza.gd
- caixas
- lugar.py
- Glb
- unit
- pano.gd
- plain
- sys
- has
- pad.gd
- cabeca.py
- start
- pecas.gd
- presa.gd
- exporta.py
- reacao.gd
- test_modos.gd
- boot.gd
- _init
- _paint_cuts
- dev_app.gd
- trapos.gd
- build
- audio.gd
- corte.gd
- _ready
- real/fx.gd
- golpes.gd
- acacia
- touch.gd
- ponte.gd
- rosto.gd
- bot.gd
- flow.gd
- hud.gd
- test_touch.gd
- dev_bench.gd
- placas.gd
- test_telas.gd
- sonda.gd
- fios.gd
- tour.gd
- correntes.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `unit()` - 37 edges
3. `has()` - 37 edges
4. `animate()` - 36 edges
5. `sst()` - 31 edges
6. `build()` - 28 edges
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
- `fn()` --calls--> `sst()`  [INFERRED]
  tools/real/fundos_020.py → tools/real/cloth.py

## Import Cycles
- None detected.

## Communities (93 total, 17 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.22
Nodes (23): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+15 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (69): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+61 more)

### Community 2 - "numpy"
Cohesion: 0.07
Nodes (28): bleed(), kuwahara(), paint(), puffs(), rough(), save(), srgb(), bar() (+20 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.10
Nodes (39): add_wound(), _after_hit(), animate(), _arm(), _blocking(), _carry(), _child(), _clear() (+31 more)

### Community 6 - "telas.gd"
Cohesion: 0.15
Nodes (36): back(), _blade_off(), _choose(), _done(), _dye(), _graphics(), _head(), _home() (+28 more)

### Community 7 - "arsenal.gd"
Cohesion: 0.11
Nodes (22): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+14 more)

### Community 8 - "rig.gd"
Cohesion: 0.10
Nodes (29): height(), _arm(), _clear(), _cloth(), _corner(), _fingers(), _floor(), _foot_yaw() (+21 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.15
Nodes (10): alto(), barril(), corda(), fn(), junta(), milho(), pano(), pau() (+2 more)

### Community 15 - "visual.gd"
Cohesion: 0.13
Nodes (30): _along(), bones(), fit(), hang(), _init(), _cam(), _ready(), _ready() (+22 more)

### Community 17 - "duel_view.gd"
Cohesion: 0.12
Nodes (31): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+23 more)

### Community 18 - "build"
Cohesion: 0.11
Nodes (23): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+15 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "som.py"
Cohesion: 0.15
Nodes (17): band(), j(), layer(), level(), load(), mix(), pick(), save() (+9 more)

### Community 26 - "tufts.py"
Cohesion: 0.12
Nodes (21): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+13 more)

### Community 27 - "numpy"
Cohesion: 0.09
Nodes (17): view(), cheio(), curva(), globo(), malha(), mapa(), olho_pintado(), olhos() (+9 more)

### Community 28 - "lin"
Cohesion: 0.11
Nodes (11): disc(), fbm(), fog(), G(), lin(), mat(), ray(), ridges() (+3 more)

### Community 29 - "obj"
Cohesion: 0.12
Nodes (11): bamboo(), palmeira(), pillar(), poste(), trunk(), obj(), coluna(), queimado() (+3 more)

### Community 30 - "vida.py"
Cohesion: 0.12
Nodes (15): norms(), fecha(), lacos(), selecao(), alvo(), boca(), bordas(), formas() (+7 more)

### Community 31 - "duel_sim.gd"
Cohesion: 0.15
Nodes (29): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+21 more)

### Community 32 - "real/main.gd"
Cohesion: 0.13
Nodes (26): has(), room(), sound(), apply(), _beat(), _box(), _clear(), _cut() (+18 more)

### Community 33 - "cloth.py"
Cohesion: 0.11
Nodes (21): ao(), closest_weights(), compact(), lap(), read(), rim_smooth(), simulate(), smooth() (+13 more)

### Community 34 - "make"
Cohesion: 0.09
Nodes (16): _process(), _ready(), wait(), contact(), reflect(), _dress(), _with(), build() (+8 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "gaiola.py"
Cohesion: 0.25
Nodes (3): acc(), encolhe(), grossa()

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.10
Nodes (18): 0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe, Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`) (+10 more)

### Community 38 - "dress.py"
Cohesion: 0.11
Nodes (16): mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only(), bone() (+8 more)

### Community 39 - "backdrop.py"
Cohesion: 0.14
Nodes (12): clara(), fn(), haze(), model(), noise(), pedras(), pico(), put() (+4 more)

### Community 41 - "real/arena.gd"
Cohesion: 0.14
Nodes (18): _ground_(), _hour(), _look_up(), _process(), _relief(), _sun_open(), _tones(), _tufts() (+10 more)

### Community 42 - "thud"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 43 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 44 - "subprocess"
Cohesion: 0.14
Nodes (14): place(), raios(), shade(), drops(), filt(), loop(), band(), estica() (+6 more)

### Community 45 - "view/poses.gd"
Cohesion: 0.17
Nodes (18): add(), after(), at(), dodge(), empty(), freed(), _dodging(), _winning() (+10 more)

### Community 46 - "duel.gd"
Cohesion: 0.22
Nodes (17): breeze_at(), _air(), _bleed(), _breathe(), _cut_snd(), _event(), _open(), _pry() (+9 more)

### Community 47 - "maos.py"
Cohesion: 0.08
Nodes (16): Mãos e punhos (0.15.1), aberta(), meu(), cabo(), Mao, molda(), norms_dedo(), pega() (+8 more)

### Community 48 - "atualiza.gd"
Cohesion: 0.25
Nodes (15): _fetch(), _get_piece(), _init(), _json(), _places(), _ready(), _run(), _say() (+7 more)

### Community 49 - "caixas"
Cohesion: 0.15
Nodes (8): caixas(), casa(), casbah(), muro(), torre_r(), viga(), caixote(), celeiro()

### Community 50 - "lugar.py"
Cohesion: 0.08
Nodes (31): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+23 more)

### Community 52 - "unit"
Cohesion: 0.14
Nodes (17): tube(), unit(), afina(), barba(), fio(), pele(), corre(), junta() (+9 more)

### Community 53 - "pano.gd"
Cohesion: 0.19
Nodes (14): _ready(), _falls(), feed(), _free_all(), _go(), mark(), _mat(), _notification() (+6 more)

### Community 54 - "plain"
Cohesion: 0.17
Nodes (7): plain(), scan(), skin(), spruce(), terrain(), turf(), agua_()

### Community 55 - "sys"
Cohesion: 0.05
Nodes (11): exr(), load(), load(), load(), put(), tang(), tsuba(), acc() (+3 more)

### Community 56 - "has"
Cohesion: 0.23
Nodes (13): astc(), has(), img(), atlas(), now(), tint(), trim(), wet() (+5 more)

### Community 57 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 59 - "start"
Cohesion: 0.16
Nodes (11): probe(), twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _cast() (+3 more)

### Community 60 - "pecas.gd"
Cohesion: 0.26
Nodes (12): _arrays(), _band(), _faces(), _fit(), hair(), _load(), _open(), pessoa() (+4 more)

### Community 61 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 62 - "exporta.py"
Cohesion: 0.19
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 63 - "reacao.gd"
Cohesion: 0.25
Nodes (10): apply(), hit(), _mola(), _side(), _free(), _life(), _init(), _need() (+2 more)

### Community 64 - "test_modos.gd"
Cohesion: 0.21
Nodes (13): _blade_on(), _dress(), _place_blade(), scene(), _stats(), _want(), sword(), _check() (+5 more)

### Community 65 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 66 - "_init"
Cohesion: 0.36
Nodes (11): _read_input(), step(), balance(), bd(), duel(), fresh(), _init(), levels() (+3 more)

### Community 67 - "_paint_cuts"
Cohesion: 0.19
Nodes (13): place(), add_wound(), _alive(), bone_xf(), cloth_points(), cut_at(), _paint_cuts(), scratch() (+5 more)

### Community 68 - "dev_app.gd"
Cohesion: 0.27
Nodes (10): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+2 more)

### Community 69 - "trapos.gd"
Cohesion: 0.29
Nodes (10): clear(), _draw(), _free(), _mat(), _move(), _new_mat(), _piece(), step() (+2 more)

### Community 70 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 71 - "audio.gd"
Cohesion: 0.27
Nodes (10): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+2 more)

### Community 72 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 73 - "_ready"
Cohesion: 0.20
Nodes (9): _ready(), animate(), hold_hit(), reset(), flinch(), phase(), deep(), _initialize() (+1 more)

### Community 74 - "real/fx.gd"
Cohesion: 0.23
Nodes (8): _blood(), _sparks(), burst(), chaff(), _one(), _ready(), spat(), step()

### Community 75 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 77 - "touch.gd"
Cohesion: 0.27
Nodes (9): pack(), _draw(), _input(), layout(), read(), _ready(), stick(), _sword() (+1 more)

### Community 78 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 79 - "rosto.gd"
Cohesion: 0.27
Nodes (6): struck(), _blink(), _gaze(), hurt(), _mood(), step()

### Community 80 - "bot.gd"
Cohesion: 0.39
Nodes (6): _attack(), _choose_defense(), think(), distance(), threat(), _train_bot()

### Community 81 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 82 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

### Community 83 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 84 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 85 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 86 - "test_telas.gd"
Cohesion: 0.67
Nodes (5): _buttons(), _check(), _initialize(), _names(), _wait()

### Community 90 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 91 - "correntes.py"
Cohesion: 0.12
Nodes (15): barba(), cabelo(), cauda(), crua(), grava4(), leque(), longe(), monta() (+7 more)

## Knowledge Gaps
- **17 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `obj()` connect `obj` to `numpy`, `fundos_020.py`, `cloth.py`, `backdrop.py`, `caixas`, `plain`, `acacia`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08441558441558442 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.07400555041628122 - nodes in this community are weakly interconnected._
- **Why does `Imagem realista: o que cada técnica pedida virou` connect `Imagem realista: o que cada técnica pedida virou` to `maos.py`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._