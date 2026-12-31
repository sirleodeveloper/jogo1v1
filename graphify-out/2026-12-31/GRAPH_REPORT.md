# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 57 files · ~73,795 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 154 file(s) not represented in the graph (top: .gd 78, .gdshader 38, .tscn 24)
- WARNING: 154 of 211 files seen (73%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1251 nodes · 3082 edges · 56 communities (45 shown, 11 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 127 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `5232f58e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- fighter_rig.gd
- game/main.gd
- build
- Um Golpe
- real/main.gd
- duel_sim.gd
- duel.gd
- sys
- Um Golpe (nome provisório)
- rig.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- view/arena.gd
- real/arena.gd
- _mount
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- build_scene.py
- clima.gd
- tufts.py
- arsenal.gd
- scenes.py
- lugar.py
- lugares.gd
- boot.gd
- lugar.py
- build
- corte.gd
- numpy
- ponte.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- Jogo realista (ramo `realista`)
- real/arena.gd
- cv2
- _init
- bot.gd
- espadas.py
- flow.gd
- touch.gd
- spruce
- test_touch.gd
- sons_corte.py
- arms_real.gd
- subprocess
- nuvens
- mocap.py
- tour.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 25 edges
4. `make()` - 20 edges
5. `_sword_part()` - 19 edges
6. `_init()` - 18 edges
7. `stats()` - 17 edges
8. `look_screen()` - 17 edges
9. `default_sword()` - 16 edges
10. `build()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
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

## Communities (56 total, 11 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.10
Nodes (41): add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds(), _cloth() (+33 more)

### Community 2 - "game/main.gd"
Cohesion: 0.07
Nodes (73): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+65 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "real/main.gd"
Cohesion: 0.05
Nodes (84): _loop(), play(), set_ambience(), set_music(), _get_piece(), _init(), _json(), _ready() (+76 more)

### Community 6 - "duel_sim.gd"
Cohesion: 0.16
Nodes (27): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+19 more)

### Community 7 - "duel.gd"
Cohesion: 0.05
Nodes (46): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+38 more)

### Community 8 - "sys"
Cohesion: 0.08
Nodes (3): exr(), view(), lay()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.11), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "rig.gd"
Cohesion: 0.06
Nodes (39): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+31 more)

### Community 15 - "build"
Cohesion: 0.25
Nodes (19): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+11 more)

### Community 17 - "view/arena.gd"
Cohesion: 0.05
Nodes (51): _process(), _ready(), wait(), build(), contact(), _dots(), _embers(), _fall() (+43 more)

### Community 18 - "real/arena.gd"
Cohesion: 0.16
Nodes (18): brush_(), _drops(), _legs(), ripple(), _snowy(), _splash(), step(), thud() (+10 more)

### Community 19 - "_mount"
Cohesion: 0.13
Nodes (12): colina(), sky(), _kd(), _mount(), neve(), sky(), sky(), _over() (+4 more)

### Community 24 - "build_scene.py"
Cohesion: 0.06
Nodes (34): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+26 more)

### Community 25 - "clima.gd"
Cohesion: 0.23
Nodes (8): _hour(), aim(), born(), go(), put(), skip(), state(), step()

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "arsenal.gd"
Cohesion: 0.13
Nodes (19): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+11 more)

### Community 28 - "scenes.py"
Cohesion: 0.14
Nodes (7): capim(), _go(), _k(), lirios(), menu(), sky(), ruinas()

### Community 29 - "lugar.py"
Cohesion: 0.24
Nodes (10): spread(), at(), campina(), leaves(), noise(), nz(), put(), sow() (+2 more)

### Community 30 - "lugares.gd"
Cohesion: 0.43
Nodes (5): atlas(), info(), now(), tint(), trim()

### Community 31 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 32 - "lugar.py"
Cohesion: 0.12
Nodes (8): disc(), noise(), nz(), over(), tex(), tint(), cores(), tapete()

### Community 33 - "build"
Cohesion: 0.14
Nodes (23): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+15 more)

### Community 34 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 35 - "numpy"
Cohesion: 0.15
Nodes (13): bar(), blobs(), strokes(), strip(), png(), smooth(), spline(), stroke() (+5 more)

### Community 36 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 37 - "cloth.py"
Cohesion: 0.05
Nodes (44): mhclo(), ao(), charts(), closest_weights(), compact(), decimate(), Glb, hit() (+36 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.22
Nodes (8): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo, Pano (`real/pano.gd`, `real/shaders/pano.glsl`), Personalização (`real/visual.gd`, `real/pecas.gd`)

### Community 39 - "backdrop.py"
Cohesion: 0.15
Nodes (14): bamboo(), bar(), beam(), fn(), noise(), pillar(), put(), rid() (+6 more)

### Community 41 - "real/arena.gd"
Cohesion: 0.21
Nodes (12): contact(), _drag(), height(), _look_up(), _process(), _relief(), _sky(), _sun_open() (+4 more)

### Community 42 - "cv2"
Cohesion: 0.11
Nodes (7): caster(), image(), ground(), pack(), rgba(), skin(), tom()

### Community 43 - "_init"
Cohesion: 0.36
Nodes (11): _read_input(), step(), balance(), bd(), duel(), fresh(), _init(), levels() (+3 more)

### Community 44 - "bot.gd"
Cohesion: 0.27
Nodes (9): _attack(), _choose_defense(), think(), distance(), pack(), reach_of(), threat(), read() (+1 more)

### Community 45 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 46 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 47 - "touch.gd"
Cohesion: 0.33
Nodes (7): _draw(), _input(), layout(), _ready(), stick(), _sword(), _update()

### Community 48 - "spruce"
Cohesion: 0.17
Nodes (6): haze(), model(), plain(), scan(), skin(), spruce()

### Community 49 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 50 - "sons_corte.py"
Cohesion: 0.19
Nodes (14): add(), add(), bub(), filt(), grains(), hiss(), save(), T() (+6 more)

### Community 51 - "arms_real.gd"
Cohesion: 0.33
Nodes (5): _ready(), animate(), phase(), _initialize(), seg()

### Community 52 - "subprocess"
Cohesion: 0.53
Nodes (3): place(), raios(), shade()

### Community 53 - "nuvens"
Cohesion: 0.67
Nodes (3): nuvens(), spire(), f()

### Community 55 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

## Knowledge Gaps
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.09805735430157261 - nodes in this community are weakly interconnected._
- **Why does `sstep()` connect `build` to `numpy`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07372346528973035 - nodes in this community are weakly interconnected._
- **Why does `unit()` connect `build` to `numpy`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._