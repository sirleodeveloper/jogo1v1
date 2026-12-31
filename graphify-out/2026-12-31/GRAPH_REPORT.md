# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 52 files · ~62,733 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 143 file(s) not represented in the graph (top: .gd 70, .gdshader 37, .tscn 22)
- WARNING: 143 of 195 files seen (73%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1078 nodes · 2612 edges · 45 communities (34 shown, 11 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 100 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1177e658`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- view/arena.gd
- build
- Um Golpe
- numpy
- fighter_rig.gd
- rig.gd
- sys
- Um Golpe (nome provisório)
- build
- snap.sh
- t.sh
- export.sh
- release.sh
- arsenal.gd
- CLAUDE.md
- duel_sim.gd
- duel_view.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- real/arena.gd
- tufts.py
- lugar.py
- bot.gd
- cv2
- lugares.gd
- animate
- field.py
- Scene
- boot.gd
- clima.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- corte.gd
- ponte.gd
- view/arena.gd
- flow.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 25 edges
4. `_sword_part()` - 19 edges
5. `make()` - 19 edges
6. `_init()` - 18 edges
7. `look_screen()` - 17 edges
8. `label()` - 17 edges
9. `menu()` - 16 edges
10. `default_sword()` - 16 edges

## Surprising Connections (you probably didn't know these)
- `_sword_part()` --calls--> `bars()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `menu()` --calls--> `entry()`  [EXTRACTED]
  game/main.gd → ui/kit.gd
- `menu()` --calls--> `rule()`  [EXTRACTED]
  game/main.gd → ui/kit.gd
- `_random_look()` --calls--> `default_look()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd
- `_refresh_rig()` --calls--> `stats()`  [EXTRACTED]
  game/main.gd → sim/arsenal.gd

## Import Cycles
- None detected.

## Communities (45 total, 11 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "game/main.gd"
Cohesion: 0.05
Nodes (92): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+84 more)

### Community 2 - "view/arena.gd"
Cohesion: 0.09
Nodes (31): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+23 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "numpy"
Cohesion: 0.16
Nodes (9): bar(), blobs(), strokes(), fn(), noise(), rid(), load(), strip() (+1 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.14
Nodes (24): add_wound(), _arm(), _child(), _clear(), clear_wounds(), _cloth(), _euler(), _floor() (+16 more)

### Community 7 - "rig.gd"
Cohesion: 0.08
Nodes (26): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+18 more)

### Community 8 - "sys"
Cohesion: 0.09
Nodes (4): exr(), place(), raios(), shade()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "build"
Cohesion: 0.25
Nodes (19): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+11 more)

### Community 15 - "arsenal.gd"
Cohesion: 0.13
Nodes (19): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _initialize() (+11 more)

### Community 17 - "duel_sim.gd"
Cohesion: 0.06
Nodes (63): _ready(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash(), distance() (+55 more)

### Community 18 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "real/arena.gd"
Cohesion: 0.15
Nodes (21): contact(), _drag(), height(), _relief(), ripple(), _sky(), _snowy(), _splash() (+13 more)

### Community 26 - "tufts.py"
Cohesion: 0.15
Nodes (14): ajisai(), bed(), blade(), bloom(), cosmos(), higan(), iris(), leaf() (+6 more)

### Community 27 - "lugar.py"
Cohesion: 0.23
Nodes (9): spread(), at(), leaves(), noise(), nz(), put(), sow(), tap() (+1 more)

### Community 28 - "bot.gd"
Cohesion: 0.06
Nodes (36): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+28 more)

### Community 29 - "cv2"
Cohesion: 0.14
Nodes (5): view(), ground(), pack(), rgba(), skin()

### Community 30 - "lugares.gd"
Cohesion: 0.43
Nodes (5): atlas(), info(), now(), tint(), trim()

### Community 31 - "animate"
Cohesion: 0.19
Nodes (17): animate(), _carry(), ease_io(), ease_out(), _feet(), _place_hat(), _self_shade(), _stance() (+9 more)

### Community 32 - "field.py"
Cohesion: 0.12
Nodes (7): noise(), nz(), over(), tex(), tint(), cores(), tapete()

### Community 35 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 36 - "clima.gd"
Cohesion: 0.19
Nodes (12): _hour(), _look_up(), _process(), _sun_open(), aim(), born(), go(), names() (+4 more)

### Community 37 - "cloth.py"
Cohesion: 0.05
Nodes (45): mhclo(), ao(), caster(), charts(), closest_weights(), compact(), decimate(), Glb (+37 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.29
Nodes (6): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.10
Nodes (16): beam(), haze(), model(), pillar(), plain(), put(), scan(), skin() (+8 more)

### Community 41 - "numpy"
Cohesion: 0.13
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 42 - "corte.gd"
Cohesion: 0.21
Nodes (7): _mow(), cut(), fill(), kick(), _put(), step(), toss()

### Community 44 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 45 - "view/arena.gd"
Cohesion: 0.11
Nodes (17): _process(), _ready(), build(), contact(), _dots(), _embers(), _fall(), info() (+9 more)

### Community 46 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

## Knowledge Gaps
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.033) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.054875976894325516 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `numpy`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Should `view/arena.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08668076109936575 - nodes in this community are weakly interconnected._
- **Why does `branch()` connect `.__init__` to `numpy`, `numpy`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._