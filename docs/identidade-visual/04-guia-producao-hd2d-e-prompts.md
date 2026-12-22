# Crônicas da Estrada Solar — Guia de Produção e Prompts

> [!IMPORTANT]
> **Atualização de Direção Técnica (2D Full HD Ilustrado):** As especificações técnicas de `32 PPU`, células `64×64 px`, cenários 3D PBR/ORM e *Dual-Quad Shadow Rig* descritas nas Seções 1, 3 e 4 deste documento foram **substituídas** pela direção **2D Full HD Ilustrado (`1920×1080`)**, documentada em [docs/prototipo-2d-fullhd/porto-alvorada-arquitetura.md](../prototipo-2d-fullhd/porto-alvorada-arquitetura.md).
> Permanecem **100% válidas** a **Seção 2 (Retratos de Diálogo Estilo *Samurai Champloo*)** e a **Seção 5 (Biblioteca de Prompts)** para conceitos, retratos e ilustrações 2D.

> **Manual Operacional de Produção Artística (Referência Histórica HD-2D + Retratos Canônicos)**  
> **Referências:** [Direção de Arte e Estilo](./01-direcao-de-arte-e-estilo.md) | [Arquitetura 2D Full HD](../prototipo-2d-fullhd/porto-alvorada-arquitetura.md) | [Bíblia do Mundo e Personagens](../../historia/00-biblia-do-mundo-e-personagens.md)

---

## 1. Especificações de *Spritesheets* (`32 PPU`)

Toda a arte 2D de personagens, inimigos e NPCs em mapa/combate é produzida sob a métrica fixa de **`32 PPU` (`1 texel = 3,125 cm` / `pixel_size = 0.03125 m`)**, garantindo que **Kael**, **Bram**, **Lina**, **Téo** e os cenários de Crocotile 3D / Blockbench / Blender compartilhem exatamente o mesmo tamanho físico de pixel.

### 1.1. Dimensões, Altura Útil e Pivô
- **Tamanho da Célula Padrão:** **`64×64 px`** (`2,0 m × 2,0 m` no espaço 3D).
  - *Exceção controlada:* Golpes muito amplos (como o avanço da *Espada Astral* ou poses de *Técnica Combinada*) podem usar células estendidas de `96×64 px` ou `96×96 px` mantendo exatamente os mesmos `32 PPU` e o mesmo ponto de pivô.
- **Altura Útil do Personagem (Idle em pé):** **`48–54 px`** (equivalente a `1,50 m – 1,68 m`):
  - **Lina Faísca (14 anos):** `48 px` de altura útil.
  - **Kael Valen & Téo Mistral (15 anos):** `50–52 px` de altura útil.
  - **Bram Rocha (16 anos):** `54 px` de altura útil (com maior largura de ombros e do *Escudo-Martelo Titã*).
  - A folga superior (`10–16 px` até o topo do quadro de `64 px`) acomoda saltos leves, pontas de cabelo, armas erguidas e efeitos de impacto sem cortar o sprite.
- **Pivô Obrigatório:** **`Bottom-Center`** (`X = 32 px`, `Y = 64 px` / base inferior do quadro). A sola dos pés do personagem **deve tocar exatamente a linha inferior útil** (respeitando apenas a margem anti-bleeding abaixo). Isso é obrigatório para que o *Camera-Facing Plane* incline para trás a partir do solo sem afundar os pés no piso 3D.
- **Margem Anti-Bleeding (*Padding*):** Todo quadro no atlas final deve possuir **`2 px` de margem transparente (ou *extrude*)** ao redor das bordas da célula, evitando vazamento de pixels vizinhos no shader *Sub-Texel Anti-Shimmering*.

