# Arquitetura do Protótipo Visual 2D Full HD — Porto Alvorada (Marco 0)

> **Objetivo:** Validar, em uma única cena jogável de **Porto Alvorada (Cena 1)**, a nova direção visual **2D Full HD Ilustrado (`1920×1080`)** antes de expandir para o restante do Capítulo 1.  
> **Gabarito Visual Direto:** [06 — Despedida em Porto Alvorada (*Ragnarok Online*)](../identidade-visual/assets/06-gameplay-cap01-porto-alvorada-ragnarok.png)  
> **Base Narrativa:** [Capítulo 1 — Partida sob o Céu de Alvorada](../../historia/capitulos/capitulo-01.md)

---

## 1. Visão e Direção Técnica

Em vez de cenários 3D em blocos (`32 PPU`), este protótipo usa **Godot 4 2D nativo em Full HD (`1920×1080`)**, tratando cada tela como um **diorama ilustrado em 4 camadas**:

1. **Fundo com Parallax (`Parallax2D`):** céu de alvorada, nuvens lentas, mar turquesa, ilhas com a torre neo-Edo ao fundo e cachoeira animada.
2. **Chão Ilustrado (`GroundLayer`):** praça de pedra clara, ponte vermelha, escadaria lateral, canteiros e trecho da estrada costeira, com colisões desenhadas em `CollisionPolygon2D`.
3. **Objetos e Personagens em `Y-Sort` (`WorldYSort`):** portais *torii* fotovoltaicos, muretas de pedra, o **Grifo Azul**, **Rei Régulo** e o quarteto (**Kael**, **Bram**, **Lina**, **Téo**) ordenados automaticamente pela coordenada `Y` dos pés (`Bottom-Center`).
4. **Primeiro Plano e Atmosfera (`ForegroundLayer` + `AtmosphereLayer`):** galhos de cerejeira nos cantos da tela em parallax rápido, pétalas caindo via `GPUParticles2D`, `CanvasModulate` dourado da manhã e `PointLight2D` suave no *Relógio de Bolso Solar*.

---

## 2. Configuração Recomendada na Godot 4

