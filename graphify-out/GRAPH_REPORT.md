# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1516 nodes · 3737 edges · 66 communities (49 shown, 17 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 185 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `32bd10c2`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- duel_sim.gd
- build
- Um Golpe
- pano.gd
- rig.gd
- fighter_rig.gd
- view/arena.gd
- Um Golpe (nome provisório)
- json
- snap.sh
- t.sh
- export.sh
- release.sh
- arsenal.gd
- CLAUDE.md
- build
- real/arena.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- build
- tufts.py
- real/main.gd
- build_scene.py
- duel_view.gd
- cv2
- fino.gd
- Scene
- exporta.py
- visual.gd
- sst
- clima.gd
- cloth.py
- telas.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- boot.gd
- pessoas.py
- setup
- corte.gd
- norms
- ponte.gd
- maos.py
- _back
- sys
- sons_passos.py
- Glb
- unit
- atualiza.gd
- lugares.gd
- flow.gd
- test_touch.gd
- test_telas.gd
- cabeca.py
- trail.gd
- sakura
- numpy
- espadas.py
- os
- dress.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `unit()` - 34 edges
3. `animate()` - 30 edges
4. `sst()` - 28 edges
5. `build()` - 28 edges
6. `has()` - 24 edges
7. `malha()` - 22 edges
8. `make()` - 21 edges
9. `_sword_part()` - 19 edges
10. `stats()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `_ready()` --calls--> `impact()`  [EXTRACTED]
  tools/dev/poses.gd → view/fighter_rig.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py

## Import Cycles
- None detected.

## Communities (66 total, 17 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (73): _loop(), play(), refresh(), set_ambience(), set_music(), heap(), mark(), _notification() (+65 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.06
Nodes (65): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+57 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "pano.gd"
Cohesion: 0.05
Nodes (50): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+42 more)

### Community 6 - "rig.gd"
Cohesion: 0.06
Nodes (49): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+41 more)

### Community 7 - "fighter_rig.gd"
Cohesion: 0.09
Nodes (45): add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds(), _cloth() (+37 more)

### Community 8 - "view/arena.gd"
Cohesion: 0.08
Nodes (25): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+17 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "json"
Cohesion: 0.11
Nodes (6): acc(), encolhe(), grossa(), acc(), at_(), back()

### Community 15 - "arsenal.gd"
Cohesion: 0.10
Nodes (24): load_all(), animate(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+16 more)

### Community 17 - "build"
Cohesion: 0.14
Nodes (21): _air(), _beds(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+13 more)

### Community 18 - "real/arena.gd"
Cohesion: 0.13
Nodes (26): brush_(), contact(), _drag(), _drops(), height(), _legs(), _relief(), ripple() (+18 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "build"
Cohesion: 0.14
Nodes (23): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+15 more)

### Community 26 - "tufts.py"
Cohesion: 0.08
Nodes (31): Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`) (+23 more)

### Community 27 - "real/main.gd"
Cohesion: 0.14
Nodes (22): blow(), apply(), _beat(), _box(), _clear(), _cut(), fight(), _govern() (+14 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "duel_view.gd"
Cohesion: 0.16
Nodes (23): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+15 more)

### Community 30 - "cv2"
Cohesion: 0.12
Nodes (12): png(), smooth(), spline(), stroke(), view(), faz(), fecha(), ground() (+4 more)

### Community 31 - "fino.gd"
Cohesion: 0.28
Nodes (19): _config(), _head(), _home(), _look(), open(), _soon(), _tap(), _train() (+11 more)

### Community 33 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 34 - "visual.gd"
Cohesion: 0.25
Nodes (15): _ready(), _wait(), _ready(), dress(), base(), beards(), build(), fix() (+7 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (19): caster(), hit(), resample(), ringpath(), borda(), casca(), sola(), collar() (+11 more)

### Community 36 - "clima.gd"
Cohesion: 0.18
Nodes (13): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+5 more)

### Community 37 - "cloth.py"
Cohesion: 0.11
Nodes (18): closest_weights(), compact(), decimate(), lap(), read(), rim_smooth(), simulate(), smooth() (+10 more)

### Community 38 - "telas.gd"
Cohesion: 0.24
Nodes (15): _blade_off(), _blade_on(), _dress(), _dye(), _fill(), _num(), _pick(), _place_blade() (+7 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (32): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+24 more)

### Community 41 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 42 - "pessoas.py"
Cohesion: 0.10
Nodes (18): sst(), twist(), fita(), cheio(), curva(), escultura(), estiliza(), globo() (+10 more)

### Community 43 - "setup"
Cohesion: 0.24
Nodes (12): _along(), bones(), fit(), hang(), _init(), place(), molde(), setup() (+4 more)

### Community 44 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 45 - "norms"
Cohesion: 0.18
Nodes (5): charts(), norms(), triplano(), Cabeca, fecha()

### Community 46 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 47 - "maos.py"
Cohesion: 0.08
Nodes (15): aberta(), meu(), cabo(), Mao, molda(), norms_dedo(), pega(), _pega() (+7 more)

### Community 48 - "_back"
Cohesion: 0.28
Nodes (6): _back(), _bridge(), _cells(), _quad(), _water(), tex()

### Community 49 - "sys"
Cohesion: 0.09
Nodes (4): exr(), load(), strip(), lay()

### Community 50 - "sons_passos.py"
Cohesion: 0.06
Nodes (38): spread(), add(), disc(), noise(), nz(), over(), tex(), tint() (+30 more)

### Community 52 - "unit"
Cohesion: 0.13
Nodes (18): ao(), tube(), unit(), shade(), afina(), barba(), fio(), pele() (+10 more)

### Community 53 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 54 - "lugares.gd"
Cohesion: 0.36
Nodes (6): astc(), img(), atlas(), now(), tint(), trim()

### Community 55 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 56 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 57 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 62 - "numpy"
Cohesion: 0.14
Nodes (22): bar(), blobs(), strokes(), place(), raios(), shade(), drops(), filt() (+14 more)

### Community 66 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 73 - "dress.py"
Cohesion: 0.16
Nodes (13): mhclo(), join(), ribbon(), belt(), body_only(), bone(), bow(), fitted() (+5 more)

## Knowledge Gaps
- **17 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `sons_passos.py`, `numpy`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.07699089039083162 - nodes in this community are weakly interconnected._
- **Why does `Scene` connect `Scene` to `.__init__`, `build_scene.py`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.055379746835443035 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `view/arena.gd` to `arsenal.gd`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._