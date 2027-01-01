# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- 73 files · ~123,652 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 169 file(s) not represented in the graph (top: .gd 91, .gdshader 38, .tscn 25)
- WARNING: 169 of 242 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1699 nodes · 4249 edges · 86 communities (69 shown, 17 thin omitted)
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
- subprocess
- tufts.py
- numpy
- build_scene.py
- obj
- sys
- audio.gd
- _paint_cuts
- cloth.py
- has
- sst
- animate
- Imagem realista: o que cada técnica pedida virou
- real/arena.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- view/arena.gd
- setup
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
- atos.gd
- _init
- _dress
- exporta.py
- presa.gd
- boot.gd
- lugares.gd
- test_telas.gd
- build
- corte.gd
- _ready
- sakura
- _ready
- pecas.gd
- stress.gd
- ponte.gd
- acacia
- pad.gd
- touch.gd
- bot.gd
- flow.gd
- _grip_arm
- test_modos.gd
- hud.gd
- test_touch.gd
- placas.gd
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 36 edges
3. `has()` - 35 edges
4. `unit()` - 34 edges
5. `sst()` - 29 edges
6. `build()` - 27 edges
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
- `_open()` --calls--> `bytes()`  [EXTRACTED]
  game/audio.gd → real/foto.gd

## Import Cycles
- None detected.

## Communities (86 total, 17 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.22
Nodes (23): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+15 more)

### Community 1 - "game/main.gd"
Cohesion: 0.09
Nodes (68): heap(), mark(), _notification(), _process(), report(), start(), _system(), _back() (+60 more)

### Community 2 - "telas.gd"
Cohesion: 0.11
Nodes (46): ready(), wait(), back(), _blade_off(), _blade_on(), _choose(), _done(), _dress() (+38 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "visual.gd"
Cohesion: 0.23
Nodes (16): _cam(), _ready(), _ready(), _wait(), _ready(), _fill(), _look(), base() (+8 more)

### Community 6 - "arsenal.gd"
Cohesion: 0.13
Nodes (19): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+11 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.12
Nodes (31): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+23 more)

### Community 8 - "real/main.gd"
Cohesion: 0.11
Nodes (25): has(), sound(), apply(), _beat(), _box(), _clear(), _cut(), fight() (+17 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.14
Nodes (10): alto(), coluna(), corda(), fn(), junta(), milho(), pano(), pau() (+2 more)

### Community 15 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (27): add_wound(), _arm(), _child(), _clear(), clear_wounds(), _cloth(), _euler(), _feet() (+19 more)

### Community 17 - "rig.gd"
Cohesion: 0.13
Nodes (19): height(), _cloth(), _corner(), _fingers(), _floor(), _foot_yaw(), _grasp(), ground_at() (+11 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.17
Nodes (25): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+17 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "subprocess"
Cohesion: 0.07
Nodes (47): nz(), band(), j(), layer(), level(), load(), mix(), pick() (+39 more)

### Community 26 - "tufts.py"
Cohesion: 0.12
Nodes (21): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+13 more)

### Community 27 - "numpy"
Cohesion: 0.07
Nodes (19): view(), cheio(), curva(), globo(), lacos(), malha(), mapa(), olho_pintado() (+11 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "obj"
Cohesion: 0.13
Nodes (10): bamboo(), palmeira(), pillar(), poste(), trunk(), obj(), subdiv(), queimado() (+2 more)

### Community 30 - "sys"
Cohesion: 0.06
Nodes (15): exr(), mhclo(), body_only(), fitted(), full(), lame(), rigid(), shade() (+7 more)

### Community 31 - "audio.gd"
Cohesion: 0.25
Nodes (12): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+4 more)

### Community 32 - "_paint_cuts"
Cohesion: 0.22
Nodes (11): place(), add_wound(), bone_xf(), cloth_points(), cut_at(), _paint_cuts(), scratch(), _seat_cut() (+3 more)

### Community 33 - "cloth.py"
Cohesion: 0.08
Nodes (24): ao(), closest_weights(), compact(), decimate(), join(), lap(), read(), resample() (+16 more)

### Community 34 - "has"
Cohesion: 0.29
Nodes (11): astc(), has(), img(), cloth(), code(), flag(), _colors(), dress() (+3 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (23): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+15 more)

### Community 36 - "animate"
Cohesion: 0.14
Nodes (25): after(), empty(), freed(), _after_hit(), animate(), _blocking(), _carry(), _dodging() (+17 more)

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.06
Nodes (22): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+14 more)