### 1.2. Orientação, Sombras (*Dual-Quad Shadow*) e Importação
- **Dual-Quad Shadow Rig (Obrigatório para todos os personagens):**
  1. **`SpriteVisual`:** Alinhado à câmera (*Camera-Facing*), `Cast Shadows = Off`, `Receive Shadows = On`. Recebe luz direcional, *Point Lights* e *rim light* sem gerar auto-sombra listrada.
  2. **`SpriteShadowCaster`:** Compartilha o mesmo *atlas*, *UV Rect* e `flip_h`; invisível à câmera principal (`Shadows Only`), `Cast Shadows = On` com `Alpha Scissor = 0.5`. Rotaciona no eixo Y para encarar a luz dominante ($\theta_{\text{sombra}} = \operatorname{atan2}(L_x, L_z)$), garantindo sombras nítidas mesmo com sol lateral.
  3. **Contact Blob (Opcional):** Decal oval suave (`20%–30%` de opacidade) sob os pés para ancoragem em áreas de sombra ocluída.
- **Cone Seguro da Câmera de Diorama (`±35°`):** Produza folhas direcionais em **4 direções diagonais** (*Frente-Esquerda*, *Frente-Direita* via espelhamento assimétrico quando possível ou dedicado para armas, *Costas-Esquerda*, *Costas-Direita*) para que rotações dramáticas de câmera em combate respeitem o cone seguro sem revelar a espessura plana do quad.
- **Importação na Engine:** Salvar em **`.png` `RGBA8 Uncompressed`** (proibido `DXT1/BC1` em personagens). Importar com **Bilinear + Mipmaps** ativados para uso exclusivo com o shader **Sub-Texel Anti-Shimmering (`dFdx`/`dFdy` + `textureGrad`)**.

### 1.3. Matriz Mínima de Animações por Protagonista (`12–15 FPS`)

| Estado de Animação | Quadros | Cadência | Observações de Direção de Arte (*Samurai Champloo*) |
| :--- | :---: | :---: | :--- |
| `idle` (Combate / Estrada) | `4–6` | `12 FPS` | Respiração angular, balanço leve de *haori*/cachecol e brilho sutil na arma. |
| `walk` / `run` | `6–8` | `14–15 FPS` | Passada larga e inclinada para frente; arma acompanhando o contrapeso. |
| `attack_1` / `attack_2` | `5–7` | `15 FPS` | Antecipação curta (`1–2 frames`), *smear* limpo em pixel art (`1 frame`), *follow-through* marcante. |
| `skill_signature` | `6–8` | `15 FPS` | Ex.: *Passo Relâmpago* (Kael), bloqueio fincado (Bram), disparo com recuo (Lina), giro de *Adagas-Pêndulo* (Téo). |
| `hit` / `ko` | `2–4` | `12 FPS` | Recuo expressivo com silhueta quebrada; *hit-flash* controlado no shader. |
| `campfire_sit` / `victory` | `4–6` | `12 FPS` | Pose relaxada na fogueira (comendo, rindo, anotando no caderno) e pose de vitória shounen. |

---

## 2. Retratos de Diálogo Estilo *Samurai Champloo*

Os retratos aparecem nas caixas de diálogo narrativas, cenas *Na Fogueira* e *cut-ins* de Técnicas Combinadas.

### 2.1. Especificações Técnicas de Enquadramento
- **Resolução Mestre:** **`512×512 px`** (busto/ombros) e **`768×512 px`** (faixa horizontal *cut-in* de Técnica Combinada). Formato `.png` `RGBA8` com fundo transparente.
- **Enquadramento Dinâmico:** Evite bustos frontais simétricos de "foto 3×4". Posicione o tronco em ângulo de **`3/4`** com a linha dos ombros levemente inclinada (`5°–10°`), deixando parte da arma samurai ou acessório icônico visível na silhueta (cabo da *Espada Astral*, óculos de Lina, colarinho do *haori* de Téo, ombreira de Bram).
- **Acabamento Gráfico:** Traço *sumi-e* de espessura variável, **cel-shading de 2 tons** + *rim light* fino na cor da era atual (ouro no Ano 400, ciano-sol no Ano 1000, âmbar-prata no Ano 1400).

