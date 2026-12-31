# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 57 files · ~72,828 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 154 file(s) not represented in the graph (top: .gd 78, .gdshader 38, .tscn 24)
- WARNING: 154 of 211 files seen (73%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1247 nodes · 3070 edges · 51 communities (39 shown, 12 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 127 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ff08e127`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- real/main.gd
- duel_sim.gd
- build
- Um Golpe
- game/main.gd
- duel.gd
- rig.gd
- sys
- Um Golpe (nome provisório)
- build
- snap.sh
- t.sh
- export.sh
- release.sh
- build
- CLAUDE.md
- arsenal.gd
- duel_view.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- build_scene.py
- fighter_rig.gd
- tufts.py
- view/arena.gd
- animate
- real/arena.gd
- clima.gd
- boot.gd
- lugar.py
- corte.gd
- ponte.gd
- numpy
- flow.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- Jogo realista (ramo `realista`)
- build_character.py
- cv2
- real/arena.gd
- grass.gd
- lugares.gd
- test_touch.gd
- dress.py
- sons_corte.py
- Glb

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 25 edges
4. `make()` - 20 edges
5. `_sword_part()` - 19 edges
6. `_init()` - 18 edges
7. `stats()` - 17 edges
8. `look_screen()` - 17 edges
9. `build()` - 16 edges
10. `default_sword()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `fight()` --calls--> `button()`  [EXTRACTED]
  real/main.gd → ui/kit.gd
- `_ready()` --calls--> `load_all()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_ready()` --calls--> `theme()`  [EXTRACTED]
  real/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (51 total, 12 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "real/main.gd"
Cohesion: 0.05
Nodes (81): _loop(), play(), set_ambience(), set_music(), _get_piece(), _init(), _json(), _ready() (+73 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.06
Nodes (65): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+57 more)

### Community 3 - "build"
Cohesion: 0.08
Nodes (33): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+25 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "game/main.gd"
Cohesion: 0.08
Nodes (69): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+61 more)

### Community 6 - "duel.gd"
Cohesion: 0.05
Nodes (46): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+38 more)

### Community 7 - "rig.gd"
Cohesion: 0.06
Nodes (39): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+31 more)

### Community 8 - "sys"
Cohesion: 0.06
Nodes (10): exr(), load(), put(), tang(), tsuba(), place(), raios(), shade() (+2 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.11), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "build"
Cohesion: 0.14
Nodes (23): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+15 more)

### Community 15 - "build"
Cohesion: 0.25
Nodes (19): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+11 more)

### Community 17 - "arsenal.gd"
Cohesion: 0.13
Nodes (19): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+11 more)

### Community 18 - "duel_view.gd"
Cohesion: 0.15
Nodes (24): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+16 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - "build_scene.py"
Cohesion: 0.06
Nodes (34): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+26 more)

### Community 25 - "fighter_rig.gd"
Cohesion: 0.11
Nodes (33): _ready(), add_wound(), animate(), _arm(), _child(), _clear(), clear_wounds(), _cloth() (+25 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "view/arena.gd"
Cohesion: 0.11
Nodes (16): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+8 more)

### Community 28 - "animate"
Cohesion: 0.24
Nodes (11): _carry(), ease_out(), _stance(), _swing(), _arc(), blade_q(), death(), mix() (+3 more)

### Community 29 - "real/arena.gd"
Cohesion: 0.16
Nodes (18): brush_(), _drops(), _legs(), ripple(), _snowy(), _splash(), step(), thud() (+10 more)

### Community 30 - "clima.gd"
Cohesion: 0.21
Nodes (9): _hour(), aim(), born(), draw(), go(), put(), skip(), state() (+1 more)

### Community 31 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 32 - "lugar.py"
Cohesion: 0.09
Nodes (18): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+10 more)

### Community 33 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 34 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 35 - "numpy"
Cohesion: 0.12
Nodes (12): bar(), blobs(), strokes(), load(), strip(), charts(), decimate(), resample() (+4 more)

### Community 36 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 37 - "cloth.py"
Cohesion: 0.13
Nodes (19): closest_weights(), compact(), lap(), norms(), read(), rim_smooth(), simulate(), smooth() (+11 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.22
Nodes (8): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo, Pano (`real/pano.gd`, `real/shaders/pano.glsl`), Personalização (`real/visual.gd`, `real/pecas.gd`)

### Community 39 - "backdrop.py"
Cohesion: 0.10
Nodes (20): bamboo(), bar(), beam(), fn(), haze(), model(), noise(), pillar() (+12 more)

### Community 41 - "build_character.py"
Cohesion: 0.12
Nodes (10): carve(), crease(), edges(), facet(), folds(), load_obj(), near(), occlusion() (+2 more)

### Community 42 - "cv2"
Cohesion: 0.13
Nodes (8): caster(), view(), image(), ground(), pack(), rgba(), skin(), tom()

### Community 44 - "real/arena.gd"
Cohesion: 0.21
Nodes (12): contact(), _drag(), height(), _look_up(), _process(), _relief(), _sky(), _sun_open() (+4 more)

### Community 45 - "grass.gd"
Cohesion: 0.25
Nodes (8): _process(), contact(), build(), _ground(), part(), tall(), thin(), _tuft()

### Community 46 - "lugares.gd"
Cohesion: 0.43
Nodes (5): atlas(), info(), now(), tint(), trim()

### Community 47 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 48 - "dress.py"
Cohesion: 0.10
Nodes (21): mhclo(), ao(), hit(), join(), ribbon(), ringpath(), tube(), unit() (+13 more)

### Community 50 - "sons_corte.py"
Cohesion: 0.19
Nodes (13): add(), bub(), filt(), grains(), hiss(), save(), T(), thump() (+5 more)

## Knowledge Gaps
- **12 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`, `build_character.py`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `real/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.053303471444568866 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `build` to `game/main.gd`, `view/arena.gd`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.055379746835443035 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `rig.gd` to `build`, `fighter_rig.gd`, `view/arena.gd`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.08282828282828283 - nodes in this community are weakly interconnected._