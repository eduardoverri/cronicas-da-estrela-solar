# 01 — Arquitetura Técnica e Renderização (Godot 4.8)

> **Fonte da verdade:** todos os números abaixo refletem diretamente a implementação validada em `game/` no **Marco 0**.

---

## 1. Engine, Janela e Renderização (`game/project.godot`)

| Parâmetro | Valor Oficial | Motivo |
| :--- | :--- | :--- |
| **Engine** | Godot `4.8.stable` (`config_version=5`) | Estabilidade 2D e exportação nativa Windows x86_64 |
| **Renderer** | `gl_compatibility` (desktop e mobile) | Máxima compatibilidade em GPUs integradas (Intel Iris Xe / Steam Deck) |
| **Viewport Base** | `960 × 540` | Escala inteira exata `2×` para `1920 × 1080` |
| **Janela Padrão** | `1280 × 720` (`window_width_override` / `height`) | Conforto em janela desktop sem distorção |
| **Stretch Mode / Aspect** | `viewport` / `keep` | Preserva *aspect ratio* 16:9 e nitidez dos sprites RO |
| **Filtro e Snap 2D** | `default_texture_filter = 0` (`Nearest`), `snap_2d_transforms_to_pixel = true`, `snap_2d_vertices_to_pixel = true` | Evita *subpixel blur* e tremulação de sprites ao caminhar |
| **Autoload** | `SteppedFade` (`res://core/stepped_fade.gd`) | Transições suaves entre cenas (ex.: `PortoAlvorada` ↔ `Mode7RoadTest`) |
| **Cena Principal** | `res://scenes/porto_alvorada/PortoAlvorada.tscn` | Ponto de entrada da Demo M0 |

---

## 2. Estrutura Modular do Projeto (`game/`)

```text
game/
├── project.godot
├── export_presets.cfg
├── core/                  # Autoloads e utilitários transversais (stepped_fade.gd)
├── data/                  # Dados e diálogos localizáveis em JSON (porto_alvorada_pt_br.json)
├── entities/player/       # KaelPlayer e PartyCaterpillar
├── scenes/
│   ├── porto_alvorada/    # Mapa 2.5D Porto Alvorada (PortoAlvorada.tscn + porto_alvorada.gd)
│   └── mode7_road/        # Rodovia Costeira Mode 7 (Mode7RoadTest.tscn + mode7_road_test.gd)
├── shaders/               # 8 shaders GLSL/Godot validados
├── ui/                    # FloatingSpeechBubble e elementos de HUD
├── assets/                # audio/, characters/, env/, props/, ui/, vehicles/
├── tests/                 # Suíte headless (verify_m0.gd) e cenas de playtest
└── tools/                 # Scripts PowerShell de normalização e captura
```

---

## 3. Arquitetura de Camadas 2.5D (`PortoAlvorada.tscn`)

| Ordem / Camada | Nó / Recurso | Conteúdo e Função |
| :--- | :--- | :--- |
| `z_index = -5` | `_horizon_sprite` (`horizon_coastal_ro.png`) | Horizonte costeiro distante acima da balaustrada |
| `z_index = 0` | `_plaza_bg` (`plaza_porto_alvorada_bg.png`, `1152×648`) | Praça pintada + shader `painted_ocean_alive.gdshader` nas áreas de mar |
| `z_index = 1` | `_ground_fx_layer` | `_focus_ring` dourado (`24` vértices elípticos), `24` pétalas físicas no solo, poeira de passos e cone de farol do Grifo Azul |
| `z_index = 2` | `_world_ysort` (`y_sort_enabled = true`) | Kael, Bram, Lina, Téo, Rei Régulo, Grifo Azul, 3 cerejeiras (`sakura_ro.png`), fogueira (`campfire_ro.png`), pilares inferiores do Torii Solar (`split_y = 58%`, colisores `20×14` em `x = ±52`) e `CollisionPolygon2D` isométrico da balaustrada |
| `z_index = 16` | `_overhead_layer` | Travessa superior do Torii Solar (`_torii_overhead`), permitindo que o quarteto passe por baixo do arco |
| `z_index = 25` | `_confetti_layer` | Pétalas/confetes flutuantes e brasas da fogueira no modo noturno |
| `CanvasLayer 20` | `_sunbeams_overlay` / `_night_overlay` | Raios solares matinais (`sunbeams_morning`) ou atmosfera noturna em passo único (`ro_night_atmosphere`) |
| `CanvasLayer 30` | HUD & Prompt `!` | Barra de status superior e indicador contextual `!` acima de alvos interativos |
| `CanvasLayer 40` | `FloatingSpeechBubble` | Balão de fala flutuante ancorado sobre o falante |

---

## 4. Catálogo Oficial dos 8 Shaders (`game/shaders/`)

