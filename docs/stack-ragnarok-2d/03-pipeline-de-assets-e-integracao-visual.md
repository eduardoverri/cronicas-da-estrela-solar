# 03 — Pipeline de Assets e Integração Visual

> **Referência canônica de estilo e proporções:** [GUIA-SPRITES-RAGNAROK.md](../sprites-ragnarok/GUIA-SPRITES-RAGNAROK.md) define célula `128×128`, proporção semi-chibi (`1:2.5`–`1:3`), pivô `Bottom-Center` e contornos *sel-out*. Este documento cobre o pipeline de produção, a integração reativa no cenário e o manifesto de assets ativos.

---

## 1. Regra de Ouro de Produção Visual

- **100% arte real gerada/pintada:** cenários, mar, árvores, fogueira, veículo, horizonte e personagens devem ser imagens reais normalizadas (`PNG` com transparência real).
- **Proibido desenho geométrico por código** para substituir sprites ou cenários (formas vetoriais só são aceitas em micro-partículas de poeira/faísca e no anel de foco no solo).

---

## 2. Normalização Determinística e Tiras de Movimento

1. **Arquivamento de brutos:** artes originais ficam em `docs/sprites-ragnarok/raw/`.
2. **Limpeza de fundo magenta (`#FF00FF`):** executada via scripts PowerShell (`docs/sprites-ragnarok/normalize_ro_sprite.ps1`, `game/tools/normalize_real_assets.ps1` e `game/tools/normalize_walk_and_road.ps1`):
   - *Flood-fill* a partir das bordas externas;
   - Passada interna para remover bolsões fechados (`IsMagentaish` com tolerância `1.45×`, ex.: vãos sob braços e armas);
   - Descontaminação de franja em 2 passadas para zerar halos rosados;
   - Recorte pelo *bounding box* justo e ancoragem `Bottom-Center`.
3. **Tiras de Animação (`512×128`, `hframes = 4`):**
   - Quadro `0`: *Idle* | Quadro `1`: *Walk A* | Quadro `2`: *Walk B* | Quadro `3`: *Run*.
   - Alinhamento com `offset = Vector2(0, -60)` sobre a sombra elíptica em `(0, -2)`.

---

## 3. Padrões Obrigatórios de Integração Estático × Movimento

Consolidados após 3 ciclos de validação com screenshots GPU, vídeos de 3s e sequências de 6 quadros:

- **Sombra Dupla nos Atores:** elipse suave de contato (`shadow_ellipse.png`) combinada com silhueta projetada 2.5D (`scale = (1.0, 0.36)`, `skew = 0.58`). No modo noturno (`F2`), as silhuetas giram em **360° radiais** apontando para fora da fogueira.
- **Tingimento Zonal (`zone_tint`):** interpolação suave (`lerp 0.15`) da cor dos personagens conforme a região do mapa (brilho marinho próximo à balaustrada, calor dourado no mosaico solar, penumbra sob cerejeiras e luz âmbar perto da fogueira).
- **Props Reativos no Mapa:**
  - *Cerejeiras (`foliage_wind_sway.gdshader`):* balanço de vento + `rustle_impulse` quando o grupo passa perto + `occlude_alpha = 0.68` quando há atores atrás da copa;
  - *Fogueira (`campfire_alive.gdshader`):* inclinação reativa (`wind_lean`) quando Kael corre próximo;
  - *Chão interativo:* `24` pétalas físicas sobre o calçamento que se dispersam na esteira do grupo + ondas suaves de poeira nos passos;
  - *NPCs & Veículo:* Rei Régulo acompanha a posição horizontal de Kael (`flip_h`), Grifo Azul projeta cone de farol no solo com leve vibração de motor e o alvo mais próximo exibe `!` flutuante + anel dourado no piso.
- **Integração na Rodovia Mode 7:**
  - `12` árvores laterais com `shadow_ellipse.png` ancorada no terreno e inclinação dinâmica de vento (*whoosh*) ao passar pelo carro;
  - Partículas de roda contextuais (poeira na pista, grama no acostamento esquerdo, areia no direito, faíscas ciano no Turbo `Shift`);
  - Variação solar na lataria do Grifo Azul acompanhando o ângulo da curva (`curve`).

---

## 4. Manifesto de Assets Ativos (`game/assets/`)

| Categoria | Arquivo Ativo | Formato / Uso |
| :--- | :--- | :--- |
| **Personagens** | `characters/{kael,bram,lina,teo}_anim_ro.png` | `512×128` (`hframes=4`), `PortoAlvorada` |
| **NPC** | `characters/rei_regulo_ro_128x128.png` | `128×128`, `PortoAlvorada` |
| **Cenários** | `env/plaza_porto_alvorada_bg.png` | `1152×648`, praça e mar de `PortoAlvorada` |
| **Horizonte** | `env/horizon_coastal_ro.png` | `960×240`, `PortoAlvorada` e `Mode7RoadTest` |
| **Props** | `props/{torii_solar_ro,sakura_ro,campfire_ro}.png` | Torii fatiado (`split_y = 58%`), cerejeiras e fogueira |
| **Veículo / Estrada** | `vehicles/{grifo_azul_ro,grifo_azul_rear_ro,road_palm_ro,road_texture}.png` | Grifo lateral/traseiro, palmeiras e textura de asfalto Mode 7 |
| **UI & Áudio** | `ui/{shadow_ellipse,speech_bubble_9patch,speech_tail}.png`, `audio/{ui_blip,ui_confirm}.wav` | Sombras, balão flutuante RO e SFX de diálogo |

> **Nota de limpeza (pré-M1):** arquivos legados de iterações anteriores ainda presentes em `game/assets/` (como `*_sheet_ro.png`, `*_ro_128x128.png` do quarteto, `porto_alvorada_32x32.png` e props não instanciados) não são carregados pela cena principal e podem ser arquivados antes do Marco 1.