### 2.2. Set Obrigatório de Expressões por Personagem
Todo protagonista e NPC principal (*Capitã Nyx*, *Chanceler Vesper*, *Mestra Lyra*, *Mestre Dario*, *Nico*) deve possuir no mínimo **6 expressões canônicas**:
1. **`neutral`:** Olhar atento, postura relaxada e confiante.
2. **`determined`:** Sobrancelhas fechadas, foco de batalha, sombra dramática sob a testa (*cut-ins* e chefes).
3. **`smile_confident`:** Sorriso aberto shounen ou sorriso irônico de canto (no caso de Téo e Nyx).
4. **`comic_chibi`:** Expressão exagerada/cômica com traço simplificado (Kael com sono, Bram assustado com "fantasmas", Lina empolgada com sucata).
5. **`emotional`:** Olhar sincero e vulnerável (exclusivo para cenas *Na Fogueira* e viradas de arco).
6. **`hurt_tense`:** Dentes cerrados, arranhão discreto no rosto, suor estilizado.

---

## 3. Mapas `Emission`, `Normal` Facetados e `ORM`

A iluminação HD-2D nunca deve transformar a pixel art em "plástico inflado" (*pillow PBR*). Siga rigorosamente as regras abaixo:

### 3.1. Normal Maps Facetados (*Flat-Faceted*)
- **Regra Absoluta:** **PROIBIDO** usar *Gaussian Blur* ou filtros automáticos suaves que arredondam faces.
- **Produção para Sprites 2D (`64×64 px`):**
  - Utilize **Laigter v1.15.1** (`Softness = 0`, `Bevel Distance = 1 px`) ou extensões nativas do **Aseprite** (*Delta Parsec Normal Maps* / *Normal Map Inspector*).
  - Cada *cluster* de cor (ex.: face frontal do *Escudo-Martelo Titã*, dobra do *haori*, visor metálico) deve receber **um único vetor normal plano constante**, criando degraus nítidos de pixel sob tochas e feixes.
  - Alternativa permitida para NPCs secundários: **Normal Plana Uniforme `(0.5, 0.5, 1.0)`** com *Wrap Diffuse Lighting*.
- **Convenção de Eixo e Espaço de Cor:**
  - Padrão do projeto: **OpenGL (`Y+`, canal verde aponta para cima)** — nativo no Godot 4.8 e Blender 5.2 LTS. *(Caso exporte para Unreal Engine 5.8/5.9, marque `Flip Green Channel` para converter para `Y-`).*
  - Importar obrigatoriamente como **`Linear / Non-Color (sRGB = Off)`**.

### 3.2. Máscaras `Emission` (Luz Própria & Bloom Seletivo)
- **Mapeamento:** Textura pixel-art `1:1` alinhada exatamente ao *albedo* do sprite ou tileset, com o mesmo `2 px` de padding e filtragem *anti-shimmering*.
- **Espaço de Cor:** **`sRGB = On`**. Fundo não-emissivo deve ser `#000000` puro.
- **Alvos Emissivos Canônicos (`HDR Intensity = 2.5` a `6.0`, `Bloom Threshold >= 1.0`):**
  - Fio energético da *Espada Astral* e ponteiro do *Relógio de Bolso Solar*.
  - Núcleo central do *Escudo-Martelo Titã* (apenas durante impacto/carregamento).
  - Bobina de cristal da *Chave-Canhão Solar* e lente da *Câmera Instantânea*.
  - Pontas dos pêndulos das *Adagas-Pêndulo*.
  - Faróis de cristal, painel e *Asas do Tempo* do *Grifo Azul*.
  - Brasas dos *Marcos da Estrada*, runas de *Aerobronze*, *Fendas Temporais* e visores do *Império de Cinza*.

