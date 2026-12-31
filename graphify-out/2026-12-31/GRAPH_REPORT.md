# Graph Report - jogo1v1  (2026-12-31)

## Corpus Check
- 67 files · ~103,993 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 158 file(s) not represented in the graph (top: .gd 82, .gdshader 38, .tscn 24)
- WARNING: 158 of 225 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1491 nodes · 3695 edges · 75 communities (56 shown, 19 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 185 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `67e9f221`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- build_audio.py
- game/main.gd
- rig.gd
- build
- Um Golpe
- build
- telas.gd
- view/arena.gd
- fighter_rig.gd
- Um Golpe (nome provisório)
- json
- snap.sh
- t.sh
- export.sh
- release.sh
- animate
- CLAUDE.md
- dress.py
- duel_sim.gd
- math
- shots.sh
- Motor corrigido para Android
- vistas.sh
- template.sh
- .__init__
- real/main.gd
- tufts.py
- duel_view.gd
- lin
- real/arena.gd
- has
- visual.gd
- Scene
- exporta.py
- pano.gd
- sst
- field.py
- cloth.py
- corte.gd
- backdrop.py
- Jogo realista (ramo `realista`)
- thud
- pessoas.py
- _init
- numpy
- cv2
- bot.gd
- maos.py
- boot.gd
- sys
- sons_passos.py
- Glb
- unit
- lugar.py
- setup
- clima.gd
- dev_app.gd
- touch.gd
- cabeca.py
- ponte.gd
- atualiza.gd
- os
- flow.gd
- test_touch.gd
- pad.gd
- espadas.py
- hud.gd
- tour.gd
- norms
- _dress
- mocap.py
- test_telas.gd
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
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `menu()` --calls--> `entry()`  [EXTRACTED]
  game/main.gd → ui/kit.gd

## Import Cycles
- None detected.

## Communities (75 total, 19 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.30
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (69): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+61 more)

### Community 2 - "rig.gd"
Cohesion: 0.06
Nodes (45): _at(), _blade(), hermite(), pose(), _quats(), _s1(), _slope(), _turn() (+37 more)

### Community 3 - "build"
Cohesion: 0.06
Nodes (43): build(), add(), cap(), clip(), cloak(), wf(), cloth(), cost() (+35 more)

### Community 4 - "Um Golpe"
Cohesion: 0.25
Nodes (7): Créditos, Jogar, Jogo realista (ramo `realista`), ONE HIT FINISH, Pastas, Publicar uma atualização, Testar

### Community 5 - "build"
Cohesion: 0.23
Nodes (16): any(), decode(), paint(), preset(), texture(), setup(), _ball(), _blade() (+8 more)

### Community 6 - "telas.gd"
Cohesion: 0.15
Nodes (35): back(), _blade_off(), _blade_on(), _config(), _dress(), _dye(), _fill(), _head() (+27 more)

### Community 7 - "view/arena.gd"
Cohesion: 0.08
Nodes (24): _process(), build(), contact(), _dots(), _embers(), _fall(), info(), _lake() (+16 more)

