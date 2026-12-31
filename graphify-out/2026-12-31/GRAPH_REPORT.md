# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 52 files · ~63,625 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 143 file(s) not represented in the graph (top: .gd 70, .gdshader 37, .tscn 22)
- WARNING: 143 of 195 files seen (73%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1090 nodes · 2638 edges · 53 communities (40 shown, 13 thin omitted)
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
- real/arena.gd
- rig.gd
- sys
- Um Golpe (nome provisório)
- dress.py
- snap.sh
- t.sh
- export.sh
- release.sh
- pano.gd
- CLAUDE.md
- duel.gd
- view/arena.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- real/main.gd
- tufts.py
- duel_view.gd
- step
- cv2
- flow.gd
- pad.gd
- lugar.py
- grass.gd
- build
- boot.gd
- clima.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- ponte.gd
- atualiza.gd
- build_scene.py
- lugares.gd
- make
- test_touch.gd
- Glb
- lugar.py
- Scene
- leaves.gd
- sakura

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 25 edges
4. `_sword_part()` - 19 edges
5. `make()` - 19 edges
6. `_init()` - 18 edges
7. `look_screen()` - 17 edges
8. `label()` - 17 edges
9. `default_sword()` - 16 edges
10. `stats()` - 16 edges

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

## Communities (53 total, 13 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (64): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+56 more)

### Community 2 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "duel_sim.gd"
Cohesion: 0.06
Nodes (63): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+55 more)

### Community 6 - "real/arena.gd"
Cohesion: 0.17
Nodes (28): _air(), _back(), _blades(), _bridge(), build(), contact(), _dust_(), _field() (+20 more)

### Community 7 - "rig.gd"
Cohesion: 0.09
Nodes (23): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+15 more)

### Community 8 - "sys"
Cohesion: 0.08
Nodes (5): exr(), place(), raios(), shade(), shot()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.22
Nodes (8): Armas e corpo, Efeitos, Estética, Fôlego, Morte, Personagens (v0.5.0), Roupas, Um Golpe (nome provisório)

### Community 10 - "dress.py"
Cohesion: 0.10
Nodes (21): mhclo(), ao(), hit(), join(), ribbon(), ringpath(), tube(), unit() (+13 more)

### Community 15 - "pano.gd"
Cohesion: 0.13
Nodes (20): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), _ready(), can() (+12 more)

### Community 17 - "duel.gd"
Cohesion: 0.13
Nodes (14): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+6 more)

### Community 18 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "real/main.gd"
Cohesion: 0.16
Nodes (20): names(), skip(), apply(), _beat(), _box(), _btn(), _clear(), _cut() (+12 more)

### Community 26 - "tufts.py"
Cohesion: 0.15
Nodes (14): ajisai(), bed(), blade(), bloom(), cosmos(), higan(), iris(), leaf() (+6 more)

### Community 27 - "duel_view.gd"
Cohesion: 0.13
Nodes (24): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+16 more)

### Community 28 - "step"
Cohesion: 0.21
Nodes (14): _drag(), _snowy(), _splash(), step(), thud(), _dust(), kick(), clear() (+6 more)

### Community 29 - "cv2"
Cohesion: 0.14
Nodes (5): view(), ground(), pack(), rgba(), skin()

### Community 30 - "flow.gd"
Cohesion: 0.21
Nodes (7): _mow(), _stir(), cut(), body(), gust(), _ix(), _iz()

### Community 31 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 32 - "lugar.py"
Cohesion: 0.12
Nodes (7): noise(), nz(), over(), tex(), tint(), cores(), tapete()

### Community 33 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 34 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 35 - "boot.gd"
Cohesion: 0.41
Nodes (10): _check_last_run(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready(), _reject() (+2 more)

### Community 36 - "clima.gd"
Cohesion: 0.38
Nodes (9): _hour(), _process(), _sun_open(), aim(), born(), go(), put(), state() (+1 more)

### Community 37 - "cloth.py"
Cohesion: 0.13
Nodes (19): closest_weights(), compact(), lap(), norms(), read(), rim_smooth(), simulate(), smooth() (+11 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.29
Nodes (6): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.09
Nodes (18): beam(), fn(), haze(), model(), noise(), pillar(), plain(), put() (+10 more)

### Community 41 - "numpy"
Cohesion: 0.12
Nodes (10): bar(), blobs(), strokes(), load(), strip(), caster(), charts(), decimate() (+2 more)

### Community 42 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 43 - "atualiza.gd"
Cohesion: 0.42
Nodes (8): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep(), title()

### Community 44 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 45 - "lugares.gd"
Cohesion: 0.43
Nodes (5): atlas(), info(), now(), tint(), trim()

### Community 46 - "make"
Cohesion: 0.28
Nodes (4): reflect(), flat(), make(), _ready()

### Community 47 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 49 - "lugar.py"
Cohesion: 0.23
Nodes (9): spread(), at(), leaves(), noise(), nz(), put(), sow(), tap() (+1 more)

### Community 51 - "leaves.gd"
Cohesion: 0.70
Nodes (4): fill(), _put(), step(), toss()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.040) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.057703081232493 - nodes in this community are weakly interconnected._
- **Why does `sstep()` connect `build` to `numpy`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07738632941884975 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `build_scene.py`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._