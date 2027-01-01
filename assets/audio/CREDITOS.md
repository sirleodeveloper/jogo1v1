# De onde vêm os sons

Quase tudo é gravação real em domínio público (CC0), cortada e misturada por `tools/build_audio.py`.

- OpenGameArt (CC0): Medieval sound effects (weapon impacts), Fantasy weapons and apparel sfx library, Swish bamboo stick, 150 combat sound effects, Fleshy bone break, Metal impact sounds, Hit sounds, 15 vocal male strain/hurt/pain, Pain sounds by emopreben, Breathing tired, Wind1, Water waves, Crows singing, Crow caw, Fire crackling, Droning sound effects.
- Kenney, RPG Audio (CC0): tecido e couro.
- Freesound (CC0): 320521 (deleted_user_2906614), 395364 (ihitokage), 370204 (nekoninja), 441666 (ethanchase7744), 394877 (deleted_user_6479820), 523230 (magnuswaker), 117611 (swiftoid), 454092 (kyles).
- Tambor: "taiko1.aif", de whatsanickname4u (https://freesound.org/people/whatsanickname4u/sounds/95624/), licença CC BY 3.0 (http://creativecommons.org/licenses/by/3.0/), cortado e filtrado.

A música do menu foi composta e tocada por código neste projeto, com esse tambor, um dos ventos e uma das notas graves acima.

Mato, corte no capim, rajada e trovão (`mato`, `corte`, `rajada`, `trovao`) foram feitos por código em `tools/real/sons_chao.py`, sem gravação de terceiros.

Pisadas por terreno (`step_grama`, `step_seca`, `step_folhas`, `step_areia`, `step_pedra`, `step_neve`, `step_madeira`, `step_lama`, `step_agua`) e som de cada lugar (`amb_campo`, `amb_deserto`, `amb_savana`, `amb_fiorde`, `amb_castelo`, `amb_mata`, `amb_sakura`, `amb_neve`, `amb_garganta`, `amb_lago`) saem de `tools/real/sons_passos.py`, que corta, filtra e mistura:

- Pacote Footfall Sounds, todo CC0: "Impact Sounds" de Kenney (www.kenney.nl); "Different steps on wood, stone, leaves, gravel and mud", de TinyWorlds; "Fantozzi's Footsteps (Grass/Sand & Stone)", de Fantozzi.
- Água: gravação 197023 de Yuval no Freesound (CC0), pelo env_sounds do Minetest Game.
- Vento: 217506, de felix.blume (CC0). Pássaros: 156826, de kvgarlic (CC0). Riacho: 333987, de gluckose (CC0). Noite de verão: "Crickets Chirping At Night", de Lisa Redfern (domínio público).
- Ondas (só em `amb_fiorde`): "Waves", de Luftrum (https://freesound.org/people/Luftrum/sounds/48412/), licença CC BY, na edição de Porrumentzio para o aplicativo Blanket; aqui recortada, filtrada e somada ao vento.
- Grilos, corvo, pingos e baques graves: feitos por código.

Sons da luta (`whoosh`, `dodge`, `carne`, `carnef`, `fura`, `osso`, `puxa`, `arranca`, `sangue`, `rasgo`, `placa`, `placaf`, `knee`, `body`, `roupa` e as pisadas `step_*`): montados em camadas por `tools/real/sons_luta.py` com gravações reais, todas CC0, reunidas em https://github.com/Robj1925/free-sfx-library:

- Ben Burnes: "Micro Pack: CaptSubtle Melon" (melancia golpeada, rasgada e espremida: é a carne), "Micro Pack: Organic Wooshes" (varas no ar), "Micro Pack: Kitchen Knives" (facas), "Retail Therapy Sample Pack" (pano, couro, baques, metal).
- Kenney (www.kenney.nl): "Impact Sounds" e "RPG Audio".
- rubberduck: "40 CC0 water / splash / slime SFX", "25 CC0 mud SFX", "75 CC0 breaking / falling / hit SFX", "100 CC0 SFX #2".
- Warfork (Team Forbidden): lâmina em corpo.
- Coleções soltas de assobio curto, pano e papel rasgado da mesma biblioteca.
- As pisadas usam ainda as gravações da lista anterior como textura do chão.

Chuva (`amb_chuva`): "Rain", de alex36917 (https://freesound.org/people/alex36917/sounds/524605/), licença CC BY, na edição de Porrumentzio para o aplicativo Blanket; aqui recortada, filtrada, dobrada e somada a goteiras feitas por código.
