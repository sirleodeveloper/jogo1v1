# Um Golpe (nome provisório)

**Frase do jogo:** duelo de espadas 1v1 em que quase todo golpe limpo decide, e a espada que você monta muda o jeito de lutar.

**Loop principal**
1. Monte a espada, escolha o estilo e a aparência.
2. Lute melhor de três contra o robô: medir distância, atacar em 4 direções, bloquear, aparar, esquivar, cuidar do fôlego.
3. Aprenda com o resultado, ajuste a espada e tente de novo.

**Regras**
- Sem barra de vida. Cada golpe tem uma gravidade: força da espada x tipo de golpe x momento. De 100% para cima é fatal.
- Abaixo disso fere braço (ataque mais lento) ou perna (passo mais lento). O segundo ferimento sempre decide.
- Contra-ataque e abertura aumentam a gravidade. Aos 40 s começa a morte súbita.
- Sem especiais, poderes ou habilidades. Estilos só mudam postura e números.

**Fases (Jornada)**

| Lugar | Rivais | Objetivo | Dificuldade |
|---|---|---|---|
| Vilarejo, fim de tarde | Tainá | distância | aprendiz |
| Floresta, manhã de outono | Bento | não bloquear tudo | duelista |
| Castelo, noite no pátio | Ícaro | passo lateral contra estocada | duelista |
| Ruínas à beira do lago, luar | Akemi | fintas e cortes baixos | veterana |
| Campo aberto ao pé da serra | Mestre Aurora | paciência | mestre |

**Na tela do duelo:** nomes, assaltos ganhos, fôlego, ferimentos, tempo, direcional e três botões.

**Músicas:** menu (violão calmo, 84 bpm), duelo A (tenso com tambor, 116 bpm), duelo B (104 bpm). Som ambiente para cada lugar. Falas: uma antes e uma depois de cada duelo da Jornada, só em texto (`game/rivals.gd`).

**Depois:** partida online (a lógica já é determinística e separada da tela), versão PC.

## Luz e ambiente

Mundo medieval, natural e construído: matas, serras, castelos, ruínas, vilarejos. A luz vem do céu, do sol ou da lua, e do fogo: tochas, braseiros, lanternas, janelas. Nada industrial ou moderno.

- **Luz refletida e oclusão:** calculadas antes, por radiosidade com 4 rebatidas, e lidas de um volume 3D.
- **Ao vivo:** sol ou lua com sombra e até 4 fogos por cenário, com queda pela distância.
- **Leve:** opção com sombra mais simples, sem facho no ar nem ajuste de cor. O celular que ficar abaixo de 40 quadros por segundo passa sozinho para ela.

## Fôlego

O corpo desacelera junto com a barra: com ela zerada, anda a menos da metade da velocidade e golpeia mais devagar. Abaixo da marca (50) só faz uma ação por vez: não anda com a guarda erguida, não finta e não emenda esquiva em golpe.

## Armas e corpo

Cada lâmina pertence a uma categoria, que muda postura, passo e os quatro golpes. O estilo de luta ajusta a guarda por cima.

| Categoria | Lâminas | Corpo |
|---|---|---|
| Uma mão | gládio, espada nórdica | fechado, golpe curto do ombro, volta rápida |
| Lâmina curva | sabre, cimitarra, falcione | três quartos, corte redondo que atravessa |
| De ponta | rapieira, jian, estoque | de lado, braço estendido, investida longa |
| Duas mãos | espada longa, montante, claymore, katana | base larga, força do quadril, peso no fim do golpe |

O golpe nasce no pé e no quadril, passa pelo peito e chega por último na lâmina. Trocas de pose guardam o embalo do corpo. Aço bloqueado volta; quem apanha reage conforme a direção.

## Efeitos

Contidos: arco fino e apagado só na ponta, conforme a velocidade real da lâmina; poucas fagulhas pequenas no ponto em que os aços se tocam; pouco sangue. Sem rastro luminoso, clarão ou explosão de partículas.

## Roupas

De épocas diferentes: túnica, gambesão, couro, malha, tabardo, couraça, gibão, quimono; capuz, coifa, elmo nasal, chapéu de ferro; capa, manta, braçadeiras, ombreiras, grevas. Cores de tingimento natural.
