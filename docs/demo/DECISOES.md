# Decisões Técnicas e Arquiteturais — Demo Capítulo 1

> **Referências de Engenharia:**  
> - `docs/stack-tecnologica/01-engines-e-iluminacao-hd2d.md`  
> - `docs/stack-tecnologica/02-pipeline-arte-retro-3d-e-shaders.md`  
> - `docs/stack-tecnologica/03-sistemas-rpg-audio-e-devops.md`  
> - `docs/identidade-visual/01-direcao-de-arte-e-estilo.md`

---

## 1. Escolha do Motor: Godot Engine 4.8 Stable (`Forward+`)

Seguindo a análise comparativa de mercado de `01-engines-e-iluminacao-hd2d.md`, adotamos a **Rota A — Godot Engine 4.8 Stable** com o renderizador **`Forward+`** (Vulkan 1.2+ / Direct3D 12) e física 3D nativa **Jolt Physics**:

- **Pipeline Híbrida 2D/3D de Primeira Classe:** O Godot 4.8 permite combinar geometria 3D iluminada por *Clustered Forward Lighting* com camadas `CanvasLayer` 2D vetoriais renderizadas na resolução nativa do monitor **após** o passe de pós-processamento 3D — garantindo que caixas de diálogo, barras CTB e números de dano jamais sejam borrados pelo *Tilt-Shift Bokeh DOF* ou pelo *Bloom HDR*.
- **Iteração Ultrarrápida & CLI Headless:** A inicialização instantânea da engine viabiliza geração procedural determinística de assets (`generate_assets.gd`) e execução de toda a suíte de testes unitários (`run_tests.gd`) em menos de 2 segundos via linha de comando, sem necessidade de servidor de licenças.
- **Soberania Comercial (Licença MIT):** Zero royalties, zero *runtime fees* e código-fonte 100% textual (`.tscn`, `.gd`, `.gdshader`, `.json`), eliminando conflitos binários no Git.

---

## 2. Coerência Matemática de *Texel Density* (`32 PPU`)

Para impedir *mixels* (discrepância de tamanho físico entre pixels de personagens e de cenários), todo o mundo tridimensional obedece estritamente à métrica **`32 PPU` (`32 pixels = 1,00 metro` | `1 texel = 3,125 cm`)**:

- **Sprites de Personagens (`pixel_size = 0.03125 m`):**
  - Humanos e fauna costeira utilizam células de **`64×64 px`** (`2,0 m × 2,0 m` no espaço 3D), respeitando as estaturas canônicas exatas: **Lina** (`48 px` / `1,50 m`), **Kael** (`51 px` / `1,60 m`), **Téo** (`53 px` / `1,65 m`), **Mestre Dario** e **Capitã Nyx** (`54 px` / `1,68–1,70 m`), **Bram** (`57 px` / `1,78 m`) e **Rei Régulo** (`58 px` / `1,82 m`).
  - O chefe **Blindado Imperial MK-I** utiliza célula ampliada de **`96×96 px`** (`3,0 m × 3,0 m` na mesma densidade `32 PPU`), impondo presença física brutalista sem quebrar o tamanho do texel.
  - Todas as células mantêm **`2 px` de margem transparente anti-*bleeding*** nas quatro bordas e pivô cravado na sola dos pés (`Bottom-Center`, `y = 0`).
- **Geometria 3D Modular:** `HD2DMeshBuilder` calcula coordenadas UV diretamente a partir das dimensões métricas reais das malhas (`UV = metros × 32 / tex_size`), mantendo calçadas, viadutos de *aerobronze* e o **Marco da Estrada** (`4,0 m` = `128×128 px`) na exata mesma escala dos heróis.
- **Regra de Albedo Seguro:** Nenhum mapa `Albedo`, sprite ou retrato contém preto absoluto (`#000000`) nem branco estourado (`#FFFFFF`). Os valores difusos são contidos na faixa `[10/255, 244/255]`, reservando `#000000` para fundo nulo de máscaras `Emission` e valores `> 1.0` exclusivamente para destaques energéticos HDR.

---

## 3. Shaders Anti-Shimmering, PBR Estilizado e Água Costeira

1. **Amostragem Sub-Texel Analítica (`hd2d_terrain_pbr.gdshader` e `hd2d_sprite.gdshader`):**
   - Em vez de `Nearest-Neighbor` seco (que causa *pixel crawling/shimmering* quando a câmera 3D se move em perspectiva), os shaders calculam a pegada de 1 pixel da tela no espaço de texels via derivadas parciais (`dFdx(UV)`, `dFdy(UV)`, `fwidth(UV)`), travando o interior do texel na cor exata e suavizando exclusivamente a fronteira de `1 px` físico com `textureGrad`.
