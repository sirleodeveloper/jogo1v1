# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1037 nodes · 2482 edges · 45 communities (32 shown, 13 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 88 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `3d880da0`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- fighter_rig.gd
- duel_sim.gd
- build
- Um Golpe
- game/main.gd
- rig.gd
- duel_view.gd
- build
- Um Golpe (nome provisório)
- real/arena.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- view/arena.gd
- CLAUDE.md
- duel.gd
- build_scene.py
- scenes.py
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- real/main.gd
- tufts.py
- flow.gd
- pad.gd
- bpy
- Scene
- grass.gd
- lugar.py
- clima.gd
- dev_app.gd
- build
- boot.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- make
- lugares.gd
- sakura

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 24 edges
4. `_sword_part()` - 19 edges
5. `_init()` - 18 edges
6. `label()` - 17 edges
7. `look_screen()` - 17 edges
8. `kosode()` - 16 edges
9. `menu()` - 16 edges
10. `default_sword()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_done()` --calls--> `encode()`  [EXTRACTED]
  ui/pad.gd → view/engrave.gd
- `_ready()` --calls--> `theme()`  [EXTRACTED]
  real/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (45 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.05
Nodes (31): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+23 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (63): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+55 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.05
Nodes (68): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+60 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 6 - "rig.gd"
Cohesion: 0.06
Nodes (35): _ready(), _sync(), _at(), _blade(), hermite(), pose(), _quats(), _s1() (+27 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.12
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 8 - "build"
Cohesion: 0.13
Nodes (17): _air(), _back(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+9 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "real/arena.gd"
Cohesion: 0.17
Nodes (19): contact(), _drag(), height(), _relief(), ripple(), _sky(), _snowy(), _splash() (+11 more)

### Community 15 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 17 - "duel.gd"
Cohesion: 0.14
Nodes (10): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+2 more)

### Community 18 - "build_scene.py"
Cohesion: 0.15
Nodes (14): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+6 more)

### Community 19 - "scenes.py"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "real/main.gd"
Cohesion: 0.18
Nodes (18): apply(), _beat(), _box(), _btn(), _clear(), _cut(), fight(), _govern() (+10 more)

### Community 26 - "tufts.py"
Cohesion: 0.19
Nodes (5): blade(), leafmat(), low(), Mesh, susuki()

### Community 27 - "flow.gd"
Cohesion: 0.15
Nodes (12): _mow(), _stir(), cut(), grown(), body(), gust(), _ix(), _iz() (+4 more)

### Community 28 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 31 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 32 - "lugar.py"
Cohesion: 0.09
Nodes (13): spread(), noise(), nz(), over(), tex(), tint(), at(), leaves() (+5 more)

### Community 33 - "clima.gd"
Cohesion: 0.27
Nodes (12): _hour(), _look_up(), _process(), _sun_open(), aim(), born(), go(), names() (+4 more)

### Community 34 - "dev_app.gd"
Cohesion: 0.26
Nodes (10): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), _process(), _ready() (+2 more)

### Community 35 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 36 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 37 - "cloth.py"
Cohesion: 0.06
Nodes (44): mhclo(), ao(), caster(), charts(), closest_weights(), compact(), decimate(), Glb (+36 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.33
Nodes (5): Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.13
Nodes (13): beam(), haze(), model(), plain(), put(), scan(), snow(), spruce() (+5 more)

### Community 41 - "numpy"
Cohesion: 0.17
Nodes (9): puffs(), rough(), bar(), blobs(), strokes(), fn(), noise(), rid() (+1 more)

### Community 42 - "make"
Cohesion: 0.28
Nodes (4): reflect(), flat(), make(), _ready()

### Community 43 - "lugares.gd"
Cohesion: 0.43
Nodes (5): atlas(), info(), now(), tint(), trim()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `build_audio.py` be split into smaller, more focused modules?**
  _Cohesion score 0.054901960784313725 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `build` to `duel_sim.gd`, `real/arena.gd`, `duel.gd`, `flow.gd`, `clima.gd`, `lugares.gd`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.057703081232493 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `build_scene.py`, `.__init__`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05220883534136546 - nodes in this community are weakly interconnected._