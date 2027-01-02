## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, use the graph before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. For a precise structural lookup, run a terse `file:line` command — `graphify def NAME`, `graphify callers NAME` / `graphify callees NAME` (add `--depth 3` for callers of callers), `graphify chain FROM TO`, `graphify importers FILE`, `graphify tests NAME`, or `graphify outline FILE`; `callers` already cross-checks with rg, so do not grep again to confirm. Use `graphify query "<question>"` for a broad question about how a feature spans files. Read raw files only for the lines these commands point to. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `python3 tools/mapa.py` (not plain `graphify update .`): Graphify does not read GDScript, and this script adds it to the graph.
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.

## Jogo

- Leia `README.md` e `design/brief.md`. Responda ao usuário em português simples.
- `sim/` não pode depender de `view/`, `ui/` nem de nós: é a base da futura partida online.
- Sem `class_name` e sem autoload: as atualizações chegam por pacote carregado depois do início.
- `boot.gd` não pode usar `preload` do jogo. Mudou `boot.gd`, permissões ou o Godot: precisa de APK novo com a mesma chave e `min_apk`.
- Antes de publicar: `tools/dev/t.sh` com `test_sim.gd`, `test_touch.gd`, `test_motion.gd` (sem e com `real`) `test_feet.gd` e `test_vida.gd` (todos em `tools/dev/`).
- Estética séria e apagada, armas e roupas históricas, sem música na luta: ver `design/brief.md`.
- Personagens: `tools/build_character.py` gera tudo em `assets/characters/`; não edite os `.glb` à mão. Braços: `_arm` em `view/fighter_rig.gd` (mão sempre no cabo, punho limitado por `WRIST`). Depois de mexer em pose ou braço, rode também `tools/dev/arms.gd` (e `tools/dev/arms_real.gd` no realista) e olhe `tools/dev/close.tscn` de perto.
