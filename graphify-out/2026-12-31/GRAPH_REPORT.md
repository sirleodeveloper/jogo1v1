# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 53 files · ~67,640 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 144 file(s) not represented in the graph (top: .gd 70, .gdshader 38, .tscn 22)
- WARNING: 144 of 197 files seen (73%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1115 nodes · 2721 edges · 48 communities (38 shown, 10 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 114 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ae93fdd3`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- fighter_rig.gd
- game/main.gd
- build
- Um Golpe
- duel_sim.gd
- view/arena.gd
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
- real/main.gd
- lugares.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- build_scene.py
- step
- tufts.py
- pano.gd
- build
- pad.gd
- flow.gd
- build
- lugar.py
- grass.gd
- clima.gd
- ponte.gd
- make
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- CREDITOS.md
- numpy
- marks.gd
- test_touch.gd
- corte.gd
- cloth.py
- lugar.py
- field.py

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

## Communities (48 total, 10 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (64): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+56 more)

### Community 2 - "game/main.gd"
Cohesion: 0.08
Nodes (72): _loop(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification(), _process() (+64 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.29
Nodes (6): Créditos, Jogar, Pastas, Publicar uma atualização, Testar, Um Golpe

### Community 5 - "duel_sim.gd"
Cohesion: 0.06
Nodes (63): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+55 more)

### Community 6 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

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
Cohesion: 0.12
Nodes (15): mhclo(), closest_weights(), join(), add(), body_only(), bone(), bow(), fitted() (+7 more)

### Community 15 - "duel_view.gd"
Cohesion: 0.15
Nodes (24): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+16 more)

### Community 17 - "real/main.gd"
Cohesion: 0.09
Nodes (40): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+32 more)

### Community 18 - "lugares.gd"
Cohesion: 0.31
Nodes (6): atlas(), info(), now(), tint(), trim(), cloth()

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - "build_scene.py"
Cohesion: 0.05
Nodes (35): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+27 more)

### Community 25 - "step"
Cohesion: 0.20
Nodes (16): contact(), _drag(), height(), _relief(), ripple(), _sky(), _snowy(), _splash() (+8 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "pano.gd"
Cohesion: 0.06
Nodes (33): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+25 more)

### Community 28 - "build"
Cohesion: 0.25
Nodes (19): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+11 more)

### Community 29 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 30 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 31 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 32 - "lugar.py"
Cohesion: 0.11
Nodes (7): view(), cores(), tapete(), ground(), pack(), rgba(), skin()

### Community 33 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 34 - "clima.gd"
Cohesion: 0.23
Nodes (11): _hour(), _look_up(), _process(), _sun_open(), aim(), born(), go(), put() (+3 more)

### Community 35 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 36 - "make"
Cohesion: 0.28
Nodes (4): reflect(), flat(), make(), _ready()

### Community 37 - "cloth.py"
Cohesion: 0.16
Nodes (13): compact(), lap(), norms(), rim_smooth(), simulate(), smooth(), sst(), tris() (+5 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.29
Nodes (6): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

### Community 39 - "backdrop.py"
Cohesion: 0.10
Nodes (17): bamboo(), bar(), beam(), haze(), model(), pillar(), plain(), put() (+9 more)

### Community 41 - "numpy"
Cohesion: 0.16
Nodes (9): bar(), blobs(), strokes(), fn(), noise(), rid(), load(), strip() (+1 more)

### Community 42 - "marks.gd"
Cohesion: 0.39
Nodes (6): clear(), drag(), flush(), foot(), _row(), stamp()

### Community 43 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 46 - "corte.gd"
Cohesion: 0.24
Nodes (6): _mow(), cut(), fill(), _put(), step(), toss()

### Community 48 - "cloth.py"
Cohesion: 0.10
Nodes (17): ao(), caster(), charts(), decimate(), Glb, hit(), read(), resample() (+9 more)

### Community 49 - "lugar.py"
Cohesion: 0.26
Nodes (9): spread(), at(), campina(), leaves(), noise(), nz(), put(), sow() (+1 more)

### Community 50 - "field.py"
Cohesion: 0.13
Nodes (14): disc(), noise(), nz(), over(), tex(), tint(), add(), bub() (+6 more)

## Knowledge Gaps
- **10 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.057703081232493 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `view/arena.gd` to `fighter_rig.gd`, `grass.gd`, `make`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07828967178560675 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05844155844155844 - nodes in this community are weakly interconnected._