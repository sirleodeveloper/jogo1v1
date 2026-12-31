# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 47 files · ~54,279 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 137 file(s) not represented in the graph (top: .gd 68, .gdshader 34, .tscn 22)
- WARNING: 137 of 184 files seen (74%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 999 nodes · 2398 edges · 48 communities (35 shown, 13 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 88 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `3d880da0`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- duel_sim.gd
- build
- Um Golpe
- real/main.gd
- build
- fighter_rig.gd
- view/arena.gd
- Um Golpe (nome provisório)
- real/arena.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- duel.gd
- CLAUDE.md
- dress.py
- build_scene.py
- scenes.py
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- marks.gd
- tufts.py
- rig.gd
- cloth.py
- gaiola.py
- lin
- boot.gd
- field.py
- clima.gd
- unit
- lugar.py
- dev_app.gd
- kosode
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- flow.gd
- sys
- test_touch.gd
- dev_bench.gd
- sakura
- Glb

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `_sword_part()` - 19 edges
4. `build()` - 18 edges
5. `_init()` - 18 edges
6. `look_screen()` - 17 edges
7. `label()` - 17 edges
8. `menu()` - 16 edges
9. `build()` - 16 edges
10. `kosode()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `_btn()` --calls--> `play()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `menu()` --calls--> `set_ambience()`  [EXTRACTED]
  real/main.gd → game/audio.gd

## Import Cycles
- None detected.

## Communities (48 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.10
Nodes (29): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+21 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.06
Nodes (63): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+55 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "real/main.gd"
Cohesion: 0.20
Nodes (17): apply(), _beat(), _box(), _btn(), _clear(), _cut(), fight(), _govern() (+9 more)

### Community 6 - "build"
Cohesion: 0.13
Nodes (24): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+16 more)

### Community 7 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (63): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+55 more)

### Community 8 - "view/arena.gd"
Cohesion: 0.05
Nodes (50): _process(), _ready(), wait(), build(), contact(), _dots(), _embers(), _fall() (+42 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "real/arena.gd"
Cohesion: 0.20
Nodes (19): _air(), _back(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+11 more)

### Community 15 - "duel.gd"
Cohesion: 0.14
Nodes (7): _ready(), _ready(), _process(), _ready(), _shoot(), start(), _sync()

### Community 17 - "dress.py"
Cohesion: 0.18
Nodes (9): mhclo(), add(), body_only(), bone(), bow(), fitted(), full(), near() (+1 more)

### Community 18 - "build_scene.py"
Cohesion: 0.20
Nodes (10): disc(), fbm(), fog(), kuwahara(), paint(), ray(), ridges(), sky() (+2 more)

### Community 19 - "scenes.py"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "marks.gd"
Cohesion: 0.18
Nodes (13): step(), thud(), _dust(), fill(), kick(), _put(), step(), clear() (+5 more)

### Community 26 - "tufts.py"
Cohesion: 0.19
Nodes (5): blade(), leafmat(), low(), Mesh, susuki()

### Community 27 - "rig.gd"
Cohesion: 0.06
Nodes (34): _ready(), _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope() (+26 more)

### Community 28 - "cloth.py"
Cohesion: 0.15
Nodes (10): caster(), charts(), closest_weights(), decimate(), join(), lap(), read(), resample() (+2 more)

### Community 30 - "lin"
Cohesion: 0.15
Nodes (4): G(), lin(), mat(), Scene

### Community 31 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 32 - "field.py"
Cohesion: 0.17
Nodes (5): noise(), nz(), over(), tex(), tint()

### Community 33 - "clima.gd"
Cohesion: 0.24
Nodes (11): _hour(), _process(), _sun_open(), aim(), born(), go(), names(), put() (+3 more)

### Community 34 - "unit"
Cohesion: 0.17
Nodes (12): ao(), hit(), ribbon(), ringpath(), spline(), tube(), unit(), belt() (+4 more)

### Community 35 - "lugar.py"
Cohesion: 0.22
Nodes (8): spread(), at(), leaves(), noise(), nz(), put(), sow(), tex()

### Community 36 - "dev_app.gd"
Cohesion: 0.62
Nodes (6): _ok(), _photo(), _photos(), _ready(), _wait(), setup()

### Community 37 - "kosode"
Cohesion: 0.18
Nodes (13): compact(), norms(), simulate(), smooth(), sst(), tris(), bodypart(), twist() (+5 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.33
Nodes (5): Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.13
Nodes (12): beam(), haze(), model(), plain(), put(), scan(), snow(), spruce() (+4 more)

### Community 41 - "numpy"
Cohesion: 0.15
Nodes (11): bleed(), puffs(), rough(), save(), bar(), blobs(), strokes(), fn() (+3 more)

### Community 42 - "flow.gd"
Cohesion: 0.33
Nodes (7): contact(), _drag(), _stir(), body(), gust(), _ix(), _iz()

### Community 43 - "sys"
Cohesion: 0.12
Nodes (3): exr(), load(), lay()

### Community 44 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 45 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `build_audio.py` be split into smaller, more focused modules?**
  _Cohesion score 0.09724238026124818 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `lin` to `build_scene.py`, `.__init__`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `view/arena.gd` to `fighter_rig.gd`?**
  _High betweenness centrality (0.004) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05844155844155844 - nodes in this community are weakly interconnected._