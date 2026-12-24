# Stack Técnica Oficial — *Crônicas da Estrada Solar* (*Ragnarok Online* 2D/2.5D)

> **Status:** `APROVADA (Marco 0 Validado — 2026-12-23)`  
> **Engine Alvo:** Godot Engine `4.8.stable` (`GL Compatibility`, 2D/2.5D nativo)  
> **Build de Validação:** [CronicasDaEstradaSolar_Demo.exe](../../build/windows/CronicasDaEstradaSolar_Demo.exe) (`106,501,720` bytes, autocontido)

Esta documentação consolida a arquitetura técnica, o padrão de renderização, o pipeline de assets e o mapeamento de cenas oficialmente aprovados após a validação jogável do **Marco 0 (Porto Alvorada + Rodovia Costeira Mode 7)**.

---

## Índice Navegável

1. [01-arquitetura-tecnica-e-renderizacao.md](./01-arquitetura-tecnica-e-renderizacao.md) — Configuração da engine, camadas 2.5D (`Y-Sort` + `CanvasLayer`), catálogo dos 8 shaders, parâmetros de gameplay e build/exportação.
2. [02-guia-de-cenas-da-demo.md](./02-guia-de-cenas-da-demo.md) — Mapeamento das 9 cenas da Demo (Capítulo 1 + Side Quest 1) para a stack validada.
3. [03-pipeline-de-assets-e-integracao-visual.md](./03-pipeline-de-assets-e-integracao-visual.md) — Regras de arte real, normalização determinística de sprites, padrões de integração estático × movimento e manifesto de assets ativos.
4. [GUIA-SPRITES-RAGNAROK.md](../sprites-ragnarok/GUIA-SPRITES-RAGNAROK.md) — Especificação canônica de proporção semi-chibi (`1:2.5`–`1:3`), célula `128×128`, pivô `Bottom-Center` e *sel-out*.
5. [PLANO.md](../../PLANO.md) — Plano de execução por marcos (`M0`–`M5`).

---

## Registro de Decisões Arquiteturais

| ID | Data | Decisão | Alternativas consideradas | Por quê | Afeta |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `D-001` | 2026-12-23 | Adotar **Godot `4.8.stable` (`GL Compatibility`)** em 2D/2.5D nativo estilo *Ragnarok Online* | HD-2D 3D (legado); Pixel art SNES `384×216` (*Chrono Trigger*) | Playtest rejeitou o visual 16-bit SNES e aprovou o contraste entre sprites semi-chibi `128×128` e cenários pintados em perspectiva 2.5D | [01-arquitetura-tecnica-e-renderizacao.md](./01-arquitetura-tecnica-e-renderizacao.md) |
| `D-002` | 2026-12-23 | Viewport interno **`960×540`** (`viewport` + `keep`, filtro `Nearest`, *pixel snap* 2D) escalando `2×` inteiro para `1920×1080` (janela `1280×720`) | `1920×1080` nativo (`canvas_items`); `384×216` | Mantém nitidez *pixel-crisp* nos sprites RO e leitura confortável dos balões flutuantes sem serrilhado em escala inteira | [01-arquitetura-tecnica-e-renderizacao.md](./01-arquitetura-tecnica-e-renderizacao.md) |
| `D-003` | 2026-12-23 | **100% arte real gerada/pintada** para cenários, árvores, veículo, água e personagens | Formas vetoriais/geométricas desenhadas por código (`FillRectangle` / `Polygon2D`) | Feedback direto de playtest reprovou formas geradas por código por parecerem "quadradas/vetoriais" | [03-pipeline-de-assets-e-integracao-visual.md](./03-pipeline-de-assets-e-integracao-visual.md) |
| `D-004` | 2026-12-23 | **Tiras 4-frames (`512×128`, `hframes=4`: `Idle \| WalkA \| WalkB \| Run`)** com pivô `Bottom-Center` (`offset = (0, -60)`) + sombra dupla (elipse + silhueta 2.5D / radial 360° à noite) | Sprite estático com *bobbing* procedural; `AnimatedSprite2D` sem tira fixa | Elimina o efeito de "papel balançando" ao andar/correr e ancora o quarteto na iluminação do cenário | [03-pipeline-de-assets-e-integracao-visual.md](./03-pipeline-de-assets-e-integracao-visual.md) |
| `D-005` | 2026-12-23 | **Balão de diálogo flutuante estilo *Ragnarok Online*** (`FloatingSpeechBubble`, `NinePatchRect`, `0.025 s/char`, pop-in `0.16 s`) | Caixa fixa inferior estilo SNES (`NinePatchRect` azul-índigo) | Mantém o foco visual sobre o falante no mapa isométrico e reforça a identidade RO aprovada | [01-arquitetura-tecnica-e-renderizacao.md](./01-arquitetura-tecnica-e-renderizacao.md) |
| `D-006` | 2026-12-23 | **Atmosfera noturna em passo único** (`ro_night_atmosphere.gdshader`) e **horizonte assimétrico sem costura** (`seamless_horizon.gdshader`) | Múltiplos `ColorRect` com `hint_screen_texture` no mesmo `CanvasLayer`; espelhamento *ping-pong* no horizonte | Evita sobrescrita de `hint_screen_texture` sem `BackBufferCopy` e elimina ilhas espelhadas tipo Rorschach na Rodovia Mode 7 | [01-arquitetura-tecnica-e-renderizacao.md](./01-arquitetura-tecnica-e-renderizacao.md) |

---

## Comandos Oficiais (Windows PowerShell 5.1)

```powershell
# 1. Verificação headless da Demo M0 (22 checks)
& "C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe" --headless --path "game" --script res://tests/verify_m0.gd

# 2. Exportação release Windows (gera .exe autocontido com .pck embutido)
New-Item -ItemType Directory -Force -Path "build\windows" | Out-Null
& "C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe" --headless --path "game" --export-release "Windows Desktop" "c:/Users/eduar/OneDrive/git/cronicas-da-estrela-solar/build/windows/CronicasDaEstradaSolar_Demo.exe"

# 3. Smoke test do pacote exportado
& "C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe" --headless --path "game" --export-pack "Windows Desktop" "c:/Users/eduar/OneDrive/git/cronicas-da-estrela-solar/build/windows/_smoke_verify.pck"
& "C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe" --headless --main-pack "build/windows/_smoke_verify.pck" --quit-after 60
```
