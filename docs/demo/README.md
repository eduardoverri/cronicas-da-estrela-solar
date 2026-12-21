# Crônicas da Estrada Solar — Demo Jogável do Capítulo 1 (HD-2D)

> **Título do Projeto:** *Crônicas da Estrada Solar — Demo Capítulo 1: Partida sob o Céu de Alvorada*  
> **Engine & Renderizador:** **Godot Engine 4.8 Stable (`Forward+`)** | **Escala Artística:** **`32 PPU`** (`1 texel = 3,125 cm`)  
> **Escopo Canônico:** **Capítulo 1** completo (*Presente Solar — Ano 1000*) + **Side Quest 1 Opcional** (*O Primeiro Motor do Grifo Azul*)

---

## 1. Visão Geral da Demo

Esta demo vertical (*Vertical Slice* ~15–25 minutos) implementa integralmente o primeiro capítulo de **Crônicas da Estrada Solar** em estética **HD-2D moderna** (cenários 3D texturizados em pixel art com mapas PBR/ORM, sprites `64×64` / `96×96` com *Dual-Quad Shadow Rig*, câmera teleobjetiva de diorama `FOV 28°` com *Tilt-Shift Bokeh DOF*, tonemapping **AgX** e interface vetorial MSDF cristalina em resolução nativa):

1. **Menu Inicial sobre Diorama 3D Vivo:** Costa de **Porto Alvorada** iluminada ao amanhecer, com *Novo Jogo*, *Continuar* (restaurando o save da fogueira), *Galeria Conceitual*, *Opções* e *Sair*.
2. **Cena 1 — Quatro Amigos e um Motor Teimoso:** Festival da Partida nos portões de **Porto Alvorada** com confetes dourados, despedida do **Rei Régulo** e entrega do **Relógio de Bolso Solar** a **Kael**; exploração livre em 8 direções com o quarteto (**Kael, Bram, Lina e Téo**), condução do conversível **Grifo Azul (Fase 1 — Modo Estrada)** ao som do rádio de cristal na **Rodovia Costeira do Sol**, pane do motor na subida e **minigame cooperativo de empurrar o carro** até a **Oficina do Mestre Dario**.
3. **Side Quest 1 Opcional — O Primeiro Motor do Grifo Azul:** Descoberta do baú de ferro trancado no fundo da oficina de **Mestre Dario**, travessia rítmica das marés nos recifes da **Praia dos Rochedos**, combate *seamless* contra **3 Caranguejos-Blindados** para recuperar a **Chave-Vela de Cristal**, revelação da fotografia amarelada do jovem **Rei Régulo** e **Mestre Dario** montando o chassi do Grifo Azul e entrega das recompensas funcionais (**Rádio de Cristal Clássico** + **Luvas da Oficina Real** para Lina).
4. **Cena 2 — O Dia em que o Céu Rachou:** Ataque aéreo do **Império de Cinza** sobre Porto Alvorada ao horizonte, feixe partindo a luz do **Coração Solar**, faíscas/cicatrizes temporais no céu, queda da ponte de retorno e transmissão de emergência do **Rei Régulo** pelo rádio de cristal.
5. **Cena 3 — Fúria no Viaduto Costeiro (Chefe):** Confronto de turno *seamless* direto na pista 3D do **Viaduto Costeiro** (sem tela de carregamento e com fuga bloqueada) contra o **Blindado Imperial MK-I** comandado pelo alto-falante pela **Capitã Nyx**, culminando na Técnica Combinada cinematográfica **Relâmpago da Muralha *(Kael + Bram)***.
6. **Na Fogueira (Mirante da Costa), Gancho & Fim da Demo:** Acampamento noturno no **Marco da Estrada** com iluminação dinâmica quente (`#FF7B29`), preparo do *Ensopado Dourado da Estrada* por **Téo** (buff persistente), cena canônica *Juramento sob as Estrelas*, captura e álbum de fotos polaroide da **Câmera Instantânea** de **Lina**, **Save/Load** em JSON versionado, amanhecer com o radar apontando para o **Cânion Vento Rubro** e tela **"Fim da Demo — Obrigado por jogar!"** com formulário interativo de feedback.

---

## 2. Como Abrir e Executar no Godot 4.8

### Pré-requisitos
- **Godot Engine 4.8 Stable** (edição padrão GDScript, renderizador `Forward+` com suporte a Vulkan 1.2+ ou Direct3D 12).
- No ambiente de desenvolvimento Windows padrão deste repositório, o binário de console localiza-se em:
  `C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe`

