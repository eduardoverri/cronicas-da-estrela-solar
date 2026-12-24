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
- **Padrão Oficial *Ragnarok Online* 2D/2.5D (Aprovado no Marco 0):** viewport base `960×540` (`viewport` + `keep`, filtro `Nearest`, *pixel snap* 2D) escalando `2×` inteiro para `1920×1080`, cenários 2D pintados com arte real e `CollisionPolygon2D`, personagens em tiras `512×128` (`4 frames`, célula `128×128`, pivô `Bottom-Center`) em `Y-Sort`, sombra dupla (elipse + silhueta 2.5D / radial 360° na fogueira), 8 shaders reativos (`ro_night_atmosphere`, `painted_ocean_alive`, `foliage_wind_sway`, etc.), balão flutuante estilo RO e segmentos da Estrada Real em 2D pseudo-3D estilo *Top Gear* (`mode7_road` + `seamless_horizon`). Detalhes completos em [docs/stack-ragnarok-2d/README.md](./docs/stack-ragnarok-2d/README.md).

---

## Diretrizes Narrativas e de Diálogo

- Mantenha fidelidade estrita aos nomes canônicos, eventos e falas definidos na Bíblia e nos Capítulos.
- Ao escrever ou revisar diálogos do quarteto, siga obrigatoriamente os perfis psicológicos (**Caráter**, **Índole**, **Personalidade**, **DISC**) e os **Tons Emocionais e de Atitude nos Diálogos (Espectro Extremo)** documentados em [historia/01-perfis-psicologicos-e-arcos-personagens.md](./historia/01-perfis-psicologicos-e-arcos-personagens.md), garantindo que cada voz seja imediatamente reconhecível.

---

## Stack Técnica (Demo / Implementação)

- **Engine:** **Godot Engine 4.8 Stable (`GL Compatibility`, 2D/2.5D nativo)**, visando **60 FPS** em GPUs integradas (Intel Iris Xe / Steam Deck).
- **Arquitetura:** núcleo de combate CTB determinístico desacoplado dos nós de apresentação **2.5D**, dados em JSON localizáveis (`pt_BR` / `en`), batalhas *seamless* no mapa e renderização validada em [docs/stack-ragnarok-2d/01-arquitetura-tecnica-e-renderizacao.md](./docs/stack-ragnarok-2d/01-arquitetura-tecnica-e-renderizacao.md).

---

## Mapa de Documentação do Repositório

- **História e Lore:**
  - [historia/README.md](./historia/README.md) — Guia e índice navegável
  - [historia/00-biblia-do-mundo-e-personagens.md](./historia/00-biblia-do-mundo-e-personagens.md) — Bíblia narrativa canônica
  - [historia/01-perfis-psicologicos-e-arcos-personagens.md](./historia/01-perfis-psicologicos-e-arcos-personagens.md) — Psicologia, arcos e tons de diálogo
  - [historia/HISTORIA-COMPLETA.md](./historia/HISTORIA-COMPLETA.md) — Edição contínua (9 capítulos + 9 side quests)
- **Identidade Visual:**
  - [docs/identidade-visual/README.md](./docs/identidade-visual/README.md) — Guias e 10 concept arts e mockups em `docs/identidade-visual/assets/`
- **Stack Técnica Oficial (*Ragnarok Online* 2D/2.5D):**
  - [docs/stack-ragnarok-2d/README.md](./docs/stack-ragnarok-2d/README.md) — Visão geral, decisões arquiteturais (`D-001`–`D-006`) e comandos oficiais
  - [docs/stack-ragnarok-2d/01-arquitetura-tecnica-e-renderizacao.md](./docs/stack-ragnarok-2d/01-arquitetura-tecnica-e-renderizacao.md) — Camadas 2.5D, 8 shaders e parâmetros validados
  - [docs/stack-ragnarok-2d/02-guia-de-cenas-da-demo.md](./docs/stack-ragnarok-2d/02-guia-de-cenas-da-demo.md) — Mapeamento das 9 cenas da Demo
  - [docs/stack-ragnarok-2d/03-pipeline-de-assets-e-integracao-visual.md](./docs/stack-ragnarok-2d/03-pipeline-de-assets-e-integracao-visual.md) — Pipeline de assets reais e integração estático × movimento
  - [docs/sprites-ragnarok/GUIA-SPRITES-RAGNAROK.md](./docs/sprites-ragnarok/GUIA-SPRITES-RAGNAROK.md) — Especificação de sprites `128×128` estilo *Ragnarok Online*
- **Plano & Prompts da Demo:**
  - [docs/prompts/prompt-demo-capitulo-1.md](./docs/prompts/prompt-demo-capitulo-1.md) — Prompt mestre da Demo do Capítulo 1
  - [PLANO.md](./PLANO.md) — Plano de execução por marcos (`M0` concluído e aprovado; `M1`–`M5`)
  - *(Nota: as especificações anteriores em `docs/stack-tecnologica/`, `docs/demo/` e `docs/prototipo-2d-fullhd/` são legado anterior à aprovação da stack Ragnarok 2D/2.5D.)*

---

## Histórico Migrado dos Chats Anteriores

O histórico completo das 4 conversas originais conduzidas no workspace anterior (`c:\Users\eduar\OneDrive\git\2d-rpg-shounen-game`) foi migrado e está disponível para consulta sob demanda em [docs/contexto-chats/README.md](./docs/contexto-chats/README.md):

1. [01-historia-completa-e-stack.md](./docs/contexto-chats/01-historia-completa-e-stack.md)
2. [02-identidade-visual-samurai-champloo.md](./docs/contexto-chats/02-identidade-visual-samurai-champloo.md)
3. [03-analise-psicologica-personagens.md](./docs/contexto-chats/03-analise-psicologica-personagens.md)
4. [04-implementacao-demo-capitulo-1.md](./docs/contexto-chats/04-implementacao-demo-capitulo-1.md)

> **Código e Build Atuais (Marco 0):** O projeto Godot 4.8 da Demo M0 está ativo neste workspace em [game/project.godot](./game/project.godot), com executável Windows validado em [build/windows/CronicasDaEstradaSolar_Demo.exe](./build/windows/CronicasDaEstradaSolar_Demo.exe).

---

## Game Development Skills

For any game-development task, load the `router` skill first and follow the skill it points to.
