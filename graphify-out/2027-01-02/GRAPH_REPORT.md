# Graph Report - jogo1v1  (2027-01-02)

## Corpus Check
- 76 files · ~127,937 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 176 file(s) not represented in the graph (top: .gd 96, .gdshader 38, .tscn 25)
- WARNING: 176 of 252 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1794 nodes · 4506 edges · 90 communities (72 shown, 18 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 208 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `957828cb`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- numpy
- build
- Um Golpe
- fighter_rig.gd
- telas.gd
- arsenal.gd
- rig.gd
- Um Golpe (nome provisório)
- fundos_020.py
- snap.sh
- t.sh
- export.sh
- release.sh
- visual.gd
- CLAUDE.md
- duel_view.gd
- build
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- subprocess
- tufts.py
- numpy
- build_scene.py
- obj
- vida.py
- duel_sim.gd
- real/main.gd
- cloth.py
- build
- sst
- gaiola.py
- Imagem realista: o que cada técnica pedida virou
- _sword_part
- backdrop.py
- Jogo realista (ramo `realista`)
- real/arena.gd
- thud
- view/arena.gd
- label
- dress
- duel.gd
- maos.py
- atualiza.gd
- caixas
- lugar.py
- Glb
- unit
- pano.gd
- plain
- sys
- has
- Scene
- cabeca.py
- _result
- pecas.gd
- presa.gd
- exporta.py
- reacao.gd
- test_modos.gd
- boot.gd
- _init
- _paint_cuts
- rearm
- diary.gd
- height
- audio.gd
- corte.gd
- _ready
- pace.gd
- sakura
- acacia
- touch.gd
- ponte.gd
- rosto.gd
- bot.gd
- flow.gd
- hud.gd
- test_touch.gd
- traje_japao.py
- placas.gd
- test_telas.gd
- fios.gd
- tour.gd
- correntes.py

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `unit()` - 37 edges
3. `has()` - 37 edges
4. `animate()` - 36 edges
5. `sst()` - 31 edges
6. `build()` - 27 edges
7. `obj()` - 26 edges
8. `norms()` - 23 edges
9. `make()` - 22 edges
10. `malha()` - 22 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe` --references--> `bigode()`  [INFERRED]
  design/render.md → tools/real/correntes.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `Som do corpo e do lugar (0.19)` --references--> `cena()`  [INFERRED]
  design/render.md → tools/slim.py
- `menu()` --calls--> `entry()`  [EXTRACTED]
  game/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (90 total, 18 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.26
Nodes (27): _beside(), _btn(), _clear_ui(), _clear_world(), crash_report(), _empty(), forge(), _header() (+19 more)

### Community 2 - "numpy"
Cohesion: 0.09
Nodes (16): blobs(), strokes(), load(), strip(), png(), smooth(), spline(), stroke() (+8 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "fighter_rig.gd"
Cohesion: 0.06
Nodes (67): add(), after(), at(), dodge(), empty(), freed(), _at(), _blade() (+59 more)

### Community 6 - "telas.gd"
Cohesion: 0.18
Nodes (25): back(), _blade_off(), _blade_on(), _choose(), _done(), _dress(), _dye(), _head() (+17 more)

### Community 7 - "arsenal.gd"
Cohesion: 0.12
Nodes (22): load_all(), _alive(), animate(), default_look(), default_sword(), fix(), migrate_look(), stats() (+14 more)

### Community 8 - "rig.gd"
Cohesion: 0.12
Nodes (19): place(), _arm(), bone_xf(), _clear(), cut_at(), _free(), _grip_arm(), _hold() (+11 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "fundos_020.py"
Cohesion: 0.15
Nodes (10): bar(), barril(), corda(), fn(), junta(), milho(), pano(), pau() (+2 more)

### Community 15 - "visual.gd"
Cohesion: 0.23
Nodes (16): _cam(), _ready(), _ready(), _wait(), _ready(), _fill(), _look(), _num() (+8 more)

### Community 17 - "duel_view.gd"
Cohesion: 0.12
Nodes (31): _air(), _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls() (+23 more)

### Community 18 - "build"
Cohesion: 0.22
Nodes (23): _air(), _back(), _beds(), _blades(), _bridge(), build(), _dust_(), _field() (+15 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "subprocess"
Cohesion: 0.06
Nodes (52): nz(), band(), j(), layer(), level(), load(), mix(), pick() (+44 more)

### Community 26 - "tufts.py"
Cohesion: 0.12
Nodes (21): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+13 more)

### Community 27 - "numpy"
Cohesion: 0.12
Nodes (16): load(), sst(), fita(), cheio(), curva(), escultura(), estiliza(), globo() (+8 more)

### Community 28 - "build_scene.py"
Cohesion: 0.12
Nodes (16): bleed(), disc(), fbm(), fog(), kuwahara(), lin(), mat(), paint() (+8 more)

### Community 29 - "obj"
Cohesion: 0.12
Nodes (11): bamboo(), palmeira(), pillar(), poste(), trunk(), obj(), coluna(), queimado() (+3 more)

### Community 30 - "vida.py"
Cohesion: 0.12
Nodes (14): tris(), lacos(), selecao(), alvo(), boca(), bordas(), formas(), pisca() (+6 more)

### Community 31 - "duel_sim.gd"
Cohesion: 0.15
Nodes (29): _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades(), _face() (+21 more)

### Community 32 - "real/main.gd"
Cohesion: 0.12
Nodes (24): has(), room(), sound(), apply(), _beat(), _box(), _clear(), _cut() (+16 more)

### Community 33 - "cloth.py"
Cohesion: 0.09
Nodes (19): ao(), closest_weights(), decimate(), join(), lap(), read(), resample(), ribbon() (+11 more)

### Community 34 - "build"
Cohesion: 0.07
Nodes (35): _ready(), wait(), clear(), _count(), _done(), _gui_input(), _sheet(), undo() (+27 more)

### Community 35 - "sst"
Cohesion: 0.10
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "gaiola.py"
Cohesion: 0.12
Nodes (6): acc(), encolhe(), grossa(), acc(), at_(), back()

### Community 37 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.05
Nodes (29): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+21 more)

### Community 38 - "_sword_part"
Cohesion: 0.16
Nodes (16): _cycle(), _pad(), _refresh_sword(), _sword_part(), _draw(), set_rows(), _stroke(), box() (+8 more)

### Community 39 - "backdrop.py"
Cohesion: 0.14
Nodes (12): clara(), fn(), haze(), model(), noise(), pedras(), pico(), put() (+4 more)

### Community 41 - "real/arena.gd"
Cohesion: 0.18
Nodes (14): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+6 more)

### Community 42 - "thud"
Cohesion: 0.12
Nodes (26): brush_(), _cells(), contact(), _drag(), _drops(), _legs(), _relief(), ripple() (+18 more)

### Community 43 - "view/arena.gd"
Cohesion: 0.10
Nodes (17): _process(), _ready(), build(), contact(), _dots(), _embers(), _fall(), info() (+9 more)

### Community 44 - "label"
Cohesion: 0.22
Nodes (18): _graphics(), _home(), _ready(), _stats(), _words(), bars(), _bare(), dyes() (+10 more)

### Community 45 - "dress"
Cohesion: 0.20
Nodes (17): _along(), bones(), fit(), hang(), _init(), dress(), _face(), _hands() (+9 more)

### Community 46 - "duel.gd"
Cohesion: 0.06
Nodes (52): breeze_at(), probe(), twins(), _cpu(), _one(), _parts(), _ready(), _time() (+44 more)

### Community 47 - "maos.py"
Cohesion: 0.09
Nodes (12): norms(), bodypart(), aberta(), meu(), cabo(), Mao, molda(), norms_dedo() (+4 more)

### Community 48 - "atualiza.gd"
Cohesion: 0.25
Nodes (15): _fetch(), _get_piece(), _init(), _json(), _places(), _ready(), _run(), _say() (+7 more)

### Community 49 - "caixas"
Cohesion: 0.15
Nodes (8): caixas(), casa(), casbah(), muro(), torre_r(), viga(), caixote(), celeiro()

### Community 50 - "lugar.py"
Cohesion: 0.09
Nodes (19): spread(), disc(), noise(), nz(), over(), tex(), tint(), alto() (+11 more)

### Community 52 - "unit"
Cohesion: 0.14
Nodes (17): unit(), shade(), afina(), barba(), fio(), pele(), corre(), fio_dir() (+9 more)

### Community 53 - "pano.gd"
Cohesion: 0.11
Nodes (25): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+17 more)

### Community 54 - "plain"
Cohesion: 0.17
Nodes (7): plain(), scan(), skin(), spruce(), terrain(), turf(), agua_()

### Community 55 - "sys"
Cohesion: 0.05
Nodes (18): exr(), mhclo(), compact(), body_only(), fitted(), full(), lame(), rigid() (+10 more)

### Community 56 - "has"
Cohesion: 0.22
Nodes (12): astc(), img(), atlas(), now(), tint(), trim(), wet(), cloth() (+4 more)

### Community 59 - "_result"
Cohesion: 0.29
Nodes (11): _back(), _cut(), fight(), _notification(), _overlay(), _pause(), _result(), _rival_intro() (+3 more)

### Community 60 - "pecas.gd"
Cohesion: 0.29
Nodes (12): _arrays(), _band(), _faces(), _fit(), hair(), _load(), _open(), pessoa() (+4 more)

### Community 61 - "presa.gd"
Cohesion: 0.29
Nodes (13): body(), _bump(), fall(), held(), _init(), _keep(), slide(), step() (+5 more)

### Community 62 - "exporta.py"
Cohesion: 0.21
Nodes (6): fio(), grava(), lods(), passo(), quatro(), torce()

### Community 63 - "reacao.gd"
Cohesion: 0.32
Nodes (8): apply(), hit(), _mola(), _side(), _init(), _need(), _pessoa(), _reacao()

### Community 64 - "test_modos.gd"
Cohesion: 0.57
Nodes (6): sword(), _check(), _fight(), _initialize(), _strike(), _wait()

### Community 65 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 66 - "_init"
Cohesion: 0.30
Nodes (13): pack(), _read_input(), step(), balance(), bd(), duel(), fresh(), _init() (+5 more)

### Community 67 - "_paint_cuts"
Cohesion: 0.53
Nodes (6): add_wound(), cloth_points(), _paint_cuts(), scratch(), _seat_cut(), _slash_face()

### Community 68 - "rearm"
Cohesion: 0.22
Nodes (10): _corner(), _fingers(), _grasp(), maos(), _quats(), rearm(), _seat(), _sleeve() (+2 more)

### Community 69 - "diary.gd"
Cohesion: 0.50
Nodes (7): heap(), mark(), _notification(), _process(), report(), start(), _system()

### Community 70 - "height"
Cohesion: 0.25
Nodes (8): height(), _cloth(), _floor(), _foot_yaw(), ground_at(), _pelvis(), _plant(), _shine()

### Community 71 - "audio.gd"
Cohesion: 0.18
Nodes (13): _buses(), _free(), _loop(), _open(), place(), play(), _process(), _ready() (+5 more)

### Community 72 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 73 - "_ready"
Cohesion: 0.33
Nodes (5): _ready(), hold_hit(), reset(), flinch(), phase()

### Community 74 - "pace.gd"
Cohesion: 0.52
Nodes (6): apply(), _beat(), plan(), _process(), _ready(), settle()

### Community 77 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 78 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 79 - "rosto.gd"
Cohesion: 0.27
Nodes (6): struck(), _blink(), _gaze(), hurt(), _mood(), step()

### Community 80 - "bot.gd"
Cohesion: 0.20
Nodes (10): _attack(), _choose_defense(), think(), can_combine(), distance(), threat(), run(), _bar() (+2 more)

### Community 81 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 83 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 85 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 86 - "test_telas.gd"
Cohesion: 0.67
Nodes (5): _buttons(), _check(), _initialize(), _names(), _wait()

### Community 90 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 91 - "correntes.py"
Cohesion: 0.10
Nodes (18): 0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe, barba(), bigode(), cabelo(), cauda(), crua(), crua_de(), grava4() (+10 more)

## Knowledge Gaps
- **18 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `obj()` connect `obj` to `numpy`, `fundos_020.py`, `cloth.py`, `backdrop.py`, `caixas`, `plain`, `acacia`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `numpy` be split into smaller, more focused modules?**
  _Cohesion score 0.09080841638981174 - nodes in this community are weakly interconnected._
- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._
- **Why does `sst()` connect `numpy` to `numpy`, `fundos_020.py`, `vida.py`, `cloth.py`, `sst`, `gaiola.py`, `backdrop.py`, `unit`, `sys`, `exporta.py`, `correntes.py`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._