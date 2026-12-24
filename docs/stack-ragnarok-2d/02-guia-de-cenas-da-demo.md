# 02 — Guia de Cenas da Demo (Capítulo 1 + Side Quest 1)

Este guia mapeia as **9 cenas planejadas da Demo** (definidas em [PLANO.md](../../PLANO.md) e [prompt-demo-capitulo-1.md](../prompts/prompt-demo-capitulo-1.md)) diretamente sobre os blocos técnicos validados no **Marco 0**.

---

## Matriz de Cenas × Stack Oficial

| # | Cena | Marco | Status | Módulos e Shaders Utilizados |
| :--- | :--- | :---: | :--- | :--- |
| **1** | **Menu Inicial / Tela de Título** | M2 | Planejado | Viewport `960×540` com arte pintada, `SteppedFade`, UI `NinePatchRect`, seletor `pt_BR` / `en` |
| **2** | **Cena 1A — Porto Alvorada (Despedida)** | M0 | **Validado** | `PortoAlvorada.tscn`, `KaelPlayer`, `PartyCaterpillar`, `Y-Sort`, Torii fatiado, `painted_ocean_alive`, `sunbeams_morning`, `FloatingSpeechBubble` |
| **3** | **Cena 1B — Rodovia Costeira do Sol** | M0 / M2 | **Base M0 validada** | `Mode7RoadTest.tscn` (`mode7_road`, `seamless_horizon`, `hdma_sky_gradient`, props laterais e Turbo) + evento de pane e minigame de empurrar o Grifo Azul em M2 |
| **4** | **Cena 1C — Oficina do Mestre Dario** | M2 | Planejado | Template de mapa pintado 2.5D (`CollisionPolygon2D` + `Y-Sort`), iluminação interna em passo único (`ro_night_atmosphere`), `FloatingSpeechBubble` |
| **5** | **Cena 2 — O Dia em que o Céu Rachou** | M2 | Planejado | Horizonte panorâmico + camadas parallax com navios do Império de Cinza, shader de feixe/fenda temporal e diálogos via rádio em `FloatingSpeechBubble` |
| **6** | **Cena 3 — Viaduto Costeiro (Combate *Seamless*)** | M3 | Planejado | Núcleo CTB determinístico desacoplado (`core/battle/`) direto sobre o mapa 2.5D sem loading; sprites RO do quarteto + Blindado Imperial MK-I; escurecimento para **Relâmpago da Muralha** |
| **7** | **Cena 4 — Na Fogueira (Mirante da Costa)** | M0 / M4 | **Atmosfera M0 validada** | Modo noturno `F2` (`ro_night_atmosphere`, `campfire_alive`, sombras radiais 360°, brasas) + receita *Ensopado Dourado da Estrada*, polaroide de Lina e Save/Load (`user://save_slot_1.json`) em M4 |
| **8** | **Cena 5 — Amanhecer & Gancho** | M4 | Planejado | Reutiliza `Mode7RoadTest` com gradiente de amanhecer, radar de Lina apontando ao **Cânion Vento Rubro** e tela *"Fim da Demo"* |
| **9** | **Side Quest 1 — Praia dos Rochedos** | M5 | Planejado | Mapa pintado 2.5D com `painted_ocean_alive` parametrizado para marés, combate *on-map* contra 3 Caranguejos-Blindados e recompensa no baú da Oficina |

---

## Diretrizes de Continuidade entre Marcos (M1 → M5)

1. **Reutilização de Template de Mapa 2.5D:** toda nova área explorável (Oficina do Mestre Dario, Viaduto Costeiro, Mirante da Costa e Praia dos Rochedos) deve seguir a mesma hierarquia de `PortoAlvorada.tscn` (`_horizon_sprite` → `_plaza_bg` → `_ground_fx_layer` → `_world_ysort` → `_overhead_layer` → `CanvasLayer 20/30/40`).
2. **Desacoplamento do Combate (M3):** a lógica de turnos CTB, cálculo de dano e fila de ações deve residir em código GDScript puro (`core/battle/`), comunicando-se por sinais com os nós 2.5D para preservar o combate *seamless* no mesmo mapa.
3. **Persistência Segura:** arquivos de save e preferências devem gravar exclusivamente em `user://` (nunca em `res://`, que é somente leitura dentro do `.pck`/`.exe`).
