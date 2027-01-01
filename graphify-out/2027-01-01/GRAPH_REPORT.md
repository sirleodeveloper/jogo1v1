# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- 68 files · ~104,986 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 165 file(s) not represented in the graph (top: .gd 87, .gdshader 38, .tscn 25)
- WARNING: 165 of 233 files seen (71%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1525 nodes · 3776 edges · 70 communities (54 shown, 16 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 183 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2a64e6ba`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- rig.gd
- build
- Um Golpe
- pano.gd
- view/arena.gd
- real/arena.gd
- setup
- Um Golpe (nome provisório)
- make
- snap.sh
- t.sh
- export.sh
- release.sh
- real/main.gd
- CLAUDE.md
- fighter_rig.gd
- duel_sim.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- has
- tufts.py
- build
- build_scene.py
- real/arena.gd
- numpy
- duel_view.gd
- _ready
- exporta.py
- build
- sst
- clima.gd
- cloth.py
- golpes.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- touch.gd
- pessoas.py
- _init
- bot.gd
- boot.gd
- _grip_arm
- maos.py
- Scene
- sys
- sons_passos.py
- Glb
- unit
- corte.gd
- dev_app.gd
- ponte.gd
- hud.gd
- atualiza.gd
- cabeca.py
- espadas.py
- flow.gd
- placas.gd
- atos.gd
- test_touch.gd
- stress.gd
- _dress
- view/fx.gd
- tour.gd
- sakura
- dress.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `unit()` - 34 edges
3. `animate()` - 33 edges
4. `sst()` - 28 edges
5. `build()` - 27 edges
6. `has()` - 24 edges
7. `malha()` - 22 edges
8. `make()` - 21 edges
9. `_sword_part()` - 19 edges
10. `stats()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `menu()` --calls--> `entry()`  [EXTRACTED]
  game/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (70 total, 16 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "game/main.gd"
Cohesion: 0.07
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 2 - "rig.gd"
Cohesion: 0.13
Nodes (17): _corner(), _fingers(), _floor(), _foot_yaw(), _free(), _grasp(), _life(), maos() (+9 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "pano.gd"
Cohesion: 0.06
Nodes (42): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+34 more)

### Community 6 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 7 - "real/arena.gd"
Cohesion: 0.17
Nodes (29): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+21 more)

### Community 8 - "setup"
Cohesion: 0.23
Nodes (13): _along(), bones(), fit(), hang(), _init(), place(), _hands(), molde() (+5 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "make"
Cohesion: 0.14
Nodes (12): _process(), contact(), reflect(), build(), _ground(), part(), tall(), thin() (+4 more)

### Community 15 - "real/main.gd"
Cohesion: 0.05
Nodes (86): blow(), _ready(), _wait(), _ready(), apply(), _beat(), _box(), _clear() (+78 more)

### Community 17 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (65): load_all(), after(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+57 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.15
Nodes (29): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+21 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "has"
Cohesion: 0.22
Nodes (10): astc(), has(), img(), atlas(), now(), tint(), trim(), cloth() (+2 more)

### Community 26 - "tufts.py"
Cohesion: 0.08
Nodes (32): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+24 more)

### Community 27 - "build"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "real/arena.gd"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 30 - "numpy"
Cohesion: 0.09
Nodes (27): bar(), blobs(), strokes(), strip(), png(), smooth(), spline(), stroke() (+19 more)

### Community 31 - "duel_view.gd"
Cohesion: 0.18
Nodes (22): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+14 more)

### Community 32 - "_ready"
Cohesion: 0.18
Nodes (10): _ready(), animate(), hold_hit(), reset(), phase(), _initialize(), seg(), deep() (+2 more)

### Community 33 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 34 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "clima.gd"
Cohesion: 0.20
Nodes (12): _hour(), _process(), _sun_open(), _weather(), aim(), born(), draw(), go() (+4 more)

### Community 37 - "cloth.py"
Cohesion: 0.11
Nodes (18): closest_weights(), compact(), decimate(), lap(), norms(), read(), rim_smooth(), simulate() (+10 more)

### Community 38 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 42 - "pessoas.py"
Cohesion: 0.11
Nodes (16): sst(), cheio(), curva(), escultura(), estiliza(), globo(), lacos(), malha() (+8 more)

### Community 43 - "_init"
Cohesion: 0.27
Nodes (13): pack(), _read_input(), step(), balance(), bd(), duel(), fresh(), _init() (+5 more)

### Community 44 - "bot.gd"
Cohesion: 0.39
Nodes (6): _attack(), _choose_defense(), think(), distance(), threat(), _train_bot()

### Community 45 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 46 - "_grip_arm"
Cohesion: 0.39
Nodes (8): _arm(), _clear(), _grip_arm(), _hold(), _inside(), _pole(), _strain(), _swivel()

### Community 47 - "maos.py"
Cohesion: 0.08
Nodes (19): Mãos e punhos (0.15.1), ao(), tube(), unit(), aberta(), meu(), cabo(), Mao (+11 more)

### Community 49 - "sys"
Cohesion: 0.06
Nodes (12): exr(), load(), place(), raios(), shade(), acc(), encolhe(), grossa() (+4 more)

### Community 50 - "sons_passos.py"
Cohesion: 0.06
Nodes (37): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+29 more)

### Community 52 - "unit"
Cohesion: 0.11
Nodes (17): afina(), barba(), fio(), pele(), Cabeca, corre(), fecha(), junta() (+9 more)

### Community 53 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 54 - "dev_app.gd"
Cohesion: 0.35
Nodes (9): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+1 more)

### Community 55 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 56 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

### Community 57 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 59 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 60 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 61 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 62 - "atos.gd"
Cohesion: 0.60
Nodes (4): add(), at(), dodge(), _dodging()

### Community 63 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 66 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 68 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 73 - "dress.py"
Cohesion: 0.08
Nodes (18): load(), mhclo(), join(), resample(), ribbon(), belt(), body_only(), bone() (+10 more)

## Knowledge Gaps
- **16 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `sons_passos.py`?**
  _High betweenness centrality (0.019) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07394957983193277 - nodes in this community are weakly interconnected._
- **Why does `Imagem realista: o que cada técnica pedida virou` connect `tufts.py` to `maos.py`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.13438735177865613 - nodes in this community are weakly interconnected._
- **Why does `obj()` connect `backdrop.py` to `numpy`, `cloth.py`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._