### 3.3. Empacotamento `ORM` para Cenários e Props 3D (`32 PPU`)
Para objetos 3D (Blockbench / Crocotile 3D / Blender + Ucupaint), empacote em textura **`Linear / Non-Color`**:
- **Canal `R`:** *Ambient Occlusion*
- **Canal `G`:** *Roughness* (`0.88–1.00` em terra, madeira, tecido e pele; `0.75–0.85` em pedra seca; `0.25–0.42` em *Aerobronze* e metais polidos; `0.12–0.25` em poças d'água).
- **Canal `B`:** *Metallic* (`0.00` em materiais orgânicos/pedra; `1.00` em metais forjados).

---

## 4. Tabela de Checklist de Consistência Visual (QA Pré-Integração)

Nenhum asset entra na *branch* principal sem passar por todos os critérios abaixo:

| Categoria | Critério Obrigatório | Padrão Exigido | Status |
| :--- | :--- | :--- | :---: |
| **Direção de Arte** | Identidade *Samurai Champloo* | Silhueta angular/cinética, fusão Edo + streetwear, cel-shading alto contraste | [ ] |
| **Direção de Arte** | Armas & Nomes Canônicos | Base samurai respeitada (*Uchigatana*, *Kanabō-Tate*, *Ōzutsu*, *Tantō-Kusari*) com nome exato da Bíblia | [ ] |
| **Direção de Arte** | Paleta & Contraste | Uso exclusivo da Paleta Mestre da Era (Ano 400 / 1000 / 1400); sem `#000000` ou `#FFFFFF` em albedo | [ ] |
| **Escala HD-2D** | *Texel Density* Unificada | `32 PPU` (`32 px/m` / `0.32 px/cm` no *Texel Density Checker*), zero escala arbitrária na cena | [ ] |
| **Spritesheet** | Dimensão & Pivô | Célula `64×64 px`, altura útil `48–54 px`, pivô exato em `Bottom-Center`, `2 px` de padding | [ ] |
| **Sombras** | *Dual-Quad Shadow Rig* | `SpriteVisual` (`Cast Shadows = Off`) + `SpriteShadowCaster` (`Shadows Only`, `Alpha Scissor = 0.5`) | [ ] |
| **Shaders / PBR** | Normal, Emission & ORM | Normal *flat-faceted* `Y+` (`sRGB Off`), `Emission` (`sRGB On`, fundo `#000000`), `ORM` (`sRGB Off`) | [ ] |
| **Filtragem** | Anti-Shimmering | Textura em **Bilinear + Mipmaps** (`RGBA8` nos heróis) rodando no shader `dFdx`/`dFdy` + `textureGrad` | [ ] |
| **VFX** | Cadência Híbrida | *Flipbooks* pixelizados em `12–15 FPS` + partículas/luzes 3D em `60+ FPS` + *Battle Dimmer* | [ ] |

---

## 5. Biblioteca de Prompts Reproduzíveis para Novos Assets

Use os modelos parametrizados abaixo para gerar conceitos, rascunhos de sprites, retratos e texturas de cenário mantendo 100% de coerência com a Bíblia de Arte.

> [!NOTE]
> **Regra de Produção:** Imagens geradas por prompts funcionam como **base conceitual ou bloqueio inicial**. Todo sprite final de `64×64 px` e toda máscara `Emission`/`Normal` devem ser refinados pixel a pixel no **Aseprite** / **Laigter** / **Pixel Composer** para garantir contagem exata de `32 PPU` e clusters limpos.

### 5.1. Prompt 1 — Conceito de Sprite HD-2D (`64×64 px`, `32 PPU`)
```text
Pixel art character sprite sheet concept, 32 PPU scale, character standing 50 pixels tall inside a 64x64 pixel grid, Bottom-Center pivot, clean 1px colored sel-out outline (no pure black #000000 outline).
Style: Samurai Champloo inspired shounen JRPG character, angular kinetic silhouette, anachronistic fusion of Edo period Japanese attire and modern streetwear utility gear.
Character: [NOME E IDADE], wearing [VESTUÁRIO EDO + STREETWEAR], holding [ARMA SAMURAI CANÔNICA].
Palette: [CÓDIGOS HEX DA PALETA MESTRE].
Shading: Crisp 2-tone cel-shaded pixel clusters, zero pillow shading, zero blur, flat readable colors, 3/4 front-diagonal RPG battle pose.
Background: Solid flat neutral magenta or transparent grid, 2px padding around frame.
Negative prompt: blurry pixels, mixels, anti-aliased soft edges, pillow shading, 3D render, realistic photo, pure black #000000 outline, chibi proportions, static stiff pose.
```

### 5.2. Prompt 2 — Retrato de Diálogo Anime (*Samurai Champloo*)
```text
Anime character dialogue portrait, bust-up 3/4 dynamic angle, 512x512 resolution, clean transparent background.
Style: Samurai Champloo anime aesthetic, bold expressive sumi-e ink lineart with variable brush weight, high-contrast 2-tone cel shading, sharp angular jawline and eyes, shounen expressiveness, subtle rim light in [COR DA ERA: #FEF08A / #38BDF8 / #F59E0B].
Character: [NOME DO PERSONAGEM], [TRAÇOS FACIAIS E CABELO], wearing [DETALHE DO COLARINHO EDO + STREETWEAR], [ARMA/ACESSÓRIO PARCIALMENTE VISÍVEL NO OMBRO OU CINTURA].
Expression: [EXPRESSÃO: neutral / determined / smile_confident / comic_chibi / emotional / hurt_tense].
Palette: [CÓDIGOS HEX DO PERSONAGEM].
Negative prompt: 3D CGI, semi-realistic airbrush, soft gradient shading, symmetrical passport photo pose, painterly oil texture, extra fingers, text, watermark, messy sketch lines.
```

### 5.3. Prompt 3 — Tileset / Cenário Tecnonatureza Solarpunk (por Era)
```text
Seamless 2D pixel art tileset for HD-2D 3D diorama environment, strictly aligned to 32 PPU grid (16x16px and 32x32px modular tiles), top-down 3/4 oblique perspective.
Theme: Solarpunk Neo-Edo Technonature — simultaneous fusion of lush living nature and advanced solar technology.
Era & Palette:
- [SE ANO 400]: Passado Ancestral, Emerald Forest (#10B981), white carved stone (#F5F5F4), Aerobronze runes (#D97706), pure sunlight (#FEF08A).
- [SE ANO 1000]: Presente Solar, Neo-Edo coastal highway, solar-tiled pagoda roofs, turquoise sea (#14B8A6), warm stone (#E7E5E4), brass wind turbines (#FBBF24).
- [SE ANO 1400]: Futuro Silencioso, ash-covered ruins (#CBD5E1), leaden sky (#475569), brutalist Grey Empire steel (#27272A), warm amber lighthouse beacons (#F59E0B).
Technical rules: Crisp pixel clusters, pixel-snapped edges, matte stone/wood feel, clear tile boundaries, zero soft noise.
Negative prompt: photorealistic texture, blurry upscaled pixels, mixels, modern generic sci-fi without Edo/nature elements, excessive specular shine, pure black #000000 shadows.
```

### 5.4. Prompt 4 — Prop / Veículo Low-Poly Pixel-Textured (Blockbench)
```text
Low-poly 3D game prop concept sheet (front, side, 3/4 isometric views) designed for Blockbench 1:1 pixel-art texturing at 32 PPU.
Object: [NOME DO PROP / VEÍCULO — ex.: Grifo Azul Fase 1, Marco da Estrada com Fogueira, Máquina do Império de Cinza].
Style: [SE HERÓIS/MUNDO]: Solarpunk Neo-Edo technonature, brass/Aerobronze pipes, solar crystal lamps, curved wooden Edo trim with modern mechanical joints. [SE IMPÉRIO DE CINZA]: Heavy brutalist 90-degree rectangular steel plates, jagged gears, cold slate grey (#27272A) and red mono-visor (#EF4444).
Texture style: Crisp hand-painted pixel art on flat UV faces, matte roughness, clear emissive crystal accents, clean silhouette readable from 20m diorama camera.
Negative prompt: high-poly smooth bevels, photorealistic PBR metal scratches, blurry textures, organic messy topology.
```

### 5.5. Prompt 5 — VFX *Flipbook* Pixelizado + *Sumi-e* (`12–15 FPS`)
```text
2D pixel art VFX sprite sheet flipbook, 8 sequential frames on a clean grid, 32 PPU pixel density, designed for 12-15 FPS stepped playback.
Effect: [NOME DA TÉCNICA COMBINADA OU ELEMENTO — ex.: arco de corte Relâmpago da Muralha, ciclone Turbilhão Gourmet, impacto Espada Astral].
Style: Luminous sumi-e ink brushstroke arc combined with crisp pixelized energy particles and sparks, high-contrast HDR core (#E0F2FE / #FDE047) fading through [COR ELEMENTAL] via stepped pixel erosion (hard pixel dissolve, no soft smoke).
Background: Solid pure black #000000 (for additive / emission mask workflow).
Negative prompt: smooth alpha gradient smoke, motion blur, realistic fire photo, soft glow halo, anti-aliased fuzzy edges.
```

### 5.6. Prompt 6 — Mockup de Gameplay 2.5D (Referência *Ragnarok Online*)
```text
16:9 widescreen gameplay concept screenshot in 2.5D isometric / 3/4 diorama perspective inspired by Ragnarok Online modernized into HD-2D.
Characters: Crisp expressive 2D pixel-art sprites (Samurai Champloo proportions, Edo-streetwear fusion) standing on a 3D low-poly pixel-textured Solarpunk Neo-Edo environment.
Scene: [DESCREVER CENA — ex.: praça costeira de Porto Alvorada, combate seamless no Viaduto Costeiro com Técnica Combinada, ou acampamento noturno no Marco da Estrada].
Lighting & VFX: [DESCREVER CLIMA — ex.: manhã ensolarada, Battle Dimmer com arcos sumi-e HDR e números de dano pixelizados, ou luz pontual quente de fogueira].
UI/HUD: Compact party status window (top-left), translucent minimap (top-right), quick-skill bar or dialogue box with Samurai Champloo anime portrait and dark-blue/gold holographic frame (or warm wood/parchment UI for campfire).
Negative prompt: photorealistic 3D characters, generic fantasy armor, blurry HUD text, pure black #000000 shadows on terrain.
```

### 5.7. Prompt 7 — Mockup de Gameplay na Estrada Real (Referência *Top Gear* SNES)
```text
16:9 widescreen gameplay concept screenshot inspired by Top Gear (Super Nintendo / SNES) evolved into vibrant 16-bit HD-2D pixel art.
Camera: Low rear chase camera directly behind the cobalt-blue convertible Grifo Azul (Modo Estrada, open top, aerobronze gold trim, four protagonists inside with hair and scarves blowing in the wind) speeding down a sweeping curved coastal highway.
Horizon & Parallax: Expansive multi-layered parallax horizon showcasing Solarpunk Technonature beauty — [DESCREVER HORIZONTE — ex.: turquoise sea with solar sailboats, towering cliffs with waterfalls under viaduct arches, photovoltaic torii gates, or golden-hour sunrise over Red Wind Canyon].
UI/HUD: Clean retro-solarpunk driving HUD with circular Solar Pocket Watch speedometer, solar mana boost bar, crystal radio widget, optional Eco Solar radar ping, and top route progress bar.
Negative prompt: front view of car, cramped closed corridor, dark gloomy sky obscuring horizon, photorealistic racing sim UI.
```
