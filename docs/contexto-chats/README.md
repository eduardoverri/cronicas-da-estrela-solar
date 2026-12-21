# Contexto Migrado dos Chats — *Crônicas da Estrada Solar*

Este diretório preserva as transcrições e decisões dos 4 chats originais conduzidos no workspace anterior (`c:\Users\eduar\OneDrive\git\2d-rpg-shounen-game`). Como o Antigravity vincula o histórico de threads da UI ao `projectId` original de forma imutável, todo o contexto conversacional foi exportado para cá para servir de memória permanente neste novo workspace (`cronicas-da-estrela-solar`).

---

## Índice dos Chats Migrados

| # | Data (UTC) | Título Original | Arquivo | Principais Entregáveis |
| :---: | :---: | :--- | :--- | :--- |
| 1 | 2026-12-20 | História Completa de JRPG Shounen | [01-historia-completa-e-stack.md](./01-historia-completa-e-stack.md) | Bíblia do Mundo, 9 Capítulos, 9 Side Quests, `HISTORIA-COMPLETA.md`, guias de stack HD-2D (`docs/stack-tecnologica/`) e `docs/prompts/prompt-demo-capitulo-1.md`. |
| 2 | 2026-12-20 | Samurai Champloo Game Visual Identity | [02-identidade-visual-samurai-champloo.md](./02-identidade-visual-samurai-champloo.md) | Guias de direção de arte, personagens/armas samurai, tecnonatureza e 5 concept arts oficiais em `docs/identidade-visual/`. |
| 3 | 2026-12-20 | Análise Psicológica de Personagens | [03-analise-psicologica-personagens.md](./03-analise-psicologica-personagens.md) | Perfis psicológicos completos (Caráter, Índole, Personalidade, DISC), arcos por Ato e Tons Emocionais/Atitude extremos em `historia/01-perfis-psicologicos-e-arcos-personagens.md`. |
| 4 | 2026-12-20 a 2026-12-21 | Implementação Demo Capítulo 1 | [04-implementacao-demo-capitulo-1.md](./04-implementacao-demo-capitulo-1.md) | `PLANO.md`, documentação da demo (`docs/demo/`), implementação da Demo jogável em Godot 4.8 (`Forward+`), 25 testes unitários e build Windows. |

---

## Resumo Cronológico das Decisões

1. **Narrativa e Público-Alvo (Chat 1):**
   - Título: ***Crônicas da Estrada Solar*** — JRPG 2D shounen inspirado em *Chrono Trigger* (três eras: Ano 400, Ano 1000 e Ano 1400 pela regra da "Semente e a Árvore", além de Técnicas Combinadas) e *Final Fantasy XV* (irmandade na estrada, carro **Grifo Azul** e cenas **Na Fogueira**).
   - Público-alvo: **12 a 15 anos**, capítulos enxutos (~550–850 palavras cada), sem violência gráfica e com 9 side quests de lore.
   - Quarteto protagonista: **Kael Valen** (15), **Bram Rocha** (16), **Lina Faísca** (14) e **Téo Mistral** (15). Antagonistas: **Chanceler Vesper** e **Capitã Nyx**.

2. **Stack Tecnológica HD-2D (Chat 1):**
   - Engine definida: **Godot Engine 4.8 Stable (`Forward+`)**, mirando **60 FPS** em GPUs integradas (Intel Iris Xe / Steam Deck).
   - Padrão visual **HD-2D em `32 PPU`**: sprites `64×64 px` com pivô `Bottom-Center`, *Dual-Quad Shadow Rig*, cenários 3D texturizados em pixel art com mapas PBR (`Normal` facetado `Y+`, `ORM`, `Emission` HDR), shader *Sub-Texel Anti-Shimmering*, câmera diorama (`FOV 28°`, *Tilt-Shift Bokeh DOF*), tonemapper **AgX** e *Bloom HDR* seletivo.

3. **Identidade Visual (Chat 2):**
   - Estilo dos personagens inspirado no anime ***Samurai Champloo*** (traço *sumi-e*, *cel-shading*, fusão Edo-streetwear).
   - Ambientação **Tecnonatureza Solarpunk** (muita tecnologia e natureza simultâneas).
   - Armas dos protagonistas baseadas em **armas samurai**: *Espada Astral* (Uchigatana-Tachi Solar), *Escudo-Martelo Titã* (Kanabō-Tate), *Chave-Canhão Solar* (Ōzutsu-Tanegashima Mecânico) e *Adagas-Pêndulo* (Tantō-Kodachi Duplas com Kusari-Pêndulo).

4. **Psicologia e Vozes nos Diálogos (Chat 3):**
   - Definição formal de **Caráter**, **Índole**, **Personalidade** e **Perfil Comportamental (DISC)** para Kael (`D/I`), Bram (`S/I`), Lina (`I/D`) e Téo (`C/S`).
   - Inclusão de **Tons Emocionais e de Atitude nos Diálogos (Espectro Extremo)** para garantir vozes distintas e marcantes em qualquer cena.

5. **Demo Jogável do Capítulo 1 (Chat 4):**
   - Escopo estrito ao **Capítulo 1 (*Partida sob o Céu de Alvorada*)** e à **Side Quest 1 opcional (*O Primeiro Motor do Grifo Azul*)**.
   - Entregue com núcleo de combate CTB desacoplado, batalha *seamless* contra o **Blindado Imperial MK-I** com **Relâmpago da Muralha**, acampamento **Na Fogueira** com Save/Load, 25 testes unitários passando e executável Windows gerado.

---

## O que Já Está Neste Workspace vs. Workspace Anterior

- **Já presente em `cronicas-da-estrela-solar`:**
  - `historia/` (bíblia do mundo, perfis psicológicos, 9 capítulos, 9 side quests e `HISTORIA-COMPLETA.md`)
  - `docs/` (`identidade-visual/` com as 5 concept arts, `stack-tecnologica/`, `prompts/`, `demo/` e agora `contexto-chats/`)
  - `PLANO.md` e `README.md`
- **Permanece no workspace anterior (`C:\Users\eduar\OneDrive\git\2d-rpg-shounen-game`):**
  - `game/` (projeto Godot 4.8 completo da Demo do Capítulo 1)
  - `build/` (executável Windows `build/windows/CronicasDaEstradaSolar_Demo.exe`)
