# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 63 files · ~88,751 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 153 file(s) not represented in the graph (top: .gd 78, .gdshader 37, .tscn 24)
- WARNING: 153 of 216 files seen (71%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1359 nodes · 3362 edges · 61 communities (46 shown, 15 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 165 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2fafed26`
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
- numpy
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
- contact
- lugares.gd
- boot.gd
- lugar.py
- build
- corte.gd
- traje_mundo.py
- ponte.gd
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- Jogo realista (ramo `realista`)
- pad.gd
- pessoas.py
- atualiza.gd
- make
- os
- flow.gd
- dress.py
- math
- test_touch.gd
- sons_corte.py
- Glb
- unit
- nuvens
- view/fx.gd
- real/arena.gd
- exporta.py
- cabeca.py
- stress.gd
- traje_japao.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `unit()` - 27 edges
4. `build()` - 25 edges
5. `sst()` - 25 edges
6. `malha()` - 22 edges
7. `make()` - 20 edges
8. `_sword_part()` - 19 edges
9. `_init()` - 18 edges
10. `stats()` - 17 edges

## Surprising Connections (you probably didn't know these)
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `shade()` --calls--> `unit()`  [INFERRED]
  tools/real/dress.py → tools/real/cloth.py
- `collar()` --calls--> `hit()`  [INFERRED]
  tools/real/traje_japao.py → tools/real/cloth.py
- `_ready()` --calls--> `load_all()`  [EXTRACTED]
  real/dev_bench.gd → game/save.gd
- `_ready()` --calls--> `load_all()`  [EXTRACTED]
  real/dev_shot.gd → game/save.gd

## Import Cycles
- None detected.

## Communities (61 total, 15 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.19
Nodes (26): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+18 more)

### Community 1 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (63): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+55 more)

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

### Community 8 - "numpy"
Cohesion: 0.07
Nodes (20): bar(), blobs(), strokes(), exr(), load(), strip(), place(), raios() (+12 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.12), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "rig.gd"
Cohesion: 0.06
Nodes (39): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+31 more)

### Community 15 - "build"
Cohesion: 0.25
Nodes (19): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+11 more)

### Community 17 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 18 - "real/arena.gd"
Cohesion: 0.16
Nodes (18): brush_(), _drops(), _legs(), ripple(), _snowy(), _splash(), step(), thud() (+10 more)

### Community 19 - "_mount"
Cohesion: 0.12
Nodes (12): _kd(), menu(), sky(), _mount(), neve(), sky(), sky(), _over() (+4 more)

### Community 24 - "build_scene.py"
Cohesion: 0.05
Nodes (35): arch_wall(), bleed(), branch(), go(), column(), disc(), fbm(), fog() (+27 more)

### Community 25 - "clima.gd"
Cohesion: 0.21
Nodes (9): _hour(), aim(), born(), draw(), go(), put(), skip(), state() (+1 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "duel_view.gd"
Cohesion: 0.20
Nodes (20): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+12 more)

### Community 28 - "scenes.py"
Cohesion: 0.15
Nodes (7): capim(), colina(), sky(), _go(), _k(), lirios(), ruinas()

### Community 29 - "contact"
Cohesion: 0.67
Nodes (3): _process(), contact(), part()

### Community 30 - "lugares.gd"
Cohesion: 0.43
Nodes (5): atlas(), info(), now(), tint(), trim()

### Community 31 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 32 - "lugar.py"
Cohesion: 0.10
Nodes (17): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+9 more)

### Community 33 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 34 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 35 - "traje_mundo.py"
Cohesion: 0.10
Nodes (21): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+13 more)

### Community 36 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 37 - "cloth.py"
Cohesion: 0.11
Nodes (19): ao(), closest_weights(), compact(), decimate(), lap(), norms(), read(), rim_smooth() (+11 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.22
Nodes (8): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo, Pano (`real/pano.gd`, `real/shaders/pano.glsl`), Personalização (`real/visual.gd`, `real/pecas.gd`)

### Community 39 - "backdrop.py"
Cohesion: 0.10
Nodes (18): bamboo(), bar(), beam(), fn(), haze(), model(), noise(), pillar() (+10 more)

### Community 41 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 42 - "pessoas.py"
Cohesion: 0.11
Nodes (16): sst(), cheio(), curva(), escultura(), estiliza(), globo(), lacos(), malha() (+8 more)

### Community 43 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 44 - "make"
Cohesion: 0.18
Nodes (9): reflect(), build(), _ground(), tall(), thin(), _tuft(), flat(), make() (+1 more)

### Community 45 - "os"
Cohesion: 0.08
Nodes (7): load(), put(), tang(), tsuba(), acc(), encolhe(), grossa()

### Community 46 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 47 - "dress.py"
Cohesion: 0.09
Nodes (19): load(), mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only() (+11 more)

### Community 48 - "math"
Cohesion: 0.29
Nodes (3): put(), spruce(), stand()

### Community 49 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 50 - "sons_corte.py"
Cohesion: 0.19
Nodes (13): add(), bub(), filt(), grains(), hiss(), save(), T(), thump() (+5 more)

### Community 52 - "unit"
Cohesion: 0.13
Nodes (15): tube(), unit(), barba(), fio(), pele(), Cabeca, corre(), junta() (+7 more)

### Community 53 - "nuvens"
Cohesion: 0.67
Nodes (3): nuvens(), spire(), f()

### Community 54 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 55 - "real/arena.gd"
Cohesion: 0.21
Nodes (12): contact(), _drag(), height(), _look_up(), _process(), _relief(), _sky(), _sun_open() (+4 more)

### Community 56 - "exporta.py"
Cohesion: 0.23
Nodes (6): fio(), fio_dir(), grava(), lods(), quatro(), torce()

## Knowledge Gaps
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.019) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05880665519219736 - nodes in this community are weakly interconnected._
- **Why does `_go()` connect `scenes.py` to `numpy`, `_mount`, `nuvens`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Why does `norms()` connect `cloth.py` to `numpy`, `traje_mundo.py`, `pessoas.py`, `dress.py`, `unit`, `exporta.py`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._