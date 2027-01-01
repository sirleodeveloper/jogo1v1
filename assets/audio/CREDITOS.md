# De onde vêm os sons

Quase tudo é gravação real em domínio público (CC0), cortada e misturada por `tools/build_audio.py`.

- OpenGameArt (CC0): Medieval sound effects (weapon impacts), Fantasy weapons and apparel sfx library, Swish bamboo stick, 150 combat sound effects, Fleshy bone break, Metal impact sounds, Hit sounds, 15 vocal male strain/hurt/pain, Pain sounds by emopreben, Breathing tired, Wind1, Water waves, Crows singing, Crow caw, Fire crackling, Droning sound effects.
- Kenney, RPG Audio (CC0): tecido e couro.
- Freesound (CC0): 320521 (deleted_user_2906614), 395364 (ihitokage), 370204 (nekoninja), 441666 (ethanchase7744), 394877 (deleted_user_6479820), 523230 (magnuswaker), 117611 (swiftoid), 454092 (kyles).
- Tambor: "taiko1.aif", de whatsanickname4u (https://freesound.org/people/whatsanickname4u/sounds/95624/), licença CC BY 3.0 (http://creativecommons.org/licenses/by/3.0/), cortado e filtrado.

A música do menu foi composta e tocada por código neste projeto, com esse tambor, um dos ventos e uma das notas graves acima.

Mato, corte no capim, rajada e trovão de perto (`mato`, `corte`, `rajada`, `trovao`) foram feitos por código em `tools/real/sons_chao.py`, sem gravação de terceiros.

## Sons da luta, do corpo e dos lugares (0.19)

Os sons curtos ficam em `assets/sons` e vão para o jogo num bloco só (`assets/real/sons.bin`, por `tools/real/junta_sons.py`). São camadas montadas por `tools/real/sons_corpo.py`; os sons contínuos de lugar, chuva e menu (`amb_*`, `chuva_*`, `longe_*`) saem de `tools/real/sons_lugar.py`. Todas as gravações são CC0, lidas destas coleções:

- https://github.com/zhuxu317/game-sfx-skill: passos, saltos e pousos por terreno, galhos, respingos e carne, de Nox_Sound_Design; capim ao vento, vento de Miguel e ondas da Normandia, de Joseph Sardin; floresta de Floris, de Karlunun; vento de inverno, de klangfabrik; cachoeiras de Þingvellir, de dikolson; rio Vístula, de RandomMind; chuva de Illinois, de kvgarlic; aguaceiro, de XeonFolf; chuva no guarda-chuva, de Pierre SIBANARCO; trovão, de richwise; tempestade no Quebec, de Wilfredor; começo de tempestade, de secretmojo; panos, papéis e fitas, de OwlishMedia; toques de Kenney.
- https://github.com/Lushegs01/CampOS-Worlds: BigSoundBank, de Joseph Sardin (homem e mulher sem fôlego, espadas no ar, quedas de corpo, bandeira).
- https://github.com/Robj1925/free-sfx-library: Ben Burnes ("CaptSubtle Melon", "Organic Wooshes", "Kitchen Knives", "Retail Therapy"), Kenney ("Impact Sounds", "RPG Audio"), rubberduck ("75 CC0 breaking / falling / hit SFX" e outros), vozes e lâminas de Warfork (Team Forbidden), assobios e pano rasgado avulsos.
- https://github.com/DomLynch/RPG-game, com gravações do Freesound: 504615 "Slicing through flesh" (NeoSpica), 323525 "Bloody Blade" (Kreastricon62), 528834 "Meaty Splosh" (magnuswaker), 30931 "rip_tear FLESH!" (aust_paul), 547042 "Hit Impact Sword 3" (CogFireStudios), 416838 e 416839 (tonsil5).
- https://github.com/StarKnightt/counter-strike-in-browser: 635049 "Flesh Stabs and Slashes 2" (sillygrizzlies).
- https://github.com/AH64-dll/flash-of-the-blade: 840716 (Nomagician), 876166 (Assetsmith), 522701 (julianmateo_), 683101 (florianreichelt), 504618 (NeoSpica), só os arquivos marcados CC0.
- https://github.com/ethan35487/Arena-fighter: golpes no ar, de StarNinjas.
- https://github.com/regahr/sound-stash: 344416 (jawbutch), 401333 (ckvoiceover), "Breathing tired" (mikeask), "Fabric rustling" (Iochi Glaucus).
- Vozes: "Female Hurt Grunts & Groans", de AuraVoice; "Male Grunt/Yelling sounds", de HaelDB.
- O tambor CC BY da lista acima também está em `m_luta` e, bem ao fundo, em `amb_menu`.

Ficaram de versões anteriores: aço (`clang`, `block`, `parry`, `guard_break`, `draw`, `sword_drop`), placa (`placa`, `placaf`) e a base das pisadas `step_*` (`tools/real/sons_passos.py`: "Impact Sounds", de Kenney; "Different steps…", de TinyWorlds; "Fantozzi's Footsteps", de Fantozzi; água 197023, de Yuval; todas CC0).

Nenhum lugar usa mais canto de pássaro. As faixas `amb_capim`, `amb_colina`, `amb_lirios`, `amb_ponte`, `amb_ruinas` e `amb_torii` são da primeira versão do jogo e não tocam mais.
