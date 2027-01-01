# ONE HIT FINISH

Duelos de espada 1v1 em cenários sérios e enevoados, para Android, feitos em Godot 4.7. Sem barra de vida: um golpe bem colocado decide.

![Duelo](production/qa/evidence/10_duelo_hit_fatal.jpg)

## Jogar
Baixe e instale o [um-golpe.apk](https://github.com/sirleodeveloper/jogo1v1/raw/downloads/um-golpe.apk). Depois disso o jogo procura versões novas ao abrir e se atualiza sozinho.

| Controle | Celular | Teclado |
|---|---|---|
| Andar (qualquer direção) | direcional livre | setas ou WASD |
| Atacar (com direção) | espada | J ou Z |
| Bloquear / aparar / fintar | escudo | K ou X |
| Esquivar (com direção) | setas | L ou C |

## Pastas
- `sim/`: regras do duelo, robô e conta das espadas. Não depende da tela.
- `view/`: personagens, espada, câmera, cenários. `shaders/`: visual pintado.
- `view/poses.gd`: guardas, golpes e ritmo de cada categoria de arma. `view/fighter_rig.gd`: transições, inércia, passos e roupas.
- `view/arena.gd`: cenários em camadas pintadas (fundo, meio, campo, chão, frente) e a luz que cai sobre os lutadores. As camadas saem de `tools/build_scene.py` e `tools/scenes.py` (precisa de `bpy`, cerca de 5 min por cenário) e `tools/pack_scenes.py` recorta e grava em `assets/scenes`.
- `view/grass.gd` e `shaders/grass.gdshader`: capim vivo. As moitas saem em poucos desenhos e o vento, a curva de cada folha e o caminho aberto pelos lutadores são feitos no vídeo. `game/pace.gd` rareia o capim antes de baixar a nitidez.
- `shaders/water.gdshader` e `mirror.gdshader`: água que reflete o céu pintado e os lutadores. `fall.gdshader`: pétalas e neve. `mist.gdshader`: névoa que anda.
- `view/engrave.gd` e `ui/pad.gd`: gravuras prontas e o desenho que o jogador faz na lâmina.
- `tools/dev/vistas.sh`: refaz os retratos dos lugares usados em Campanha e Treino.
- `view/fx.gd`: sangue, poeira e fagulhas, criados uma vez só e reaproveitados.
- `game/pace.gd`: quadros no compasso da tela e nitidez que se ajusta ao celular, sempre com a tela escura.
- `game/diary.gd`: diário de falhas no próprio aparelho (Opções > Relatório de falhas).
- `ui/`, `game/`: controles, telas, som, progresso, rivais.
- `boot.gd`: atualização. É a única parte que só muda com APK novo.
- `tools/build_audio.py`: corta e mistura as gravações listadas em `assets/audio/CREDITOS.md`.
- `tools/`: geradores de arte e som, testes e publicação. `design/brief.md`: o projeto em uma página.

## Jogo realista (ramo `realista`)
- `real/main.gd` e `real/telas.gd`: menu (Jogar › Online, Solo › Treino, Campanha; Configurações › Gráfico, Volume). `real/modos.gd`: modos de luta. `real/extras.gd`: segundo pacote, com os lugares que não cabem no principal. `ui/fino.gd`: letras e linhas das telas.
- `real/visual.gd`: as dezoito pessoas e o catálogo do que se pode vestir e empunhar. `real/pecas.gd`: monta rosto, cabelo, barba e espada. Detalhes em `design/render.md`.

## Testar
```
tools/dev/t.sh tools/dev/test_sim.gd            # regras e níveis do robô
tools/dev/t.sh tools/dev/test_sim.gd balance    # vitórias por espada, estilo e peso
tools/dev/t.sh tools/dev/test_touch.gd           # toques na tela
tools/dev/t.sh tools/dev/test_motion.gd          # procura trancos na animação
tools/dev/t.sh tools/dev/test_telas.gd           # aperta tudo nas telas do jogo realista
tools/dev/t.sh tools/dev/arms_real.gd novos      # braços: corpos femininos e espadas novas
tools/dev/t.sh tools/dev/fit.gd                  # encaixe da mão no cabo em cada golpe
tools/dev/snap.sh res://tools/dev/walk.tscn -- andar.png   # tira de filme da passada
```

## Publicar uma atualização
```
tools/release.sh 0.1.1 "o que mudou"
```
Aumenta a versão, empacota o jogo, envia o pacote para o ramo `downloads` e muda `updates/version.json`. Os celulares pegam na próxima abertura.

APK novo só é preciso ao mudar `boot.gd`, permissões, ícone ou a versão do Godot. Ele tem de ser assinado com a mesma chave (`KEYSTORE` e `KEYSTORE_PASS` em `tools/export.sh apk`). A chave não fica no repositório.

## Créditos
Arte, música e código produzidos com apoio de IA. Corpos derivados dos dados CC0 do MakeHuman. Sons gravados: coleções CC0 (Nox Sound Design, BigSoundBank, Kenney, Ben Burnes e outras), mais um tambor de whatsanickname4u (CC BY 3.0); lista em `assets/audio/CREDITOS.md`. Fontes Shippori Mincho e Alegreya Sans (OFL, licenças em `assets/fonts`).
