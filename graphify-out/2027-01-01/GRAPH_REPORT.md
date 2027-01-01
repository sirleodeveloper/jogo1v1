# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- 73 files · ~123,647 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 169 file(s) not represented in the graph (top: .gd 91, .gdshader 38, .tscn 25)
- WARNING: 169 of 242 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1664 nodes · 4126 edges · 77 communities (60 shown, 17 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 202 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `d6d9980e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- duel.gd
- build
- Um Golpe
- view/arena.gd
- fighter_rig.gd
- duel_view.gd
- duel_sim.gd
- Um Golpe (nome provisório)
- fundos_020.py
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- build
- real/main.gd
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
- thud
- rig.gd
- espadas.py
- real/arena.gd
- sst
- fino.gd
- Imagem realista: o que cada técnica pedida virou
- presa.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- pano.gd
- dress.py
- visual.gd
- has
- build
- dress
- cloth.py
- Scene
- caixas
- lugar.py
- Glb
- unit
- numpy
- plain
- boot.gd
- corte.gd
- setup
- cabeca.py
- grass.gd
- _paint_cuts
- view/fx.gd
- ponte.gd
- arms_real.gd
- touch.gd
- real/arena.gd
- atualiza.gd
- height
- _corner
- flow.gd
- sakura
- _dress
- test_touch.gd
- placas.gd
- test_telas.gd
- acacia

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 36 edges
3. `unit()` - 34 edges
4. `has()` - 31 edges
5. `sst()` - 29 edges
6. `build()` - 27 edges
7. `obj()` - 26 edges
8. `make()` - 22 edges
9. `malha()` - 22 edges
10. `_sword_part()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `Som do corpo e do lugar (0.19)` --references--> `cena()`  [INFERRED]
  design/render.md → tools/slim.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `capim()` --calls--> `alto()`  [INFERRED]
  tools/real/lugar.py → tools/real/fundos_020.py

## Import Cycles
- None detected.

## Communities (77 total, 17 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.06
Nodes (86): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+78 more)

### Community 2 - "duel.gd"
Cohesion: 0.07
Nodes (48): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+40 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "view/arena.gd"
Cohesion: 0.14
Nodes (14): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+6 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (65): after(), at(), dodge(), empty(), freed(), _at(), _blade(), hermite() (+57 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.16
Nodes (26): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+18 more)

### Community 8 - "duel_sim.gd"
Cohesion: 0.06
Nodes (70): load_all(), _cam(), _ready(), default_look(), default_sword(), fix(), migrate_look(), stats() (+62 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.14
Nodes (10): alto(), coluna(), corda(), fn(), junta(), milho(), pano(), pau() (+2 more)

### Community 15 - "build"
Cohesion: 0.21
Nodes (24): _air(), _back(), _beds(), _blades(), _bridge(), build(), _dust_(), _field() (+16 more)

### Community 17 - "build"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 18 - "real/main.gd"
Cohesion: 0.12
Nodes (23): has(), room(), sound(), apply(), _beat(), _box(), _clear(), _cut() (+15 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "subprocess"
Cohesion: 0.06
Nodes (52): nz(), band(), j(), layer(), level(), load(), mix(), pick() (+44 more)

### Community 26 - "tufts.py"
Cohesion: 0.12
Nodes (21): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+13 more)

### Community 27 - "numpy"
Cohesion: 0.08
Nodes (20): cheio(), curva(), globo(), lacos(), malha(), mapa(), olho_pintado(), olhos() (+12 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "obj"
Cohesion: 0.13
Nodes (10): bamboo(), palmeira(), pillar(), poste(), trunk(), obj(), queimado(), galho() (+2 more)

### Community 30 - "sys"
Cohesion: 0.05
Nodes (7): exr(), load(), place(), raios(), shade(), view(), lay()

### Community 31 - "thud"
Cohesion: 0.16
Nodes (18): brush_(), _drops(), _legs(), ripple(), _snowy(), _splash(), step(), thud() (+10 more)

### Community 32 - "rig.gd"
Cohesion: 0.14
Nodes (16): add(), _arm(), _clear(), _fingers(), _free(), _grip_arm(), _hold(), _inside() (+8 more)

### Community 33 - "espadas.py"
Cohesion: 0.08
Nodes (11): load(), put(), tang(), tsuba(), acc(), encolhe(), grossa(), acc() (+3 more)

### Community 34 - "real/arena.gd"
Cohesion: 0.23
Nodes (9): _hour(), aim(), born(), draw(), go(), put(), skip(), state() (+1 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "fino.gd"
Cohesion: 0.16
Nodes (32): back(), _blade_off(), _blade_on(), _config(), _dress(), _dye(), _head(), _home() (+24 more)

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.11
Nodes (17): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+9 more)

### Community 38 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 39 - "backdrop.py"
Cohesion: 0.14
Nodes (12): clara(), fn(), haze(), model(), noise(), pedras(), pico(), put() (+4 more)

### Community 41 - "pano.gd"
Cohesion: 0.11
Nodes (25): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+17 more)

### Community 42 - "dress.py"
Cohesion: 0.10
Nodes (18): mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only(), bone() (+10 more)

### Community 43 - "visual.gd"
Cohesion: 0.23
Nodes (18): _ready(), _wait(), _ready(), dress(), _fill(), scene(), _want(), base() (+10 more)

### Community 44 - "has"
Cohesion: 0.24
Nodes (11): astc(), img(), atlas(), now(), tint(), trim(), wet(), cloth() (+3 more)

### Community 45 - "build"
Cohesion: 0.33
Nodes (12): setup(), flat(), _ball(), _blade(), _bow(), _box(), build(), _crescent() (+4 more)

### Community 46 - "dress"
Cohesion: 0.32
Nodes (11): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+3 more)

