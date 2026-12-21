# Parte 2 — Pipeline de Arte 3D Retrô, Pixel Art & Shaders (HD-2D / 2.5D Moderno)

> **Referência de Mercado:** Dezembro de 2026  
> **Escopo:** Ferramentas de criação 2D/3D híbrida, matemática de *Texel Density* (PPU), shaders anti-shimmering, sombras 3D para sprites 2D, PBR estilizado, VFX híbridos e câmera cinematográfica de diorama para RPGs de turno.

---

## Visão Geral: O Equilíbrio Delicado do Visual HD-2D

A estética **HD-2D / 2.5D Pixel-in-3D** — consagrada por títulos como *Octopath Traveler II*, *Dragon Quest III HD-2D Remake*, *Star Ocean: The Second Story R* e *Wandering Sword* — não nasce simplesmente de "jogar sprites 2D dentro de uma cena 3D iluminada". Sem disciplina técnica rigorosa na pipeline de arte e nos shaders, o resultado sofre imediatamente de quatro defeitos clássicos:

1. **Incoerência de *Texel Density* (*Mixels*):** personagens com pixels minúsculos pisando em texturas de chão com pixels gigantescos (ou vice-versa).
2. **Tremor Sub-Texel (*Pixel Shimmering / Crawling*):** texturas `Nearest-Neighbor` tremendo violentamente sempre que a câmera 3D se move suavemente em perspectiva.
3. **Efeito "Plástico Inflado" (*Pillow PBR*):** sprites e paredes com *normal maps* borrados e brilho especular excessivo que destroem a nitidez artesanal da pixel art.
4. **Sombras Colapsadas:** sprites *billboard* virados para a câmera cuja sombra desaparece (vira uma linha de 1 pixel) quando o sol ilumina o cenário lateralmente.

Este documento estabelece a **pipeline completa de produção artística e shaders para 2026**, desenhada tanto para equipes indie enxutas quanto para produções AA — trazendo exemplos práticos aplicáveis diretamente a um JRPG de turno através de múltiplas eras como [**Crônicas da Estrada Solar**](../../historia/README.md).

---

## 1. Stack de Ferramentas de Arte 2D + 3D em 2026

Em dezembro de 2026, o ecossistema de arte híbrida amadureceu significativamente: ferramentas dedicadas de modelagem orientada a *tiles* e pintura *pixel-perfect* direto na malha eliminaram o atrito antigo de alinhar UVs manualmente vértice por vértice.

### 1.1. Matriz de Ferramentas Recomendadas (Dezembro de 2026)

| Categoria | Ferramenta | Versão Estável (Dez/2026) | Licença / Custo | Papel Principal na Pipeline HD-2D | Formatos de Saída |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Pixel Art, Tilesets & Animação 2D** | **Aseprite** | **v1.3.18.x** (ramo estável 1.3) | Comercial (~US$ 19,99) ou compilação própria (*source-available*) | Criação de *spritesheets* de personagens, *Tilemap Layers* nativas para cenários, máscaras de emissão e normais facetadas via extensões. | `.png`, `.json` (atlas/tags), `.aseprite` |
| **Pixel Art Open-Source** | **LibreSprite** | **v1.3** | Gratuito / Open-Source (GPLv2) | Alternativa 100% livre ao Aseprite com suporte a *frames*, camadas, *onion skinning* e modo de desenho em mosaico (*tiled*). | `.png`, `.gif`, `.ase` |
| **Rigging 2D, Mesh & Pré-Render Pixelizado** | **PixelOver** | **v0.19.x** (v0.19.4 / v0.19.5) | Comercial (~US$ 20–25, Steam / itch.io) | Animação *skeletal/mesh* 2D, câmeras 2D/3D com *Graph Editor* e conversão em tempo real de modelos 3D em sprites *pixel-perfect* indexados (ideal para chefes colossais e veículos). | `.png` (*spritesheet*), `.gif`, `.json` |
| **VFX Procedurais em Pixel Art** | **Pixel Composer** | **v1.22** | Comercial (~US$ 14,99, Steam / itch.io) | Compositor nodal (+300 nós) de fluidos, fogo, fumaça, raios e partículas pixelizadas, com *Variant System* e suporte direto a animações do Blockbench. | `.png` (*flipbooks*), `.gif` |
| **Modelagem 3D Baseada em Tilesets 2D** | **Crocotile 3D** | **v2.7.5** (nov/2026) | Comercial vitalício (~US$ 29,99, Steam / itch.io) | Construção rápida de cenários e arquiteturas 3D puxando, rotacionando e extrudando *tiles* diretamente de um tileset 2D (com *Texture Blending* nativo na v2.7.5). | `.glb` / `.gltf`, `.obj`, `.fbx` |
| **Props Low-Poly & Pintura 3D Pixelada** | **Blockbench** | **v5.2.4** (nov/2026) | Gratuito / Open-Source (GPLv3) | Criação de props, móveis, máquinas e veículos *low-poly* com grade UV automática 1:1, pintura *pixel-perfect* na malha 3D, *splines*, *armatures* e seletor de cores de Normal Map. | `.glb` / `.gltf`, `.obj`, `.bbmodel` |
| **Montagem de Cena, Terreno, UV & Baking** | **Blender** | **5.2 LTS** (jul/2026) / **5.3** (nov/2026) *(4.5 LTS legado)* | Gratuito / Open-Source (GPL) | Montagem final de módulos 3D, terrenos orgânicos, *vertex color painting* (vento/mistura de texturas), auditoria de densidade UV e *channel packing* PBR. | `.glb` / `.gltf 2.0`, `.fbx` |
| **Auditoria de PPU & Camadas PBR no Blender** | **Texel Density Checker** + **Ucupaint** | **Streams 2026.x** (Blender Extensions Platform 5.0–5.3) | Gratuitos / Open-Source | **Texel Density Checker:** mede e padroniza pixels por metro em todas as malhas. **Ucupaint:** sistema de camadas tipo Substance nativo no Blender 5.x para *baking* de Albedo, ORM e Emission. | Texturas `.png` / `.tga` empacotadas |
| **Mapas PBR 2D (Normal / Specular / AO)** | **Laigter** / **Extensões Aseprite** / **SpriteIlluminator** | **Laigter v1.15.1** / **SpriteIlluminator v3.0.0** | Laigter: Gratuito (GPLv3) / SpriteIlluminator: Comercial | Geração controlada de Normal Maps, Specular, Parallax e Occlusion com preview de luz pontual em tempo real sem borrar bordas de pixel. | `.png` (Normal `Y+` ou `Y-`, Specular, AO) |

