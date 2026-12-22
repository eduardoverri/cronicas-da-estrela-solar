# Contexto do Projeto — *Crônicas da Estrada Solar*

Este arquivo fornece o contexto permanente do projeto para qualquer conversa iniciada neste workspace (`cronicas-da-estrela-solar`).

---

## Visão Geral

- **Título:** *Crônicas da Estrada Solar*
- **Gênero e Público:** JRPG 2D Full HD Ilustrado shounen de turno, projetado para o público de **12 a 15 anos** (textos claros, ritmo ágil, sem violência gráfica).
- **Influências Principais:**
  - ***Final Fantasy XV*:** viagem de estrada no conversível **Grifo Azul**, irmandade do quarteto e cenas de acampamento **Na Fogueira** (receitas de Téo + fotos instantâneas de Lina).
  - ***Chrono Trigger*:** três eras (**Ano 400**, **Ano 1000** e **Ano 1400**) regidas pela regra simples da *"Semente e a Árvore"*, além de **Técnicas Combinadas** em combate.
- **Quarteto Protagonista:** **Kael Valen** (15), **Bram Rocha** (16), **Lina Faísca** (14) e **Téo Mistral** (15).
- **Antagonistas:** **Chanceler Vesper** (Império de Cinza) e **Capitã Nyx**.

---

## Identidade Visual e Direção de Arte

- **Estilo de Personagens:** inspirado no anime ***Samurai Champloo*** (traço *sumi-e*, *cel-shading*, fusão Edo-streetwear).
- **Ambientação:** **Tecnonatureza Solarpunk** (alta tecnologia e natureza integradas simultaneamente).
- **Armas Samurai do Quarteto:**
  - **Kael:** *Espada Astral* (*Uchigatana-Tachi Solar*)
  - **Bram:** *Escudo-Martelo Titã* (*Kanabō-Tate*)
  - **Lina:** *Chave-Canhão Solar* (*Ōzutsu-Tanegashima Mecânico*)
  - **Téo:** *Adagas-Pêndulo* (*Tantō-Kodachi Duplas com Kusari-Pêndulo*)
- **Padrão 2D Full HD Ilustrado:** resolução base `1920×1080` (`canvas_items` + `expand`), cenários 2D pintados em 4 camadas de profundidade (`Parallax2D`, chão ilustrado com `CollisionPolygon2D`, props e personagens em `Y-Sort`, `foreground` + `GPUParticles2D`), sprites 2D Full HD (`~180–256 px` de altura em 1080p) com traço *sumi-e*/*cel-shading* e pivô `Bottom-Center`, sombra elíptica suave no solo, iluminação 2D atmosférica (`CanvasModulate` + `PointLight2D` + *Glow* sutil), e segmentos da Estrada Real em 2D pseudo-3D estilo *Top Gear* (SNES).

---

## Diretrizes Narrativas e de Diálogo

- Mantenha fidelidade estrita aos nomes canônicos, eventos e falas definidos na Bíblia e nos Capítulos.
- Ao escrever ou revisar diálogos do quarteto, siga obrigatoriamente os perfis psicológicos (**Caráter**, **Índole**, **Personalidade**, **DISC**) e os **Tons Emocionais e de Atitude nos Diálogos (Espectro Extremo)** documentados em [historia/01-perfis-psicologicos-e-arcos-personagens.md](./historia/01-perfis-psicologicos-e-arcos-personagens.md), garantindo que cada voz seja imediatamente reconhecível.

---

## Stack Técnica (Demo / Implementação)

- **Engine:** **Godot Engine 4.x Stable (2D nativo)**, visando **60 FPS** em GPUs integradas (Intel Iris Xe / Steam Deck).
- **Arquitetura:** núcleo de combate CTB determinístico 100% desacoplado dos nós de apresentação **2D**, dados em JSON localizáveis (`pt_BR` / `en`) e batalhas *seamless* diretamente no mapa **2D**.

---

## Mapa de Documentação do Repositório

- **História e Lore:**
  - [historia/README.md](./historia/README.md) — Guia e índice navegável
  - [historia/00-biblia-do-mundo-e-personagens.md](./historia/00-biblia-do-mundo-e-personagens.md) — Bíblia narrativa canônica
  - [historia/01-perfis-psicologicos-e-arcos-personagens.md](./historia/01-perfis-psicologicos-e-arcos-personagens.md) — Psicologia, arcos e tons de diálogo
  - [historia/HISTORIA-COMPLETA.md](./historia/HISTORIA-COMPLETA.md) — Edição contínua (9 capítulos + 9 side quests)
- **Identidade Visual:**
  - [docs/identidade-visual/README.md](./docs/identidade-visual/README.md) — Guias e 10 concept arts e mockups em `docs/identidade-visual/assets/`
- **Protótipo 2D Full HD & Demo:**
  - [docs/prototipo-2d-fullhd/porto-alvorada-arquitetura.md](./docs/prototipo-2d-fullhd/porto-alvorada-arquitetura.md) — Arquitetura e lista de assets do Protótipo Visual 2D Full HD (Porto Alvorada)
  - [docs/prompts/prompt-demo-capitulo-1.md](./docs/prompts/prompt-demo-capitulo-1.md) — Prompt mestre da Demo do Capítulo 1
  - [PLANO.md](./PLANO.md) — Plano de execução por marcos (M0–M5)
  - *(Nota: as especificações anteriores de HD-2D 3D em `docs/stack-tecnologica/` e `docs/demo/` são legado do workspace anterior e não fazem parte da direção 2D Full HD atual.)*

---

## Histórico Migrado dos Chats Anteriores

O histórico completo das 4 conversas originais conduzidas no workspace anterior (`c:\Users\eduar\OneDrive\git\2d-rpg-shounen-game`) foi migrado e está disponível para consulta sob demanda em [docs/contexto-chats/README.md](./docs/contexto-chats/README.md):

1. [01-historia-completa-e-stack.md](./docs/contexto-chats/01-historia-completa-e-stack.md)
2. [02-identidade-visual-samurai-champloo.md](./docs/contexto-chats/02-identidade-visual-samurai-champloo.md)
3. [03-analise-psicologica-personagens.md](./docs/contexto-chats/03-analise-psicologica-personagens.md)
4. [04-implementacao-demo-capitulo-1.md](./docs/contexto-chats/04-implementacao-demo-capitulo-1.md)

> **Nota sobre código e build:** Os arquivos de código-fonte Godot (`game/`) e o executável Windows (`build/windows/CronicasDaEstradaSolar_Demo.exe`) da Demo do Capítulo 1 continuam no workspace anterior (`C:\Users\eduar\OneDrive\git\2d-rpg-shounen-game`), caso precisem ser consultados ou copiados para cá posteriormente.

---

## Game Development Skills

For any game-development task, load the `router` skill first and follow the skill it points to.
