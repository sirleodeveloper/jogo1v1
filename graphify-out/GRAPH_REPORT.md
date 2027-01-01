# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1588 nodes · 3917 edges · 66 communities (52 shown, 14 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 183 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2a64e6ba`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- fighter_rig.gd
- build
- Um Golpe
- duel.gd
- build
- rig.gd
- real/main.gd
- Um Golpe (nome provisório)
- build
- snap.sh
- t.sh
- export.sh
- release.sh
- telas.gd
- CLAUDE.md
- duel_sim.gd
- duel_view.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- arsenal.gd
- tufts.py
- Imagem realista: o que cada técnica pedida virou
- build_scene.py
- visual.gd
- numpy
- gaiola.py
- view/arena.gd
- exporta.py
- real/arena.gd
- sst
- corte.gd
- thud
- clima.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- _ready
- cloth.py
- boot.gd
- pecas.gd
- setup
- bot.gd
- maos.py
- Scene
- sys
- sons_passos.py
- Glb
- unit
- _init
- real/fx.gd
- ponte.gd
- touch.gd
- atualiza.gd
- cabeca.py
- espadas.py
- flow.gd
- test_touch.gd
- test_telas.gd
- traje_japao.py
- sakura
- dress.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 36 edges
3. `unit()` - 34 edges
4. `sst()` - 28 edges
5. `build()` - 28 edges
6. `has()` - 26 edges
7. `malha()` - 22 edges
8. `make()` - 22 edges
9. `_sword_part()` - 19 edges
10. `stats()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py

## Import Cycles
- None detected.

## Communities (66 total, 14 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.07
Nodes (76): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+68 more)

### Community 2 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (67): add(), after(), at(), dodge(), empty(), freed(), _at(), _blade() (+59 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "duel.gd"
Cohesion: 0.05
Nodes (57): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+49 more)

### Community 6 - "build"
Cohesion: 0.05
Nodes (44): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+36 more)

### Community 7 - "rig.gd"
Cohesion: 0.06
Nodes (54): height(), _relief(), _frame(), _pose(), run(), _step(), body(), _bump() (+46 more)

### Community 8 - "real/main.gd"
Cohesion: 0.09
Nodes (25): blow(), _loop(), play(), set_ambience(), set_music(), apply(), _beat(), _box() (+17 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "build"
Cohesion: 0.11
Nodes (27): _air(), _beds(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+19 more)

### Community 15 - "telas.gd"
Cohesion: 0.15
Nodes (35): back(), _blade_off(), _blade_on(), _config(), _dress(), _dye(), _fill(), _head() (+27 more)

### Community 17 - "duel_sim.gd"
Cohesion: 0.16
Nodes (27): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+19 more)

### Community 18 - "duel_view.gd"
Cohesion: 0.14
Nodes (26): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+18 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "arsenal.gd"
Cohesion: 0.15
Nodes (17): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), setup(), _start_round() (+9 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.09
Nodes (20): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+12 more)

### Community 28 - "build_scene.py"
Cohesion: 0.13
Nodes (14): bleed(), disc(), fbm(), fog(), kuwahara(), paint(), puffs(), ray() (+6 more)

### Community 29 - "visual.gd"
Cohesion: 0.22
Nodes (17): _cam(), _ready(), _ready(), _wait(), _ready(), dress(), base(), beards() (+9 more)

### Community 30 - "numpy"
Cohesion: 0.07
Nodes (36): bar(), blobs(), strokes(), strip(), decimate(), place(), raios(), shade() (+28 more)

### Community 31 - "gaiola.py"
Cohesion: 0.13
Nodes (6): acc(), encolhe(), grossa(), acc(), at_(), back()

### Community 32 - "view/arena.gd"
Cohesion: 0.14
Nodes (10): _process(), pack(), _ready(), _ready(), contact(), light(), _lin(), _pale() (+2 more)

### Community 33 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 34 - "real/arena.gd"
Cohesion: 0.17
Nodes (12): _back(), _bridge(), _cells(), _look_up(), _process(), _quad(), _sky(), _sun_open() (+4 more)

### Community 35 - "sst"
Cohesion: 0.10
Nodes (21): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+13 more)

### Community 36 - "corte.gd"
Cohesion: 0.15
Nodes (15): brush_(), _drops(), _legs(), _mow(), clear(), cut(), grown(), _init() (+7 more)

### Community 37 - "thud"
Cohesion: 0.19
Nodes (16): contact(), _drag(), ripple(), _snowy(), _splash(), step(), thud(), _wade() (+8 more)

### Community 38 - "clima.gd"
Cohesion: 0.20
Nodes (10): _hour(), aim(), born(), draw(), go(), put(), skip(), state() (+2 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "_ready"
Cohesion: 0.18
Nodes (10): _ready(), animate(), hold_hit(), reset(), phase(), _initialize(), seg(), deep() (+2 more)

### Community 42 - "cloth.py"
Cohesion: 0.07
Nodes (32): ao(), closest_weights(), compact(), lap(), read(), rim_smooth(), simulate(), smooth() (+24 more)

### Community 43 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 44 - "pecas.gd"
Cohesion: 0.28
Nodes (11): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+3 more)

### Community 45 - "setup"
Cohesion: 0.27
Nodes (11): _along(), bones(), fit(), hang(), _init(), place(), molde(), setup() (+3 more)

### Community 46 - "bot.gd"
Cohesion: 0.27
Nodes (7): _attack(), _choose_defense(), think(), distance(), threat(), run(), _train_bot()

### Community 47 - "maos.py"
Cohesion: 0.12
Nodes (8): aberta(), meu(), cabo(), Mao, molda(), sdf(), f(), uma()

### Community 48 - "Scene"
Cohesion: 0.13
Nodes (5): G(), lin(), mat(), Scene, tex()

### Community 49 - "sys"
Cohesion: 0.06
Nodes (9): exr(), load(), noise(), nz(), over(), tint(), lay(), cores() (+1 more)

### Community 50 - "sons_passos.py"
Cohesion: 0.09
Nodes (30): spread(), disc(), at(), campina(), capim(), leaves(), noise(), nz() (+22 more)

### Community 52 - "unit"
Cohesion: 0.10
Nodes (21): norms(), tube(), unit(), norms_dedo(), afina(), barba(), fio(), pele() (+13 more)

### Community 53 - "_init"
Cohesion: 0.41
Nodes (11): _read_input(), step(), balance(), bd(), duel(), fresh(), _init(), levels() (+3 more)

### Community 54 - "real/fx.gd"
Cohesion: 0.27
Nodes (5): chaff(), _one(), _ready(), spat(), step()

### Community 55 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 56 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 57 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 59 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 60 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 61 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 62 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 73 - "dress.py"
Cohesion: 0.07
Nodes (19): load(), mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only() (+11 more)

## Knowledge Gaps
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `sons_passos.py`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06870428422152561 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `build` to `duel.gd`, `real/arena.gd`, `corte.gd`, `clima.gd`, `_ready`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.061052631578947365 - nodes in this community are weakly interconnected._
- **Why does `unit()` connect `unit` to `Imagem realista: o que cada técnica pedida virou`, `numpy`, `exporta.py`, `sst`, `cloth.py`, `maos.py`, `Glb`, `dress.py`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._