# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1266 nodes · 3098 edges · 55 communities (43 shown, 12 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 127 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ff08e127`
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
- duel_view.gd
- scenes.py
- grass.gd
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
- pad.gd
- cv2
- atualiza.gd
- make
- espadas.py
- flow.gd
- marks.gd
- math
- test_touch.gd
- sons_corte.py
- engrave.gd
- view/fx.gd
- nuvens
- Glb

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 26 edges
4. `make()` - 20 edges
5. `_sword_part()` - 19 edges
6. `_init()` - 18 edges
7. `look_screen()` - 17 edges
8. `stats()` - 17 edges
9. `kosode()` - 16 edges
10. `menu()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `disc()` --indirect_call--> `T()`  [INFERRED]
  tools/real/field.py → tools/real/sons_chao.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_done()` --calls--> `encode()`  [EXTRACTED]
  ui/pad.gd → view/engrave.gd

## Import Cycles
- None detected.

## Communities (55 total, 12 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (64): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+56 more)

### Community 2 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "real/main.gd"
Cohesion: 0.06
Nodes (72): _ready(), _wait(), _ready(), apply(), _beat(), _box(), _clear(), _cut() (+64 more)

### Community 6 - "duel_sim.gd"
Cohesion: 0.06
Nodes (64): _ready(), animate(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine() (+56 more)

### Community 7 - "duel.gd"
Cohesion: 0.05
Nodes (46): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+38 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.11), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "rig.gd"
Cohesion: 0.06
Nodes (39): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+31 more)

### Community 15 - "build"
Cohesion: 0.16
Nodes (14): _air(), _back(), _bridge(), build(), _dust_(), _flare(), _ground_(), _quad() (+6 more)

### Community 17 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 18 - "real/arena.gd"
Cohesion: 0.18
Nodes (19): brush_(), contact(), _drag(), _drops(), height(), _legs(), _relief(), ripple() (+11 more)

### Community 19 - "_mount"
Cohesion: 0.12
Nodes (12): _kd(), menu(), sky(), _mount(), neve(), sky(), sky(), _over() (+4 more)

### Community 24 - "build_scene.py"
Cohesion: 0.06
Nodes (34): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+26 more)

### Community 25 - "clima.gd"
Cohesion: 0.15
Nodes (14): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+6 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "duel_view.gd"
Cohesion: 0.22
Nodes (19): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+11 more)

### Community 28 - "scenes.py"
Cohesion: 0.15
Nodes (7): capim(), colina(), sky(), _go(), _k(), lirios(), ruinas()

### Community 29 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 30 - "lugares.gd"
Cohesion: 0.19
Nodes (10): _blades(), _field(), _tones(), _tuft(), _tufts(), grown(), atlas(), info() (+2 more)

### Community 31 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 32 - "lugar.py"
Cohesion: 0.09
Nodes (18): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+10 more)

### Community 33 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 34 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 35 - "numpy"
Cohesion: 0.10
Nodes (19): bar(), blobs(), strokes(), strip(), charts(), decimate(), place(), raios() (+11 more)

### Community 36 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 37 - "cloth.py"
Cohesion: 0.07
Nodes (40): mhclo(), ao(), closest_weights(), compact(), hit(), join(), lap(), norms() (+32 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.22
Nodes (8): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo, Pano (`real/pano.gd`, `real/shaders/pano.glsl`), Personalização (`real/visual.gd`, `real/pecas.gd`)

### Community 39 - "backdrop.py"
Cohesion: 0.10
Nodes (18): bamboo(), bar(), beam(), fn(), haze(), model(), noise(), pillar() (+10 more)

### Community 41 - "pad.gd"
Cohesion: 0.31
Nodes (7): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), encode()

### Community 42 - "cv2"
Cohesion: 0.15
Nodes (8): caster(), view(), image(), ground(), pack(), rgba(), skin(), tom()

### Community 43 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 44 - "make"
Cohesion: 0.28
Nodes (4): reflect(), flat(), make(), _ready()

### Community 45 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 46 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 47 - "marks.gd"
Cohesion: 0.39
Nodes (6): clear(), drag(), flush(), foot(), _row(), stamp()

### Community 48 - "math"
Cohesion: 0.29
Nodes (3): put(), spruce(), stand()

### Community 49 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 50 - "sons_corte.py"
Cohesion: 0.19
Nodes (14): add(), add(), bub(), filt(), grains(), hiss(), save(), T() (+6 more)

### Community 51 - "engrave.gd"
Cohesion: 0.60
Nodes (5): any(), decode(), paint(), preset(), texture()

### Community 52 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 53 - "nuvens"
Cohesion: 0.67
Nodes (3): nuvens(), spire(), f()

## Knowledge Gaps
- **12 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.028) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.057703081232493 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `ponte.gd` to `build`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Why does `nuvens()` connect `nuvens` to `_mount`, `scenes.py`, `numpy`, `math`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._