> [!WARNING]
> **Nota de Mercado 2026 sobre o Sprytile:** O antigo add-on *Sprytile* (popular na era do Blender 2.8/3.x) encontra-se oficialmente inativo e sofre quebras recorrentes de API Python/GPU (`bgl` depreciado) no **Blender 5.0–5.3**. Embora existam forks comunitários parciais (*SprytileForever* / *ReSprytile*), para pipelines de produção estáveis em 2026 recomenda-se fortemente adotar o **Crocotile 3D v2.7.5** (para arquitetura *tile-based*) em conjunto com **Blockbench v5.2.4** (para props) e exportar via **glTF 2.0 (`.glb`)** para o **Blender 5.2 LTS** ou direto para a engine.

---

### 1.2. Fluxo Completo de Produção (Do Concept à Engine 3D)

O diagrama abaixo resume a esteira de produção paralela entre artistas 2D e modeladores 3D, convergindo sob uma única métrica de densidade de pixels (PPU):

```mermaid
flowchart TD
    A["1. Direção de Arte: Paleta Mestre + Definição Fixa de PPU (ex.: 32 px/m)"] --> B["2A. Arte 2D de Personagens e Anim (Aseprite v1.3.18 / PixelOver v0.19)"]
    A --> C["2B. Tilesets 2D de Arquitetura e Terreno (Aseprite Tilemap Layers)"]
    A --> D["2C. Props Modulares e Veículos Low-Poly (Blockbench v5.2.4)"]

    B --> E["3A. Mapas Secundários 2D: Emission Mask + Normal Facetado (Aseprite / Laigter v1.15)"]
    C --> F["3B. Construção Modular 3D via Tiles (Crocotile 3D v2.7.5)"]
    D --> G["3C. Unificação, Terreno, Vertex Colors e Auditoria UV (Blender 5.2 LTS / 5.3)"]
    F --> G

    G --> H["4. Validação Texel Density Checker + Baking ORM/Emission (Ucupaint)"]
    E --> I["5. Engine 3D (Godot 4.8 / Unity 6.7 LTS URP / Unreal 5.8-5.9)"]
    H --> I
    J["VFX Flipbooks Pixelizados (Pixel Composer v1.22)"] --> I

    I --> K["6. Shaders Anti-Shimmering + Dual-Quad Shadows + Iluminação Global + Câmera Diorama"]
```

**Divisão prática de responsabilidades na modelagem:**
- **Use o Blockbench (v5.2.4)** quando a peça for um objeto autocontido (carroças, postes solares, baús, barracas de feira, autômatos ou o conversível mecânico *Grifo Azul*): ao criar um cubo ou malha de `1.5 m × 0.75 m` configurada a `32 PPU`, o Blockbench gera automaticamente a ilha UV exata de `48 × 24 px` pronta para pintura direta.
- **Use o Crocotile 3D (v2.7.5)** quando estiver erguendo vilarejos, paredões de cânion, ruínas, pontes e interiores a partir de um *tileset* desenhado no Aseprite.
- **Use o Blender (5.2 LTS / 5.3)** para esculpir relevos maiores, aplicar *Vertex Colors* (canal `R` para intensidade de balanço de vento em folhagens, canal `G` para máscara de mistura musgo/cinza entre eras temporais), posicionar colisores simplificados (`-colonly`) e validar a escala métrica final antes de exportar `.glb`.

---

## 2. A Regra de Ouro Visual: Coerência de *Texel Density* (PPU)

Nada denuncia mais rápido um projeto amador em 2.5D do que a falta de **coerência de *Texel Density*** (densidade de texels no espaço 3D). Em um jogo HD-2D profissional, **todo pixel do mundo — seja na espada de um herói, na madeira de uma porta ou nas pedras da calçada — precisa ter o mesmo tamanho físico em centímetros no espaço 3D**.

### 2.1. Escolhendo o Padrão de PPU (*Pixels Per Unit / Pixels por Metro*)

Definimos `1 Unidade 3D = 1 Metro` (padrão nativo do Godot 4.x, Unity 6 e Blender 5.x; na Unreal Engine 5.x, `1 Metro = 100 Unreal Units / cm`).

