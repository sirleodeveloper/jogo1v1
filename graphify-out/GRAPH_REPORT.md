# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1105 nodes · 2658 edges · 52 communities (38 shown, 14 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 100 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `29847d73`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- fighter_rig.gd
- game/main.gd
- build
- Um Golpe
- duel_sim.gd
- view/arena.gd
- rig.gd
- sys
- Um Golpe (nome provisório)
- dress.py
- snap.sh
- t.sh
- export.sh
- release.sh
- duel_view.gd
- CLAUDE.md
- real/main.gd
- build
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- step
- tufts.py
- duel.gd
- make
- pano.gd
- flow.gd
- boot.gd
- lugar.py
- real/arena.gd
- clima.gd
- ponte.gd
- atualiza.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- dev_app.gd
- dev_bench.gd
- build_scene.py
- quality.gd
- leaves.gd
- Glb
- lugar.py
- lin
- sakura

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 26 edges
4. `_sword_part()` - 19 edges
5. `make()` - 19 edges
6. `_init()` - 18 edges
7. `label()` - 17 edges
8. `look_screen()` - 17 edges
9. `kosode()` - 16 edges
10. `menu()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_done()` --calls--> `encode()`  [EXTRACTED]
  ui/pad.gd → view/engrave.gd
- `_ready()` --calls--> `theme()`  [EXTRACTED]
  real/main.gd → ui/kit.gd
- `_box()` --calls--> `label()`  [EXTRACTED]
  real/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (52 total, 14 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (63): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+55 more)

### Community 2 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification(), _process() (+65 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "duel_sim.gd"
Cohesion: 0.05
Nodes (68): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+60 more)

### Community 6 - "view/arena.gd"
Cohesion: 0.05
Nodes (49): _process(), _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet() (+41 more)

### Community 7 - "rig.gd"
Cohesion: 0.09
Nodes (22): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+14 more)

### Community 8 - "sys"
Cohesion: 0.06
Nodes (4): exr(), load(), shot(), lay()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "dress.py"
Cohesion: 0.10
Nodes (21): mhclo(), ao(), hit(), join(), ribbon(), ringpath(), tube(), unit() (+13 more)

### Community 15 - "duel_view.gd"
Cohesion: 0.15
Nodes (24): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+16 more)

### Community 17 - "real/main.gd"
Cohesion: 0.21
Nodes (19): play(), apply(), _beat(), _box(), _btn(), _clear(), _cut(), fight() (+11 more)

### Community 18 - "build"
Cohesion: 0.17
Nodes (14): _air(), _blades(), build(), _field(), _sky(), _suns(), _tuft(), grown() (+6 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "step"
Cohesion: 0.18
Nodes (17): contact(), _drag(), ripple(), _snowy(), _splash(), step(), thud(), _wade() (+9 more)

### Community 26 - "tufts.py"
Cohesion: 0.15
Nodes (14): ajisai(), bed(), blade(), bloom(), cosmos(), higan(), iris(), leaf() (+6 more)

### Community 27 - "duel.gd"
Cohesion: 0.13
Nodes (8): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), start(), can()

### Community 28 - "make"
Cohesion: 0.14
Nodes (9): _back(), _bridge(), _dust_(), _flare(), _quad(), _rain(), _water(), cloth() (+1 more)

### Community 29 - "pano.gd"
Cohesion: 0.18
Nodes (13): _ready(), _sync(), _falls(), feed(), _go(), mark(), _mat(), _notification() (+5 more)

### Community 30 - "flow.gd"
Cohesion: 0.21
Nodes (7): _mow(), _stir(), cut(), body(), gust(), _ix(), _iz()

### Community 31 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 32 - "lugar.py"
Cohesion: 0.10
Nodes (11): noise(), nz(), over(), tint(), view(), cores(), tapete(), ground() (+3 more)

### Community 33 - "real/arena.gd"
Cohesion: 0.23
Nodes (8): _ground_(), height(), _look_up(), _relief(), _tones(), _tufts(), now(), _pelvis()

### Community 34 - "clima.gd"
Cohesion: 0.30
Nodes (11): _hour(), _process(), _sun_open(), aim(), born(), go(), names(), put() (+3 more)

### Community 35 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 36 - "atualiza.gd"
Cohesion: 0.42
Nodes (8): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep(), title()

### Community 37 - "cloth.py"
Cohesion: 0.13
Nodes (19): closest_weights(), compact(), lap(), norms(), read(), rim_smooth(), simulate(), smooth() (+11 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.29
Nodes (6): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.10
Nodes (18): beam(), fn(), haze(), model(), noise(), pillar(), plain(), put() (+10 more)

### Community 41 - "numpy"
Cohesion: 0.12
Nodes (16): bar(), blobs(), strokes(), strip(), caster(), charts(), decimate(), resample() (+8 more)

### Community 42 - "dev_app.gd"
Cohesion: 0.42
Nodes (7): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), setup()

### Community 43 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 44 - "build_scene.py"
Cohesion: 0.13
Nodes (14): bleed(), disc(), fbm(), fog(), kuwahara(), paint(), puffs(), ray() (+6 more)

### Community 46 - "leaves.gd"
Cohesion: 0.70
Nodes (4): fill(), _put(), step(), toss()

### Community 49 - "lugar.py"
Cohesion: 0.23
Nodes (9): spread(), at(), leaves(), noise(), nz(), put(), sow(), tap() (+1 more)

### Community 50 - "lin"
Cohesion: 0.13
Nodes (5): G(), lin(), mat(), Scene, tex()

## Knowledge Gaps
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.019) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05880665519219736 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `view/arena.gd` to `fighter_rig.gd`, `make`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07669703203056127 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `lin` to `.__init__`, `build_scene.py`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._