### Community 8 - "fighter_rig.gd"
Cohesion: 0.10
Nodes (41): add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds(), _cloth() (+33 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "json"
Cohesion: 0.13
Nodes (5): acc(), grossa(), acc(), at_(), back()

### Community 15 - "animate"
Cohesion: 0.11
Nodes (23): load_all(), animate(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+15 more)

### Community 17 - "dress.py"
Cohesion: 0.18
Nodes (9): load(), mhclo(), body_only(), fitted(), full(), lame(), rigid(), shade() (+1 more)

### Community 18 - "duel_sim.gd"
Cohesion: 0.16
Nodes (27): _ready(), _advance_passive(), attack_from_dir(), _clash(), e_factor(), _enter(), _enter_block(), evades() (+19 more)

### Community 19 - "math"
Cohesion: 0.07
Nodes (25): bar(), blobs(), strokes(), capim(), colina(), sky(), _go(), _k() (+17 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "real/main.gd"
Cohesion: 0.12
Nodes (24): blow(), _loop(), play(), set_ambience(), set_music(), apply(), _beat(), _box() (+16 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "duel_view.gd"
Cohesion: 0.14
Nodes (25): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+17 more)

### Community 28 - "lin"
Cohesion: 0.23
Nodes (9): disc(), fbm(), fog(), lin(), mat(), ray(), ridges(), sky() (+1 more)

### Community 29 - "real/arena.gd"
Cohesion: 0.17
Nodes (29): _air(), _back(), _beds(), _blades(), _bridge(), build(), _cells(), _dust_() (+21 more)

### Community 30 - "has"
Cohesion: 0.22
Nodes (10): astc(), has(), img(), atlas(), now(), tint(), trim(), cloth() (+2 more)

### Community 31 - "visual.gd"
Cohesion: 0.26
Nodes (16): _ready(), _wait(), _ready(), fight(), dress(), base(), beards(), build() (+8 more)

### Community 33 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 34 - "pano.gd"
Cohesion: 0.06
Nodes (41): twins(), _cpu(), _one(), _parts(), _ready(), _time(), _ready(), _ready() (+33 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "field.py"
Cohesion: 0.09
Nodes (8): disc(), noise(), nz(), over(), tex(), tint(), cores(), tapete()

### Community 37 - "cloth.py"
Cohesion: 0.09
Nodes (24): ao(), closest_weights(), compact(), decimate(), join(), lap(), read(), ribbon() (+16 more)

### Community 38 - "corte.gd"
Cohesion: 0.24
Nodes (9): _mow(), clear(), cut(), _init(), _pack(), fill(), _put(), step() (+1 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (32): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+24 more)

### Community 41 - "thud"
Cohesion: 0.14
Nodes (21): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+13 more)

### Community 42 - "pessoas.py"
Cohesion: 0.10
Nodes (18): sst(), encolhe(), fita(), cheio(), curva(), escultura(), estiliza(), globo() (+10 more)

### Community 43 - "_init"
Cohesion: 0.29
Nodes (13): _read_input(), setup(), _start_round(), step(), balance(), bd(), duel(), fresh() (+5 more)

### Community 44 - "numpy"
Cohesion: 0.15
Nodes (12): bleed(), kuwahara(), paint(), puffs(), rough(), save(), srgb(), drops() (+4 more)

### Community 45 - "cv2"
Cohesion: 0.12
Nodes (12): png(), smooth(), spline(), stroke(), view(), faz(), fecha(), ground() (+4 more)

### Community 46 - "bot.gd"
Cohesion: 0.26
Nodes (9): _attack(), _choose_defense(), think(), distance(), reach_of(), threat(), _ready(), wait() (+1 more)

### Community 47 - "maos.py"
Cohesion: 0.06
Nodes (25): Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou, Lugares (`real/lugares.gd`), Malhas dos lutadores na origem do mundo (+17 more)

### Community 48 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 49 - "sys"
Cohesion: 0.14
Nodes (5): strip(), place(), raios(), shade(), lay()

### Community 50 - "sons_passos.py"
Cohesion: 0.11
Nodes (29): nz(), add(), bub(), filt(), grains(), hiss(), novos(), save() (+21 more)

### Community 52 - "unit"
Cohesion: 0.14
Nodes (16): tube(), unit(), afina(), barba(), fio(), pele(), corre(), junta() (+8 more)

### Community 53 - "lugar.py"
Cohesion: 0.26
Nodes (10): spread(), at(), campina(), capim(), leaves(), noise(), put(), sow() (+2 more)

### Community 54 - "setup"
Cohesion: 0.26
Nodes (12): _along(), bones(), fit(), hang(), _init(), place(), _hands(), molde() (+4 more)

### Community 55 - "clima.gd"
Cohesion: 0.20
Nodes (12): _hour(), _process(), _sun_open(), _weather(), aim(), born(), draw(), go() (+4 more)

### Community 56 - "dev_app.gd"
Cohesion: 0.35
Nodes (9): _ok(), _photo(), _photos(), _ready(), _wait(), _best(), _parts(), _ready() (+1 more)

### Community 57 - "touch.gd"
Cohesion: 0.27
Nodes (9): pack(), _draw(), _input(), layout(), read(), _ready(), stick(), _sword() (+1 more)

### Community 59 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 60 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 62 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 63 - "test_touch.gd"
Cohesion: 0.48
Nodes (5): dr(), fr(), ok(), run(), t()

### Community 64 - "pad.gd"
Cohesion: 0.31
Nodes (7): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), encode()

### Community 66 - "espadas.py"
Cohesion: 0.28
Nodes (4): load(), put(), tang(), tsuba()

### Community 67 - "hud.gd"
Cohesion: 0.33
Nodes (4): can_combine(), _bar(), _draw(), _ready()

### Community 68 - "tour.gd"
Cohesion: 0.83
Nodes (3): _ready(), shot(), wait()

### Community 69 - "norms"
Cohesion: 0.20
Nodes (5): norms(), bodypart(), norms_dedo(), Cabeca, fecha()

### Community 73 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

## Knowledge Gaps
- **19 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `numpy`, `lugar.py`?**
  _High betweenness centrality (0.021) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08441558441558442 - nodes in this community are weakly interconnected._
- **Why does `casca()` connect `sst` to `dress.py`, `norms`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `rig.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.06298701298701298 - nodes in this community are weakly interconnected._
- **Why does `sst()` connect `pessoas.py` to `exporta.py`, `sst`, `cloth.py`, `backdrop.py`, `numpy`, `unit`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._