| Padrão de PPU | Tamanho Físico de 1 Texel | Altura de um Herói Humano (~1,60 m) | Estética de Referência | Custo de Produção de Arte |
| :---: | :---: | :---: | :--- | :--- |
| **16 PPU** (`16 px/m`) | `6,25 cm` (`0.0625 m`) | `24–28 px` (quadro `32×32 px`) | Era 8-bit / SNES compacto (*Live A Live* mini-sprites) | Muito baixo (alta velocidade para solo devs) |
| **32 PPU** (`32 px/m`) | `3,125 cm` (`0.03125 m`) | `48–54 px` (quadro `64×64 px`) | **Ponto doce clássico do HD-2D** (*Octopath Traveler*, *Chrono Trigger* modernizado) | Equilibrado (expressividade shounen + produção viável) |
| **48 PPU** (`48 px/m`) | `2,083 cm` (`0.02083 m`) | `72–80 px` (quadro `96×96 px`) | Pixel art de alta densidade (*Star Ocean: The Second Story R*, *Eiyuden Chronicle*) | Alto (animações quadro a quadro exigem equipe dedicada) |

> [!TIP]
> Para um JRPG shounen expressivo como *Crônicas da Estrada Solar*, **32 PPU** é a escolha ideal: um protagonista de 15 anos como Kael (~1,60 m) possui `50–52 px` de altura útil dentro de uma célula `64×64 px` (sobrando margem para pulos e golpes da *Espada Astral*), permitindo distinguir claramente olhos, cachecol e expressões sem triplicar o custo de animação.

### 2.2. A Matemática Exata Entre Sprites 2D e Texturas 3D

Uma vez travado o projeto em **`PPU = 32` (`32 pixels = 1 metro`)**:

1. **Configuração dos Sprites 2D na Engine:**
   - **Godot 4.8 (`Sprite3D` / `AnimatedSprite3D`):** configure `pixel_size = 1.0 / 32.0 = 0.03125` metros. Um quadro `64×64 px` terá exatamente `2,0 m × 2,0 m` no mundo 3D.
   - **Unity 6.7 LTS (ou 6.3 LTS em projetos em andamento) (`Sprite Import Settings`):** configure `Pixels Per Unit = 32`.
   - **Unreal Engine 5.8/5.9 (`Paper2D / PaperZD`):** configure `Pixels Per Unreal Unit = 0.32` (pois `100 cm / 32 px = 3,125 cm/px`, ou `0,32 px/cm`).

2. **Dimensionamento Matemático das Texturas e UVs 3D:**
   A área física máxima que uma textura quadrada cobre sem repetição (*tiling*) é dada por:

   $$\text{Cobertura Física (m)} = \frac{\text{Resolução da Textura (px)}}{\text{PPU}}$$

   E a escala UV necessária para qualquer face planar de largura $L$ e altura $A$ (em metros) sobre uma textura de dimensões $W_{\text{tex}} \times H_{\text{tex}}$ é:

   $$U_{\text{range}} = \frac{L \times \text{PPU}}{W_{\text{tex}}}, \qquad V_{\text{range}} = \frac{A \times \text{PPU}}{H_{\text{tex}}}$$

   **Tabela de Bolso para Modeladores 3D (Padrão 32 PPU):**
   - Tile `16×16 px` = bloco modular de **`0,5 m × 0,5 m`** (meio metro — perfeito para degraus, muretas e caixotes).
   - Tile `32×32 px` = piso ou parede de **`1,0 m × 1,0 m`**.
   - Atlas `256×256 px` = cobre **`8 m × 8 m`** de superfície única.
   - Atlas `512×512 px` = cobre **`16 m × 16 m`** de superfície única.

### 2.3. Protocolo de Auditoria no Blender 5.2 LTS / 5.3

Antes de exportar qualquer módulo `.glb`:
1. **Aplicar Escala (`Ctrl + A > Scale`):** toda malha deve ter escala `(1.0, 1.0, 1.0)`.
2. **Validar no *Texel Density Checker*:**
   - Instale a extensão oficial via `Edit > Preferences > Get Extensions > Texel Density Checker`.
   - Defina a unidade para `px/cm` (para `32 px/m`, o alvo exato é **`0.32 px/cm`**) ou `px/m` (`32 px/m`) informando a resolução do atlas atual (ex.: `512×512`).
   - Use o modo *Checker Viewport Color*: faces verdes estão em `32 PPU`; faces azuis ou vermelhas denunciam sub ou superamostragem e são corrigidas instantaneamente com o botão **`Set My TD`**.
3. **Travar Vértices UV na Grade de Pixels (*Pixel Snapping*):**
   - No *UV Editor* do Blender 5.x, ative **`UV > Round to Pixels > Corner`**. Isso impede que a borda de uma viga ou degrau corte um texel ao meio (evitando meios-pixels tortos nas quinas).
4. **Proibir *Mixels* por Escala de Objeto na Engine:** Level designers nunca devem escalar um prop 3D por `1.7x` ou `2.5x` dentro da cena. Precisa de uma rocha duas vezes maior? Crie a variante `2m` na malha com o dobro de texels mapeados.

---

## 3. Shaders Essenciais para Estética Retrô com Iluminação Moderna

### 3.1. Anti-Shimmering / Sub-Texel Filtering (*Sharp Bilinear* / *AA Point Filtering*)

