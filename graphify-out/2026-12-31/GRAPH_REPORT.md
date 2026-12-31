# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 43 files · ~47,981 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 131 file(s) not represented in the graph (top: .gd 65, .gdshader 32, .tscn 21)
- WARNING: 131 of 174 files seen (75%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 964 nodes · 2321 edges · 52 communities (39 shown, 13 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 85 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `13c93b92`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- real/arena.gd
- build
- Um Golpe
- real/main.gd
- pad.gd
- duel_sim.gd
- rig.gd
- Um Golpe (nome provisório)
- numpy
- snap.sh
- t.sh
- export.sh
- release.sh
- duel_view.gd
- CLAUDE.md
- dress.py
- fighter_rig.gd
- scenes.py
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- duel.gd
- tufts.py
- view/arena.gd
- cloth.py
- grass.gd
- build
- Scene
- field.py
- boot.gd
- lin
- clima.gd
- touch.gd
- kosode
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- tex.py
- marks.gd
- sys
- flow.gd
- make
- dev_app.gd
- Glb
- test_touch.gd
- dev_bench.gd
- leaves.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `_sword_part()` - 19 edges
4. `build()` - 18 edges
5. `_init()` - 18 edges
6. `look_screen()` - 17 edges
7. `label()` - 17 edges
8. `menu()` - 16 edges
9. `default_sword()` - 16 edges
10. `stats()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_btn()` --calls--> `play()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `menu()` --calls--> `set_ambience()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `menu()` --calls--> `set_music()`  [EXTRACTED]
  real/main.gd → game/audio.gd

## Import Cycles
- None detected.

## Communities (52 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.27
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 2 - "real/arena.gd"
Cohesion: 0.20
Nodes (19): _air(), _back(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+11 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "real/main.gd"
Cohesion: 0.18
Nodes (18): apply(), _beat(), _box(), _btn(), _clear(), _cut(), fight(), _govern() (+10 more)

### Community 6 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 7 - "duel_sim.gd"
Cohesion: 0.07
Nodes (56): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+48 more)

### Community 8 - "rig.gd"
Cohesion: 0.07
Nodes (32): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+24 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "numpy"
Cohesion: 0.10
Nodes (13): bleed(), kuwahara(), paint(), puffs(), rough(), save(), srgb(), bar() (+5 more)

### Community 15 - "duel_view.gd"
Cohesion: 0.12
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 17 - "dress.py"
Cohesion: 0.20
Nodes (11): mhclo(), add(), body_only(), bone(), bow(), fitted(), full(), lame() (+3 more)

### Community 18 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (62): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+54 more)

### Community 19 - "scenes.py"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "duel.gd"
Cohesion: 0.16
Nodes (7): _ready(), _ready(), _process(), _ready(), _shoot(), start(), _sync()

### Community 26 - "tufts.py"
Cohesion: 0.27
Nodes (4): blade(), low(), Mesh, susuki()

### Community 27 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 28 - "cloth.py"
Cohesion: 0.13
Nodes (16): ao(), caster(), closest_weights(), hit(), join(), lap(), resample(), ribbon() (+8 more)

### Community 29 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 30 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 32 - "field.py"
Cohesion: 0.17
Nodes (5): noise(), nz(), over(), tex(), tint()

### Community 33 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 34 - "lin"
Cohesion: 0.23
Nodes (9): disc(), fbm(), fog(), lin(), mat(), ray(), ridges(), sky() (+1 more)

### Community 35 - "clima.gd"
Cohesion: 0.30
Nodes (11): _hour(), _process(), _sun_open(), aim(), born(), go(), names(), put() (+3 more)

### Community 36 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 37 - "kosode"
Cohesion: 0.17
Nodes (14): compact(), norms(), read(), simulate(), smooth(), sst(), tris(), bodypart() (+6 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.40
Nodes (4): Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.16
Nodes (10): beam(), fn(), haze(), model(), noise(), plain(), scan(), terrain() (+2 more)

### Community 41 - "tex.py"
Cohesion: 0.12
Nodes (5): view(), ground(), pack(), rgba(), skin()

### Community 42 - "marks.gd"
Cohesion: 0.24
Nodes (10): step(), thud(), _dust(), kick(), clear(), drag(), flush(), foot() (+2 more)

### Community 43 - "sys"
Cohesion: 0.10
Nodes (4): exr(), load(), shot(), leafmat()

### Community 44 - "flow.gd"
Cohesion: 0.33
Nodes (7): contact(), _drag(), _stir(), body(), gust(), _ix(), _iz()

### Community 45 - "make"
Cohesion: 0.28
Nodes (4): reflect(), flat(), make(), _ready()

### Community 46 - "dev_app.gd"
Cohesion: 0.62
Nodes (6): _ok(), _photo(), _photos(), _ready(), _wait(), setup()

### Community 49 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 50 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 51 - "leaves.gd"
Cohesion: 0.83
Nodes (3): fill(), _put(), step()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `lin`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05575065847234416 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `view/arena.gd` to `fighter_rig.gd`, `grass.gd`, `make`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06777493606138107 - nodes in this community are weakly interconnected._