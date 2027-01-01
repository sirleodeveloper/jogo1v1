# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- 67 files · ~106,670 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 165 file(s) not represented in the graph (top: .gd 87, .gdshader 38, .tscn 25)
- WARNING: 165 of 232 files seen (71%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1584 nodes · 3949 edges · 75 communities (59 shown, 16 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 176 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `48742f10`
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
- real/main.gd
- real/arena.gd
- Um Golpe (nome provisório)
- real/arena.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- view/arena.gd
- CLAUDE.md
- duel_view.gd
- visual.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- sons_luta.py
- tufts.py
- pessoas.py
- build_scene.py
- fino.gd
- cv2
- clima.gd
- pano.gd
- sys
- duel_sim.gd
- sst
- lugares.gd
- build
- numpy
- backdrop.py
- Jogo realista (ramo `realista`)
- duel.gd
- cloth.py
- dress.py
- boot.gd
- pil
- dress
- maos.py
- Scene
- setup
- lugar.py
- Glb
- unit
- exporta.py
- _init
- bot.gd
- subprocess
- ponte.gd
- cabeca.py
- touch.gd
- atualiza.gd
- glob
- flow.gd
- leaves.gd
- test_touch.gd
- _paint_cuts
- _ready
- test_telas.gd
- Cabeca
- golpes.gd
- sakura
- _grip_arm
- placas.gd
- atos.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 36 edges
3. `unit()` - 34 edges
4. `has()` - 29 edges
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
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_ready()` --calls--> `load_all()`  [EXTRACTED]
  real/dev_bench.gd → game/save.gd

## Import Cycles
- None detected.

## Communities (75 total, 16 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "arsenal.gd"
Cohesion: 0.13
Nodes (19): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+11 more)

### Community 2 - "game/main.gd"
Cohesion: 0.07
Nodes (76): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+68 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.08
Nodes (53): after(), empty(), freed(), add_wound(), _after_hit(), animate(), _arm(), _blocking() (+45 more)

### Community 6 - "rig.gd"
Cohesion: 0.12
Nodes (20): height(), _cloth(), _corner(), _fingers(), _floor(), _foot_yaw(), _free(), _grasp() (+12 more)

### Community 7 - "real/main.gd"
Cohesion: 0.11
Nodes (24): blow(), _loop(), play(), set_ambience(), set_music(), apply(), _beat(), _box() (+16 more)

### Community 8 - "real/arena.gd"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "real/arena.gd"
Cohesion: 0.19
Nodes (28): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+20 more)

### Community 15 - "view/arena.gd"
Cohesion: 0.11
Nodes (16): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+8 more)

### Community 17 - "duel_view.gd"
Cohesion: 0.14
Nodes (26): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+18 more)

### Community 18 - "visual.gd"
Cohesion: 0.24
Nodes (17): _cam(), _ready(), _ready(), _wait(), _ready(), fight(), base(), beards() (+9 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "sons_luta.py"
Cohesion: 0.23
Nodes (10): band(), j(), layer(), level(), many(), mix(), old(), pick() (+2 more)

### Community 26 - "tufts.py"
Cohesion: 0.08
Nodes (33): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+25 more)

### Community 27 - "pessoas.py"
Cohesion: 0.11
Nodes (16): sst(), cheio(), curva(), escultura(), estiliza(), globo(), lacos(), malha() (+8 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "fino.gd"
Cohesion: 0.15
Nodes (35): back(), _blade_off(), _blade_on(), _config(), _dress(), _dye(), _fill(), _head() (+27 more)

### Community 30 - "cv2"
Cohesion: 0.11
Nodes (12): png(), smooth(), spline(), stroke(), view(), faz(), fecha(), ground() (+4 more)

### Community 31 - "clima.gd"
Cohesion: 0.18
Nodes (13): _hour(), _look_up(), _process(), _sun_open(), aim(), born(), draw(), go() (+5 more)

### Community 32 - "pano.gd"
Cohesion: 0.12
Nodes (24): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+16 more)

### Community 33 - "sys"
Cohesion: 0.08
Nodes (11): load(), load(), put(), tang(), tsuba(), acc(), encolhe(), grossa() (+3 more)

### Community 34 - "duel_sim.gd"
Cohesion: 0.15
Nodes (27): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+19 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "lugares.gd"
Cohesion: 0.24
Nodes (10): astc(), img(), tex(), atlas(), now(), tint(), trim(), wet() (+2 more)

### Community 37 - "build"
Cohesion: 0.07
Nodes (35): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+27 more)

### Community 38 - "numpy"
Cohesion: 0.17
Nodes (16): bar(), blobs(), strokes(), strip(), decimate(), agua(), baque(), bolhas() (+8 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (32): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+24 more)

### Community 41 - "duel.gd"
Cohesion: 0.06
Nodes (54): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+46 more)

### Community 42 - "cloth.py"
Cohesion: 0.11
Nodes (17): ao(), closest_weights(), compact(), lap(), read(), rim_smooth(), simulate(), smooth() (+9 more)

### Community 43 - "dress.py"
Cohesion: 0.11
Nodes (17): mhclo(), join(), resample(), ribbon(), belt(), body_only(), bone(), bow() (+9 more)

### Community 44 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 45 - "pil"
Cohesion: 0.11
Nodes (3): exr(), load(), lay()

### Community 46 - "dress"
Cohesion: 0.24
Nodes (15): cloth(), _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa() (+7 more)

### Community 47 - "maos.py"
Cohesion: 0.08
Nodes (16): Mãos e punhos (0.15.1), aberta(), meu(), cabo(), Mao, molda(), norms_dedo(), pega() (+8 more)

### Community 49 - "setup"
Cohesion: 0.29
Nodes (10): _along(), bones(), fit(), hang(), _init(), molde(), setup(), _springs() (+2 more)

### Community 50 - "lugar.py"
Cohesion: 0.08
Nodes (31): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+23 more)

### Community 52 - "unit"
Cohesion: 0.14
Nodes (17): tube(), unit(), afina(), barba(), fio(), pele(), corre(), junta() (+9 more)

### Community 53 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 54 - "_init"
Cohesion: 0.30
Nodes (13): pack(), _read_input(), step(), balance(), bd(), duel(), fresh(), _init() (+5 more)

### Community 55 - "bot.gd"
Cohesion: 0.26
Nodes (8): _attack(), _choose_defense(), think(), distance(), grazes(), reach_of(), threat(), _train_bot()

### Community 56 - "subprocess"
Cohesion: 0.23
Nodes (8): place(), raios(), shade(), drops(), filt(), loop(), range_(), save()

### Community 57 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 59 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 60 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 62 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 63 - "leaves.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 64 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 65 - "_paint_cuts"
Cohesion: 0.22
Nodes (11): place(), add_wound(), bone_xf(), cloth_points(), cut_at(), _paint_cuts(), scratch(), _seat_cut() (+3 more)

### Community 66 - "_ready"
Cohesion: 0.22
Nodes (8): _ready(), animate(), hold_hit(), reset(), phase(), deep(), _initialize(), _initialize()

### Community 67 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 68 - "Cabeca"
Cohesion: 0.22
Nodes (4): norms(), bodypart(), Cabeca, fecha()

### Community 69 - "golpes.gd"
Cohesion: 0.36
Nodes (10): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+2 more)

### Community 71 - "_grip_arm"
Cohesion: 0.39
Nodes (8): _arm(), _clear(), _grip_arm(), _hold(), _inside(), _pole(), _strain(), _swivel()

### Community 72 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 73 - "atos.gd"
Cohesion: 0.60
Nodes (4): add(), at(), dodge(), _dodging()

## Knowledge Gaps
- **16 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `arsenal.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.13306451612903225 - nodes in this community are weakly interconnected._
- **Why does `unit()` connect `unit` to `pessoas.py`, `sst`, `numpy`, `cloth.py`, `dress.py`, `maos.py`, `Glb`, `exporta.py`, `Cabeca`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06870428422152561 - nodes in this community are weakly interconnected._
- **Why does `Imagem realista: o que cada técnica pedida virou` connect `tufts.py` to `maos.py`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._