### Community 38 - "real/arena.gd"
Cohesion: 0.15
Nodes (32): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+24 more)

### Community 39 - "backdrop.py"
Cohesion: 0.14
Nodes (12): clara(), fn(), haze(), model(), noise(), pedras(), pico(), put() (+4 more)

### Community 41 - "view/arena.gd"
Cohesion: 0.08
Nodes (24): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+16 more)

### Community 42 - "setup"
Cohesion: 0.33
Nodes (9): _along(), bones(), fit(), hang(), _init(), molde(), setup(), kind() (+1 more)

### Community 43 - "clima.gd"
Cohesion: 0.23
Nodes (9): _hour(), aim(), born(), draw(), go(), put(), skip(), state() (+1 more)

### Community 44 - "pano.gd"
Cohesion: 0.11
Nodes (25): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+17 more)

### Community 45 - "atualiza.gd"
Cohesion: 0.29
Nodes (13): _fetch(), _get_piece(), _init(), _json(), _places(), _ready(), _run(), _say() (+5 more)

### Community 46 - "duel.gd"
Cohesion: 0.06
Nodes (48): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+40 more)

### Community 47 - "maos.py"
Cohesion: 0.07
Nodes (19): Mãos e punhos (0.15.1), norms(), aberta(), meu(), cabo(), Mao, molda(), norms_dedo() (+11 more)

### Community 49 - "caixas"
Cohesion: 0.15
Nodes (8): caixas(), casa(), casbah(), muro(), torre_r(), viga(), caixote(), celeiro()

### Community 50 - "lugar.py"
Cohesion: 0.10
Nodes (18): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+10 more)

### Community 52 - "unit"
Cohesion: 0.13
Nodes (20): load(), sst(), unit(), afina(), barba(), fio(), pele(), corre() (+12 more)

### Community 53 - "numpy"
Cohesion: 0.10
Nodes (16): bar(), blobs(), strokes(), load(), strip(), barril(), png(), smooth() (+8 more)

### Community 54 - "plain"
Cohesion: 0.17
Nodes (7): plain(), scan(), skin(), spruce(), terrain(), turf(), agua_()

### Community 55 - "scipy_ndimage"
Cohesion: 0.10
Nodes (6): acc(), encolhe(), grossa(), acc(), at_(), back()

### Community 56 - "real/arena.gd"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 57 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 59 - "atos.gd"
Cohesion: 0.38
Nodes (6): add(), at(), dodge(), _dodging(), _free(), _life()

### Community 60 - "_init"
Cohesion: 0.29
Nodes (13): _read_input(), setup(), _start_round(), step(), balance(), bd(), duel(), fresh() (+5 more)

### Community 62 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 63 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 64 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 65 - "lugares.gd"
Cohesion: 0.48
Nodes (5): atlas(), now(), tint(), trim(), wet()

### Community 66 - "test_telas.gd"
Cohesion: 0.67
Nodes (5): _buttons(), _check(), _initialize(), _names(), _wait()

### Community 67 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 68 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 69 - "_ready"
Cohesion: 0.50
Nodes (3): _ready(), reset(), phase()

### Community 72 - "_ready"
Cohesion: 0.24
Nodes (7): animate(), hold_hit(), _initialize(), seg(), deep(), _initialize(), _initialize()

### Community 73 - "pecas.gd"
Cohesion: 0.32
Nodes (11): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+3 more)

### Community 75 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 78 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 79 - "touch.gd"
Cohesion: 0.27
Nodes (9): pack(), _draw(), _input(), layout(), read(), _ready(), stick(), _sword() (+1 more)

### Community 80 - "bot.gd"
Cohesion: 0.33
Nodes (8): _attack(), _choose_defense(), think(), distance(), grazes(), reach_of(), threat(), _train_bot()

### Community 81 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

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

### Community 88 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 92 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **17 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.021) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0856140350877193 - nodes in this community are weakly interconnected._
- **Why does `obj()` connect `obj` to `fundos_020.py`, `sys`, `cloth.py`, `backdrop.py`, `caixas`, `numpy`, `plain`, `acacia`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Should `telas.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.1130952380952381 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._
- **Should `arsenal.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.1268939393939394 - nodes in this community are weakly interconnected._