| Configuração (`project.godot`) | Valor Recomendado | Motivo |
| :--- | :--- | :--- |
| `display/window/size/viewport_width` | `1920` | Resolução nativa Full HD (16:9). |
| `display/window/size/viewport_height` | `1080` | Nitidez para traço anime/*sumi-e* e HUD legível. |
| `display/window/stretch/mode` | `canvas_items` | Mantém UI vetorial e sprites Full HD nítidos em qualquer monitor. |
| `display/window/stretch/aspect` | `expand` | Evita barras pretas em telas ultrawide ou 16:10. |
| `rendering/textures/canvas_textures/default_texture_filter` | `Linear` (com Mipmaps) | Arte ilustrada Full HD suave sem serrilhado (substitui `Nearest`). |
| `rendering/renderer/rendering_method` | `gl_compatibility` ou `forward_plus` | `gl_compatibility` garante 60 FPS folgados em GPUs integradas; `forward_plus` caso use Glow HDR avançado. |

---

## 3. Estrutura de Pastas (`game/`)

Organizada por *feature* para crescer sem retrabalho nos marcos M1–M5:

```text
game/
├── project.godot
├── core/
│   ├── dialogue_runner.gd        # Leitor simples de falas/retratos em JSON
│   └── game_state.gd             # Autoload leve para estado da cena
├── data/
│   └── porto_alvorada_pt_br.json # Falas canônicas da Cena 1 (Rei Régulo + Quarteto)
├── entities/
│   ├── player/
│   │   ├── KaelPlayer.tscn       # CharacterBody2D + AnimatedSprite2D + ContactShadow
│   │   └── kael_player.gd        # Movimento 8 direções + direção do sprite + interação
│   └── npc/
│       └── NpcBase.tscn          # NPC genérico com Y-Sort, sombra e Area2D de interação
├── scenes/
│   └── porto_alvorada/
│       ├── PortoAlvorada.tscn    # Cena principal do Protótipo M0
│       └── porto_alvorada.gd     # Orquestração da despedida + trigger de diálogo
├── ui/
│   ├── HUDLayer.tscn             # PartyWindow + MinimapWidget + DialogueBox
│   ├── party_window.gd
│   ├── minimap_widget.gd
│   └── dialogue_box.gd
└── assets/
    └── porto_alvorada/
        ├── bg/                   # Céu, mar, ilhas, cachoeira
        ├── ground/               # Piso ilustrado da praça e estrada
        ├── props/                # Torii, mureta, ponte, Grifo Azul
        ├── characters/           # Spritesheets/poses 1080p de Kael, Bram, Lina, Téo, Rei Régulo
        ├── portraits/            # Retratos 3/4 (512×512) para a caixa de diálogo
        └── ui/                   # Molduras estilo Ragnarok/Solarpunk, ícones de barra
```

---

## 4. Árvore de Cena Completa (`PortoAlvorada.tscn`)

```text
PortoAlvorada (Node2D)
├── BackgroundParallax (Node2D)
│   ├── SkyLayer (Parallax2D, scroll_scale = 0.05)
│   │   └── SkySprite (Sprite2D)
│   ├── CloudsLayer (Parallax2D, scroll_scale = 0.12, autoscroll = (-8, 0))
│   │   └── CloudsSprite (Sprite2D)
│   ├── OceanAndIslandsLayer (Parallax2D, scroll_scale = 0.25)
│   │   ├── OceanSprite (Sprite2D)
│   │   └── WaterfallAnimated (AnimatedSprite2D)
│
├── GroundLayer (Node2D)
│   ├── PlazaGroundSprite (Sprite2D)          # Praça de pedra, ponte, escadaria, estrada
│   └── WalkableCollisions (StaticBody2D)
│       ├── BorderWalls (CollisionPolygon2D)  # Limites externos do cais e muretas
│       └── GrifoCollider (CollisionPolygon2D)
│
├── WorldYSort (Node2D, y_sort_enabled = true)
│   ├── ToriiEsquerda (Sprite2D, offset_y = -altura)   # Pivô exato na base dos pilares
│   ├── ToriiDireita (Sprite2D, offset_y = -altura)
│   ├── MuretaFrontal (Sprite2D, offset_y = -altura)
│   ├── GrifoAzul (Sprite2D, offset_y = -altura)       # Sombra própria no solo
│   ├── ReiReguloNPC (NpcBase)
│   │   ├── ContactShadow (Sprite2D)
│   │   ├── Sprite2D (pivô Bottom-Center)
│   │   ├── InteractZone (Area2D + CollisionShape2D)
│   │   └── PromptIcon (Sprite2D — balão "..." flutuante)
│   ├── BramNPC (NpcBase)
│   ├── LinaNPC (NpcBase)
│   ├── TeoNPC (NpcBase)
│   └── KaelPlayer (CharacterBody2D)
│       ├── ContactShadow (Sprite2D — elipse suave 35% opacidade)
│       ├── AnimatedSprite2D (pivô Bottom-Center, ~200 px de altura)
│       ├── FootCollider (CollisionShape2D — cápsula/círculo apenas nos pés)
│       ├── InteractionRay (Area2D — detecta NPCs à frente)
│       └── DioramaCamera (Camera2D — position_smoothing_enabled = true, limits do mapa)
│
├── ForegroundLayer (Parallax2D, scroll_scale = 1.15)
│   ├── SakuraBranchesTopLeft (Sprite2D)
│   ├── SakuraBranchesTopRight (Sprite2D)
│   └── SakuraPetalsVFX (GPUParticles2D — pétalas suaves + brilho solar)
│
├── AtmosphereLayer (Node2D)
│   ├── MorningTint (CanvasModulate — #FFF7E8 suave para calor de alvorada)
│   ├── SolarWatchLight (PointLight2D — brilho dourado sutil perto de Rei Régulo)
│   └── WorldEnvironment (Glow leve apenas para luzes/partículas solares)
│
└── HUDLayer (CanvasLayer)
    ├── PartyWindow (Control — canto superior esquerdo: Kael, Bram, Lina, Téo com HP/SP)
    ├── MinimapWidget (Control — canto superior direito: mapa simplificado + marcador de Kael)
    ├── ControlsHint (Label discreto — "WASD/Setas: Mover | E/Enter: Conversar")
    └── DialogueBox (Control — base central: retrato 3/4 + nome + texto + seta de avanço)
```

### Regras Críticas de `Y-Sort` e Pivô
- **Regra de Ouro do `Y-Sort`:** Em todos os nós dentro de `WorldYSort` (personagens, *torii*, muretas, **Grifo Azul**), a posição `(0, 0)` do nó **deve coincidir com o ponto em que o objeto toca o chão** (`Bottom-Center`).
- **Colisor nos pés:** O `FootCollider` de `KaelPlayer` fica apenas na base (altura ~`20 px`, largura ~`44 px`), permitindo que a cabeça e o tronco se sobreponham visualmente atrás de muretas e pilares sem travar o movimento.

---

## 5. Catálogo Mínimo de Assets PNG do Protótipo

Para validar o visual rapidamente sem inflar a produção, o protótipo precisa apenas de **12 arquivos de arte**:

| Arquivo | Camada | Dimensão Sugerida (1080p) | Pivô | Transparência (Alpha) |
| :--- | :--- | :--- | :--- | :---: |
| `bg_sky_ocean.png` | `BackgroundParallax` | `2400×1080` | Center | Não (fundo sólido) |
| `bg_clouds.png` | `BackgroundParallax` | `2400×500` | Top-Left | Sim |
| `ground_porto_alvorada.png` | `GroundLayer` | `2400×1350` | Center | Não |
| `prop_torii_solar.png` | `WorldYSort` | `520×480` | Bottom-Center | Sim |
| `prop_mureta_pedra.png` | `WorldYSort` | `640×180` | Bottom-Center | Sim |
| `prop_grifo_azul.png` | `WorldYSort` | `560×260` | Bottom-Center | Sim |
| `fg_sakura_branches.png` | `ForegroundLayer` | `1920×1080` | Center | Sim |
| `char_kael_sheet.png` | `WorldYSort` | Célula `220×240` (`idle`/`walk`, 4–6 frames) | Bottom-Center | Sim |
| `char_bram_idle.png` | `WorldYSort` | `220×240` (ou sheet `idle`) | Bottom-Center | Sim |
| `char_lina_idle.png` | `WorldYSort` | `190×210` (ou sheet `idle`) | Bottom-Center | Sim |
| `char_teo_idle.png` | `WorldYSort` | `210×230` (ou sheet `idle`) | Bottom-Center | Sim |
| `char_rei_regulo_idle.png` | `WorldYSort` | `210×230` + `portrait_rei_regulo.png` (`512×512`) | Bottom-Center | Sim |

*(Nota: para testar movimentação imediata antes das artes finais, a caixa de diálogo, `PartyWindow`, `MinimapWidget` e `ContactShadow` podem ser construídos nativamente com `StyleBoxFlat` / `PanelContainer` / `GradientTexture2D` na própria Godot 4.)*

---

## 6. Controles, Fluxo Interativo e Critérios de Aceite (M0)

### Controles do Protótipo
- **Mover:** `W A S D` ou `Setas` (8 direções normalizadas, velocidade ~`320 px/s`).
- **Interagir / Avançar Diálogo:** `E`, `Espaço` ou `Enter`.
- **Alternar HUD (para inspeção limpa da arte):** `F1` (opcional).

### Fluxo da Cena de Teste
1. O jogo abre direto em **Porto Alvorada** com **Kael** próximo à escadaria da praça, pétalas de cerejeira caindo e música/ambiente calmo (opcional no M0).
2. O jogador pode caminhar livremente pela praça, passar **atrás e na frente** dos portais *torii* e do **Grifo Azul** para testar o `Y-Sort` e o `Parallax2D`.
3. Ao se aproximar de **Rei Régulo** (ou de **Bram**, **Lina** e **Téo**) e pressionar `E`/`Enter`, abre-se a **DialogueBox** estilo anime com o retrato 3/4 e as falas canônicas da despedida e entrega do **Relógio de Bolso Solar**.

### Critérios de Aceite Visual (Gate para avançar para M1)
- [ ] A tela lembra imediatamente uma cena desenhada em **2D Full HD** estilo *Ragnarok Online* HD (zero aparência de "blocos 3D sem textura").
- [ ] O `Y-Sort` funciona sem falhas: Kael fica atrás dos pilares do *torii* quando sobe e à frente quando desce.
- [ ] A câmera acompanha Kael suavemente sem mostrar bordas vazias fora do mapa.
- [ ] Pétalas de cerejeira e luz da manhã dão vida à cena mantendo **60 FPS** estáveis.
- [ ] A HUD (`PartyWindow`, `MinimapWidget` e `DialogueBox`) é nítida, legível em 1080p e fiel à composição do mockup `06-gameplay-cap01-porto-alvorada-ragnarok.png`.
- [ ] Aprovação explícita do usuário após rodar o protótipo no PC.
