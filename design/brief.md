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
| Clareira | Tainá, Akemi | distância; fintas e cortes baixos | aprendiz, veterano |
| Estrada | Bento, Mestre Aurora | não bloquear tudo; paciência | duelista, mestre |
| Píer | Ícaro | passo lateral contra estocada | duelista |

**Na tela do duelo:** nomes, assaltos ganhos, fôlego, ferimentos, tempo, direcional e três botões.

**Músicas:** menu (violão calmo, 84 bpm), duelo A (tenso com tambor, 116 bpm), duelo B (104 bpm). Som ambiente para cada lugar. Falas: uma antes e uma depois de cada duelo da Jornada, só em texto (`game/rivals.gd`).

**Depois:** partida online (a lógica já é determinística e separada da tela), versão PC.

## Luz e ambiente

Uma civilização que vive há muito tempo no subsolo. Não existe sol: toda luz vem de luminária industrial, lâmpada, painel ou lanterna. Sem claridade uniforme, sem cor saturada demais, sem futurismo.

- **Luz refletida e oclusão:** calculadas antes, por radiosidade com 4 rebatidas, e lidas de um volume 3D.
- **Ao vivo:** 5 luminárias por cenário com queda pela distância, duas com sombra, e o clarão das faíscas.
- **Leve:** opção com uma sombra só, sem facho no ar nem ajuste de cor. O celular que ficar abaixo de 40 quadros por segundo passa sozinho para ela.

## Fôlego

O corpo desacelera junto com a barra: com ela zerada, anda a menos da metade da velocidade e golpeia mais devagar. Abaixo da marca (50) só faz uma ação por vez: não anda com a guarda erguida, não finta e não emenda esquiva em golpe.
