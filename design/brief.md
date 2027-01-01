# ONE HIT FINISH

**Frase do jogo:** duelo de espadas 1v1 em que quase todo golpe limpo decide, e a espada que você monta muda o jeito de lutar.

**Loop principal**
1. Escolha a pessoa, vista-a e monte a espada.
2. Lute melhor de três contra o robô: andar livre em volta do rival, medir distância, atacar em 4 direções, bloquear, aparar, esquivar, cuidar do fôlego.
3. Aprenda com o resultado, ajuste a espada e tente de novo.

**Regras**
- Sem barra de vida. Cada golpe tem uma gravidade: força da espada x tipo de golpe x momento. De 100% para cima é fatal.
- Abaixo disso corta o braço (ataque mais lento e mais fraco, bloqueio custa mais) ou a perna (manca, esquiva e investe menos). Quem sangra perde fôlego máximo até 55. O segundo ferimento sempre decide.
- Contra-ataque e abertura aumentam a gravidade. Aos 40 s começa a morte súbita.
- Sem especiais, poderes ou habilidades. No jogo realista não há estilo de luta: a espada (modelo, tamanho e peso) decide tudo.

**Fases (Campanha)**

| Lugar | Rivais | Objetivo | Dificuldade |
|---|---|---|---|
| Floresta de cerejeiras | Tainá | distância | aprendiz |
| Mar de capim, lua cheia | Bento | não bloquear tudo | duelista |
| Espelho sem fim, lua dentro da água | Ícaro | passo lateral contra estocada | duelista |
| Passo nevado | Akemi | fintas e cortes baixos | veterana |
| Acima das nuvens | Mestre Aurora | paciência | mestre |

No treino há ainda campo de lírios, capim branco e abadia caída.

**Na tela do duelo:** nomes, assaltos ganhos, fôlego, ferimentos, tempo, direcional e três botões.

**Som:** música só no menu (nota grave, koto esparso, sopro, tambor). Na luta, nenhuma: só vento, passos, aço, golpe e corpo, de gravações reais. Falas: uma antes e uma depois de cada duelo da Campanha, só em texto (`game/rivals.gd`).

**Depois:** partida online (a lógica já é determinística e separada da tela), versão PC.

## Menu e personalização (realista 0.13)

- **Itens (0.20):** Jogar › Online (em desenvolvimento), Solo › Treino › Mapa, Personalização, Nível, Modo e Jogar, Campanha (em desenvolvimento). Configurações › Gráfico (qualidade, mostrar FPS) e Volume (geral, luta, ambiente, vibração). O menu é a própria cena do campo, sem ninguém.
- **Hora e clima:** sempre sorteados a cada luta. O jogador não escolhe em nenhum modo.
- **Pessoas:** dezoito, nove homens e nove mulheres, de povos diferentes: Kenji, Tadao, Eirik, Kwame, Rodrigo, Arjun, Bayar, Farid, Manu, Aiko, Mei, Isolda, Zahra, Makena, Citlali, Leila, Astrid e Nandi. Cada uma tem rosto, idade e marca próprios e chega com a sua figura. Qualquer pessoa pode ter qualquer cor de pele (15 tons, do mais claro ao mais escuro). O traje de samurai (armadura) saiu.
- **Mapas:** catorze, de regiões diferentes: Campo, Milharal, Floresta queimada, Porto antigo, Coliseu grego, Deserto, Savana, Fiorde, Castelo em ruínas, Mata alta, Cerejeiras, Neve, Espelho d'água e Ponte da garganta. O portal japonês só existe no Espelho d'água. A Floresta na chuva está guardada, fora do jogo por enquanto.
- **Modos:** Melhor de três; One Hit (melhor de três, qualquer acerto mata); Aleatório (melhor de três, espadas sorteadas a cada assalto); Contínuo (uma luta atrás da outra até cair, com recorde).
- **Arte das pessoas:** o mesmo realismo do cenário. Pele com poro, mancha e ruga de foto; sobrancelha fio a fio; roupa amassada e gasta, com a poeira do lugar na bota e na barra. A luz do corpo é a mesma do capim ao lado: contra o sol, a frente fica na sombra. Cada pessoa mantém o próprio rosto. O tom continua sério e apagado.
- **Personalização:** pessoa, cor da pele, cabelo e barba com cor, traje (quimono, cota de malha, gibão, túnica, manto), cabeça, rosto, cores tingidas e gastas, e a espada (lâmina, tamanho, peso, guarda, cabo, acabamento). Só o modelo, o tamanho e o peso da espada mudam a luta.

## Estética

Séria, apagada, silenciosa. Cor forte só onde importa: lírio, sol, sangue. Nada brilha.

- **Lugares:** pintados em camadas, com névoa entre elas. Um motivo grande e parado por cenário (sol, portal, árvore morta).
- **Personagens:** adultos, proporção real, rosto em planos simples, roupa pesada e gasta de cor escura.
- **Luz:** a mesma do cenário, mas a pele guarda a própria cor. Sem luz de motor, sem sombra calculada, sem pós-processo: é o que mantém o jogo leve.
- **Letras:** Shippori Mincho nos títulos, Alegreya Sans no texto. Preto, osso e vermelho de sangue seco.
- **Alvo:** 60 quadros; até 90 desenhos e 60 mil triângulos por quadro no duelo.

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

Contidos: arco fino e apagado só na ponta, conforme a velocidade real da lâmina; poucas fagulhas pequenas no ponto em que os aços se tocam. O sangue sai no sentido do corte, encharca o pano, mancha a lâmina e fica no chão até o fim do assalto. Sem rastro luminoso, clarão ou explosão de partículas.

## Roupas

Uma peça por parte do corpo, sem sobreposição: cabeça (acessório), cabelo, rosto, peitoral (da cintura para cima, já com os braços), pernas (da cintura para baixo), pés e espada (forma, desenho, cores, estilo). Cores de tingimento natural.

## Morte

Cada golpe derruba de um jeito (`DEATH` em `view/poses.gd`): de cima, ajoelha e tomba; de lado, dobra e deita; estocada, senta e cai de costas; nas pernas, desaba sobre as mãos. A espada solta, quica e para; o chapéu cai. Joelho, corpo e aço soam no quadro em que tocam o chão.

## Personagens (v0.5.0)

3D estilizado, semirrealista: proporção humana real, rosto em planos talhados, sobrancelha forte, cabelo e barba em mechas grossas, sombra suave em dois tons e meio, traço de tinta discreto nas dobras. A cor da luz do cenário sempre tinge a pele e a roupa. Nada de brilho forte.
