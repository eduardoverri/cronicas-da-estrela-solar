# Contexto do Projeto — *Crônicas da Estrada Solar*

Este arquivo fornece o contexto permanente do projeto para qualquer conversa iniciada neste workspace (`cronicas-da-estrela-solar`).

---

## Visão Geral

- **Título:** *Crônicas da Estrada Solar*
- **Gênero e Público:** JRPG 2D / HD-2D shounen de turno, projetado para o público de **12 a 15 anos** (textos claros, ritmo ágil, sem violência gráfica).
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
- **Padrão HD-2D:** `32 PPU`, sprites `64×64 px` com pivô `Bottom-Center`, *Dual-Quad Shadow Rig*, cenários 3D em pixel art com mapas PBR (`Normal` facetado `Y+`, `ORM`, `Emission` HDR), shader *Sub-Texel Anti-Shimmering*, câmera diorama (`FOV 28°`, *Tilt-Shift Bokeh DOF*), tonemapper **AgX** e *Bloom HDR* seletivo.

---

## Diretrizes Narrativas e de Diálogo

- Mantenha fidelidade estrita aos nomes canônicos, eventos e falas definidos na Bíblia e nos Capítulos.
- Ao escrever ou revisar diálogos do quarteto, siga obrigatoriamente os perfis psicológicos (**Caráter**, **Índole**, **Personalidade**, **DISC**) e os **Tons Emocionais e de Atitude nos Diálogos (Espectro Extremo)** documentados em [historia/01-perfis-psicologicos-e-arcos-personagens.md](./historia/01-perfis-psicologicos-e-arcos-personagens.md), garantindo que cada voz seja imediatamente reconhecível.

---

## Stack Técnica (Demo / Implementação)

- **Engine:** **Godot Engine 4.8 Stable (`Forward+`)**, visando **60 FPS** em GPUs integradas (Intel Iris Xe / Steam Deck).
- **Arquitetura:** núcleo de combate CTB determinístico 100% desacoplado dos nós de apresentação 3D, dados em JSON localizáveis (`pt_BR` / `en`) e batalhas *seamless* diretamente no mapa 3D.

---

## Mapa de Documentação do Repositório

- **História e Lore:**
  - [historia/README.md](./historia/README.md) — Guia e índice navegável
  - [historia/00-biblia-do-mundo-e-personagens.md](./historia/00-biblia-do-mundo-e-personagens.md) — Bíblia narrativa canônica
  - [historia/01-perfis-psicologicos-e-arcos-personagens.md](./historia/01-perfis-psicologicos-e-arcos-personagens.md) — Psicologia, arcos e tons de diálogo
  - [historia/HISTORIA-COMPLETA.md](./historia/HISTORIA-COMPLETA.md) — Edição contínua (9 capítulos + 9 side quests)
- **Identidade Visual:**
  - [docs/identidade-visual/README.md](./docs/identidade-visual/README.md) — Guias e 5 concept arts em `docs/identidade-visual/assets/`
- **Stack Tecnológica e Demo:**
  - `docs/stack-tecnologica/` (`01-engines-e-iluminacao-hd2d.md`, `02-pipeline-arte-retro-3d-e-shaders.md`, `03-sistemas-rpg-audio-e-devops.md`)
  - [docs/prompts/prompt-demo-capitulo-1.md](./docs/prompts/prompt-demo-capitulo-1.md) — Prompt mestre da Demo do Capítulo 1
  - [docs/demo/README.md](./docs/demo/README.md) — Documentação da Demo, decisões, assets, lacunas e checklist de fidelidade
  - [PLANO.md](./PLANO.md) — Plano de execução por marcos (M1–M5)

---

## Histórico Migrado dos Chats Anteriores

O histórico completo das 4 conversas originais conduzidas no workspace anterior (`c:\Users\eduar\OneDrive\git\2d-rpg-shounen-game`) foi migrado e está disponível para consulta sob demanda em [docs/contexto-chats/README.md](./docs/contexto-chats/README.md):

1. [01-historia-completa-e-stack.md](./docs/contexto-chats/01-historia-completa-e-stack.md)
2. [02-identidade-visual-samurai-champloo.md](./docs/contexto-chats/02-identidade-visual-samurai-champloo.md)
3. [03-analise-psicologica-personagens.md](./docs/contexto-chats/03-analise-psicologica-personagens.md)
4. [04-implementacao-demo-capitulo-1.md](./docs/contexto-chats/04-implementacao-demo-capitulo-1.md)

> **Nota sobre código e build:** Os arquivos de código-fonte Godot (`game/`) e o executável Windows (`build/windows/CronicasDaEstradaSolar_Demo.exe`) da Demo do Capítulo 1 continuam no workspace anterior (`C:\Users\eduar\OneDrive\git\2d-rpg-shounen-game`), caso precisem ser consultados ou copiados para cá posteriormente.