### Abrindo no Editor Visual
1. Abra o **Godot 4.8**.
2. Clique em **Importar (Import)** e selecione o arquivo `game/project.godot`.
3. Pressione **`F5`** (ou clique em *Run Project*) para iniciar diretamente `res://scenes/main.tscn`.

### Rodando Direto via Linha de Comando (PowerShell)

```powershell
# 1. (Opcional) Regerar todos os assets determinísticos 32 PPU (PNGs + WAVs)
& "C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe" --headless --path "game" -s "res://tools/generate_assets.gd"

# 2. Executar a suíte automatizada de testes unitários (headless)
& "C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe" --headless --path "game" -s "res://tests/run_tests.gd"

# 3. Iniciar a Demo Jogável em janela 1280x720 (60 FPS)
& "C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe" --path "game"
```

---

## 3. Tabela Completa de Controles

Toda a interface e jogabilidade respondem tanto a **Teclado** quanto a **Mouse**:

| Contexto | Teclado | Mouse | Ação no Jogo |
| :--- | :--- | :--- | :--- |
| **Exploração 3D / Veículo** | `W`, `A`, `S`, `D` ou `Setas (↑ ↓ ← →)` | — | Movimentação livre em 8 direções (a pé com seguidores em fila ou pilotando o **Grifo Azul**) |
| **Interação Contextual** | `E`, `Enter` ou `Espaço` | — | Falar com NPCs, examinar placas/baús, embarcar/desembarcar do **Grifo Azul** |
| **Rádio do Grifo Azul** | `R` | — | Alternar sintonia do rádio (*Estrada Solar* → *Rádio de Cristal Clássico* [se SQ1 concluída] → *Desligado*) |
| **Câmera *Top Gear* (Grifo Azul)** | `C` | — | Alternar câmera no veículo entre *Diorama 2.5D* (`MODE_DIORAMA`) e câmera traseira baixa ***Top Gear*** (`MODE_TOP_GEAR_CHASE`) |
| **Diálogos** | `E`, `Enter` ou `Espaço` | `Clique Esquerdo` | Revelar linha instantaneamente (durante digitação) ou avançar para a próxima fala |
| **Minigame (Empurrar Carro)** | `Espaço` ou `E` | — | Empurrar o **Grifo Azul** no ritmo para manter a barra de embalo na subida |
| **Combate de Turno (CTB)** | `W / S` ou `↑ / ↓` + `E / Enter` | `Hover` + `Clique Esquerdo` | Navegar comandos/habilidades/sincronia/itens (com preview fantasma na barra CTB) e confirmar alvo |
| **Barra Rápida (Combate)** | `F1–F8` ou `1–8` | `Clique nos slots F1–F8` | Acionar rapidamente Atacar (`F1`/`1`), Habilidades (`F2–F6`/`2–6`), Sincronia (`F7`/`7`) e Defender (`F8`/`8`) |
| **Voltar Submenu (Combate)** | `Esc` ou `Backspace` | `Clique em Voltar` | Retornar da seleção de alvo ou submenu para a lista principal de comandos |
| **Velocidade de Combate** | `T` | `Clique em [T] Turbo` | Alternar velocidade da fila de apresentação visual entre **`1x` (Normal)** e **`2x` (Turbo)** |
| **Menu de Pausa & Opções** | `Esc` | `Clique nos controles` | Abrir/fechar Diário de Pausa (*Quarteto & Equipamentos*, *Caderno de Receitas*, *Opções*) |

---

## 4. Estrutura Modular de Sistemas Implementados (`game/`)