#### Por que `Nearest-Neighbor` puro falha em 3D?
Em um jogo 2D ortográfico puro com câmera presa à grade de pixels, a filtragem `Nearest-Neighbor` (`Point`) funciona porque cada texel mapeia para um múltiplo inteiro exato de pixels na tela. Porém, **no espaço 3D em perspectiva**, um texel ocupa `4.3` pixels da tela perto da câmera e `2.7` pixels alguns metros atrás. Quando a câmera faz um movimento suave (*pan* ou *dolly*), as fronteiras entre texels pulam abruptamente de um pixel físico do monitor para o vizinho, causando o temido **shimmering / pixel crawling** (o chão e os personagens parecem "ferver" ou tremer). Por outro lado, ativar `Bilinear` comum transforma toda a arte retrô em um borrão opaco.

#### A Solução Padrão da Indústria: Filtragem Sub-Texel Analítica via Derivadas (`dFdx` / `dFdy`)
O segredo técnico é importar a textura no hardware com **filtragem Bilinear + Mipmaps ativados**, mas interceptar as coordenadas UV no *Fragment Shader*. Usando as derivadas parciais em espaço de tela (`dFdx`/`dFdy` em GLSL ou `ddx`/`ddy` em HLSL), calculamos quantos texels cabem dentro de **1 pixel da tela**:
- No **interior** de cada texel da arte, o shader trava a coordenada UV exatamente no centro do texel (`floor(uv) + 0.5`), preservando 100% da cor pura e crocante da pixel art.
- Apenas na **fronteira de 1 pixel físico do monitor** entre dois texels vizinhos, o shader permite uma interpolação linear ultra-curta proporcional à derivada de tela — e passa os gradientes originais para `textureGrad` / `SampleGrad` para manter o *mipmapping* estável no horizonte.

#### Implementação Pronta para Produção — Godot 4.x (`Spatial Shader` GLSL)

```glsl
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

// IMPORTANTE: a textura DEVE usar filter_linear_mipmap (Bilinear + Mipmaps no hardware!)
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.5;
uniform bool use_alpha_cutout = false;

// Amostragem Pixel Art 3D sem Shimmering (AA Point Filtering)
vec4 sample_pixel_art_3d(sampler2D tex, vec2 uv) {
    vec2 tex_res = vec2(textureSize(tex, 0));
    vec2 inv_tex_res = 1.0 / tex_res;

    // 1. Derivadas parciais da UV em espaço de tela (preservadas para o mipmap!)
    vec2 dx = dFdx(uv);
    vec2 dy = dFdy(uv);

    // 2. Pegada (footprint) de 1 pixel da tela no espaço de texels
    vec2 box_size = clamp(fwidth(uv) * tex_res, 1e-5, 1.0);

    // 3. Coordenada em espaço de texels e deslocamento sub-texel suavizado apenas na borda
    vec2 tx = uv * tex_res - 0.5 * box_size;
    vec2 tx_offset = smoothstep(vec2(1.0) - box_size, vec2(1.0), fract(tx));

    // 4. Reconstrução da UV final apontando para o centro exato do texel
    vec2 final_uv = (floor(tx) + 0.5 + tx_offset) * inv_tex_res;

    // 5. textureGrad usa dx/dy originais para evitar artefatos de mipmap nas bordas dos texels
    return textureGrad(tex, final_uv, dx, dy);
}

void fragment() {
    vec4 col = sample_pixel_art_3d(albedo_tex, UV);
    ALBEDO = col.rgb;
    if (use_alpha_cutout) {
        ALPHA = col.a;
        ALPHA_SCISSOR_THRESHOLD = alpha_scissor;
    }
}
```

#### Implementação Equivalente — Unity 6 URP / Unreal 5 (`Custom Function` HLSL)

```hlsl
// Função HLSL reutilizável em Custom Function Node (Shader Graph / Material Editor)
// Requer SamplerState configurado como Linear (Bilinear/Anisotropic) + Mipmaps!
void SamplePixelArtAA_float(
    UnityTexture2D Tex,
    UnitySamplerState LinearSampler,
    float2 UV,
    float2 TexelSize_ZW, // (Width, Height) da textura em pixels, ex.: _MainTex_TexelSize.zw
    out float4 OutColor)
{
    float2 dx = ddx(UV);
    float2 dy = ddy(UV);

    // Largura do filtro limitada a [0.00001, 1.0] texel para transitar suavemente para o mipmap ao longe
    float2 boxSize = clamp(fwidth(UV) * TexelSize_ZW, 1e-5, 1.0);

    float2 tx = UV * TexelSize_ZW - 0.5 * boxSize;
    float2 txOffset = smoothstep(1.0 - boxSize, 1.0, frac(tx));
    float2 sharpUV = (floor(tx) + 0.5 + txOffset) / TexelSize_ZW;

    OutColor = SAMPLE_TEXTURE2D_GRAD(Tex, LinearSampler, sharpUV, dx, dy);
}
```

