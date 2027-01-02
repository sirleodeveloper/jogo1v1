# Imagem realista: o que cada técnica pedida virou

Motor: Godot 4.7.2, renderizador `mobile` (Vulkan) no Android. Regra da casa: 60 fps no nível Máxima.

| Pedido | Situação | Onde |
|---|---|---|
| Luz direcional, hora e tempo variáveis | feito: 5 momentos com passagem gradual | `real/clima.gd` |
| Céu dinâmico, dispersão no ar, nuvens | feito: céu calculado, nuvens de foto que andam | `backdrop.gdshader`, `tools/real/ceu.py` |
| IBL e luz indireta (GI) | feito por conta própria: `bounce()` e `mirror()` seguem a hora. SDFGI e VoxelGI não existem no `mobile` | `luz.gdshaderinc`, `corpo.gdshaderinc` |
| Luz volumétrica, névoa variável, poeira | feito por vértice. A névoa volumétrica do motor não existe no `mobile` | `air.gdshader`, `poeira.gdshader` |
| Sombras suaves, próprias e de contato | feito: penumbra cresce com a distância; contato calculado sob solas e corpo | `ground.gdshader`, `arena.gd` |
| Cascatas de sombra (CSM) | não usado: só os lutadores fazem sombra ao vivo, em 12 m; uma cascata já dá a nitidez toda | `arena.gd` |
| Sombra de capim, copas e pedras | calculada antes (traçado de raios); balança com o vento, anda e encolhe com o sol | `tools/real/field.py` |
| SSAO ou GTAO | não: o SSAO do motor não existe no `mobile`. Oclusão pré-calculada no lugar | texturas `_n`, `_m`, `chao_n` |
| Grama na GPU, instâncias, LOD, corte por câmera, vento em camadas, mola amortecida | feito | `folha.gdshader`, `planta.gdshader`, `vento.gdshaderinc`, `flow.gd` |
| Pés: IK, altura e inclinação do chão, trava, quadril | feito e medido | `real/rig.gd`, `tools/dev/test_feet.gd` |
| PBR (cor, relevo, rugosidade, oclusão) | feito | `real/shaders/` |
| Parallax no chão | não: custo por ponto alto para um relevo de 3 cm que já é malha | |
| HDR, tone mapping, cor e exposição | feito: AgX; exposição e balanço de cor seguem a hora | `clima.gd` |
| Exposição automática do motor, TAA | não existem no `mobile`; usamos MSAA dentro de uma imagem própria (veja Bordas) e folhas com largura mínima | `quality.gd`, `janela.gd` |
| Bloom | não: o glow do motor refaz um buffer por quadro no Android (godot#126228). O clarão do sol é desenhado | `air.gdshader`, `flare.gdshader` |
| Motion blur | não na tela toda (borra a leitura do golpe); a lâmina tem rastro | `view/trail.gd` |

## Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas)

| | antes | depois |
|---|---|---|
| folga do pé apoiado, 95% dos quadros | 12,5 mm no ar | 4 mm assentado na terra |
| maior afundamento | 50 mm | 6 mm |
| deslize somado, parado e andando | 7,4 m | 1,7 m |

## Pano (`real/pano.gd`, `real/shaders/pano.glsl`)

As hakamas, as mangas do quimono, a calça do manto e as saias (cota, túnica, manto) são simuladas na placa de vídeo: grade de 40×20 pontos por peça, 120 passos por segundo, com peso, vento, dobra, costura e o corpo como obstáculo.

- A malha guarda em que ponto da grade está cada vértice (`tools/real/gaiola.py`, gera também `assets/real/*.pano.bin`).
- O resultado é um *desvio* da pose normal dos ossos: textura zerada = roupa como antes. Sem Vulkan, ou se o app cair duas vezes no começo (`user://pano_prova`), voltam as molas.
- Regra da hakama: o pano de cada perna fica fora da própria perna.

## Golpes (`real/golpes.gd`)

Cada golpe de katana é uma lista de 9 a 10 momentos com curva entre eles, em vez de 3 poses. `t` = 1 é o contato e cai no mesmo quadro da simulação: tempo, alcance e dano não mudaram. Um corte lateral com a lâmina já à esquerda volta pelo outro lado (`back`). A mão esquerda fica sempre no cabo (`_arm` em `real/rig.gd`); confira com `tools/dev/t.sh tools/dev/arms_real.gd`.

Para olhar: `real/dev_golpes.tscn` (tira de um golpe) e `real/dev_luta.tscn` (luta com a câmera do jogo).

## Lugares (`real/lugares.gd`)
Um só `arena.gd` monta todos: a ficha de cada lugar diz arquivos, cores, folhas, poeira, som e o que o chão devolve de luz. A luz do dia é a mesma em todos.
- **Raios de sol** (`air.gdshader`): saem sempre do sol e só passam onde a máscara `<lugar>_raios.png` mostra céu aberto entre as árvores.
- **Mata alta**: campina aberta com bambuzal ao fundo. O corpo abre caminho (`flow.gd`), o pé e a queda deitam o capim e a lâmina ceifa (`corte.gd`, mapa de 10 cm: R = altura do corte, G = pisado, que volta devagar).
- **Cerejeiras**: grama rala, pétalas pintadas no chão, soltas (voam com o passo) e caindo.
- **Densidade**: milhares de tufos por lugar (`planta.gdshader`, cabeça pesada que atrasa no vento) e, onde a planta fica pequena demais, um tapete de cor (`tapete.py`, `CARPET` em `campo.gdshader`) que continua a flor até o morro. O morro sobe no fundo para o campo aparecer inteiro.
- **Atlas de plantas**: `tufts.py` com `PLUMA=1` (campo), `FLOR=1` (cerejeiras) ou `MATO=1` (mata, chuva, savana, fiorde e castelo), `MILHO=1` (milharal) → `atlas.py` → `recorte.py`.
- **Neve** (`ground.gdshader`, `SNOW`): malha fina que afunda com pé, arrasto e corpo; borda macia, neve soprada rente ao chão.
- **Ponte da garganta** (`ponte.gd`): tábuas e cordas geradas por código; cada passo e queda solta uma onda (`onda.gdshaderinc`) que corre pela ponte. Embaixo do lutador a tábua não sai do zero.
- **Floresta na chuva** (`chuva.gdshader`, `WET`): cortinas de chuva que passam com o vento, gota no chão, na planta e no corpo, cortina ao longe dentro do próprio fundo, relâmpago (`bolt`) e trovão; `real_env.w` deixa roupa e pele molhadas.
- **Deserto, savana, fiorde e castelo**: usam as mesmas plantas com outra cor (`plant`, `blade` na ficha). O deserto tem ondinhas de areia desenhadas no chão; o castelo, calçamento com mato nas juntas. Pisada própria: areia e pedra.
- **Espelho d'água** (`agua.gdshader`): um portal grande dentro da água, a única estrutura japonesa do jogo, no plano `close` e também no espelho; céu e montanha refletidos por conta, lutadores por uma segunda câmera (desligada no Leve), ondas a cada passo.
- **Luta dentro da vegetação** (campo, mata, cerejeiras, chuva): a faixa da luta também é plantada, com plantas de até uns 60 cm na frente para esconder só até o joelho. O passo solta palha, faz som do piso (`foley`) e o mato farfalha.
- **Vento** (`vento.gdshaderinc`): rajadas que atravessam o campo em ondas, com som próprio (`rajada`).
- **Sangue e fagulha** (`fx.gd`, `solto.gdshader`): fios que quebram em gotas no sentido do corte, escuros; a planta perto fica manchada. Tudo num desenho só.
- **Sons do chão**: `tools/real/sons_chao.py` (feitos por código).
- Referência de peso: `real/dev_lugar.tscn ... mede` compara o tempo de um quadro entre versões.

Para refazer: `backdrop.py` (fundos no Blender) → `fundos.py` (recortes, `fundos.json`, raios) → `lugar.py` (chão e plantas) → `oculta.py` → `godot --import` → `importar.py` → `godot --import`. Ver um lugar: `real/dev_lugar.tscn`. O pacote não pode passar de 100 MiB (limite do GitHub).

## Bordas e nitidez (`real/janela.gd`)
- O 3D é desenhado numa imagem própria (`SubViewport`), do tamanho que o aparelho aguenta, e o shader `janela.gdshader` a leva para a tela. Assim o MSAA vale em qualquer nitidez (a regra do godot#126228 continua: escala 3D do motor sempre 1,0). Alto: MSAA 4x e até 1440 linhas.
- O motor junta as amostras antes de ajustar o brilho, então pessoa escura contra céu claro ainda serrilha. `janela.gdshader` alisa a borda de novo na imagem pronta e só depois amplia, sem borrar.
- Capim: `alpha_to_coverage` com borda de largura fixa em pontos da tela (`planta.gdshader`). `ALPHA_ANTIALIASING_EDGE` precisa ser 0,5: com 0 a borda endurece.
- Cabelo: mechas de seção arredondada, e o risco dos fios some quando fica menor que um ponto.
- Fotos grandes (`real/foto.gd`): fundos de 4096 de largura e pele de 2048×2048 vão no pacote como WebP com nome `.bin`, para o importador não mexer, e abrem inteiros na memória.

## Personalização (`real/visual.gd`, `real/pecas.gd`)
- O visual é um dicionário simples, guardado em `save.gd` (`visual`). `Visual.fix()` conserta qualquer valor estranho; `Visual.build()` entrega o que o duelo e o corpo usam; `Visual.rival()` sorteia o rival pela semente.
- Pessoa e cenário na mesma imagem: `body_ambient()` usa a conta de luz do capim (sem luz de frente inventada); `soil()` e `dusty()` sobem a cor da terra do lugar pela roupa; metal reflete claridade, não o azul do céu.
- Pano: trama e couro de 1024 (`tecidos.py`, fotos do Poly Haven) e, por cima, dobras largas (`dobra.png`, feita por `amassado.py`) que mexem na luz, na sombra e no desgaste.
- Pele: `pessoas.py` mistura as fotos do MakeHuman pela origem e idade da pessoa e usa só a variação em volta do tom médio; o tom e a troca de cor continuam os de cada um.
- Custo do Alto: MSAA 2x (a borda ainda passa por `janela.gdshader`) e mais pontos na tela valem mais que MSAA 4x com a nitidez caindo para 57%. `janela.gdshader` só procura degrau onde as leituras da ampliação já mostram um.
- Pessoa (rosto, pescoço, mãos e olhos, uma malha só): `pessoas.py` esculpe e monta a pele, `mechas.py` faz cabelo e barba em mechas sólidas, `exporta.py` junta tudo em `pessoas.bin` (Brotli) com versões reduzidas para longe. `pecas.gd` monta no esqueleto do traje. `skin.gdshader` troca a cor da pele pela proporção entre a cor pintada (`pele` em `pessoas.json`) e a escolhida, sem mexer em olho, sobrancelha e contorno. A transparência da textura marca o couro cabeludo, que recebe a cor do cabelo.
- Traje: `<traje>_<m|f>.glb` com `.json` e, se tiver pano solto, `.pano.bin`. `body.py` → `sim.py` → `dress.py` (`traje_japao.py`, `traje_mundo.py`) → `gaiola.py`. Chapéus, elmos e máscaras: `cabeca_<m|f>.glb` (`cabeca.py`). Cota de malha: `malha.py`. Espadas e guardas: `espadas.py`.
- Malha com ossos montada em código não aceita `ARRAY_FLAG_COMPRESS_ATTRIBUTES`: os pontos saem voando.
- WebP com transparência: gravar com `exact=True`, senão a cor some onde o alfa é zero.
- A coxa debaixo da saia é encolhida em `gaiola.py`; o raio de cada perna para o pano vai em `rest.q` (`pano.glsl`).
- Pacote novo de cabelo ou roupa: conferir a licença na página do pacote **e** na descrição de cada peça, e anotar em `CREDITOS.md`.
- Olhar: `real/dev_visual.tscn` (fotos de um visual) e `real/dev_lugar.tscn ... tela=visual:traje` (telas).

## Malhas dos lutadores na origem do mundo
No celular de teste (Adreno 642L, Godot 4.7.2, Vulkan) as peças com o material `cloth` de um lutador foram desenhadas com a posição do outro: a roupa andava no corpo errado. No PC não acontece. Por isso `real/rig.gd` deixa todas as malhas na origem e põe a posição do lutador no osso da bacia (`animate`): trocar uma posição pela outra não muda nada. Nos shaders do corpo, `VERTEX` já é o mundo. `tools/dev/test_telas.gd` confere.

## Atualização direta
- APK atual: ONE HIT FINISH 0.11.1 (build 14, versionCode 14, mesma chave). `tools/slim.py` tira do pacote o que ele já tem igual (`tools/apk_base.json`), então o pacote leva só o que mudou. Por isso o aviso sai com `min_apk` 14. APK novo: refazer a base com `slim.py --base` e subir o `min_apk` em `release.sh`.
- O pacote tem de ficar abaixo de 100 MiB (limite do GitHub por arquivo) sem baixar a qualidade: os atlas de plantas (4096×2048) viajam em ASTC comprimido com brotli, sem perda, e `Foto.astc` abre. `slim.py` precisa do pip `brotli` (`PY=caminho/python tools/release.sh ...`). Se um dia não couber, dividir o download; não reduzir textura (pedido do dono do jogo).
- `boot.gd` (mora no APK) baixa em pedaços de 2 MB. Com 3 falhas seguidas ou 2 minutos, abre o jogo, e `real/atualiza.gd` continua do mesmo arquivo `user://parte_*.tmp`. A abertura grava `user://apk.json` com a versão do APK.
- Física do pano desligada (`pano.can()` falso): `pano_on` fica 0 e a roupa segue os ossos. Sem isso a imagem vazia vem branca e joga a roupa 1 m para o lado. Testar com `dev_lugar.tscn ... liso`.

- Pacote abaixo de 100 MiB sem perder qualidade: `exporta.py` guarda pontos e índices de cabelo e barba como diferença (volta igual) e `slim.py` comprime atlas, chão, tecido e couro (`Foto.img` abre).

## Corpos, mangas, desempenho e som do lugar (0.15)
- `real/corpo.gd`: tipo de corpo e altura são medidas por osso aplicadas no encaixe da malha (`Skin`), sem custo por quadro e sem mexer na luta (`sim/` não sabe disso). Traje novo pode precisar de um fator em `MANGA`. Capuz: `HOOD` em `real/rig.gd`.
- `tools/real/mangas.py`: roda **depois** de `gaiola.py` e põe as mangas da cota e da túnica na simulação (peças 2 e 3; a 1 fica vazia, porque 0 e 1 são tratadas como perna).
- Pele: `skin.gdshader` abaixa o contraste ao clarear uma pintura escura; sem isso o rosto estoura em branco.
- `world_vertex_coords` entrega `VERTEX` já no mundo. Quem usa o lugar local do ponto guarda em `UV2` (`folha.gdshader`).
- Capim em canteiros de 5 m com caixa justa (`_beds`): fora da tela, não é desenhado. Fotos de perto viram quadrinhos (`tools/real/quadrinhos.py`, rodar depois de refazer uma foto): vazio não é desenhado, cheio sai antes do céu.
- Raios e clarão do sol só existem com sol; ondinha de poça só onde há poça. Mudança de desempenho se confere comparando a imagem com a versão anterior: só os bonecos podem mudar.
- Som: cada lugar tem `amb`, `foley` (pisada) e `blow` (força do vento). `audio.blow()` segue a mesma rajada que deita o capim. Celular quase não toca abaixo de 200 Hz: pisada só com grave some no aparelho.

## Mãos e punhos (0.15.1)
- `tools/real/maos.py data corpos pessoas assets/real` roda **depois** de `pessoas.py`/`mechas.py` e **antes** de `exporta.py`: abre a mão das pessoas, cria 15 ossos de dedo por mão e grava `maos.json` com a pegada de cada espada (pele contra a seção real do cabo), para vários tombos (cabo na diagonal da palma) e giros (fio contra os dedos). `exporta.py ... sem_pintura so_pessoas` refaz só as pessoas.
- `real/rig.gd`: `_grip_arm` escolhe, a partir do quadro anterior, o tombo e o giro que menos forçam o punho (`_strain`: mindinho, polegar, palma e torção do antebraço). `_fingers` mistura as poses vizinhas; mão sem espada usa `solta`. `pull` aproxima a espada quando a mão de trás não alcança.
- A mão de trás fica no fim do cabo (`OFF`), a da frente encosta na guarda sem atravessar. O cabo do estoque é afinado em `pecas.gd` e em `maos.py`: mudar nos dois. Espada nova: entrar em `OFF` e `GUARDA`.
- Conferir: `tools/dev/t.sh tools/dev/maos.gd` (graus de dobra por golpe) e `dev_visual.tscn ... luta ... maos [de_cima|de_tras]` (foto de perto).

## Cotovelos e antebraços (0.15.2)

- `real/rig.gd` `_pole`/`_swivel`: a direção do cotovelo sai da posição da mão. Braço caído, cotovelo para trás; braço à frente, para baixo; braço erguido, para a frente. Em volta da linha ombro-mão ele só abre para fora (até ~66°), o quanto o tronco pedir. Nunca para o lado avesso.
- `_inside`: o tronco vestido é um oval por altura, na medida do corpo escolhido. Com duas mãos, quem cede é a espada: ela vai para a frente até o antebraço esquerdo ficar fora da roupa. A mão livre contorna o corpo pelo lado e pela frente.
- Teste: `tools/dev/t.sh tools/dev/bracos.gd [parte total]` (`0 4` … `3 4` = as 18 pessoas, misturando corpos, alturas, trajes e espadas). AVESSO tem que ser zero. Restam toques de manga (DENTRO) de 1 a 4 quadros no fim do golpe baixo, pior caso 7 cm no Tadao; na defesa, uns 3 cm. Total de referência: 38.

## Atos do corpo, raspão e golpe final (0.16)

- **Tempo dos golpes** (`sim/duel_sim.gd` ATTACKS): preparação de 24 a 53 quadros conforme a espada (katana 27 a 38). Antes o corte de lado chegava em 17, abaixo do reflexo humano somado ao atraso do toque. `test_sim.gd` cobra que quem reage no quadro 18 consiga defender ou recuar de qualquer golpe. Na tela a espera é lenta e a lâmina dispara só nos últimos 8 a 12 quadros (`real/rig.gd` `_swing`).
- **Raspão** (`grazes`): esquiva na hora errada, ou só a ponta alcançando quem recua. Não conta como ferida; deixa mais lento (muito por ~1,3 s, depois 9% por corte, até 3 por ponto). Na tela: risco curto, corpo que encolhe, "De raspão".
- `real/atos.gd`: defesa por direção (em pé à frente, telhado, de lado, varrida, ponta baixa), esquiva em tempos (junta, sai, pousa, levanta), guardas de espera, vitória (fica em guarda, sacode a lâmina, relaxa). São somadas à guarda, então servem a qualquer boneco e espada.
- `real/rig.gd` `_free`: guarda solta longe do rival e fechada perto (`gap`); atraso da lâmina (`lag`) e dos ombros (`loose`); `brace` dobra braços e joelhos ao segurar um golpe.
- **Quedas** (`view/poses.gd` DEATH): ~2,6 s em quatro histórias; no corte de lado a espada finca no chão (`plant`) e sustenta o corpo até a mão ceder.
- **Golpe final** (`view/duel_view.gd`): `_kill_rate` para, arrasta e devolve o tempo; câmera fecha em quem caiu (`drama`); botões somem; ambiente emudece (`audio.hush`).
- Testes: `test_motion.gd real` mede trancos no boneco do jogo; `bracos.gd parte total atos` cobre defesas, esquivas e guarda solta (referência: 17, só toques de até 2 quadros). Fotos: `real/dev_golpes.tscn` aceita `BLOCK-over+DODGE-side+DEAD-thrust`.

## Roupa rasgada e lâmina presa (0.17)

- **Rasgo** (`real/shaders/rasgo.gdshaderinc`, até 6 cortes por corpo): a abertura é pintada com fundo falso (fibra, pano de baixo ou pele, carne), sem furar a malha. Borda desfiada, vincos em volta e pano repuxado (`torn_lift`). `cut_n` e `cut_k` saem de `real/rig.gd` `add_wound`, que assenta o corte na peça mais de fora (`_seat_cut`). Estocada tem também a saída nas costas. Mulheres e cota mostram o pano de baixo, nunca o peito. Sangue em pano claro escurece por subtração, para não virar cor-de-rosa.
- **Pedaços** (`real/trapos.gd`): retalhos de 4 x 5 pontos com peso e mola, no mundo. Uma malha só; os pontos vão no material (`nodes`). Os materiais ficam prontos no escuro (`warm`, `pool`): criá-los no golpe custava 15 ms, agora 0,4 ms. Repousam no chão, por cima da neve (`rise`) e boiam na água (`floor_y`). Uma tira fica pendurada no corte fatal. Tudo some no assalto seguinte.
- **Lâmina presa** (`real/presa.gd`): todo golpe final entra, trava, é puxado (`TEMPO`) e só então solta. Estocada e ombro alternam entre sair e **ficar fincada** (`turn_` em `duel.gd`); quem venceu termina de mãos vazias (`Atos.VAZIO`). Lado e coxa sempre saem. As mãos mandam no giro da lâmina e o corpo só a entorta (`VAI`). `fall()` segura a queda enquanto a lâmina prende: só desenho, a `sim/` não sabe de nada.
- Sons: ver a 0.18.
- Fotos: `real/dev_final.tscn` (ver o topo do arquivo): `kenji tadao thrust 60,118,260 perto fica`, com `fere`, `raspa`, `vira`, `mapa=neve`, `v:outfit=cota`, `liso` (sem simular o pano, mais rápido).
- `bracos.gd ... atos` varia de uma rodada para outra: 20 a 25 (a 0.16, medida duas vezes, deu 20 e 21).

## Peso do pano, ferida funda e sons (0.18)

- **Por que a 0.17 caiu no Alto:** o código do rasgo entrou no shader de TODA roupa, mesmo inteira. Medido no compilador da Adreno (600 e poucos): de 16 para 32 registradores sem MSAA, metade dos pontos por vez. Regra: acima de 16 registradores o pano custa o dobro; não pôr efeito raro no shader comum.
- **Variantes** (`real/mats.gd` `flag`): `RASGO` só na peça que um corte alcança (`rig.gd` `tearing`), `PAT` só em roupa estampada, `SECO` em todo lugar sem chuva. Roupa lisa: 2712 instruções e 16 registradores (0.16) → 1072 e 12. A versão rasgada é preparada no escuro antes do assalto (`duel.gd` `dark`).
- **Ferida** (`rasgo.gdshaderinc`): o corpo afunda na linha do corte, a carne aparece em camadas, o sangue escorre e encharca em volta. Na estocada, `seat_exit` mantém o furo das costas onde a lâmina de fato sai. `_bleed`: jorros cada vez mais fracos e poça que cresce.
- **Cama no mato** (`arena.gd` `_legs`): o corpo caído achata o capim debaixo e na frente dele. Sem isso, na chuva, quem perdeu sumia.
- **Queda de lado** (`view/poses.gd`): deita sobre o lado direito. Para deitar de lado usar z perto de 1,5 no quadril; x perto de 1,5 entorta o tronco (trava dos ângulos).
- **Sons** (`tools/real/sons_luta.py`): cada golpe é uma soma de camadas curtas (peso grave, corte, molhado). Vento da lâmina de 0,16 a 0,40 s e ~10 dB mais baixo; passos ~10 dB mais baixos, 8 gravações por piso, com volume e tom sorteados e uma camada de roupa.
- `dev_final.gd` precisa gravar as marcas do chão e do mato por conta própria (o lugar não anda sozinho ali); sem isso a foto sai sem sangue no chão.

## Som do corpo e do lugar (0.19)

- **Banco** (`game/audio.gd`): 500 e poucos sons curtos num bloco só, `assets/real/sons.bin`; para trocar um, mexer em `assets/sons` e rodar `tools/real/junta_sons.py`. Canais: Luta (compressor, eco do lugar), Lugar, Esquerda e Direita; um limite no fim impede estouro.
- **Passo** (`real/duel.gd` `_step`): o som sai do rumo e da pressa do corpo. Avançar `corre_`, recuar `recua_`, esquivar `salta_` e depois `pousa_`, devagar `step_`; cansaço e perna ferida arrastam. No mínimo 0,17 s entre passos do mesmo lutador.
- **Corte** (`_under`, `_cut_snd`): o som depende da peça que a lâmina achou. Pano no raspão `cpano`; pano e carne `cambos`; só pele `cpele` (sem roupa ali, ou roupa já aberta); fatal `cfundo`; estocada `fura` e, 0,13 s depois, `vara` (a ponta sai atrás). Couro rasga surdo; só ferro e malha tinem.
- **Lâmina presa**: `osso` (trava), `puxa`, `torce`, `arranca`; `jorro` segue os jatos de sangue.
- **Fôlego** (`_breathe`): só se ouve abaixo de ~60 % do fôlego ou ferido, nunca no meio do golpe. Raspão não grita. Vozes próprias de homem e mulher.
- **Lugares** (`real/lugares.gd` `SONS`, `ABERTO`): camadas de durações diferentes, sons soltos sorteados e eco por lugar. Vento forte só no aberto.
- **Chuva**: três camadas que sobem e descem com `arena.pour`, com pancada depois do trovão. Medido: sobe e desce entre -30 e -24 dB, e chega a -16 dB com o trovão.
- **Conferir sem ouvir**: `tools/dev/ouve.gd` grava uma luta e conta quantas vezes cada som tocou e com que volume.
- **Espaço** (`tools/slim.py` `cena`): as cenas `.scn` são recomprimidas sem perda em blocos de 1 MB (o Godot lê qualquer tamanho de bloco); ~3,5 MB a menos.

## Mapas novos, modos e segundo pacote (0.20)

- **Porto antigo, Coliseu grego, Floresta queimada e Milharal**: fundos em `tools/real/fundos_020.py` (roda dentro do `backdrop.py`; modelos e fotos CC0 do Poly Haven: navios, barris, caixas, busto, troncos, toco e pisos). O chão da luta continua até o fundo espelhado na borda (`piso` na ficha, `PISO` em `campo.gdshader`), com o mesmo relevo.
- **Porto**: o cais acaba em z = -13; dali em diante a água é a da foto. **Milharal**: pés de milho do `tufts.py` com `MILHO=1`, em fileiras; no meio, a faixa colhida. **Queimada**: capim do campo tingido de carvão e cinza caindo. **Coliseu**: a areia para no pódio.
- **Floresta na chuva**: fora da escolha (`ORDER`) e do pacote (`export_presets.cfg`). Os arquivos continuam no repositório; para voltar, pôr `chuva` em `ORDER` e tirar do `exclude_filter`. Quem a tinha escolhida cai no Campo.
- **Segundo pacote** (`real/extras.gd`): os quatro lugares não cabem nos 100 MB do arquivo principal. `tools/slim.py` (`EXTRA`) separa, dá nome pelo conteúdo (`extra-<sha>.pck`) e escreve `extras.json` dentro do principal; `atualiza.gd` baixa em pedaços com o jogo aberto, confere e abre na hora. Até lá o quadro do mapa mostra quanto falta. Conteúdo igual = mesmo nome = ninguém baixa de novo. Lugar novo: acrescentar em `EXTRA`.
- **Fotos dos mapas**: agora em pé, em `assets/real/cartao/mapa_<id>.bin` (ver o menu da 0.22).
- **Modos** (`real/modos.gd`): `need` (assaltos para vencer), `lethal` (até o raspão mata), `mix` (espadas sorteadas a cada assalto, `duel.gd` `_shuffle`), `chain` (emenda a próxima luta; recorde por nível em `Save.data.best`). Teste: `tools/dev/test_modos.gd`.
- **Queda sem gemido** (`sons_corpo.py`, `morre_`): as gravações de morte tinham voz de até 900 Hz. Agora é só ar saindo do peito, filtrado abaixo de 1500 Hz e sem voz.
- `mats.gd` procurava `capim.bin` pelo nome de fora do pacote: nos lugares da 0.13 em diante a luz do chão em volta vinha do Campo. Use sempre `Foto.has`.

## 0.21: luz ao vivo, rosto, cabelo, pano e reacao ao golpe

Limites do renderizador `mobile`: nao ha SDFGI, VoxelGI, SSAO/SSIL, SSR nem nevoa volumetrica. O que segue faz o papel deles sem trocar de renderizador nem de APK.

- **Luz indireta** (`real/sonda.gd`, `shaders/sonda.glsl`, `shaders/sonda.gdshaderinc`): grade de 32 x 6 x 5 sondas que anda com a luta. Passo 0 calcula o sol em cada palmo do chao (copa + sombra dos corpos); passo 1 guarda em cada sonda quanto cada lutador tapa e de que lado (harmonicos de 1a ordem) e a claridade do chao em volta. Sem sorteio, entao nao cintila. Os corpos leem no vertice; o chao, no fragmento. So' Medio e Alto; usa o buffer de capsulas do pano e a mesma trava de seguranca dele. Sem ela `gi_on` = 0 e vale a conta antiga.
- **Sombra das copas**: curva mais larga em `leaves_lod`; no corpo, media entre a imagem nitida e uma borrada.
- **Rosto** (`real/rosto.gd`): 14 formas FACS por pessoa em `rostos.bin`, olhos e queixo com osso. Humor por estado da luta; piscada com relogio proprio; olhar em saltos, preso ao rival.
- **Cabelo** (`real/fios.gd`): correntes de ossos com peso, vento e colisao. Parado fica como foi esculpido. Com a cabeca tombada a raiz perde forca e o cabelo escorre.
- **Reacao** (`real/reacao.gd`): rosto, ombro, tronco, braco, perna e costas. Tranco (molas) + protecao (pose) somados 'a animacao, na forca e no rumo do golpe. No meio de ataque ou defesa cai para 25% para a lamina nao sair do lugar. A luta (`sim/`) nao muda.
- **Pano**: `TECIDO` em `pano.gd` da' ar, dobra, atrito e corte por material; o vento e' o do lugar (`arena.breeze_at`), o mesmo do capim.
- **Refazer os dados**: `tools/real/vida.py` (usa `rostos.py` e `correntes.py`) le' o `pessoas.bin` e grava `pessoas.bin`, `pessoas.json` e `rostos.bin`. As expressoes saem das unidades de expressao do MakeHuman (CC0).
- **Teste**: `godot --headless -s tools/dev/test_vida.gd` (FALHAS: 0). Comparar luz: `real/dev_final.tscn ... semgi`.
- **Bigode** (0.21.1): `correntes.bigode` penteia as 14 mechas sobre o labio de cada pessoa, com os mesmos pontos de antes. Nenhum ponto passa de poucos milimetros da pele; a parte de cima da boca leva o bigode junto nas expressoes.

## Menu em cartões (0.22)
- **Quadro do início** (`real/fundo.gd`, `shaders/menu.gdshader`): a arte enviada pelo dono do jogo, sem os textos (LaMa, Apache 2.0), com a paisagem estendida em volta (o quadro mostra mais longe desde a 0.23) até 20:9 e ampliada para 2400 x 1080 (Real-ESRGAN, BSD). `assets/real/menu/vento.png` diz onde o vento mexe: R = folhagem, G = capim, B = fitas das espadas. Folhas e névoa são desenhadas na hora.
- O quadro cobre o 3D: fora da personalização a janela 3D não desenha (`UPDATE_DISABLED`), e o celular descansa.
- **Abertura (0.23)** (`real/abertura.gd`, teste `tools/dev/test_abertura.gd`, fotos `real/dev_abertura.tscn`): o nome sobre o preto, a katana corta, as duas metades abrem como cortina. O menu é montado enquanto o nome está parado na tela, então o tranco não aparece. Um toque adianta. Só na entrada; quem passa `force` (testes e fotos) pula.
- **Letreiro** (`assets/real/menu/nome.bin`): Bebas Neue (OFL), gasta por `tools/real/logo.py`. Só aparece na abertura.
- **Símbolos** (`assets/real/menu/s_*.bin`): `tools/real/simbolos.py`; origem e licença em `assets/real/menu/CREDITOS.md`.
- **Moldura** (`F.frame` em `ui/fino.gd`, `tools/real/moldura.py`): ferro velho em todo cartão; a dourada, de cravos vermelhos, é a do escolhido.
- **Carrossel** (`ui/rolo.gd`): cartões em pé; o do meio é o escolhido. Arrastar, tocar num do lado ou soltar com impulso. `settle()` leva o rolo ao destino antes de trocar de tela ou jogar.
- **Cartões parados** (`F.card` em `ui/fino.gd`): Jogar, Personalização, Configurações e as telas que só têm saídas.
- **Fotos dos cartões**: `real/dev_cartoes.gd` fotografa cada opção em estúdio, `tools/real/cartoes.py` põe o fundo e grava em `assets/real/cartao/`. Opção nova na personalização precisa da sua foto (`test_telas.gd` cobra).
- **Letra**: nada abaixo de 24 pontos no menu (fora a versão do jogo), botões com 50 de altura ou mais.
