# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1147 nodes · 2780 edges · 60 communities (45 shown, 15 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 114 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ae93fdd3`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- duel_sim.gd
- game/main.gd
- build
- Um Golpe
- fighter_rig.gd
- build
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
- view/arena.gd
- real/main.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- duel.gd
- tufts.py
- pano.gd
- real/arena.gd
- pad.gd
- clima.gd
- grass.gd
- lugar.py
- Scene
- boot.gd
- corte.gd
- build
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- lugares.gd
- ponte.gd
- touch.gd
- atualiza.gd
- dev_app.gd
- cloth.py
- real/fx.gd
- sons_chao.py
- make
- flow.gd
- marks.gd
- test_touch.gd
- dev_bench.gd
- Glb
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 26 edges
4. `make()` - 20 edges
5. `_sword_part()` - 19 edges
6. `_init()` - 18 edges
7. `label()` - 17 edges
8. `look_screen()` - 17 edges
9. `kosode()` - 16 edges
10. `menu()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `disc()` --indirect_call--> `T()`  [INFERRED]
  tools/real/field.py → tools/real/sons_chao.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd

## Import Cycles
- None detected.

## Communities (60 total, 15 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "duel_sim.gd"
Cohesion: 0.05
Nodes (73): load_all(), _ready(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats() (+65 more)

### Community 2 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "fighter_rig.gd"
Cohesion: 0.08
Nodes (51): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+43 more)

### Community 6 - "build"
Cohesion: 0.11
Nodes (21): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _flare(), _ground_() (+13 more)

### Community 7 - "rig.gd"
Cohesion: 0.10
Nodes (16): height(), _relief(), _cloth(), _floor(), _foot_yaw(), _katana(), outfit(), _pelvis() (+8 more)

### Community 8 - "sys"
Cohesion: 0.08
Nodes (5): exr(), place(), raios(), shade(), lay()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "dress.py"
Cohesion: 0.12
Nodes (21): mhclo(), ao(), hit(), join(), ribbon(), ringpath(), spline(), unit() (+13 more)

### Community 15 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 17 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 18 - "real/main.gd"
Cohesion: 0.21
Nodes (20): names(), apply(), _beat(), _box(), _btn(), _clear(), _cut(), fight() (+12 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "duel.gd"
Cohesion: 0.16
Nodes (14): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _blood(), _event() (+6 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "pano.gd"
Cohesion: 0.19
Nodes (13): _ready(), can(), _falls(), feed(), _go(), mark(), _mat(), _notification() (+5 more)

### Community 28 - "real/arena.gd"
Cohesion: 0.26
Nodes (14): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+6 more)

### Community 29 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 30 - "clima.gd"
Cohesion: 0.22
Nodes (12): _hour(), _process(), _sun_open(), _weather(), aim(), born(), go(), put() (+4 more)

### Community 31 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 32 - "lugar.py"
Cohesion: 0.06
Nodes (24): spread(), load(), disc(), noise(), nz(), over(), tex(), tint() (+16 more)

### Community 34 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 35 - "corte.gd"
Cohesion: 0.22
Nodes (10): _mow(), clear(), cut(), _init(), _pack(), fill(), kick(), _put() (+2 more)

### Community 36 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 37 - "cloth.py"
Cohesion: 0.20
Nodes (12): compact(), norms(), smooth(), sst(), tris(), bodypart(), twist(), axis_t() (+4 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.29
Nodes (6): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.09
Nodes (21): bamboo(), bar(), beam(), fn(), haze(), model(), noise(), pillar() (+13 more)

### Community 41 - "numpy"
Cohesion: 0.11
Nodes (20): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+12 more)

### Community 43 - "lugares.gd"
Cohesion: 0.27
Nodes (7): _field(), _tufts(), grown(), atlas(), info(), now(), trim()

### Community 44 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 45 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 46 - "atualiza.gd"
Cohesion: 0.42
Nodes (8): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep(), title()

### Community 47 - "dev_app.gd"
Cohesion: 0.42
Nodes (7): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), setup()

### Community 48 - "cloth.py"
Cohesion: 0.13
Nodes (11): caster(), charts(), closest_weights(), decimate(), lap(), read(), resample(), rim_smooth() (+3 more)

### Community 49 - "real/fx.gd"
Cohesion: 0.31
Nodes (5): chaff(), _one(), _ready(), spat(), step()

### Community 50 - "sons_chao.py"
Cohesion: 0.44
Nodes (8): add(), bub(), filt(), grains(), hiss(), save(), T(), thump()

### Community 51 - "make"
Cohesion: 0.28
Nodes (4): reflect(), flat(), make(), _ready()

### Community 52 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 53 - "marks.gd"
Cohesion: 0.39
Nodes (6): clear(), drag(), flush(), foot(), _row(), stamp()

### Community 54 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 55 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 57 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.027) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05112347969490827 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `numpy`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `view/arena.gd` to `duel_sim.gd`, `grass.gd`, `make`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._