> [!NOTE]
> **Adaptação para a Unreal Engine 5.8/5.9 (Custom Node do Material Editor):** os tipos UnityTexture2D, UnitySamplerState e a macro SAMPLE_TEXTURE2D_GRAD existem apenas na Unity. No nó **Custom** da Unreal, passe a textura (`Tex`) e o tamanho em pixels (`TexSize`, via Texture Size / TextureProperty) como entradas e use diretamente:
> `float2 dx = ddx(UV); float2 dy = ddy(UV); float2 box = clamp(fwidth(UV) * TexSize, 1e-5, 1.0); float2 tx = UV * TexSize - 0.5 * box; float2 off = smoothstep(1.0 - box, 1.0, frac(tx)); float2 suv = (floor(tx) + 0.5 + off) / TexSize; return Tex.SampleGrad(TexSampler, suv, dx, dy);`
> Configure o *Sampler Source* da textura como Shared: Wrap (ou *Clamp*) com filtro Linear/Anisotrópico + mipmaps.
> [!IMPORTANT]
> **3 Regras Obrigatórias de Importação para este Shader Funcionar:**
> 1. **Nunca marque o ativo de textura como `Nearest/Point` no importador da engine:** o shader *precisa* do interpolador linear da GPU para calcular a fração sub-pixel na borda; o visual pontual vem da matemática `floor() + smoothstep()`.
> 2. **Ative *Anisotropic Filtering* (4x ou 8x) para pisos 3D:** como a câmera de diorama olha o chão a ~30°, sem filtro anisotrópico o hardware seleciona mipmaps baixos cedo demais na horizontal.
> 3. **Adicione *1–2 pixels de Padding / Extrude* em Atlas e Spritesheets:** como a borda do texel interpola levemente, deixar sprites encostados sem margem transparente de `2 px` (ou ilhas UV sem *extrude margin*) causa vazamento de cor (*bleeding*) do frame vizinho. Além disso, evite compressão `DXT1/BC1` em *spritesheets* de personagens com paletas sutis — use **`RGBA8 Uncompressed`** nos personagens principais e **`BC7`** de alta qualidade nos atlas de cenário 3D.

---

### 3.2. Billboarding Inteligente & O Truque de Sombra em Dois Passos

Colocar personagens 2D dentro de um palco 3D exige resolver dois problemas geométricos simultâneos: **como o plano encara a câmera** e **como ele projeta sombras 3D coerentes no chão**.

#### Comparativo de Modos de Billboarding

| Modo de Orientação | Como Funciona | Vantagens | Problema Clássico & Quando Usar |
| :--- | :--- | :--- | :--- |
| **Y-Axis Billboarding** (*Cylindrical*) | Gira apenas em torno do eixo vertical global (`Y`), mantendo o plano 100% perpendicular ao chão. | Pés nunca afundam no terreno; não inclina para dentro de paredes próximas ao girar a câmera. | Sob câmeras altas (>35°), o sprite sofre leve escorço vertical. Excelente para **árvores finas, postes, gramas altas e NPCs** próximos a paredes. |
| **Camera-Facing Plane** (*Spherical / View-Plane Aligned*) | Alinha o plano do sprite paralelamente ao plano de projeção da câmera (`View Matrix`), mantendo o vetor `Up` consistente. | **Zero distorção vertical** na proporção da pixel art do artista, independentemente do *pitch* da câmera. | A metade inferior do quad pode intersectar o chão se o pivô estiver no centro! **Solução:** colocar o **pivô na sola dos pés (`Bottom-Center`)** para o quad inclinar apenas para trás a partir do solo. Padrão ouro para **heróis e inimigos**. |

#### O Truque de Sombra em Dois Passos (*Dual-Quad Shadow Rig*)

**O Problema:** Imagine o grupo caminhando ao entardecer em *Porto Alvorada*, com o sol baixo vindo da esquerda (azimute ~85° em relação à câmera). Como o sprite do personagem está virado de frente para a câmera, o plano 2D dele está **de perfil (quase paralelo) aos raios solares**. O mapa de sombras (*Shadow Map*) enxerga apenas a espessura zero do plano — e a sombra do personagem vira um risco fino de 1 pixel ou desaparece por completo!

**A Solução Profissional em Dois Passos:**
Todo prefab/cena de personagem HD-2D deve conter **dois planos sincronizados** no mesmo nó raiz (compartilhando o mesmo *Texture Atlas*, *UV Rect / Frame* atual e `flip_h`):

```mermaid
flowchart LR
    P["Nó Raiz do Personagem (Pivô nos Pés)"] --> Q1["Quad 1: SpriteVisual (Encara a Câmera)"]
    P --> Q2["Quad 2: SpriteShadowCaster (Encara a Luz Principal)"]
    Q1 --> R1["Renderiza para a Câmera: SIM / Cast Shadows: OFF / Receive Shadows: SIM"]
    Q2 --> R2["Renderiza para a Câmera: NÃO (Shadows Only) / Cast Shadows: ON (Alpha Scissor 0.5)"]
```

1. **Passo 1 — `SpriteVisual` (`Cast Shadows = Off`):**
   - Alinhado ao plano da câmera (*Camera-Facing* com pivô nos pés).
   - Recebe iluminação difusa, *rim light* e sombras do cenário normalmente, mas **não projeta sombra própria** (o que também elimina 100% de *self-shadow acne* listrado sobre o próprio peito do sprite!).
