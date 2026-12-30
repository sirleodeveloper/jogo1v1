# Um Golpe

Duelos de espada 1v1 para Android, feitos em Godot 4.7. Sem barra de vida: um golpe bem colocado decide.

![Duelo](production/qa/evidence/10_duelo_hit_fatal.jpg)

## Jogar
Baixe e instale o [um-golpe.apk](https://github.com/sirleodeveloper/jogo1v1/raw/downloads/um-golpe.apk). Depois disso o jogo procura versões novas ao abrir e se atualiza sozinho.

| Controle | Celular | Teclado |
|---|---|---|
| Direções | direcional | setas ou WASD |
| Atacar (com direção) | espada | J ou Z |
| Bloquear / aparar / fintar | escudo | K ou X |
| Esquivar (com direção) | setas | L ou C |

## Pastas
- `sim/`: regras do duelo, robô e conta das espadas. Não depende da tela.
- `view/`: personagens, espada, câmera, cenários. `shaders/`: visual pintado.
- `view/lights.gd`: todas as luminárias. A luz refletida e a oclusão são calculadas por `tools/build_light.py` e ficam em `assets/light/`. **Mexeu nas lâmpadas ou nos objetos do cenário, rode esse script de novo** (cerca de 40 s; precisa de `numpy` e `scipy`).
- `ui/`, `game/`: controles, telas, som, progresso, rivais.
- `boot.gd`: atualização. É a única parte que só muda com APK novo.
- `tools/`: geradores de arte e som, testes e publicação. `design/brief.md`: o projeto em uma página.

## Testar
```
tools/dev/t.sh tools/dev/test_sim.gd            # regras e níveis do robô
tools/dev/t.sh tools/dev/test_sim.gd balance    # vitórias por espada, estilo e peso
godot --headless --fixed-fps 60 -s tools/dev/test_touch.gd
```

## Publicar uma atualização
```
tools/release.sh 0.1.1 "o que mudou"
```
Aumenta a versão, empacota o jogo, envia o pacote para o ramo `downloads` e muda `updates/version.json`. Os celulares pegam na próxima abertura.

APK novo só é preciso ao mudar `boot.gd`, permissões, ícone ou a versão do Godot. Ele tem de ser assinado com a mesma chave (`KEYSTORE` e `KEYSTORE_PASS` em `tools/export.sh apk`). A chave não fica no repositório.

## Créditos
Arte, sons, músicas e código produzidos com apoio de IA. Corpos derivados dos dados CC0 do MakeHuman. Fontes Caveat Brush e Nunito Sans (OFL, licenças em `assets/fonts`).
