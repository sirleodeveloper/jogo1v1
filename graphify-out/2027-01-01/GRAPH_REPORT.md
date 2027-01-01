# Graph Report - jogo1v1  (2027-01-01)

## Corpus Check
- 67 files · ~104,412 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 160 file(s) not represented in the graph (top: .gd 84, .gdshader 38, .tscn 24)
- WARNING: 160 of 227 files seen (70%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1501 nodes · 3721 edges · 62 communities (48 shown, 14 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 185 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `48ec49bd`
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
- gaiola.py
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
- lin
- duel_view.gd
- logo.py
- fino.gd
- Imagem realista: o que cada técnica pedida virou
- exporta.py
- visual.gd
- sst
- clima.gd
- cloth.py
- dress
- backdrop.py
- Jogo realista (ramo `realista`)
- boot.gd
- pessoas.py
- grass.gd
- corte.gd
- pad.gd
- ponte.gd
- maos.py
- paint
- sys
- sons_passos.py
- Glb
- unit
- atualiza.gd
- lugares.gd
- flow.gd
- test_telas.gd
- cabeca.py
- trail.gd
- numpy
- dress.py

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
10. `stats()` - 19 edges

## Surprising Connections (you probably didn't know these)
- `Lugares (`real/lugares.gd`)` --references--> `blade()`  [INFERRED]
  design/render.md → tools/real/tufts.py
- `Mãos e punhos (0.15.1)` --references--> `solta()`  [INFERRED]
  design/render.md → tools/real/maos.py
- `keep()` --calls--> `store()`  [EXTRACTED]
  real/main.gd → game/save.gd
- `fight()` --calls--> `refresh()`  [EXTRACTED]
  real/main.gd → game/audio.gd
- `fight()` --calls--> `set_ambience()`  [EXTRACTED]
  real/main.gd → game/audio.gd

## Import Cycles
- None detected.

## Communities (62 total, 14 thin omitted)

### Community 0 - "build_audio.py"
Cohesion: 0.28
Nodes (21): air(), ambience(), cut(), filt(), flesh(), head(), loop(), misc() (+13 more)

### Community 1 - "game/main.gd"
Cohesion: 0.08
Nodes (69): refresh(), heap(), mark(), _notification(), _process(), report(), start(), _system() (+61 more)

### Community 2 - "duel_sim.gd"
Cohesion: 0.05
Nodes (69): _ready(), _attack(), _choose_defense(), think(), _advance_passive(), attack_from_dir(), can_combine(), _clash() (+61 more)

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
Nodes (50): height(), _along(), bones(), fit(), hang(), _init(), place(), _at() (+42 more)

### Community 7 - "fighter_rig.gd"
Cohesion: 0.09
Nodes (44): add_wound(), animate(), _arm(), _carry(), _child(), _clear(), clear_wounds(), _cloth() (+36 more)

### Community 8 - "view/arena.gd"
Cohesion: 0.14
Nodes (14): build(), _dots(), _embers(), _fall(), info(), _lake(), light(), _lin() (+6 more)

### Community 9 - "Um Golpe (nome provisório)"
Cohesion: 0.20
Nodes (9): Armas e corpo, Efeitos, Estética, Fôlego, Menu e personalização (realista 0.13), Morte, ONE HIT FINISH, Personagens (v0.5.0) (+1 more)

### Community 10 - "gaiola.py"
Cohesion: 0.25
Nodes (3): acc(), encolhe(), grossa()

### Community 15 - "arsenal.gd"
Cohesion: 0.10
Nodes (25): load_all(), animate(), default_look(), default_sword(), fix(), migrate_look(), stats(), _ready() (+17 more)

### Community 17 - "build"
Cohesion: 0.21
Nodes (24): _air(), _back(), _beds(), _blades(), _bridge(), build(), _dust_(), _field() (+16 more)

### Community 18 - "real/arena.gd"
Cohesion: 0.15
Nodes (20): brush_(), contact(), _drag(), _drops(), _legs(), ripple(), _snowy(), _splash() (+12 more)

### Community 19 - "math"
Cohesion: 0.08
Nodes (22): capim(), colina(), sky(), _go(), _k(), _kd(), lirios(), menu() (+14 more)

### Community 24 - ".__init__"
Cohesion: 0.14
Nodes (16): arch_wall(), branch(), go(), column(), grass(), lily(), M, pagoda() (+8 more)

### Community 25 - "build"
Cohesion: 0.15
Nodes (19): any(), decode(), paint(), preset(), texture(), _dress(), setup(), _with() (+11 more)

### Community 26 - "tufts.py"
Cohesion: 0.13
Nodes (19): ajisai(), bed(), blade(), bloom(), chao(), cosmos(), feto(), fuki() (+11 more)

### Community 27 - "real/main.gd"
Cohesion: 0.12
Nodes (24): blow(), _loop(), play(), set_ambience(), set_music(), apply(), _beat(), _box() (+16 more)

### Community 28 - "lin"
Cohesion: 0.11
Nodes (11): disc(), fbm(), fog(), G(), lin(), mat(), ray(), ridges() (+3 more)

### Community 29 - "duel_view.gd"
Cohesion: 0.16
Nodes (22): _bleed(), _blood(), _buzz(), _camera(), _dust(), _event(), _falls(), _float() (+14 more)

### Community 30 - "logo.py"
Cohesion: 0.38
Nodes (4): png(), smooth(), spline(), stroke()

### Community 31 - "fino.gd"
Cohesion: 0.16
Nodes (32): back(), _blade_off(), _blade_on(), _config(), _dress(), _dye(), _head(), _home() (+24 more)

### Community 32 - "Imagem realista: o que cada técnica pedida virou"
Cohesion: 0.11
Nodes (18): Atos do corpo, raspão e golpe final (0.16), Atualização direta, Bordas e nitidez (`real/janela.gd`), Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas), Corpos, mangas, desempenho e som do lugar (0.15), Cotovelos e antebraços (0.15.2), Golpes (`real/golpes.gd`), Imagem realista: o que cada técnica pedida virou (+10 more)

### Community 33 - "exporta.py"
Cohesion: 0.18
Nodes (7): fio(), fio_dir(), grava(), lods(), passo(), quatro(), torce()

### Community 34 - "visual.gd"
Cohesion: 0.23
Nodes (18): _ready(), _wait(), _ready(), fight(), _fill(), scene(), _want(), base() (+10 more)

### Community 35 - "sst"
Cohesion: 0.09
Nodes (22): caster(), charts(), hit(), ringpath(), add(), borda(), casca(), near() (+14 more)

### Community 36 - "clima.gd"
Cohesion: 0.15
Nodes (18): _cells(), _hour(), _look_up(), _process(), _relief(), _sky(), _sun_open(), _suns() (+10 more)

### Community 37 - "cloth.py"
Cohesion: 0.11
Nodes (17): ao(), closest_weights(), compact(), lap(), read(), rim_smooth(), simulate(), smooth() (+9 more)

### Community 38 - "dress"
Cohesion: 0.24
Nodes (15): cloth(), _arrays(), _band(), _fit(), hair(), _load(), _open(), pessoa() (+7 more)

### Community 39 - "backdrop.py"
Cohesion: 0.06
Nodes (33): acacia(), galho(), bamboo(), caixas(), casa(), casbah(), clara(), fn() (+25 more)

### Community 41 - "boot.gd"
Cohesion: 0.41
Nodes (12): _check_last_run(), _download(), _drop(), _fetch(), _json(), _pack_path(), _play(), _ready() (+4 more)

### Community 42 - "pessoas.py"
Cohesion: 0.08
Nodes (20): cheio(), curva(), globo(), lacos(), malha(), mapa(), olho_pintado(), olhos() (+12 more)

### Community 43 - "grass.gd"
Cohesion: 0.20
Nodes (10): _process(), _ready(), wait(), contact(), build(), _ground(), part(), tall() (+2 more)

### Community 44 - "corte.gd"
Cohesion: 0.22
Nodes (10): _mow(), clear(), cut(), _init(), _pack(), fill(), kick(), _put() (+2 more)

### Community 45 - "pad.gd"
Cohesion: 0.31
Nodes (7): clear(), _count(), _done(), _gui_input(), _sheet(), undo(), encode()

### Community 46 - "ponte.gd"
Cohesion: 0.50
Nodes (6): build(), _planks(), _ropes(), sag(), _show(), _tube()

### Community 47 - "maos.py"
Cohesion: 0.07
Nodes (13): norms(), aberta(), meu(), cabo(), Mao, molda(), norms_dedo(), pega() (+5 more)

### Community 48 - "paint"
Cohesion: 0.40
Nodes (3): kuwahara(), paint(), srgb()

### Community 49 - "sys"
Cohesion: 0.06
Nodes (9): load(), load(), put(), tang(), tsuba(), acc(), at_(), back() (+1 more)

### Community 50 - "sons_passos.py"
Cohesion: 0.07
Nodes (36): spread(), disc(), noise(), nz(), over(), tex(), tint(), at() (+28 more)

### Community 52 - "unit"
Cohesion: 0.14
Nodes (19): sst(), unit(), afina(), barba(), fio(), pele(), corre(), junta() (+11 more)

### Community 53 - "atualiza.gd"
Cohesion: 0.42
Nodes (7): _get_piece(), _init(), _json(), _ready(), _run(), _say(), _sweep()

### Community 54 - "lugares.gd"
Cohesion: 0.23
Nodes (6): astc(), img(), atlas(), now(), tint(), trim()

### Community 55 - "flow.gd"
Cohesion: 0.46
Nodes (5): _stir(), body(), gust(), _ix(), _iz()

### Community 57 - "test_telas.gd"
Cohesion: 0.70
Nodes (4): _buttons(), _check(), _initialize(), _wait()

### Community 62 - "numpy"
Cohesion: 0.08
Nodes (30): bleed(), puffs(), rough(), save(), bar(), blobs(), strokes(), exr() (+22 more)

### Community 73 - "dress.py"
Cohesion: 0.07
Nodes (19): load(), mhclo(), join(), resample(), ribbon(), spline(), belt(), body_only() (+11 more)

## Knowledge Gaps
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `build()` connect `build` to `sons_passos.py`, `numpy`?**
  _High betweenness centrality (0.037) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `build()` (e.g. with `.mesh()` and `.save()`) actually correct?**
  _`build()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `game/main.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.08441558441558442 - nodes in this community are weakly interconnected._
- **Why does `unit()` connect `unit` to `Imagem realista: o que cada técnica pedida virou`, `exporta.py`, `sst`, `cloth.py`, `pessoas.py`, `maos.py`, `Glb`, `numpy`, `dress.py`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `unit()` (e.g. with `bow()` and `lame()`) actually correct?**
  _`unit()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `duel_sim.gd` be split into smaller, more focused modules?**
  _Cohesion score 0.0515406162464986 - nodes in this community are weakly interconnected._
- **Should `build` be split into smaller, more focused modules?**
  _Cohesion score 0.05698778833107191 - nodes in this community are weakly interconnected._