2. **Passo 2 — `SpriteShadowCaster` (`Cast Shadows = Shadows Only`):**
   - Invisível para a câmera principal, mas visível na passagem de *Shadow Depth*.
   - Um script leve (ou *Vertex Shader* na passagem de sombra) rotaciona este plano no eixo Y para apontar diretamente para a direção horizontal da `DirectionalLight` (ou da luz pontual mais intensa próxima, como uma fogueira ou tocha):
     $$\theta_{\text{sombra}} = \operatorname{atan2}(L_x, L_z)$$
   - **Resultado:** Não importa se o sol está a pino ao meio-dia, nascendo a leste ou girando durante uma cutscene — a silhueta projetada no chão de pedra sempre tem a largura completa, nítida e recortada dos cabelos, capa e arma do personagem!
3. **Complemento Opcional (*Contact Blob / Capsule AO*):** adicione um pequeno *decal* oval suave (20–30% de opacidade) exatamente sob a sola dos pés para ancorar visualmente o personagem quando ele entra na sombra total de um telhado ou caverna (onde a luz direcional direta está ocluída).

---

### 3.3. PBR Estilizado em Pixel Art (Sem Parecer "Plástico Borrado")

O objetivo da iluminação moderna em HD-2D é fazer tochas, cristais e relâmpagos banharem a cena com atmosfera rica **sem destruir a leitura plana e gráfica dos *clusters* de pixel art**.

#### 1. Normal Maps: *Flat-Faceted* vs. Chanfrado vs. *Pillow Shading*
- **O Que NUNCA Fazer:** passar o sprite de um personagem num filtro automático com *Gaussian Blur* alto. Isso cria um relevo arredondado como um balão de plástico (*pillow shading*), fazendo a luz escorregar em degradês suaves incompatíveis com a pixel art e gerando reflexos oleosos no rosto dos heróis.
- **Para Sprites 2D de Personagens:**
  - **Opção A (Clássica *Octopath*):** usar **Normal Plana Uniforme `(0.5, 0.5, 1.0)`** apontando para cima/frente com *Wrap Diffuse Lighting* (`N·L * 0.5 + 0.5`), deixando o sombreamento interno 100% na mão do pixel artist e usando a luz 3D apenas para colorir a silhueta global, adicionar *Rim Light* nas bordas do alpha e iluminar o chão ao redor.
  - **Opção B (Relevo Seletivo Facetado):** pintar normais em **blocos planos (*flat-faceted*)** usando extensões nativas do Aseprite (*Delta Parsec Normal Maps* ou *Normal Map Inspector*) ou **Laigter v1.15.1** com `Softness = 0` e `Bevel Distance = 1 px`. Cada *cluster* de cor (ex.: face esquerda do escudo de Bram, ombreira metálica, dobra da capa) recebe **um único vetor normal constante**, reagindo dramaticamente às tochas mantendo degraus nítidos de pixel!
- **Para Texturas 3D de Cenário (Paredes, Calçadas, Ruínas):**
  - Gere mapas normais **alinhados ao texel** (*pixel-snapped bevels* de 1–2 px nas bordas de tijolos, telhas e entalhes).
  - **Atenção Crítica ao Canal Verde (Y):** Godot 4.x e Blender 5.x seguem o padrão **OpenGL (`Y+`, luz verde aponta para cima)**; Unreal Engine 5.x segue **DirectX (`Y-`, canal verde invertido)** (marque `Flip Green Channel` ao importar normais OpenGL na UE5).

#### 2. Emission Maps (Luz Própria & Gatilho Seletivo de Bloom)
Em vez de subir o *threshold* do Bloom até estourar camisas brancas e nuvens, mantenha `Bloom Threshold >= 1.0` (HDR) e use uma **textura de máscara `Emission` pixel-art** (com o mesmo filtro *anti-shimmering*):
- Pixels comuns têm emissão `(0, 0, 0)`.
- Apenas pixels luminosos — os faróis dourados do *Grifo Azul*, fragmentos do *Coração Solar*, runas de *Aerobronze* nas forjas ancestrais, brasas de fogueira, janelas noturnas e o fio energético da *Espada Astral* — recebem cor multiplicada por **`HDR Intensity = 2.5` a `6.0`**.
- Nas engines modernas com GI em tempo real (SDFGI no Godot 4.8, APV/lightmaps (GI baked), o novo *Surface Cache GI* (SCGI) do URP na Unity 6.7 LTS ou *Point Lights* acopladas, Lumen na Unreal 5.8/5.9), superfícies emissivas maiores em cenários chegam a banhar sutilmente o piso vizinho com luz colorida!

#### 3. Specular, Roughness e Metallic Discretos (Empacotamento ORM)
Para economizar memória de vídeo e *texture samplers*, empacote os mapas secundários das texturas 3D em uma única textura **ORM** (`Canal R = Ambient Occlusion`, `Canal G = Roughness`, `Canal B = Metallic`, importada em espaço **Linear / Non-Color / sRGB Off**):

| Tipo de Superfície Retrô | `Roughness (G)` | `Metallic (B)` | Comportamento Sob Luz Dinâmica |
| :--- | :---: | :---: | :--- |
| **Terra, Grama, Madeira Fosca, Tecido e Pele** | `0.88 – 1.00` | `0.00` | Totalmente fosco; preserva 100% da paleta original sem reflexo branco lavado. |
| **Pedra Seca / Tijolo Antigo** | `0.75 – 0.85` | `0.00` | Leve resposta direcional nos chanfros do *Normal Map* quando uma tocha passa perto. |
| **Paralelepípedos Molhados / Poças de Chuva** | `0.12 – 0.25` (poça) / `0.85` (pedra) | `0.00` | Contraste espetacular: apenas os texels escuros entre as pedras refletem nitidamente os postes, o céu e magias! |
| **Metais Polidos (*Aerobronze*, Trilhos, Armaduras)** | `0.25 – 0.42` | `1.00` | Brilho metálico colorido pela cor base (*albedo*), quantizado por *cluster* de pixel. |

