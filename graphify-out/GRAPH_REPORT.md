# Graph Report - jogo1v1  (2027-01-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1842 nodes · 4607 edges · 81 communities (63 shown, 18 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 208 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `76b41de9`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- telas.gd
- build
- Um Golpe
- real/main.gd
- fighter_rig.gd
- build
- rig.gd
- Um Golpe (nome provisório)
- fundos_020.py
- snap.sh
- t.sh
- export.sh
- release.sh
- arsenal.gd
- CLAUDE.md
- duel_sim.gd
- real/arena.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- som.py
- tufts.py
- numpy
- build_scene.py
- duel_view.gd
- build
- view/arena.gd
- bot.gd
- cloth.py
- has
- sst
- duel.gd
- Imagem realista: o que cada técnica pedida virou
- dress.py
- backdrop.py
- Jogo realista (ramo `realista`)
- pano.gd
- visual.gd
- clima.gd
- _back
- pecas.gd
- presa.gd
- maos.py
- pessoas
- caixas
- lugar.py
- Glb
- unit
- lugares.gd
- golpes.gd
- sys
- trapos.gd
- Scene
- cabeca.py
- corte.gd
- rosto.gd
- start
- exporta.py
- ponte.gd
- touch.gd
- real/fx.gd
- flow.gd
- test_modos.gd
- test_touch.gd
- dodge
- dev_bench.gd
- placas.gd
- sonda.gd
- sons_luta.py
- dev_shot.gd
- fios.gd
- acacia
- sakura
- rostos.py
- espadas.py
- numpy