2. **Escrita Real no Depth Buffer (`ALPHA_SCISSOR_THRESHOLD = 0.5`):**
   - Descarta texels transparentes com escrita limpa no Z-Buffer, evitando falhas de ordenação alfa contra a água costeira e permitindo interação exata com *Volumetric Fog* e *Bokeh DOF*.
3. **PBR Anti-Plástico (`Normal Y+`, `ORM` e `Emission HDR`):**
   - Mapas normais são **facetados / chanfrados por cluster de pixel** em convenção OpenGL `Y+` (zero *Gaussian blur*, evitando o aspecto de plástico inflado).
   - Mapas `ORM` mantêm superfícies orgânicas, areia, madeira e pedra secas foscas (`Roughness 0.78–0.94`, `Metallic 0.0`), reservando brilho metálico para o ***Aerobronze*** (`Roughness 0.33`, `Metallic 1.0`) e o **Aço Imperial** (`Roughness 0.42`, `Metallic 0.95`).
4. **Água Costeira Híbrida (`hd2d_water.gdshader`):**
   - Combina transparência óptica turquesa com anéis de espuma pixel-art recortados por degrau binário `step(0.55, foam_mask)` sobre ruído celular *tileable* `64×64`.

---

## 4. *Dual-Quad Shadow Rig*, Câmera de Diorama e Tonemapping AgX

- **Solução para Sombras Colapsadas (*Dual-Quad Shadow Rig*):**
  `HD2DCharacterRig` separa cada personagem em dois planos sincronizados no mesmo quadro de animação:
  1. `SpriteVisual`: alinhado à câmera com `cast_shadow = OFF`, eliminando 100% de *self-shadow acne* no peito do personagem.
  2. `SpriteShadowCaster`: configurado como `SHADOW_CASTING_SETTING_SHADOWS_ONLY`, rotacionado continuamente no eixo Y via `atan2(L_x, L_z)` para encarar o sol direcional (ou o `OmniLight3D` da fogueira no Mirante da Costa), projetando silhuetas largas e fiéis no chão 3D sob qualquer ângulo de incidência, complementadas por um *Contact Blob* sutil sob os pés.
- **Óptica de Maquete Viva & Estrada *Top Gear* (`DioramaCamera3D`):**
  Opera em dois modos cinematográficos: `MODE_DIORAMA` (*Ragnarok 2.5D*) com lente teleobjetiva (`FOV = 28°`), distância de `18 m` e inclinação de `32°` em exploração / `26°` em combate, com `CameraAttributesPractical` rastreando a distância focal do grupo para gerar *Tilt-Shift Bokeh DOF* sem borrar nenhum combatente na arena, respeitando o cone seguro de azimute (`±30°`); e `MODE_TOP_GEAR_CHASE` (alternável via `[C]` no **Grifo Azul**), posicionando a câmera traseira baixa (`FOV = 38°`, altura `2,35 m`, distância `6,2 m`) atrás do conversível rumo ao horizonte.
- **Colorimetría AgX & Presets Atmosféricos (`HD2DLightingDirector`):**
  Utiliza `Environment.TONE_MAPPER_AGX` com exposição manual fixa, leve reforço cromático (`saturation = 1.10`, `contrast = 1.05`) e `glow_hdr_threshold = 1.15` (impedindo halo esbranquiçado em roupas claras). Transiciona suavemente entre os 5 estados dramáticos do Capítulo 1: `morning_alvorada`, `sky_cracked_attack`, `viaduct_afternoon`, `campfire_night` e `dawn_mirante`, além do *Battle Dimmer* (`-52%` de luz ambiente em `0.25s`) durante o **Relâmpago da Muralha**.

---

## 5. Arquitetura de Combate CTB Desacoplada (*Simulation vs. View*)

Conforme `03-sistemas-rpg-audio-e-devops.md` (Seção 1.1), o sistema de batalha separa rigorosamente matemática e apresentação:

1. **Camada de Simulação Determinística Pura (`RefCounted`, zero `Node3D`):**
   - `DamageCalculator`: PRNG determinístico com semente controlada, cálculo físico/elemental/híbrido, mitigação de `frontal_armor_active`, quebra `ARMOR_SHRED`, postura `DEFEND`, bônus persistente do *Ensopado Dourado da Estrada* (`+15% DEF`) e piso invariante `dano >= 1`.
   - `TurnScheduler`: fila **CTB (*Conditional Turn-Based*)** baseada em `ActionValue = base_delay / max(1, spd)`, com simulação sem mutação para preview fantasma de custo de turno na UI e `push_back_target` para o atraso de turno das *Adagas-Pêndulo* de Téo.
   - `ComboEvaluator` & `BattleCore`: validam a barra de **Sincronia Solar (`0–100%`)**, flags de vínculo, MP e status, produzindo uma lista pura de **Eventos de Domínio** (`Array[Dictionary]`) auditada em milissegundos por testes unitários headless.
2. **Camada de Apresentação *Seamless On-Map* (`BattlePresentationController`):**
   - Inicia combates **direto no cenário 3D atual** sem tela de carregamento, deslizando o quarteto em `0.40s` para *Battle Anchors* pré-validados.
   - Suporta velocidade **`1x / 2x Turbo`** escalando exclusivamente os tempos de animação/câmera sem alterar um único resultado matemático.

---

## 6. UI Vetorial MSDF, Acessibilidade e Localização (PT-BR / EN)

- **UI Programática em Resolução Nativa (`game/ui/*.gd`):** Construída 100% em código GDScript (`CanvasLayer` + `StyleBoxFlat` chanfrados a `45°` com `corner_detail = 1`), eliminando texturas de UI borradas e respeitando a Direção de Arte (`#0F172A` 85%, bordas `#FBBF24` / `#38BDF8`, tema quente `#F59E0B` na Fogueira e faixas *sumi-e*). `ExplorationHudUI` alterna dinamicamente entre o modo *Ragnarok* a pé (grupo no topo esquerdo + Minimapa Regional `_draw()` no topo direito) e o modo *Top Gear* no **Grifo Azul** (velocímetro circular *Relógio de Bolso Solar*, *Rádio Cristal* com equalizador `[R]`/`[C]`/`[E]` e radar circular *Eco Solar* no amanhecer). `CombatHudUI` inclui barra rápida `F1–F8` (`1–8`), seletor de alvo, `[T] 1x/2x Turbo` e `TitleMenuUI` oferece a *Galeria Conceitual*.
- **Tipografia MSDF & Escala Acessível:** `project.godot` habilita `default_font_multichannel_signed_distance_field = true`, permitindo redimensionamento cristalino em tempo real entre **`100%`**, **`125%`** e **`150%`** nas Opções.
- **Widgets Espaciais com *Object Pool*:** Números de dano e tags táticas (*BLINDAGEM PARTIDA!*, *Turno Atrasado!*) são pré-alocados em um pool fixo de 24 `Label`s 2D e projetados a cada frame via `camera.unproject_position(world_pos)` com `0 KB` de alocação de memória durante rajadas em área.
- **Localização Dia 1:** Todas as strings de UI (`ui_strings.json`) e sequências narrativas (`dialogues_pt_BR.json` e `dialogues_en.json`) são carregadas por IDs estáveis via `DataDB`, preservando 100% das falas canônicas em Português palavra por palavra e oferecendo tradução completa para Inglês em tempo real.

---

## 7. Orçamento de Performance: 60 FPS em GPU Integrada / Steam Deck

Para sustentar **60 FPS estáveis (`16,6 ms/frame`)** em GPUs integradas modernas (Intel Iris Xe / AMD RDNA2 de portáteis):

| Subsistema | Otimização Aplicada na Demo |
| :--- | :--- |
| **Escalabilidade de GI** | Perfil padrão **`Equilibrada (60 FPS)`** desativa o custo pesado de `SDFGI` mantendo iluminação direcional + *ambient sky* calibrado + *Bloom HDR* + *Bokeh DOF*; o perfil **`Alta (SDFGI)`** ativa `SDFGI` em tempo real sob demanda nas Opções. |
| **Cascaded Shadow Maps Concentrados** | `directional_shadow_max_distance = 55.0 m` (em vez de `200+ m`), maximizando a nitidez da sombra nos pés dos sprites sem inflar VRAM. |
| **Orçamento de Luzes com Sombra** | Máximo de **1 `DirectionalLight3D`** + **1 `OmniLight3D` principal** com sombra ativa (fogueira no Mirante); luzes temporárias de golpe (como o clarão ciano da *Espada Astral*) operam com `shadow_enabled = false`. |
| **Zero Stutter de Áudio / GC** | Pool fixo de `10 AudioStreamPlayer` para SFX, pool fixo de `24 Label`s para números de combate e texturas `32 PPU` compactas (`64×64` a `256×256`), mantendo o uso total de VRAM e RAM enxuto. |