| Pasta / Módulo | Responsabilidade Técnica |
| :--- | :--- |
| `game/core/` | Autoloads globais desacoplados: `DataDB` (carregador JSON e localização `pt_BR` / `en`), `GameState` (`WorldBlackboard` tipado, inventário, veículo, configurações e Save/Load JSON versionado) e `AudioManager` (barramentos `Master`/`BGM`/`SFX`, *crossfade* sem corte seco, *stinger* de batalha, *ducking* e síntese fallback). |
| `game/core/hd2d/` | Pipeline visual HD-2D: `HD2DCharacterRig` (*Dual-Quad Shadow Rig* + *Contact Blob*), `DioramaCamera3D` (`FOV 28°`, *Tilt-Shift Bokeh DOF*, cortes `±30°`), `HD2DLightingDirector` (AgX, Volumetric Fog, SDFGI escalável, *Battle Dimmer* e 5 presets atmosféricos) e `HD2DMeshBuilder` (geometria modular `32 PPU`). |
| `game/shaders/` | `hd2d_terrain_pbr.gdshader` (amostragem analítica anti-shimmering `dFdx`/`dFdy` + `textureGrad`, Normal `Y+`, ORM, Emission HDR e dither Bayer 4×4), `hd2d_sprite.gdshader` (`ALPHA_SCISSOR_THRESHOLD = 0.5`, Wrap Diffuse + Rim Light + `hit_flash`) e `hd2d_water.gdshader` (espuma costeira quantizada `step(0.55, foam_mask)`). |
| `game/data/` | Dados declarativos JSON: `characters.json`, `combo_techs.json`, `enemies.json`, `items_and_recipes.json`, `dialogues_pt_BR.json`, `dialogues_en.json` e `ui_strings.json`. |
| `game/entities/` | `PlayerPartyController` (líder Kael + fila orgânica de seguidores Bram, Lina e Téo), `GrifoAzulVehicle` (Fase 1 — Modo Estrada) e `Interactable3D`. |
| `game/systems/exploration/` | `PushCarMinigame` (minigame cooperativo na Rodovia Costeira) e `TideHazardController` (ritmo de maré baixa/alta nos recifes da Praia dos Rochedos sem *game over* punitivo). |
| `game/systems/combat/` | Núcleo determinístico 100% desacoplado de `Node3D` (`DamageCalculator`, `TurnScheduler` CTB, `ComboEvaluator`, `BattleCore`) + `BattlePresentationController` (*seamless on-map* com *Battle Anchors* e coreografia do *Relâmpago da Muralha*). |
| `game/ui/` | UI programática MSDF nítida acima do pós-processamento 3D: `UIThemeBuilder`, `TitleMenuUI` (com Galeria Conceitual), `DialogueBoxUI`, `ExplorationHudUI` (HUD Duplo *Ragnarok* com Minimapa Regional + *Top Gear* com velocímetro *Relógio de Bolso Solar*, *Rádio Cristal* e radar *Eco Solar*), `PushMinigameUI`, `CombatHudUI` (medidor vetorial *Relógio de Bolso Solar*, barra rápida `F1–F8`/`1–8` e números flutuantes em *Object Pool* de 24 Labels), `CampfireUI` (com álbum Polaroide), `PauseOptionsUI` e `DemoEndUI`. |
| `game/scenes/` | `main.tscn`, `main_director.gd` (orquestrador completo do Capítulo 1 + Side Quest 1 sem telas de carregamento bruscas) e `chapter1_world_builder.gd`. |
| `game/tests/` & `game/tools/` | `run_tests.gd` (suíte de testes unitários headless) e `generate_assets.gd` (gerador determinístico `32 PPU` sob licença MIT). |

---

## 5. Arquivos Persistentes do Usuário (`user://`)

No Windows, o diretório `user://` mapeia para `%APPDATA%\Godot\app_userdata\Crônicas da Estrada Solar — Demo Capítulo 1\`:
- `user://save_slot_1.json` — Save versionado (`saveSchemaVersion: 1`) gravado no Marco da Estrada do Mirante da Costa.
- `user://settings.json` — Preferências de volume, escala de texto (`100% / 125% / 150%`), idioma (`pt_BR` / `en`), qualidade gráfica (`balanced` / `high`) e modo Turbo.
- `user://demo_feedback.json` — Registros locais do formulário de avaliação ao final da demo (também copiados automaticamente para a área de transferência).

---

## 6. Como Exportar o Executável para Windows

O projeto já inclui o preset configurado em `game/export_presets.cfg` (`Windows Desktop`, `x86_64`, `embed_pck = true`, incluindo `*.json` e excluindo `tests/*` e `tools/*`).

1. Certifique-se de que os **Export Templates** oficiais do **Godot 4.8.stable** estejam instalados em `%APPDATA%\Godot\export_templates\4.8.stable\`.
2. Crie a pasta de destino caso não exista e execute a exportação *headless*:

```powershell
New-Item -ItemType Directory -Force -Path "build\windows" | Out-Null
& "C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe" --headless --path "game" --export-release "Windows Desktop" "../build/windows/CronicasDaEstradaSolar_Demo.exe"
```

O executável autossuficiente será gerado em `build/windows/CronicasDaEstradaSolar_Demo.exe`.
