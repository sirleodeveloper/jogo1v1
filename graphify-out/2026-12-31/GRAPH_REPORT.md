# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 66 files · ~100,683 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 157 file(s) not represented in the graph (top: .gd 81, .gdshader 38, .tscn 24)
- WARNING: 157 of 223 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1445 nodes · 3593 edges · 70 communities (55 shown, 15 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 180 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `740a3eb9`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- fighter_rig.gd
- build
- Um Golpe
- view/arena.gd
- rig.gd
- arsenal.gd
- duel_sim.gd
- Um Golpe (nome provisório)
- numpy
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- dress.py
- real/arena.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- real/main.gd
- tufts.py
- build
- build_scene.py
- _init
- duel_view.gd
- visual.gd
- Scene
- exporta.py
- pano.gd
- sst
- fino.gd
- cloth.py
- json
- backdrop.py
- Jogo realista (ramo `realista`)
- clima.gd
- pessoas.py
- bot.gd
- real/fx.gd
- sons_passos.py
- boot.gd
- duel.gd
- corte.gd
- pecas.gd
- lugar.py
- Glb
- unit
- ponte.gd
- touch.gd
- view/poses.gd
- atualiza.gd
- lugares.gd
- cabeca.py
- flow.gd
- dev_app.gd
- test_touch.gd
- dev_bench.gd
- test_telas.gd
- sakura
- espadas.py
- golpes.gd
- placas.gd
- tour.gd
- traje_japao.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `sst()` - 28 edges
4. `unit()` - 28 edges
5. `build()` - 27 edges
6. `has()` - 23 edges
7. `malha()` - 22 edges
8. `make()` - 21 edges
9. `_sword_part()` - 19 edges
10. `_init()` - 18 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `menu()` --calls--> `entry()`  [EXTRACTED]
  game/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (70 total, 15 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.07
Nodes (73): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+65 more)

### Community 2 - "fighter_rig.gd"
Cohesion: 0.10
Nodes (30): add_wound(), _arm(), _child(), _clear(), clear_wounds(), _cloth(), ease_io(), _euler() (+22 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "view/arena.gd"
Cohesion: 0.11
Nodes (16): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+8 more)

### Community 6 - "rig.gd"
Cohesion: 0.10
Nodes (20): _along(), bones(), fit(), hang(), _init(), place(), _floor(), _foot_yaw() (+12 more)

### Community 7 - "arsenal.gd"
Cohesion: 0.13
Nodes (21): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+13 more)

### Community 8 - "duel_sim.gd"
Cohesion: 0.14
Nodes (30): _ready(), animate(), _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block() (+22 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "numpy"
Cohesion: 0.08
Nodes (16): bar(), blobs(), strokes(), exr(), strip(), place(), raios(), shade() (+8 more)

### Community 15 - "build"
Cohesion: 0.17
Nodes (29): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+21 more)

### Community 17 - "dress.py"
Cohesion: 0.08
Nodes (15): load(), mhclo(), join(), resample(), ribbon(), belt(), body_only(), bone() (+7 more)

### Community 18 - "real/arena.gd"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "real/main.gd"
Cohesion: 0.10
Nodes (25): blow(), _loop(), play(), set_ambience(), set_music(), apply(), _beat(), _box() (+17 more)

### Community 26 - "tufts.py"
Cohesion: 0.09
Nodes (29): Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo (+21 more)

### Community 27 - "build"
Cohesion: 0.07
Nodes (35): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+27 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "_init"
Cohesion: 0.41
Nodes (11): _read_input(), step(), balance(), bd(), duel(), fresh(), _init(), levels() (+3 more)

### Community 30 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 31 - "visual.gd"
Cohesion: 0.26
Nodes (16): _ready(), _wait(), _ready(), fight(), dress(), base(), beards(), build() (+8 more)

### Community 33 - "exporta.py"
Cohesion: 0.20
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 34 - "pano.gd"
Cohesion: 0.17
Nodes (16): _ready(), can(), _falls(), feed(), _free_all(), _go(), mark(), _mat() (+8 more)

### Community 35 - "sst"
Cohesion: 0.08
Nodes (25): caster(), charts(), hit(), norms(), ringpath(), add(), bodypart(), borda() (+17 more)

### Community 36 - "fino.gd"
Cohesion: 0.16
Nodes (34): _blade_off(), _blade_on(), _config(), _dress(), _dye(), _fill(), _head(), _home() (+26 more)

### Community 37 - "cloth.py"
Cohesion: 0.10
Nodes (21): closest_weights(), compact(), decimate(), lap(), read(), rim_smooth(), simulate(), smooth() (+13 more)

### Community 38 - "json"
Cohesion: 0.08
Nodes (7): load(), acc(), encolhe(), grossa(), acc(), at_(), back()

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "clima.gd"
Cohesion: 0.20
Nodes (12): _hour(), _process(), _sun_open(), _weather(), aim(), born(), draw(), go() (+4 more)

### Community 42 - "pessoas.py"
Cohesion: 0.09
Nodes (18): cheio(), curva(), globo(), lacos(), malha(), mapa(), olho_pintado(), olhos() (+10 more)

### Community 43 - "bot.gd"
Cohesion: 0.24
Nodes (7): _attack(), _choose_defense(), think(), distance(), reach_of(), threat(), _train_bot()

### Community 44 - "real/fx.gd"
Cohesion: 0.36
Nodes (5): chaff(), _one(), _ready(), spat(), step()

### Community 45 - "sons_passos.py"
Cohesion: 0.09
Nodes (34): nz(), add(), bub(), filt(), grains(), hiss(), novos(), save() (+26 more)

### Community 46 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 47 - "duel.gd"
Cohesion: 0.16
Nodes (16): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _blood(), _cast() (+8 more)

### Community 48 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 49 - "pecas.gd"
Cohesion: 0.32
Nodes (11): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+3 more)

### Community 50 - "lugar.py"
Cohesion: 0.10
Nodes (18): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+10 more)

### Community 52 - "unit"
Cohesion: 0.12
Nodes (19): ao(), tube(), unit(), shade(), afina(), barba(), fio(), pele() (+11 more)

### Community 53 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 54 - "touch.gd"
Cohesion: 0.27
Nodes (9): pack(), _draw(), _input(), layout(), read(), _ready(), stick(), _sword() (+1 more)

### Community 55 - "view/poses.gd"
Cohesion: 0.24
Nodes (11): _carry(), ease_out(), _stance(), _swing(), _arc(), blade_q(), death(), mix() (+3 more)

### Community 56 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 57 - "lugares.gd"
Cohesion: 0.22
Nodes (10): astc(), has(), img(), atlas(), now(), tint(), trim(), cloth() (+2 more)

### Community 59 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 60 - "dev_app.gd"
Cohesion: 0.35
Nodes (9): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+1 more)

### Community 61 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 62 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 63 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 65 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 66 - "golpes.gd"
Cohesion: 0.42
Nodes (9): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+1 more)

### Community 67 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 68 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.035) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07372346528973035 - nodes in this community are weakly interconnected._
- **Why does `sst()` connect `cloth.py` to `numpy`, `dress.py`, `exporta.py`, `sst`, `json`, `backdrop.py`, `pessoas.py`, `unit`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `sst()` (e.g. with `blusa()` and `bota()`) actually correct?**
  _`sst()` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.1021021021021021 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._