## God Nodes (most connected - your core abstractions)
1. `has()` - 43 edges
2. `build()` - 41 edges
3. `unit()` - 37 edges
4. `animate()` - 36 edges
5. `sst()` - 31 edges
6. `build()` - 28 edges
7. `obj()` - 26 edges
8. `norms()` - 23 edges
9. `make()` - 23 edges
10. `malha()` - 22 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe` --references--> `bigode()`  [INFERRED]
  design/render.md → tools/real/correntes.py
- `Som do corpo e do lugar (0.19)` --references--> `cena()`  [INFERRED]
  design/render.md → tools/slim.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd

## Import Cycles
- None detected.

## Communities (81 total, 18 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.06
Nodes (88): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+80 more)

### Community 2 - "telas.gd"
Cohesion: 0.07
Nodes (76): _area(), _blade_off(), _blade_on(), _cards(), _chips(), _dress(), _dyes(), _fill() (+68 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "real/main.gd"
Cohesion: 0.05
Nodes (62): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+54 more)

### Community 6 - "fighter_rig.gd"
Cohesion: 0.08
Nodes (53): after(), empty(), freed(), _winning(), add_wound(), _after_hit(), animate(), _arm() (+45 more)

### Community 7 - "build"
Cohesion: 0.07
Nodes (35): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+27 more)

### Community 8 - "rig.gd"
Cohesion: 0.09
Nodes (34): add_wound(), _arm(), bone_xf(), _clear(), _cloth(), cloth_points(), _corner(), cut_at() (+26 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.09
Nodes (15): bar(), barril(), caixote(), coluna(), corda(), fn(), junta(), milho() (+7 more)

### Community 15 - "arsenal.gd"
Cohesion: 0.10
Nodes (24): load_all(), animate(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+16 more)

### Community 17 - "duel_sim.gd"
Cohesion: 0.13
Nodes (32): _ready(), reset(), _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block() (+24 more)

### Community 18 - "real/arena.gd"
Cohesion: 0.11
Nodes (30): breeze_at(), brush_(), contact(), _drag(), _drops(), height(), _legs(), _look_up() (+22 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "som.py"
Cohesion: 0.20
Nodes (15): band(), j(), layer(), level(), load(), mix(), pick(), save() (+7 more)

### Community 26 - "tufts.py"
Cohesion: 0.12
Nodes (21): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+13 more)

### Community 27 - "numpy"
Cohesion: 0.08
Nodes (21): load(), cheio(), curva(), escultura(), estiliza(), globo(), malha(), mapa() (+13 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "duel_view.gd"
Cohesion: 0.13
Nodes (29): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+21 more)

### Community 30 - "build"
Cohesion: 0.12
Nodes (20): _air(), _beds(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+12 more)

### Community 31 - "view/arena.gd"
Cohesion: 0.11
Nodes (16): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+8 more)

### Community 32 - "bot.gd"
Cohesion: 0.16
Nodes (19): _attack(), _choose_defense(), think(), distance(), grazes(), pack(), reach_of(), threat() (+11 more)

### Community 33 - "cloth.py"
Cohesion: 0.11
Nodes (18): ao(), closest_weights(), compact(), decimate(), lap(), norms(), read(), rim_smooth() (+10 more)

### Community 34 - "has"
Cohesion: 0.15
Nodes (22): _along(), bones(), fit(), hang(), _init(), place(), has(), cloth() (+14 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "duel.gd"
Cohesion: 0.21
Nodes (18): _air(), _bleed(), _blood(), _breathe(), _cut_snd(), _event(), _open(), _pry() (+10 more)

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.07
Nodes (25): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+17 more)

### Community 38 - "dress.py"
Cohesion: 0.07
Nodes (18): mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only(), bone() (+10 more)

### Community 39 - "backdrop.py"
Cohesion: 0.09
Nodes (19): clara(), fn(), haze(), model(), noise(), pedras(), pico(), plain() (+11 more)

### Community 41 - "pano.gd"
Cohesion: 0.18
Nodes (15): _ready(), can(), _falls(), feed(), _free_all(), _go(), mark(), _mat() (+7 more)

### Community 42 - "visual.gd"
Cohesion: 0.25
Nodes (12): _jobs(), _ready(), _cam(), _ready(), _ready(), _wait(), _ready(), base() (+4 more)

### Community 43 - "clima.gd"
Cohesion: 0.20
Nodes (10): _hour(), aim(), born(), draw(), go(), put(), skip(), state() (+2 more)

### Community 44 - "_back"
Cohesion: 0.17
Nodes (9): _back(), _bridge(), _cells(), _quad(), _water(), tex(), _leaf(), _process() (+1 more)

### Community 45 - "pecas.gd"
Cohesion: 0.26
Nodes (12): _arrays(), _band(), _faces(), _fit(), hair(), _load(), _open(), pessoa() (+4 more)

### Community 46 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 47 - "maos.py"
Cohesion: 0.10
Nodes (9): aberta(), meu(), cabo(), Mao, molda(), norms_dedo(), sdf(), f() (+1 more)

### Community 48 - "pessoas"
Cohesion: 0.26
Nodes (10): apply(), hit(), _mola(), _side(), pessoas(), skin(), _init(), _need() (+2 more)

### Community 49 - "caixas"
Cohesion: 0.10
Nodes (14): bamboo(), caixas(), casa(), casbah(), muro(), palmeira(), pillar(), poste() (+6 more)

### Community 50 - "lugar.py"
Cohesion: 0.08
Nodes (32): spread(), disc(), noise(), nz(), over(), tex(), tint(), alto() (+24 more)

### Community 52 - "unit"
Cohesion: 0.13
Nodes (19): sst(), tube(), unit(), afina(), barba(), fio(), pele(), corre() (+11 more)

### Community 53 - "lugares.gd"
Cohesion: 0.27
Nodes (9): astc(), img(), atlas(), now(), tint(), trim(), wet(), code() (+1 more)

### Community 54 - "golpes.gd"
Cohesion: 0.29
Nodes (12): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+4 more)

### Community 55 - "sys"
Cohesion: 0.05
Nodes (11): exr(), load(), acc(), encolhe(), grossa(), acc(), at_(), back() (+3 more)

### Community 56 - "trapos.gd"
Cohesion: 0.29
Nodes (10): clear(), _draw(), _free(), _mat(), _move(), _new_mat(), _piece(), step() (+2 more)

### Community 59 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 60 - "rosto.gd"
Cohesion: 0.21
Nodes (8): hold_hit(), struck(), _blink(), flinch(), _gaze(), hurt(), _mood(), step()

### Community 61 - "start"
Cohesion: 0.24
Nodes (9): probe(), twins(), _ready(), _ready(), _cast(), recast(), start(), _sync() (+1 more)

### Community 62 - "exporta.py"
Cohesion: 0.19
Nodes (7): fio(), grava(), lods(), passo(), quatro(), torce(), fio_dir()

### Community 63 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 64 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 65 - "real/fx.gd"
Cohesion: 0.31
Nodes (5): chaff(), _one(), _ready(), spat(), step()

### Community 66 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 67 - "test_modos.gd"
Cohesion: 0.57
Nodes (6): sword(), _check(), _fight(), _initialize(), _strike(), _wait()

### Community 68 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 69 - "dodge"
Cohesion: 0.33
Nodes (6): add(), at(), dodge(), _dodging(), _free(), _life()

### Community 70 - "dev_bench.gd"
Cohesion: 0.73
Nodes (5): _cpu(), _one(), _parts(), _ready(), _time()

### Community 71 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 74 - "dev_shot.gd"
Cohesion: 0.67
Nodes (3): _process(), _ready(), _shoot()

### Community 80 - "rostos.py"
Cohesion: 0.13
Nodes (13): lacos(), selecao(), alvo(), boca(), bordas(), formas(), pisca(), volta() (+5 more)

### Community 83 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 91 - "numpy"
Cohesion: 0.06
Nodes (46): 0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe, blobs(), strokes(), strip(), barba(), bigode(), cabelo(), cauda() (+38 more)

## Knowledge Gaps
- **18 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `lugar.py`, `numpy`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.057076295864880604 - nodes in this community are weakly interconnected._
- **Why does `has()` connect `has` to `game/main.gd`, `telas.gd`, `real/main.gd`, `rig.gd`, `real/arena.gd`, `build`, `pano.gd`, `_back`, `lugares.gd`, `start`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `telas.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0671484492622704 - nodes in this community are weakly interconnected._
- **Why does `obj()` connect `caixas` to `fundos_020.py`, `cloth.py`, `backdrop.py`, `acacia`, `numpy`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._