| Shader | Alvo | Função Visual e Parâmetros Reativos |
| :--- | :--- | :--- |
| `painted_ocean_alive.gdshader` | `_plaza_bg` | Ondulação suave e brilho especular nas áreas aquáticas da praça pintada |
| `sunbeams_morning.gdshader` | `_sunbeams_overlay` | Raios solares matinais diagonais + sombras suaves de nuvens costeiras à deriva |
| `ro_night_atmosphere.gdshader` | `_night_overlay` | **Passo único** com `hint_screen_texture`: grade noturna índigo + 3 focos quentes (fogueira, lanternas do Torii e faróis do Grifo Azul) |
| `foliage_wind_sway.gdshader` | Props `sakura_ro.png` | Balanço de brisa, impulso de proximidade (`rustle_impulse`) e transparência (`occlude_alpha = 0.68`) quando atores passam atrás da copa |
| `campfire_alive.gdshader` | `_campfire_sprite` | Tremulação viva das chamas + inclinação reativa (`wind_lean`) quando Kael corre próximo |
| `seamless_horizon.gdshader` | `_horizon_sprite` (Mode 7) | *Cross-fade* cossenoidal assimétrico (`u1` com `u1 + 0.5` em faixa de `14%`) controlado por `pan_offset` |
| `mode7_road.gdshader` | `_road_rect` (`Mode7RoadTest`) | Pista costeira em perspectiva pseudo-3D (`scroll_distance`, `curve_offset`), grama à esquerda, mar com espuma à direita e névoa de horizonte |
| `hdma_sky_gradient.gdshader` | `sky_bg` (`Mode7RoadTest`) | Gradiente de céu em bandas suaves estilo HDMA |

> **Regra crítica de renderização:** nunca empilhar dois `ColorRect` com `hint_screen_texture` no mesmo `CanvasLayer` sem `BackBufferCopy`, pois o segundo sobrescreve o buffer do primeiro. Toda composição noturna deve permanecer unificada em `ro_night_atmosphere.gdshader`.

---

## 5. Sistemas de Gameplay Validados

### 5.1 Movimentação, Seguidores e Interação
- **`KaelPlayer` (`game/entities/player/kael_player.gd`):**
  - Velocidades: `walk_speed = 165.0 px/s`, `run_speed = 285.0 px/s` (`Shift`).
  - Animação: `WALK_SEQ = [1, 0, 2, 0]` (`7.5 fps`), `RUN_SEQ = [3, 1, 3, 2]` (`11.0 fps`), troca de `flip_h` sincronizada com `_cast_shadow`.
  - Passos: sinal `footstep_triggered` emitido a cada `0.30 s` (andando) ou `0.18 s` (correndo).
  - Colisão física: `CapsuleShape2D` rotacionada (`radius = 12.0`, `height = 16.0`, `position = (0, -4)`).
  - Detecção de interação: `Area2D` (`CircleShape2D`, `radius = 56.0`, `collision_mask = 2`).
- **`PartyCaterpillar` (`game/entities/player/party_caterpillar.gd`):**
  - `step_spacing = 20`, histórico circular de até `220` posições (pré-populado com `180`).
  - Seguidores **Bram**, **Lina** e **Téo** com offsets iniciais `-48`, `-96` e `-144 px`, `Area2D` (`radius = 28.0`, `collision_layer = 2`).

### 5.2 Balão Flutuante (`FloatingSpeechBubble`)
- **`game/ui/floating_speech_bubble.gd`:**
  - `NinePatchRect` (`speech_bubble_9patch.png`, `patch_margin = 8`) + `speech_tail.png`.
  - Largura dinâmica `clampf(220.0 + line_len * 1.4, 240.0, 340.0)`, altura `76.0` ou `92.0 px`.
  - Pop-in com `Tween.TRANS_BACK` (`0.16 s`), *typewriter* a `0.025 s/char`, `ui_blip.wav` (`-8.0 dB` a cada 3 caracteres) e `ui_confirm.wav` (`-6.0 dB`).
  - Diálogos carregados de `res://data/porto_alvorada_pt_br.json`.

### 5.3 Rodovia Costeira Mode 7 (`Mode7RoadTest`)
- **`game/scenes/mode7_road/mode7_road_test.gd`:**
  - Velocidade: `82 KM/H` (`speed_mult = 2.5`) / `135 KM/H` com `Shift` (`speed_mult = 4.2`).
  - Direção: `270.0 px/s` limitada a `x ∈ [250.0, 710.0]`, com vibração de acostamento na grama (`x < 310.0`) e na areia (`x > 650.0`).
  - Props laterais: `12` instâncias (`road_palm_ro.png` e `sakura_ro.png`) projetadas com `horizon_y = 0.42`, `focal = 0.32`, inclinação de vento (*whoosh*) proporcional à profundidade e velocidade.

### 5.4 Mapeamento de Entrada (`InputMap`)
- `move_up` / `move_down` / `move_left` / `move_right`: `WASD` + Setas.
- `run`: `Shift` (correr em Porto Alvorada / Turbo na rodovia).
- `interact`: `E`, `Enter` ou `Espaço` (falar quando `!` estiver visível e avançar balões).
- `toggle_campfire`: `F2` (alternar dia / modo fogueira noturno).
- `toggle_mode7`: `F3` (alternar entre Porto Alvorada e Rodovia Costeira Mode 7).

---

## 6. Verificação e Exportação Windows

- **Suíte Headless (`game/tests/verify_m0.gd`):** verifica ação `run`, compilação dos `8` shaders, largura `512 px` das `4` tiras de animação, `road_texture.png`, instanciação de `PortoAlvorada.tscn` e `Mode7RoadTest.tscn` (`22 passed, 0 failed`, exit code `0`).
- **Preset (`game/export_presets.cfg`):** `"Windows Desktop"`, `x86_64`, `binary_format/embed_pck=true`, `debug/export_console_wrapper=1`, `include_filter="*.json"`, `exclude_filter="tests/*,tools/*"`.
- **Artefato gerado:** [CronicasDaEstradaSolar_Demo.exe](../../build/windows/CronicasDaEstradaSolar_Demo.exe) (`106,501,720` bytes), validado com `--main-pack` e `--headless --quit-after 60` sem erros de script, shader ou recurso ausente.
