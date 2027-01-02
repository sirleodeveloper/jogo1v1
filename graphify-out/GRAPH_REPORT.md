# Graph Report - jogo1v1  (2027-01-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1810 nodes · 4523 edges · 98 communities (78 shown, 20 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 208 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `957828cb`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- numpy
- build
- Um Golpe
- fighter_rig.gd
- rig.gd
- arsenal.gd
- telas.gd
- Um Golpe (nome provisório)
- fundos_020.py
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- pano.gd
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
- vida.py
- duel_view.gd
- real/main.gd
- cloth.py
- real/arena.gd
- sst
- gaiola.py
- Imagem realista: o que cada técnica pedida virou
- dress.py
- backdrop.py
- Jogo realista (ramo `realista`)
- thud
- view/poses.gd
- view/arena.gd
- subprocess
- make
- dress
- maos.py
- atualiza.gd
- caixas
- lugar.py
- Glb
- unit
- duel.gd
- plain
- sys
- has
- Scene
- cabeca.py
- bot.gd
- visual.gd
- pad.gd
- exporta.py
- audio.gd
- presa.gd
- reacao.gd
- boot.gd
- _init
- _fill
- trapos.gd
- build
- corte.gd
- _ready
- real/fx.gd
- pecas.gd
- sakura
- acacia
- start
- ponte.gd
- rosto.gd
- rostos.py
- _dress
- flow.gd
- _blade
- test_modos.gd
- test_touch.gd
- logo.py
- dev_bench.gd
- placas.gd
- test_telas.gd
- view/fx.gd
- correntes.py
- sonda.gd
- dev_shot.gd
- fios.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `unit()` - 37 edges
3. `has()` - 37 edges
4. `animate()` - 36 edges
5. `sst()` - 31 edges
6. `build()` - 28 edges
7. `obj()` - 26 edges
8. `norms()` - 23 edges
9. `malha()` - 22 edges
10. `make()` - 22 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe` --references--> `bigode()`  [INFERRED]
  design/render.md → tools/real/correntes.py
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
Cohesion: 0.06
Nodes (83): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+75 more)

### Community 2 - "numpy"
Cohesion: 0.10
Nodes (23): bar(), blobs(), strokes(), exr(), strip(), decimate(), quatro(), barril() (+15 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.09
Nodes (48): after(), empty(), freed(), _winning(), add_wound(), _after_hit(), animate(), _arm() (+40 more)

### Community 6 - "rig.gd"
Cohesion: 0.09
Nodes (34): height(), add_wound(), _arm(), bone_xf(), _clear(), _cloth(), cloth_points(), _corner() (+26 more)

### Community 7 - "arsenal.gd"
Cohesion: 0.12
Nodes (21): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+13 more)

### Community 8 - "telas.gd"
Cohesion: 0.19
Nodes (31): _choose(), _done(), _graphics(), _head(), _home(), _levels(), _list(), _look() (+23 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.15
Nodes (9): corda(), fn(), junta(), milho(), pano(), pau(), semeia(), sobrado() (+1 more)

### Community 15 - "build"
Cohesion: 0.11
Nodes (23): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+15 more)

### Community 17 - "pano.gd"
Cohesion: 0.11
Nodes (25): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+17 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.15
Nodes (27): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+19 more)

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
Cohesion: 0.09
Nodes (20): norms(), sst(), torce(), fecha(), fio_dir(), onda(), cheio(), curva() (+12 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "obj"
Cohesion: 0.13
Nodes (10): bamboo(), palmeira(), pillar(), poste(), trunk(), obj(), coluna(), queimado() (+2 more)

### Community 30 - "vida.py"
Cohesion: 0.18
Nodes (8): selecao(), boca(), volta(), abre(), grava(), le(), penteado(), pessoa()

### Community 31 - "duel_view.gd"
Cohesion: 0.15
Nodes (27): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+19 more)

### Community 32 - "real/main.gd"
Cohesion: 0.15
Nodes (25): has(), sound(), apply(), _beat(), _box(), _clear(), _cut(), fight() (+17 more)

### Community 33 - "cloth.py"
Cohesion: 0.12
Nodes (16): closest_weights(), compact(), lap(), read(), rim_smooth(), simulate(), smooth(), spline() (+8 more)

### Community 34 - "real/arena.gd"
Cohesion: 0.14
Nodes (18): _ground_(), _hour(), _look_up(), _process(), _relief(), _sun_open(), _tones(), _tufts() (+10 more)

### Community 35 - "sst"
Cohesion: 0.10
Nodes (21): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+13 more)

### Community 36 - "gaiola.py"
Cohesion: 0.18
Nodes (6): acc(), encolhe(), grossa(), acc(), at_(), back()

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.11
Nodes (17): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+9 more)

### Community 38 - "dress.py"
Cohesion: 0.10
Nodes (18): load(), mhclo(), join(), resample(), ribbon(), belt(), body_only(), bone() (+10 more)

### Community 39 - "backdrop.py"
Cohesion: 0.13
Nodes (12): clara(), fn(), haze(), model(), noise(), pedras(), pico(), put() (+4 more)

### Community 41 - "thud"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 42 - "view/poses.gd"
Cohesion: 0.16
Nodes (20): add(), at(), dodge(), _at(), _blade(), hermite(), pose(), _quats() (+12 more)

### Community 43 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 44 - "subprocess"
Cohesion: 0.14
Nodes (14): place(), raios(), shade(), drops(), filt(), loop(), band(), estica() (+6 more)

### Community 45 - "make"
Cohesion: 0.14
Nodes (12): _process(), contact(), reflect(), build(), _ground(), part(), tall(), thin() (+4 more)

### Community 46 - "dress"
Cohesion: 0.17
Nodes (17): _along(), bones(), fit(), hang(), _init(), place(), _alive(), dress() (+9 more)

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
Nodes (32): spread(), disc(), noise(), nz(), over(), tex(), tint(), alto() (+24 more)

### Community 52 - "unit"
Cohesion: 0.13
Nodes (17): ao(), tube(), unit(), afina(), barba(), fio(), pele(), corre() (+9 more)

### Community 53 - "duel.gd"
Cohesion: 0.24
Nodes (15): _air(), _bleed(), _breathe(), _cut_snd(), _event(), _open(), _pry(), _shuffle() (+7 more)

### Community 54 - "plain"
Cohesion: 0.17
Nodes (7): plain(), scan(), skin(), spruce(), terrain(), turf(), agua_()

### Community 55 - "sys"
Cohesion: 0.05
Nodes (11): load(), load(), put(), tang(), tsuba(), view(), ground(), rgba() (+3 more)

### Community 56 - "has"
Cohesion: 0.23
Nodes (13): astc(), has(), img(), atlas(), now(), tint(), trim(), wet() (+5 more)

### Community 59 - "bot.gd"
Cohesion: 0.21
Nodes (12): _cam(), _ready(), _attack(), _choose_defense(), think(), distance(), grazes(), pack() (+4 more)

### Community 60 - "visual.gd"
Cohesion: 0.28
Nodes (12): _ready(), _wait(), _ready(), base(), beards(), fix(), hairs(), pessoas() (+4 more)

### Community 61 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 62 - "exporta.py"
Cohesion: 0.29
Nodes (4): fio(), grava(), lods(), passo()

### Community 63 - "audio.gd"
Cohesion: 0.23
Nodes (12): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+4 more)

### Community 64 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 65 - "reacao.gd"
Cohesion: 0.25
Nodes (10): apply(), hit(), _mola(), _side(), _free(), _life(), _init(), _need() (+2 more)

### Community 66 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 67 - "_init"
Cohesion: 0.36
Nodes (11): _read_input(), step(), balance(), bd(), duel(), fresh(), _init(), levels() (+3 more)

### Community 68 - "_fill"
Cohesion: 0.22
Nodes (13): _blade_off(), _blade_on(), _dress(), _dye(), _fill(), _num(), _pick(), _place_blade() (+5 more)

### Community 69 - "trapos.gd"
Cohesion: 0.29
Nodes (10): clear(), _draw(), _free(), _mat(), _move(), _new_mat(), _piece(), step() (+2 more)

### Community 70 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 71 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 72 - "_ready"
Cohesion: 0.20
Nodes (9): _ready(), animate(), hold_hit(), reset(), flinch(), phase(), deep(), _initialize() (+1 more)

### Community 73 - "real/fx.gd"
Cohesion: 0.23
Nodes (8): _blood(), _sparks(), burst(), chaff(), _one(), _ready(), spat(), step()

### Community 74 - "pecas.gd"
Cohesion: 0.32
Nodes (11): _arrays(), _band(), _faces(), _fit(), hair(), _load(), _open(), pessoa() (+3 more)

### Community 77 - "start"
Cohesion: 0.22
Nodes (9): breeze_at(), probe(), twins(), _ready(), _ready(), _cast(), recast(), start() (+1 more)

### Community 78 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 79 - "rosto.gd"
Cohesion: 0.27
Nodes (6): struck(), _blink(), _gaze(), hurt(), _mood(), step()

### Community 80 - "rostos.py"
Cohesion: 0.27
Nodes (5): lacos(), alvo(), bordas(), formas(), pisca()

### Community 81 - "_dress"
Cohesion: 0.22
Nodes (4): _ready(), wait(), _dress(), _with()

### Community 82 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 83 - "_blade"
Cohesion: 0.38
Nodes (6): _blade(), _grasp(), _hands(), maos(), _quats(), rearm()

### Community 84 - "test_modos.gd"
Cohesion: 0.57
Nodes (6): sword(), _check(), _fight(), _initialize(), _strike(), _wait()

### Community 85 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 86 - "logo.py"
Cohesion: 0.38
Nodes (4): png(), smooth(), spline(), stroke()

### Community 87 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 88 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 89 - "test_telas.gd"
Cohesion: 0.67
Nodes (5): _buttons(), _check(), _initialize(), _names(), _wait()

### Community 90 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 91 - "correntes.py"
Cohesion: 0.10
Nodes (18): 0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe, barba(), bigode(), cabelo(), cauda(), crua(), crua_de(), grava4() (+10 more)

### Community 93 - "dev_shot.gd"
Cohesion: 0.67
Nodes (3): _process(), _ready(), _shoot()

## Knowledge Gaps
- **20 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05949312714776632 - nodes in this community are weakly interconnected._
- **Why does `obj()` connect `obj` to `numpy`, `fundos_020.py`, `cloth.py`, `backdrop.py`, `caixas`, `plain`, `acacia`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.10420168067226891 - nodes in this community are weakly interconnected._
- **Why does `has()` connect `has` to `rig.gd`, `build`, `pano.gd`, `real/main.gd`, `real/arena.gd`, `thud`, `dress`, `atualiza.gd`, `audio.gd`, `_blade`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._