### Community 47 - "cloth.py"
Cohesion: 0.05
Nodes (35): Mãos e punhos (0.15.1), ao(), closest_weights(), compact(), lap(), norms(), read(), rim_smooth() (+27 more)

### Community 49 - "caixas"
Cohesion: 0.15
Nodes (8): caixas(), casa(), casbah(), muro(), torre_r(), viga(), caixote(), celeiro()

### Community 50 - "lugar.py"
Cohesion: 0.10
Nodes (18): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+10 more)

### Community 52 - "unit"
Cohesion: 0.09
Nodes (22): load(), sst(), torce(), afina(), barba(), fio(), pele(), Cabeca (+14 more)

### Community 53 - "numpy"
Cohesion: 0.10
Nodes (16): bar(), blobs(), strokes(), strip(), decimate(), fio(), fio_dir(), grava() (+8 more)

### Community 54 - "plain"
Cohesion: 0.17
Nodes (7): plain(), scan(), skin(), spruce(), terrain(), turf(), agua_()

### Community 55 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 56 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 57 - "setup"
Cohesion: 0.29
Nodes (10): _along(), bones(), fit(), hang(), _init(), molde(), setup(), _springs() (+2 more)

### Community 59 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 60 - "_paint_cuts"
Cohesion: 0.22
Nodes (11): place(), add_wound(), bone_xf(), cloth_points(), cut_at(), _paint_cuts(), scratch(), _seat_cut() (+3 more)

### Community 61 - "view/fx.gd"
Cohesion: 0.22
Nodes (5): _make(), _ready(), stain(), step(), _ready()

### Community 62 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 63 - "arms_real.gd"
Cohesion: 0.22
Nodes (8): _ready(), animate(), hold_hit(), reset(), phase(), deep(), _initialize(), _initialize()

### Community 64 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 65 - "real/arena.gd"
Cohesion: 0.20
Nodes (12): _cells(), contact(), _drag(), _look_up(), _process(), _relief(), _sky(), _sun_open() (+4 more)

### Community 66 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 67 - "height"
Cohesion: 0.29
Nodes (7): height(), _cloth(), _floor(), _foot_yaw(), ground_at(), _pelvis(), _plant()

### Community 68 - "_corner"
Cohesion: 0.38
Nodes (7): _corner(), _grasp(), _hands(), maos(), _quats(), _seat(), _slot()

### Community 69 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 73 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 74 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 75 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

## Knowledge Gaps
- **17 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Imagem realista: o que cada técnica pedida virou` connect `Imagem realista: o que cada técnica pedida virou` to `cloth.py`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.058787878787878785 - nodes in this community are weakly interconnected._
- **Why does `cena()` connect `Imagem realista: o que cada técnica pedida virou` to `espadas.py`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `duel.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06838106370543542 - nodes in this community are weakly interconnected._
- **Why does `sst()` connect `unit` to `fundos_020.py`, `numpy`, `espadas.py`, `sst`, `backdrop.py`, `dress.py`, `cloth.py`, `numpy`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._