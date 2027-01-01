# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1537 nodes · 3791 edges · 71 communities (54 shown, 17 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 185 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `48ec49bd`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- rig.gd
- build
- Um Golpe
- pano.gd
- view/arena.gd
- build
- visual.gd
- Um Golpe (nome provisório)
- json
- snap.sh
- t.sh
- export.sh
- release.sh
- real/main.gd
- CLAUDE.md
- arsenal.gd
- duel_sim.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- fighter_rig.gd
- tufts.py
- build
- build_scene.py
- real/arena.gd
- cv2
- duel_view.gd
- cloth.py
- exporta.py
- animate
- sst
- clima.gd
- cloth.py
- fino.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- telas.gd
- pessoas.py
- _init
- bot.gd
- boot.gd
- pecas.gd
- maos.py
- Scene
- sys
- sons_passos.py
- Glb
- unit
- corte.gd
- dev_app.gd
- ponte.gd
- _back
- atualiza.gd
- cabeca.py
- espadas.py
- flow.gd
- numpy
- test_touch.gd
- norms
- _dress
- view/fx.gd
- tour.gd
- sakura
- dress.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `unit()` - 34 edges
3. `animate()` - 33 edges
4. `sst()` - 28 edges
5. `build()` - 28 edges
6. `has()` - 24 edges
7. `malha()` - 22 edges
8. `make()` - 21 edges
9. `_sword_part()` - 19 edges
10. `stats()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `tex()` --calls--> `lin()`  [INFERRED]
  tools/real/lugar.py → tools/build_scene.py
- `shade()` --calls--> `unit()`  [INFERRED]
  tools/real/dress.py → tools/real/cloth.py

## Import Cycles
- None detected.

## Communities (71 total, 17 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.06
Nodes (81): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+73 more)

### Community 2 - "rig.gd"
Cohesion: 0.05
Nodes (57): height(), add(), after(), at(), dodge(), _ready(), _at(), _blade() (+49 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "pano.gd"
Cohesion: 0.06
Nodes (41): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+33 more)

### Community 6 - "view/arena.gd"
Cohesion: 0.08
Nodes (24): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+16 more)

### Community 7 - "build"
Cohesion: 0.11
Nodes (26): _air(), _beds(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+18 more)

### Community 8 - "visual.gd"
Cohesion: 0.12
Nodes (31): _along(), bones(), fit(), hang(), _init(), place(), _ready(), _wait() (+23 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "json"
Cohesion: 0.12
Nodes (5): acc(), grossa(), acc(), at_(), back()

### Community 15 - "real/main.gd"
Cohesion: 0.11
Nodes (26): blow(), _loop(), play(), set_ambience(), set_music(), apply(), _beat(), _box() (+18 more)

### Community 17 - "arsenal.gd"
Cohesion: 0.14
Nodes (18): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+10 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.15
Nodes (28): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+20 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (25): add_wound(), _arm(), _child(), _clear(), clear_wounds(), ease_out(), _euler(), _floor() (+17 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "build"
Cohesion: 0.14
Nodes (23): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+15 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "real/arena.gd"
Cohesion: 0.14
Nodes (24): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _sky(), _snowy() (+16 more)

### Community 30 - "cv2"
Cohesion: 0.12
Nodes (12): png(), smooth(), spline(), stroke(), view(), faz(), fecha(), ground() (+4 more)

### Community 31 - "duel_view.gd"
Cohesion: 0.18
Nodes (22): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+14 more)

### Community 32 - "cloth.py"
Cohesion: 0.12
Nodes (11): ao(), closest_weights(), decimate(), lap(), read(), resample(), rim_smooth(), subdiv() (+3 more)

### Community 33 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 34 - "animate"
Cohesion: 0.19
Nodes (21): animate(), _blocking(), _carry(), _cloth(), _dodging(), ease_io(), _feet(), _hurt_body() (+13 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "clima.gd"
Cohesion: 0.16
Nodes (15): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+7 more)

### Community 37 - "cloth.py"
Cohesion: 0.14
Nodes (15): compact(), simulate(), smooth(), sst(), tris(), bodypart(), twist(), encolhe() (+7 more)

### Community 38 - "fino.gd"
Cohesion: 0.28
Nodes (19): _config(), _head(), _home(), _look(), open(), _soon(), _tap(), _train() (+11 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (32): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+24 more)

### Community 41 - "telas.gd"
Cohesion: 0.24
Nodes (15): _blade_off(), _blade_on(), _dress(), _dye(), _fill(), _num(), _pick(), _place_blade() (+7 more)

### Community 42 - "pessoas.py"
Cohesion: 0.10
Nodes (16): load(), cheio(), curva(), escultura(), estiliza(), globo(), lacos(), malha() (+8 more)

### Community 43 - "_init"
Cohesion: 0.30
Nodes (12): pack(), step(), balance(), bd(), duel(), fresh(), _init(), levels() (+4 more)

### Community 44 - "bot.gd"
Cohesion: 0.24
Nodes (10): _attack(), _choose_defense(), think(), distance(), grazes(), reach_of(), threat(), _ready() (+2 more)

### Community 45 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 46 - "pecas.gd"
Cohesion: 0.28
Nodes (11): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+3 more)

### Community 47 - "maos.py"
Cohesion: 0.05
Nodes (28): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+20 more)

### Community 49 - "sys"
Cohesion: 0.10
Nodes (4): exr(), load(), strip(), lay()

### Community 50 - "sons_passos.py"
Cohesion: 0.07
Nodes (36): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+28 more)

### Community 52 - "unit"
Cohesion: 0.16
Nodes (15): unit(), afina(), barba(), fio(), pele(), corre(), junta(), junto() (+7 more)

### Community 53 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 54 - "dev_app.gd"
Cohesion: 0.35
Nodes (9): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+1 more)

### Community 55 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 56 - "_back"
Cohesion: 0.28
Nodes (6): _back(), _bridge(), _cells(), _quad(), _water(), tex()

### Community 57 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 59 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 60 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 62 - "numpy"
Cohesion: 0.14
Nodes (22): bar(), blobs(), strokes(), place(), raios(), shade(), drops(), filt() (+14 more)

### Community 63 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 64 - "norms"
Cohesion: 0.29
Nodes (3): norms(), Cabeca, fecha()

### Community 66 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 68 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 73 - "dress.py"
Cohesion: 0.10
Nodes (14): mhclo(), join(), ribbon(), spline(), belt(), body_only(), bone(), bow() (+6 more)

## Knowledge Gaps
- **17 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `sons_passos.py`, `numpy`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06245710363761153 - nodes in this community are weakly interconnected._
- **Why does `hit()` connect `sst` to `cloth.py`, `unit`, `numpy`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.052313883299798795 - nodes in this community are weakly interconnected._
- **Why does `sst()` connect `cloth.py` to `cloth.py`, `exporta.py`, `sst`, `backdrop.py`, `pessoas.py`, `unit`, `numpy`, `dress.py`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._