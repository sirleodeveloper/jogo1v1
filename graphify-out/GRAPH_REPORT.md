# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1600 nodes · 3966 edges · 85 communities (66 shown, 19 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 176 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `48742f10`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- duel.gd
- build
- Um Golpe
- arsenal.gd
- real/main.gd
- fighter_rig.gd
- has
- Um Golpe (nome provisório)
- real/arena.gd
- snap.sh
- t.sh
- export.sh
- release.sh
- duel_sim.gd
- CLAUDE.md
- Imagem realista: o que cada técnica pedida virou
- rig.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- sons_luta.py
- tufts.py
- pessoas.py
- build_scene.py
- golpes.gd
- cv2
- view/arena.gd
- duel_view.gd
- sys
- fino.gd
- sst
- visual.gd
- animate
- dress
- backdrop.py
- Jogo realista (ramo `realista`)
- telas.gd
- cloth.py
- dress.py
- make
- clima.gd
- pad.gd
- maos.py
- Scene
- _init
- lugar.py
- Glb
- unit
- exporta.py
- presa.gd
- boot.gd
- lugares.gd
- build
- cabeca.py
- corte.gd
- setup
- _paint_cuts
- dev_app.gd
- _ready
- bot.gd
- touch.gd
- ponte.gd
- _corner
- _back
- atualiza.gd
- sakura
- gaiola.py
- flow.gd
- hud.gd
- test_touch.gd
- placas.gd
- _dress
- view/fx.gd
- test_telas.gd
- tour.gd
- contact
- stress.gd
- traje_japao.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `animate()` - 36 edges
3. `unit()` - 34 edges
4. `has()` - 29 edges
5. `sst()` - 28 edges
6. `build()` - 28 edges
7. `malha()` - 22 edges
8. `make()` - 22 edges
9. `_sword_part()` - 19 edges
10. `stats()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `collar()` --calls--> `hit()`  [INFERRED]
  tools/real/traje_japao.py → tools/real/cloth.py
- `shade()` --calls--> `unit()`  [INFERRED]
  tools/real/dress.py → tools/real/cloth.py

## Import Cycles
- None detected.

## Communities (85 total, 19 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (69): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+61 more)

### Community 2 - "duel.gd"
Cohesion: 0.05
Nodes (56): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+48 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "arsenal.gd"
Cohesion: 0.12
Nodes (21): load_all(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready(), _initialize() (+13 more)

### Community 6 - "real/main.gd"
Cohesion: 0.11
Nodes (25): blow(), _loop(), play(), set_ambience(), set_music(), apply(), _beat(), _box() (+17 more)

### Community 7 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (27): add_wound(), _arm(), _child(), _clear(), clear_wounds(), _cloth(), _euler(), _feet() (+19 more)

### Community 8 - "has"
Cohesion: 0.12
Nodes (23): _air(), _beds(), _blades(), build(), _dust_(), _field(), _flare(), _ground_() (+15 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "real/arena.gd"
Cohesion: 0.14
Nodes (25): brush_(), contact(), _drag(), _drops(), _legs(), _look_up(), _process(), ripple() (+17 more)

### Community 15 - "duel_sim.gd"
Cohesion: 0.17
Nodes (25): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+17 more)

### Community 17 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.08
Nodes (21): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+13 more)

### Community 18 - "rig.gd"
Cohesion: 0.14
Nodes (18): height(), _arm(), _clear(), _cloth(), _floor(), _foot_yaw(), _free(), _grip_arm() (+10 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "sons_luta.py"
Cohesion: 0.08
Nodes (40): nz(), add(), bub(), filt(), grains(), hiss(), novos(), save() (+32 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "pessoas.py"
Cohesion: 0.10
Nodes (19): bar(), blobs(), strokes(), strip(), cheio(), curva(), escultura(), estiliza() (+11 more)

### Community 28 - "build_scene.py"
Cohesion: 0.11
Nodes (17): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+9 more)

### Community 29 - "golpes.gd"
Cohesion: 0.15
Nodes (21): add(), at(), dodge(), _at(), _blade(), hermite(), pose(), _quats() (+13 more)

### Community 30 - "cv2"
Cohesion: 0.08
Nodes (12): png(), smooth(), spline(), stroke(), view(), faz(), fecha(), ground() (+4 more)

### Community 31 - "view/arena.gd"
Cohesion: 0.14
Nodes (12): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+4 more)

### Community 32 - "duel_view.gd"
Cohesion: 0.18
Nodes (22): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+14 more)

### Community 33 - "sys"
Cohesion: 0.06
Nodes (13): exr(), load(), load(), put(), tang(), tsuba(), place(), raios() (+5 more)

### Community 34 - "fino.gd"
Cohesion: 0.28
Nodes (19): _config(), _head(), _home(), _look(), open(), _soon(), _tap(), _train() (+11 more)

### Community 35 - "sst"
Cohesion: 0.10
Nodes (21): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+13 more)

### Community 36 - "visual.gd"
Cohesion: 0.24
Nodes (16): draw(), _cam(), _ready(), _ready(), _wait(), _ready(), fight(), base() (+8 more)

### Community 37 - "animate"
Cohesion: 0.20
Nodes (18): after(), empty(), freed(), _after_hit(), animate(), _blocking(), _carry(), _dodging() (+10 more)

### Community 38 - "dress"
Cohesion: 0.20
Nodes (15): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+7 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "telas.gd"
Cohesion: 0.24
Nodes (15): _blade_off(), _blade_on(), _dress(), _dye(), _fill(), _num(), _pick(), _place_blade() (+7 more)

### Community 42 - "cloth.py"
Cohesion: 0.10
Nodes (18): ao(), closest_weights(), compact(), decimate(), lap(), read(), rim_smooth(), simulate() (+10 more)

### Community 43 - "dress.py"
Cohesion: 0.09
Nodes (19): load(), mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only() (+11 more)

### Community 44 - "make"
Cohesion: 0.18
Nodes (9): reflect(), build(), _ground(), tall(), thin(), _tuft(), flat(), make() (+1 more)

### Community 45 - "clima.gd"
Cohesion: 0.21
Nodes (10): _hour(), aim(), born(), go(), put(), skip(), state(), step() (+2 more)

### Community 46 - "pad.gd"
Cohesion: 0.21
Nodes (12): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), any(), decode() (+4 more)

### Community 47 - "maos.py"
Cohesion: 0.11
Nodes (8): aberta(), meu(), cabo(), Mao, molda(), sdf(), f(), uma()

### Community 49 - "_init"
Cohesion: 0.29
Nodes (13): _read_input(), setup(), _start_round(), step(), balance(), bd(), duel(), fresh() (+5 more)

### Community 50 - "lugar.py"
Cohesion: 0.10
Nodes (17): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+9 more)

### Community 52 - "unit"
Cohesion: 0.11
Nodes (21): norms(), sst(), unit(), norms_dedo(), afina(), barba(), fio(), pele() (+13 more)

### Community 53 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 54 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 55 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 56 - "lugares.gd"
Cohesion: 0.27
Nodes (9): astc(), img(), atlas(), now(), tint(), trim(), wet(), code() (+1 more)

### Community 57 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 59 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 60 - "setup"
Cohesion: 0.29
Nodes (10): _along(), bones(), fit(), hang(), _init(), molde(), setup(), _springs() (+2 more)

### Community 61 - "_paint_cuts"
Cohesion: 0.22
Nodes (11): place(), add_wound(), bone_xf(), cloth_points(), cut_at(), _paint_cuts(), scratch(), _seat_cut() (+3 more)

### Community 62 - "dev_app.gd"
Cohesion: 0.35
Nodes (9): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+1 more)

### Community 63 - "_ready"
Cohesion: 0.22
Nodes (8): _ready(), animate(), hold_hit(), reset(), phase(), deep(), _initialize(), _initialize()

### Community 64 - "bot.gd"
Cohesion: 0.33
Nodes (8): _attack(), _choose_defense(), think(), distance(), grazes(), reach_of(), threat(), _train_bot()

### Community 65 - "touch.gd"
Cohesion: 0.27
Nodes (9): pack(), _draw(), _input(), layout(), read(), _ready(), stick(), _sword() (+1 more)

### Community 66 - "ponte.gd"
Cohesion: 0.36
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 67 - "_corner"
Cohesion: 0.24
Nodes (10): _corner(), _fingers(), _grasp(), _hands(), maos(), _quats(), _seat(), _sleeve() (+2 more)

### Community 68 - "_back"
Cohesion: 0.28
Nodes (6): _back(), _bridge(), _cells(), _quad(), _water(), tex()

### Community 69 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 71 - "gaiola.py"
Cohesion: 0.25
Nodes (3): acc(), encolhe(), grossa()

### Community 72 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 73 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

### Community 74 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 75 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 77 - "view/fx.gd"
Cohesion: 0.47
Nodes (4): _make(), _ready(), stain(), step()

### Community 78 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 80 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 81 - "contact"
Cohesion: 0.67
Nodes (3): _process(), contact(), part()

## Knowledge Gaps
- **19 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `pessoas.py`, `lugar.py`?**
  _High betweenness centrality (0.018) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08441558441558442 - nodes in this community are weakly interconnected._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `duel.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0528169014084507 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._
- **Should `arsenal.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.11587301587301588 - nodes in this community are weakly interconnected._