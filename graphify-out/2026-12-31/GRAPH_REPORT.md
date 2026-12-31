# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 50 files · ~60,686 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 142 file(s) not represented in the graph (top: .gd 69, .gdshader 37, .tscn 22)
- WARNING: 142 of 192 files seen (74%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1062 nodes · 2575 edges · 48 communities (35 shown, 13 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 100 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e76b2ad6`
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
- pil
- Um Golpe (nome provisório)
- real/arena.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- view/arena.gd
- CLAUDE.md
- duel.gd
- pano.gd
- scenes.py
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- build_scene.py
- real/main.gd
- tufts.py
- _mount
- pad.gd
- sys
- cv2
- grass.gd
- field.py
- lugar.py
- dev_app.gd
- build
- boot.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- make
- math
- dev_bench.gd
- view/fx.gd
- mocap.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 23 edges
4. `_sword_part()` - 19 edges
5. `_init()` - 18 edges
6. `look_screen()` - 17 edges
7. `label()` - 17 edges
8. `default_sword()` - 16 edges
9. `stats()` - 16 edges
10. `build()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_ready()` --calls--> `load_all()`  [EXTRACTED]
  real/dev_bench.gd → game/save.gd
- `_ready()` --calls--> `load_all()`  [EXTRACTED]
  real/dev_shot.gd → game/save.gd
- `_ready()` --calls--> `load_all()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_random_look()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (48 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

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
Nodes (72): _loop(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification(), _process() (+64 more)

### Community 6 - "rig.gd"
Cohesion: 0.09
Nodes (23): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+15 more)

### Community 7 - "duel_view.gd"
Cohesion: 0.19
Nodes (21): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+13 more)

### Community 8 - "pil"
Cohesion: 0.14
Nodes (3): place(), raios(), shade()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "real/arena.gd"
Cohesion: 0.05
Nodes (66): _air(), _back(), _blades(), build(), contact(), _drag(), _dust_(), _field() (+58 more)

### Community 15 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 17 - "duel.gd"
Cohesion: 0.13
Nodes (8): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), _dust(), start()

### Community 18 - "pano.gd"
Cohesion: 0.18
Nodes (11): _ready(), _sync(), can(), _falls(), feed(), _go(), _mat(), _pass() (+3 more)

### Community 19 - "scenes.py"
Cohesion: 0.15
Nodes (7): capim(), colina(), sky(), _go(), _k(), lirios(), ruinas()

### Community 24 - "build_scene.py"
Cohesion: 0.05
Nodes (35): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+27 more)

### Community 25 - "real/main.gd"
Cohesion: 0.21
Nodes (19): play(), apply(), _beat(), _box(), _btn(), _clear(), _cut(), fight() (+11 more)

### Community 26 - "tufts.py"
Cohesion: 0.15
Nodes (14): ajisai(), bed(), blade(), bloom(), cosmos(), higan(), iris(), leaf() (+6 more)

### Community 27 - "_mount"
Cohesion: 0.15
Nodes (10): menu(), sky(), _mount(), nuvens(), sky(), spire(), f(), _over() (+2 more)

### Community 28 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 30 - "cv2"
Cohesion: 0.24
Nodes (5): view(), ground(), pack(), rgba(), skin()

### Community 31 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 32 - "field.py"
Cohesion: 0.12
Nodes (7): noise(), nz(), over(), tex(), tint(), cores(), tapete()

### Community 33 - "lugar.py"
Cohesion: 0.26
Nodes (8): spread(), at(), leaves(), noise(), nz(), put(), sow(), tap()

### Community 34 - "dev_app.gd"
Cohesion: 0.42
Nodes (7): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), setup()

### Community 35 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 36 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 37 - "cloth.py"
Cohesion: 0.06
Nodes (45): mhclo(), ao(), caster(), charts(), closest_weights(), compact(), decimate(), Glb (+37 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.33
Nodes (5): Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.11
Nodes (16): beam(), fn(), haze(), model(), noise(), pillar(), plain(), rid() (+8 more)

### Community 41 - "numpy"
Cohesion: 0.18
Nodes (10): bar(), blobs(), strokes(), strip(), lay(), drops(), filt(), loop() (+2 more)

### Community 42 - "make"
Cohesion: 0.28
Nodes (4): reflect(), flat(), make(), _ready()

### Community 43 - "math"
Cohesion: 0.18
Nodes (7): put(), stand(), _kd(), neve(), sky(), sakura(), sky()

### Community 44 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 45 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.019) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.058519793459552494 - nodes in this community are weakly interconnected._
- **Why does `sstep()` connect `build` to `numpy`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05220883534136546 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `grass.gd` to `view/arena.gd`, `make`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._