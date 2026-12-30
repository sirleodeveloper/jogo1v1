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