---

### 3.4. VFX Híbridos (2D + 3D) para Cenários e Combates de Turno

Um dos maiores encantos visuais do HD-2D moderno — especialmente em momentos épicos de combate de turno e **Técnicas Combinadas (*Dual / Triple Techs*)** — é fundir física e iluminação espacial 3D com texturas e cadência de animação retrô.

1. **Partículas 3D Quantizadas & Cadência *Stepped* (12–15 FPS):**
   - Emita sistemas de partículas no espaço 3D real (`GPUParticles3D` no Godot 4.8, `VFX Graph` na Unity 6.7 LTS, `Niagara` na Unreal 5.8/5.9) para que fagulhas da forja, folhas ao vento, neve de cinzas e explosões circundem os personagens com paralaxe e profundidade reais.
   - **Segredo Estético:** use *flipbooks* desenhados/gerados no **Pixel Composer v1.22** ou **Aseprite**, respeitando o mesmo `32 PPU` da cena, sem *motion blur* contínuo nas texturas e atualizando o quadro do *flipbook* a **12 ou 15 FPS** (mesma taxa dos sprites dos personagens), enquanto a trajetória espacial e as luzes pontuais rodam lisas a **60/120 FPS**.
   - **Rastros de Espada e Projéteis (`Trail3D` / Ribbon Trails):** ao executar um golpe veloz (como o *Passo Relâmpago* de Kael combinado às *Adagas-Pêndulo* de Téo), utilize malhas de rastro 3D (`Trail3D` nativo do Godot 4.8, `Trail Renderer` / `VFX Ribbon` na Unity 6, `Niagara Ribbon` na UE5) mapeadas com uma textura pixel-art emissiva em `Nearest/AA Point` + *stepped alpha erosion* (`step(erosion_threshold, noise_pixelado)`), fazendo o arco do golpe se dissolver em fragmentos de pixel luminosos em vez de um degradê esfumaçado genérico.

2. **Shader de Água 3D Híbrida (Refração Moderna + Espuma Pixel-Art):**
   A água icônica de *Octopath Traveler* e *Star Ocean R* combina o melhor de dois mundos:
   - **Camada Moderna (Profundidade & Óptica):** transparência com *Beer-Lambert Depth Fade* (água rasa cristalina esverdeada na beira da praia, azul-profundo no fundo), refração de tela (*Screen-Space Refraction*) distorcendo suavemente as pedras submersas e reflexos especulares solares cintilantes (*Schlick-GGX* ou *SSR*).
   - **Camada Retrô (Espuma e *Caustics* Quantizados):** leia a diferença entre o `Depth Buffer` da cena e o `Z` do vértice da água para detectar a margem onde a água toca pedras, pilares ou os pés dos personagens; some uma textura de ruído celular pixelizada (`64×64 px` em `32 PPU`) e aplique um corte binário **`step(0.55, foam_mask)`** (sem *smoothstep* largo!). Isso desenha **anéis de espuma branca em pixels nítidos** abraçando cada rocha 3D em tempo real.

3. **Coreografia de Iluminação em Técnicas Combinadas (Combate de Turno):**
   - Durante a ativação de uma *Dual/Triple Tech*, reduza temporariamente (em `0.25s`) a intensidade da luz direcional ambiente da arena em **40%–60%** (*battle dimmer*).
   - Dispare *Point Lights* 3D dinâmicas presas aos projéteis/impactos com sombras ativas: os sprites `Dual-Quad` dos aliados e inimigos projetarão sombras radiais dramáticas se alongando pelo chão do cenário 3D a cada explosão!

---

## 4. Câmera de Diorama (O Segredo Cinematográfico)

Se você montar todos os assets e shaders acima, mas observar a cena com uma câmera 3D padrão de jogo de ação (`FOV = 70°` a `4 metros` de distância), **o efeito HD-2D desmorona**: os prédios entortam com perspectiva exagerada, o chão estica nos cantos do monitor e o jogador percebe imediatamente que os personagens são cartões 2D planos inclinados.

O visual de "maquete viva pintada à mão" depende da **óptica de lente teleobjetiva**:

### 4.1. Parâmetros Matemáticos da Câmera de Exploração e Arena

| Parâmetro Óptico | Faixa Recomendada HD-2D | Valor Ideal (*Sweet Spot*) | Por Que Funciona |
| :--- | :---: | :---: | :--- |
| **FOV Vertical** (*Field of View*) | `22°` a `35°` *(equiv. ≈ 38–62 mm em Full-Frame, considerando FOV vertical com sensor de 24 mm de altura)* | **`28°` (`30°` em interiores)** | Achata a distorção trapezoidal, mantendo texels de tamanho quase uniforme entre a frente e o fundo da tela, sem perder a paralaxe 3D real que uma câmera ortográfica pura mataria. |
| **Distância da Câmera ao Pivô** | `14 m` a `26 m` | **`18 m – 20 m`** | Compensa o FOV estreito enquadrando o quarteto inteiro + arquitetura ao redor com respiro tático. |
| **Ângulo de Inclinação (*Pitch*)** | `25°` a `40°` | **`32°` (exploração) / `26°` (combate)** | Mostra simultaneamente o desenho rico do piso 3D, a fachada vertical das construções e a altura inteira dos sprites sem esmagá-los. |
| **Tilt-Shift Depth of Field (DOF)** | Abertura `f/2.8 – f/4.0` simulada (em escala miniatura) | **Foco travado no pivô do líder (`±3.5 m` nítidos)** | Mantém toda a *party* e a área imediata de interação 100% crocantes, desfocando apenas silhuetas de primeiro plano (*foreground* a `< 12 m`) e montanhas/horizontes distantes (`> 28 m`). |

