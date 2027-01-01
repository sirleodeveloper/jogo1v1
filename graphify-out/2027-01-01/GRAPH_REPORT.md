# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- 67 files · ~104,148 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 159 file(s) not represented in the graph (top: .gd 83, .gdshader 38, .tscn 24)
- WARNING: 159 of 226 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1492 nodes · 3696 edges · 82 communities (64 shown, 18 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 185 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `32bd10c2`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- _sword_part
- fighter_rig.gd
- build
- Um Golpe
- pano.gd
- real/main.gd
- build
- build
- Um Golpe (nome provisório)
- sys
- snap.sh
- t.sh
- export.sh
- release.sh
- arsenal.gd
- CLAUDE.md
- real/arena.gd
- duel_sim.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- view/arena.gd
- tufts.py
- rig.gd
- build_scene.py
- telas.gd
- cv2
- clima.gd
- Scene
- exporta.py
- duel_view.gd
- sst
- field.py
- cloth.py
- _init
- backdrop.py
- Jogo realista (ramo `realista`)
- dress
- pessoas.py
- setup
- corte.gd
- bot.gd
- game/main.gd
- maos.py
- touch.gd
- numpy
- sons_passos.py
- Glb
- unit
- Imagem realista: o que cada técnica pedida virou
- golpes.gd
- lugares.gd
- flow.gd
- test_touch.gd
- cabeca.py
- placas.gd
- view/arena.gd
- sakura
- sons_passos.py
- boot.gd
- subprocess
- grass.gd
- espadas.py
- pad.gd
- atualiza.gd
- diary.gd
- pace.gd
- _dress
- bow
- mangas.py
- bars.gd
- engrave.gd
- leaves.gd
- view/mats.gd
- hud.gd
- sola

## God Nodes (most connected - your core abstractions)
1. `build()` - 41 edges
2. `unit()` - 34 edges
3. `animate()` - 30 edges
4. `sst()` - 28 edges
5. `build()` - 27 edges
6. `has()` - 24 edges
7. `malha()` - 22 edges
8. `make()` - 21 edges
9. `_sword_part()` - 19 edges
10. `stats()` - 18 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `_sword_part()` --calls--> `set_rows()`  [EXTRACTED]
  game/main.gd → ui/bars.gd
- `_fight_now()` --calls--> `label()`  [EXTRACTED]
  game/main.gd → ui/kit.gd
- `_fight_now()` --calls--> `stepper()`  [EXTRACTED]
  game/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (82 total, 18 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "_sword_part"
Cohesion: 0.23
Nodes (28): _beside(), _btn(), _clear_ui(), crash_report(), _empty(), _header(), help(), journey() (+20 more)

### Community 2 - "fighter_rig.gd"
Cohesion: 0.12
Nodes (33): _ready(), add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds() (+25 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "pano.gd"
Cohesion: 0.06
Nodes (50): twins(), _ok(), _photo(), _photos(), _ready(), _wait(), _cpu(), _one() (+42 more)

### Community 6 - "real/main.gd"
Cohesion: 0.10
Nodes (27): blow(), _loop(), play(), refresh(), set_ambience(), set_music(), _fight_now(), build() (+19 more)

### Community 7 - "build"
Cohesion: 0.36
Nodes (11): setup(), _ball(), _blade(), _bow(), _box(), build(), _crescent(), _merge() (+3 more)

### Community 8 - "build"
Cohesion: 0.17
Nodes (29): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+21 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "sys"
Cohesion: 0.07
Nodes (13): load(), mhclo(), body_only(), fitted(), full(), lame(), rigid(), shade() (+5 more)

### Community 15 - "arsenal.gd"
Cohesion: 0.12
Nodes (21): load_all(), animate(), bars(), default_look(), default_sword(), fix(), migrate_look(), stats() (+13 more)

### Community 17 - "real/arena.gd"
Cohesion: 0.13
Nodes (26): brush_(), contact(), _drag(), _drops(), _legs(), _mow(), ripple(), _sky() (+18 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.14
Nodes (31): _ready(), _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades() (+23 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.16
Nodes (14): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+6 more)

### Community 25 - "view/arena.gd"
Cohesion: 0.16
Nodes (10): build(), _dots(), _embers(), _fall(), info(), _lake(), _plane(), _sheet() (+2 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "rig.gd"
Cohesion: 0.12
Nodes (21): height(), _relief(), _arm(), _cloth(), _corner(), _fingers(), _floor(), _foot_yaw() (+13 more)

### Community 28 - "build_scene.py"
Cohesion: 0.13
Nodes (14): bleed(), disc(), fbm(), fog(), kuwahara(), paint(), puffs(), ray() (+6 more)

### Community 29 - "telas.gd"
Cohesion: 0.10
Nodes (52): _ready(), _wait(), _ready(), back(), _blade_off(), _blade_on(), _config(), _dress() (+44 more)

### Community 30 - "cv2"
Cohesion: 0.10
Nodes (8): view(), faz(), fecha(), ground(), pack(), rgba(), skin(), tom()

### Community 31 - "clima.gd"
Cohesion: 0.22
Nodes (13): _hour(), _look_up(), _process(), _sun_open(), _weather(), aim(), born(), draw() (+5 more)

### Community 32 - "Scene"
Cohesion: 0.13
Nodes (5): G(), lin(), mat(), Scene, tex()

### Community 33 - "exporta.py"
Cohesion: 0.20
Nodes (6): fio(), fio_dir(), grava(), lods(), passo(), torce()

### Community 34 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "field.py"
Cohesion: 0.16
Nodes (7): disc(), noise(), nz(), over(), tint(), cores(), tapete()

### Community 37 - "cloth.py"
Cohesion: 0.12
Nodes (17): closest_weights(), compact(), lap(), read(), rim_smooth(), simulate(), smooth(), spline() (+9 more)

### Community 38 - "_init"
Cohesion: 0.42
Nodes (9): balance(), bd(), duel(), fresh(), _init(), levels(), ok(), play() (+1 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "dress"
Cohesion: 0.32
Nodes (11): _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa(), sword() (+3 more)

### Community 42 - "pessoas.py"
Cohesion: 0.10
Nodes (17): sst(), encolhe(), cheio(), curva(), escultura(), estiliza(), globo(), lacos() (+9 more)

### Community 43 - "setup"
Cohesion: 0.24
Nodes (12): _along(), bones(), fit(), hang(), _init(), place(), molde(), setup() (+4 more)

### Community 44 - "corte.gd"
Cohesion: 0.47
Nodes (4): clear(), cut(), _init(), _pack()

### Community 45 - "bot.gd"
Cohesion: 0.18
Nodes (13): _attack(), _choose_defense(), think(), can_combine(), distance(), reach_of(), threat(), _ready() (+5 more)

### Community 46 - "game/main.gd"
Cohesion: 0.18
Nodes (23): _back(), _clear_world(), _cut(), _cycle(), fight(), forge(), menu(), _notification() (+15 more)

### Community 47 - "maos.py"
Cohesion: 0.12
Nodes (8): aberta(), meu(), cabo(), Mao, molda(), sdf(), f(), uma()

### Community 48 - "touch.gd"
Cohesion: 0.31
Nodes (8): _draw(), _input(), layout(), read(), _ready(), stick(), _sword(), _update()

### Community 49 - "numpy"
Cohesion: 0.11
Nodes (13): bar(), blobs(), strokes(), exr(), load(), strip(), decimate(), quatro() (+5 more)

### Community 50 - "sons_passos.py"
Cohesion: 0.11
Nodes (28): spread(), at(), campina(), capim(), leaves(), noise(), nz(), put() (+20 more)

### Community 52 - "unit"
Cohesion: 0.10
Nodes (21): ao(), norms(), unit(), norms_dedo(), afina(), barba(), fio(), pele() (+13 more)

### Community 53 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.09
Nodes (18): Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`) (+10 more)

### Community 54 - "golpes.gd"
Cohesion: 0.16
Nodes (20): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+12 more)

### Community 55 - "lugares.gd"
Cohesion: 0.20
Nodes (12): astc(), img(), atlas(), now(), tint(), trim(), build(), _planks() (+4 more)

### Community 56 - "flow.gd"
Cohesion: 0.52
Nodes (4): body(), gust(), _ix(), _iz()

### Community 57 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 59 - "placas.gd"
Cohesion: 0.53
Nodes (4): _frame(), _pose(), run(), _step()

### Community 60 - "view/arena.gd"
Cohesion: 0.16
Nodes (9): _process(), pack(), _ready(), contact(), light(), _lin(), _pale(), reflect() (+1 more)

### Community 62 - "sons_passos.py"
Cohesion: 0.24
Nodes (11): agua(), baque(), bolhas(), corvo(), filt(), grava(), laco(), ler() (+3 more)

### Community 63 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 64 - "subprocess"
Cohesion: 0.23
Nodes (8): place(), raios(), shade(), drops(), filt(), loop(), range_(), save()

### Community 65 - "grass.gd"
Cohesion: 0.27
Nodes (7): _ready(), wait(), build(), _ground(), tall(), thin(), _tuft()

### Community 66 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 67 - "pad.gd"
Cohesion: 0.31
Nodes (7): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), encode()

### Community 68 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 69 - "diary.gd"
Cohesion: 0.50
Nodes (7): heap(), mark(), _notification(), _process(), report(), start(), _system()

### Community 70 - "pace.gd"
Cohesion: 0.52
Nodes (6): apply(), _beat(), plan(), _process(), _ready(), settle()

### Community 72 - "_dress"
Cohesion: 0.29
Nodes (3): _dress(), _with(), flat()

### Community 73 - "bow"
Cohesion: 0.29
Nodes (5): join(), ribbon(), belt(), bone(), bow()

### Community 74 - "mangas.py"
Cohesion: 0.47
Nodes (3): acc(), at_(), back()

### Community 75 - "bars.gd"
Cohesion: 0.40
Nodes (3): _draw(), set_rows(), _stroke()

### Community 76 - "engrave.gd"
Cohesion: 0.60
Nodes (5): any(), decode(), paint(), preset(), texture()

### Community 77 - "leaves.gd"
Cohesion: 0.70
Nodes (4): fill(), _put(), step(), toss()

## Knowledge Gaps
- **18 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `sons_passos.py`?**
  _High betweenness centrality (0.042) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `fighter_rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.11605937921727395 - nodes in this community are weakly interconnected._
- **Why does `unit()` connect `unit` to `sys`, `exporta.py`, `sst`, `cloth.py`, `pessoas.py`, `maos.py`, `numpy`, `Glb`, `Imagem realista: o que cada técnica pedida virou`, `bow`, `sola`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05827505827505827 - nodes in this community are weakly interconnected._
- **Why does `_dress()` connect `_dress` to `fighter_rig.gd`, `build`, `view/arena.gd`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._