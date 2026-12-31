# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 57 files · ~72,746 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 152 file(s) not represented in the graph (top: .gd 77, .gdshader 38, .tscn 23)
- WARNING: 152 of 209 files seen (73%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1169 nodes · 2847 edges · 62 communities (48 shown, 14 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 127 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1e9e3101`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- duel_sim.gd
- game/main.gd
- build
- Um Golpe
- fighter_rig.gd
- build
- rig.gd
- sys
- Um Golpe (nome provisório)
- numpy
- snap.sh
- t.sh
- export.sh
- release.sh
- duel_view.gd
- CLAUDE.md
- view/arena.gd
- real/main.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- duel.gd
- tufts.py
- pano.gd
- real/arena.gd
- pad.gd
- clima.gd
- contact
- field.py
- Scene
- boot.gd
- corte.gd
- build
- cloth.py
- Imagem realista: o que cada técnica pedida virou
- backdrop.py
- Jogo realista (ramo `realista`)
- numpy
- pelo.py
- lugares.gd
- ponte.gd
- cv2
- atualiza.gd
- dev_app.gd
- cloth.py
- duel.gd
- sons_corte.py
- make
- flow.gd
- json
- lugar.py
- dev_bench.gd
- Glb
- real/arena.gd
- engrave.gd
- view/fx.gd
- stress.gd

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 30 edges
3. `build()` - 25 edges
4. `make()` - 20 edges
5. `_sword_part()` - 19 edges
6. `_init()` - 18 edges
7. `look_screen()` - 17 edges
8. `label()` - 17 edges
9. `kosode()` - 16 edges
10. `default_sword()` - 16 edges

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

## Communities (62 total, 14 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.27
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "duel_sim.gd"
Cohesion: 0.05
Nodes (68): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+60 more)

### Community 2 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (63): load_all(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+55 more)

### Community 6 - "build"
Cohesion: 0.25
Nodes (19): _air(), _back(), _blades(), _bridge(), build(), _dust_(), _field(), _flare() (+11 more)

### Community 7 - "rig.gd"
Cohesion: 0.09
Nodes (24): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+16 more)

### Community 8 - "sys"
Cohesion: 0.11
Nodes (6): exr(), place(), raios(), shade(), shot(), lay()

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.11), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "numpy"
Cohesion: 0.10
Nodes (20): bleed(), puffs(), rough(), save(), bar(), blobs(), strokes(), fn() (+12 more)

### Community 15 - "duel_view.gd"
Cohesion: 0.19
Nodes (21): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+13 more)

### Community 17 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 18 - "real/main.gd"
Cohesion: 0.23
Nodes (19): apply(), _beat(), _box(), _btn(), _clear(), _cut(), fight(), _govern() (+11 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "duel.gd"
Cohesion: 0.20
Nodes (8): twins(), _ready(), _ready(), _process(), _ready(), _shoot(), start(), can()

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "pano.gd"
Cohesion: 0.18
Nodes (13): _ready(), _sync(), _falls(), feed(), _go(), mark(), _mat(), _notification() (+5 more)

### Community 28 - "real/arena.gd"
Cohesion: 0.16
Nodes (18): brush_(), _drops(), _legs(), ripple(), _snowy(), _splash(), step(), thud() (+10 more)

### Community 29 - "pad.gd"
Cohesion: 0.31
Nodes (7): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), encode()

### Community 30 - "clima.gd"
Cohesion: 0.23
Nodes (9): _hour(), aim(), born(), go(), names(), put(), skip(), state() (+1 more)

### Community 31 - "contact"
Cohesion: 0.67
Nodes (3): _process(), contact(), part()

### Community 32 - "field.py"
Cohesion: 0.14
Nodes (8): disc(), noise(), nz(), over(), tex(), tint(), cores(), tapete()

### Community 34 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 35 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 36 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 37 - "cloth.py"
Cohesion: 0.13
Nodes (18): compact(), norms(), sst(), tris(), body_only(), bodypart(), fitted(), full() (+10 more)

### Community 38 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.25
Nodes (7): Atualização direta, Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Pano (`real/pano.gd`, `real/shaders/pano.glsl`), Personalização (`real/visual.gd`, `real/pecas.gd`)

### Community 39 - "backdrop.py"
Cohesion: 0.10
Nodes (17): bamboo(), bar(), beam(), haze(), model(), pillar(), plain(), put() (+9 more)

### Community 41 - "numpy"
Cohesion: 0.19
Nodes (12): disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint(), ray() (+4 more)

### Community 42 - "pelo.py"
Cohesion: 0.10
Nodes (4): mhclo(), load(), caster(), image()

### Community 43 - "lugares.gd"
Cohesion: 0.43
Nodes (5): atlas(), info(), now(), tint(), trim()

### Community 44 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 45 - "cv2"
Cohesion: 0.14
Nodes (10): png(), smooth(), spline(), stroke(), view(), ground(), pack(), rgba() (+2 more)

### Community 46 - "atualiza.gd"
Cohesion: 0.42
Nodes (8): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep(), title()

### Community 47 - "dev_app.gd"
Cohesion: 0.42
Nodes (7): _ok(), _photo(), _photos(), _ready(), _wait(), _ready(), setup()

### Community 48 - "cloth.py"
Cohesion: 0.09
Nodes (19): ao(), charts(), closest_weights(), decimate(), hit(), join(), lap(), resample() (+11 more)

### Community 49 - "duel.gd"
Cohesion: 0.17
Nodes (11): _blood(), _event(), _snd(), _sparks(), burst(), chaff(), _one(), _ready() (+3 more)

### Community 50 - "sons_corte.py"
Cohesion: 0.19
Nodes (14): add(), add(), bub(), filt(), grains(), hiss(), save(), T() (+6 more)

### Community 51 - "make"
Cohesion: 0.18
Nodes (9): reflect(), build(), _ground(), tall(), thin(), _tuft(), flat(), make() (+1 more)

### Community 52 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 53 - "json"
Cohesion: 0.12
Nodes (4): load(), put(), tang(), tsuba()

### Community 54 - "lugar.py"
Cohesion: 0.24
Nodes (10): spread(), at(), campina(), leaves(), noise(), nz(), put(), sow() (+2 more)

### Community 55 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 57 - "real/arena.gd"
Cohesion: 0.21
Nodes (12): contact(), _drag(), height(), _look_up(), _process(), _relief(), _sky(), _sun_open() (+4 more)

### Community 59 - "engrave.gd"
Cohesion: 0.60
Nodes (5): any(), decode(), paint(), preset(), texture()

### Community 60 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

## Knowledge Gaps
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.05220883534136546 - nodes in this community are weakly interconnected._
- **Why does `capim()` connect `math` to `backdrop.py`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `numpy`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._