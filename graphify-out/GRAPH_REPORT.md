# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1461 nodes · 3610 edges · 71 communities (56 shown, 15 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 180 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `740a3eb9`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- build
- build
- Um Golpe
- animate
- fighter_rig.gd
- real/main.gd
- view/arena.gd
- Um Golpe (nome provisório)
- numpy
- snap.sh
- t.sh
- export.sh
- release.sh
- visual.gd
- CLAUDE.md
- dress.py
- duel_sim.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- real/arena.gd
- tufts.py
- build
- build_scene.py
- rig.gd
- fino.gd
- duel_view.gd
- Scene
- exporta.py
- duel.gd
- sst
- pano.gd
- cloth.py
- espadas.py
- backdrop.py
- Jogo realista (ramo `realista`)
- telas.gd
- pessoas.py
- clima.gd
- bot.gd
- sons_passos.py
- boot.gd
- quality.gd
- pecas.gd
- view/poses.gd
- lugar.py
- Glb
- unit
- corte.gd
- _init
- dev_app.gd
- golpes.gd
- ponte.gd
- cabeca.py
- _back
- atualiza.gd
- real/fx.gd
- flow.gd
- test_touch.gd
- sakura
- dev_bench.gd
- placas.gd
- view/fx.gd
- test_telas.gd
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `sst()` - 28 edges
4. `unit()` - 28 edges
5. `build()` - 28 edges
6. `has()` - 23 edges
7. `malha()` - 22 edges
8. `make()` - 21 edges
9. `_sword_part()` - 19 edges
10. `obj()` - 18 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `disc()` --indirect_call--> `T()`  [INFERRED]
  tools/real/field.py → tools/real/sons_chao.py

## Import Cycles
- None detected.

## Communities (71 total, 15 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "game/main.gd"
Cohesion: 0.06
Nodes (79): heap(), mark(), _notification(), _process(), report(), start(), _system(), _back() (+71 more)

### Community 2 - "build"
Cohesion: 0.07
Nodes (35): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+27 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "animate"
Cohesion: 0.14
Nodes (21): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+13 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (29): add_wound(), _arm(), _child(), _clear(), clear_wounds(), _cloth(), ease_io(), _euler() (+21 more)

### Community 7 - "real/main.gd"
Cohesion: 0.12
Nodes (26): blow(), _loop(), play(), refresh(), set_ambience(), set_music(), apply(), _beat() (+18 more)

### Community 8 - "view/arena.gd"
Cohesion: 0.09
Nodes (16): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+8 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "numpy"
Cohesion: 0.07
Nodes (18): bar(), blobs(), strokes(), exr(), load(), strip(), place(), raios() (+10 more)

### Community 15 - "visual.gd"
Cohesion: 0.15
Nodes (26): _along(), bones(), fit(), hang(), _init(), place(), _ready(), _wait() (+18 more)

### Community 17 - "dress.py"
Cohesion: 0.07
Nodes (18): load(), mhclo(), join(), resample(), ribbon(), belt(), body_only(), bone() (+10 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.16
Nodes (29): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+21 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "real/arena.gd"
Cohesion: 0.14
Nodes (24): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _sky(), _snowy() (+16 more)

### Community 26 - "tufts.py"
Cohesion: 0.09
Nodes (29): Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo (+21 more)

### Community 27 - "build"
Cohesion: 0.15
Nodes (19): _air(), _beds(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+11 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "rig.gd"
Cohesion: 0.11
Nodes (15): height(), _relief(), _ready(), cloth(), animate(), _colors(), _floor(), _foot_yaw() (+7 more)

### Community 30 - "fino.gd"
Cohesion: 0.26
Nodes (20): back(), _config(), _head(), _home(), _look(), open(), _soon(), _tap() (+12 more)

### Community 31 - "duel_view.gd"
Cohesion: 0.20
Nodes (20): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+12 more)

### Community 33 - "exporta.py"
Cohesion: 0.20
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 34 - "duel.gd"
Cohesion: 0.16
Nodes (16): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _blood(), _cast() (+8 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "pano.gd"
Cohesion: 0.17
Nodes (16): _ready(), can(), _falls(), feed(), _free_all(), _go(), mark(), _mat() (+8 more)

### Community 37 - "cloth.py"
Cohesion: 0.08
Nodes (22): ao(), closest_weights(), compact(), decimate(), lap(), norms(), read(), rim_smooth() (+14 more)

### Community 38 - "espadas.py"
Cohesion: 0.10
Nodes (7): load(), put(), tang(), tsuba(), acc(), encolhe(), grossa()

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (32): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+24 more)

### Community 41 - "telas.gd"
Cohesion: 0.24
Nodes (15): _blade_off(), _blade_on(), _dress(), _dye(), _fill(), _num(), _pick(), _place_blade() (+7 more)

### Community 42 - "pessoas.py"
Cohesion: 0.08
Nodes (20): cheio(), curva(), globo(), lacos(), malha(), mapa(), olho_pintado(), olhos() (+12 more)

### Community 43 - "clima.gd"
Cohesion: 0.22
Nodes (13): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+5 more)

### Community 44 - "bot.gd"
Cohesion: 0.23
Nodes (8): _attack(), _choose_defense(), think(), distance(), reach_of(), threat(), _tick(), _train_bot()

### Community 45 - "sons_passos.py"
Cohesion: 0.11
Nodes (29): nz(), add(), bub(), filt(), grains(), hiss(), novos(), save() (+21 more)

### Community 46 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 47 - "quality.gd"
Cohesion: 0.23
Nodes (6): astc(), img(), atlas(), now(), tint(), trim()

### Community 48 - "pecas.gd"
Cohesion: 0.28
Nodes (11): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+3 more)

### Community 49 - "view/poses.gd"
Cohesion: 0.22
Nodes (12): _carry(), ease_out(), _stance(), _swing(), _arc(), blade_q(), death(), dir_mix() (+4 more)

### Community 50 - "lugar.py"
Cohesion: 0.10
Nodes (18): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+10 more)

### Community 52 - "unit"
Cohesion: 0.12
Nodes (20): sst(), tube(), unit(), afina(), barba(), fio(), pele(), corre() (+12 more)

### Community 53 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 54 - "_init"
Cohesion: 0.36
Nodes (11): pack(), balance(), bd(), duel(), fresh(), _init(), levels(), ok() (+3 more)

### Community 55 - "dev_app.gd"
Cohesion: 0.35
Nodes (9): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+1 more)

### Community 56 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 57 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 59 - "_back"
Cohesion: 0.28
Nodes (6): _back(), _bridge(), _cells(), _quad(), _water(), tex()

### Community 60 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 61 - "real/fx.gd"
Cohesion: 0.31
Nodes (5): chaff(), _one(), _ready(), spat(), step()

### Community 62 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 63 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 65 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 66 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 67 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 68 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 70 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06402293358815098 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `build` to `real/arena.gd`, `rig.gd`, `duel.gd`, `clima.gd`, `quality.gd`, `corte.gd`, `_back`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `sst()` (e.g. with `blusa()` and `bota()`) actually correct?**
  _`sst()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.06821480406386067 - nodes in this community are weakly interconnected._
- **Why does `colina()` connect `math` to `numpy`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._