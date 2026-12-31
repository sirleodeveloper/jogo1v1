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
| Exposição automática do motor, TAA | não existem no `mobile`; usamos MSAA com nitidez cheia e folhas com largura mínima | `quality.gd` |
| Bloom | não: o glow do motor refaz um buffer por quadro no Android (godot#126228). O clarão do sol é desenhado | `air.gdshader`, `flare.gdshader` |
| Motion blur | não na tela toda (borra a leitura do golpe); a lâmina tem rastro | `view/trail.gd` |

## Contato dos pés (`tools/dev/test_feet.gd`, 3 lutas)

| | antes | depois |
|---|---|---|
| folga do pé apoiado, 95% dos quadros | 12,5 mm no ar | 4 mm assentado na terra |
| maior afundamento | 50 mm | 6 mm |
| deslize somado, parado e andando | 7,4 m | 1,7 m |