> [!TIP]
> **Oclusão Elegante de Primeiro Plano (*Foreground Dither / Fade*):** Ao posicionar árvores, arcos de pedra, bandeiras e telhados entre a câmera e os heróis (essencial para criar camadas ricas de paralaxe!), adicione no shader de cenário um *Cylinder/Sphere Mask* entre a câmera e o pivô do jogador usando **Bayer 4×4 Dithered Alpha** (ou *fade* suave) para revelar o grupo sem cortes bruscos sempre que passarem atrás de um telhado.

### 4.2. Coreografia Dinâmica de Câmera em Combate de Turno

Em batalhas de turno integradas diretamente ao mapa 3D (sem transição para arena vazia genérica), a câmera torna-se parte ativa da narrativa visual:

1. **Estado Neutro de Escolha de Turno (*Tactical Framing*):**
   - `FOV = 28°`, `Pitch = 26°–28°`, leve *breathing* senoidal quase imperceptível, enquadrando aliados de um lado e inimigos do outro com leitura limpa de distâncias e áreas de efeito (AoE).
2. **Seleção de Alvo / Preparação de Habilidade (*Focus Shift*):**
   - Deslocamento suave (`0.35s`, curva *Ease-Out Cubic*) do ponto focal do *Depth of Field* e leve *dolly-in* (`18 m -> 14 m`) destacando quem vai agir.
3. **Execução de Ataque Especial / Técnica Combinada (*Action Cut*):**
   - Use câmeras virtuais pré-coreografadas (*Cinemachine 3* na Unity 6.7 LTS, *Phantom Camera* no Godot 4.8 ou *Gameplay Cameras / Sequencer* na Unreal 5.8/5.9).
   - **A Regra do Cone Seguro de Azimute (`±35°`):** durante giros dramáticos de câmera em ataques especiais, limite a rotação orbital máxima a **`±30°–35°`** em relação ao eixo base da arena — ou acione automaticamente a troca das folhas direcionais do sprite (frente-diagonal / costas-diagonal / perfil) conforme o produto escalar entre o vetor *Forward* do personagem e a câmera. Isso garante dinamismo digno de anime shounen sem jamais flagrar um sprite "virando de papel" durante um corte rápido!

---

## 5. Checklist Técnico de Validação de Assets HD-2D (QA de Arte)

Antes de integrar qualquer novo bioma, era temporal ou personagem na *branch* principal, valide estes 8 itens obrigatórios:

- [ ] **PPU Unificado:** Todos os sprites (`pixel_size` / `PPU`) e todas as malhas 3D auditadas no *Texel Density Checker* respeitam rigorosamente a mesma densidade (ex.: `32 px/m`), sem objetos reescalados arbitrariamente na cena?
- [ ] **Zero *Nearest-Neighbor* Seco em 3D:** As texturas de cenário e *spritesheets* estão importadas com **Bilinear + Mipmaps (+ Anisotropic 4x/8x nos pisos)** e renderizadas pelo shader **Sub-Texel Anti-Shimmering (`dFdx`/`dFdy` + `textureGrad`)**?
- [ ] **Margem Anti-Bleeding:** Todos os quadros de *spritesheets* e ilhas UV de texturas possuem `2 px` de margem/padding (ou *extrude*) para evitar linhas fantasmas nas bordas?
- [ ] **Pivô e *Dual-Quad Shadow*:** Os personagens têm pivô na sola dos pés (`Bottom-Center`), `SpriteVisual` sem auto-sombra e `SpriteShadowCaster` girando em direção à luz dominante com `Alpha Scissor = 0.5`?
- [ ] **Convenção de Normal Map:** Mapas normais são *flat-faceted* ou *pixel-beveled* (zero aspecto de almofada borrada) e respeitam a orientação `Y+` (Godot/Blender) ou `Y-` (Unreal)?
- [ ] **Espaço de Cor PBR Correto:** Texturas `Albedo` e `Emission` estão marcadas como **`sRGB = On`**, enquanto mapas `Normal` e `ORM (Occlusion/Roughness/Metallic)` estão marcados como **`Linear / Non-Color (sRGB = Off)`**?
- [ ] **Roughness Base Controlado:** Materiais não-metálicos e orgânicos têm `Roughness >= 0.85` por padrão, reservando `Roughness < 0.35` exclusivamente para água, poças, cristais e metais forjados?
- [ ] **Óptica de Diorama Ativa:** As câmeras de exploração e combate operam com `FOV 22°–35°` (ideal 28°) a longa distância (`14 m–26 m`, ideal 18–20 m) e *Depth of Field* ancorado dinamicamente no plano focal do grupo?
