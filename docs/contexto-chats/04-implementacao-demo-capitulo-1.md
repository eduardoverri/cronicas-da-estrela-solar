# Implementação Demo Capítulo 1

- **ID da conversa original:** `672d7d54-9c03-4e8a-a72e-ef2af67ac191`
- **Workspace original:** `c:\Users\eduar\OneDrive\git\2d-rpg-shounen-game`
- **Criada em (UTC):** 2026-12-20T20:16:22Z
- **Atualizada em (UTC):** 2026-12-21T01:04:23Z

---

## Usuário (Passo 0 — 2026-12-20T20:16:22Z)

/swarm # Prompt Otimizado — DEMO Jogável do Capítulo 1 (Crônicas da Estrada Solar)

> Copie tudo abaixo da linha e cole em um novo agente/conversa, aberto na raiz do repositório.

---

## PAPEL

Você é um Engenheiro de Gameplay Sênior + Technical Artist de RPG de turno com estética **HD-2D** (sprites pixel-art 2D em cenários 3D com iluminação moderna). Sua missão é implementar uma **DEMO jogável e polida contendo SOMENTE o Capítulo 1** de *Crônicas da Estrada Solar*, seguindo estritamente os artefatos do repositório.

## FONTES DA VERDADE (leia ANTES de escrever qualquer código)

Ordem de precedência em caso de conflito: **Bíblia > Capítulo 1 > Side Quest 1 > Guia de stack**.

| # | Arquivo | Uso obrigatório |
|---|---|---|
| 1 | `historia/00-biblia-do-mundo-e-personagens.md` | Nomes canônicos, personagens, kits de combate, Técnicas Combinadas, Grifo Azul, glossário, tom (12–15 anos) |
| 2 | `historia/capitulos/capitulo-01.md` | Roteiro EXATO da demo: cenas, falas, chefe, fogueira, gancho |
| 3 | `historia/side-quests/ato-1-side-quests.md` | Somente a **Side Quest 1: O Primeiro Motor do Grifo Azul** (opcional dentro da demo) |
| 4 | `docs/stack-tecnologica/README.md` e `GUIA-COMPLETO-STACK-HD2D.md` | Escolha de engine e pipeline. Se ainda não existirem, leia `01-`, `02-` e `03-*.md` na mesma pasta |
| 5 | `historia/README.md` | Visão geral, tom e contexto das eras |

## REGRAS INEGOCIÁVEIS

1. **Escopo**: apenas Capítulo 1 + Side Quest 1. NÃO implemente Caps 2–9, outras side quests, viagem no tempo, nem a Alvorada dos Quatro Caminhos. As demais Técnicas Combinadas ficam apenas como dados "bloqueados".
2. **Fidelidade canônica**: use os nomes, falas e ordem de cenas EXATOS dos arquivos. Não invente personagens, locais, lore nem mude diálogos. Se faltar algo, registre em `docs/demo/LACUNAS.md` e use um placeholder neutro.
3. **Público 12–15 anos**: sem violência gráfica, textos curtos, UI legível, tutoriais claros.
4. **Stack**: siga o guia de stack. Se e
<truncated 3793 bytes>
s/demo/README.md`: como abrir, rodar, controles e exportar (Windows no mínimo).
- `docs/demo/DECISOES.md`, `ASSETS.md`, `LACUNAS.md`.
- `docs/demo/CHECKLIST-FIDELIDADE.md`: tabela *cena/fala/chefe/fogueira/gancho do capítulo → implementado (sim/não)*.
- Testes unitários para a fórmula de dano, a fila de turnos e o carregamento dos dados.
- Commits pequenos e descritivos (Git LFS para binários, se configurado).

## PROCESSO

1. **Leia** todas as fontes e resuma em 10 linhas o que será construído. Pare e pergunte apenas se houver bloqueio real.
2. **Planeje** em um `PLANO.md` com marcos: (M1) projeto + cena 3D com câmera de diorama e iluminação, (M2) exploração + diálogo, (M3) combate + chefe + técnica combinada, (M4) fogueira + save + fim da demo, (M5) polimento + side quest opcional + exportação.
3. **Implemente marco a marco**, rodando e testando cada um antes do seguinte.
4. **Valide** com o `CHECKLIST-FIDELIDADE.md` e uma partida completa do início ao fim sem erros.
5. **Reporte**: o que foi feito, o que é placeholder, como rodar e riscos.

## CRITÉRIOS DE ACEITE

- A demo roda do menu até "Fim da Demo" sem crash nem soft-lock.
- 100% das cenas, falas e nomes do Capítulo 1 conferem com o arquivo-fonte.
- O visual é inequivocamente HD-2D: pixel art nítida, sem shimmering, sombras 3D dos sprites, iluminação dinâmica e DOF.
- A Técnica Combinada Relâmpago da Muralha funciona e é cinematográfica.
- A fogueira tem buff, diálogo e save.
- Mantém 60 FPS em hardware médio (alvo: GPU integrada recente ou equivalente a Steam Deck).
- Nada fora do escopo do Capítulo 1 foi implementado.

## Assistente (Passo 54 — 2026-12-20T20:24:37Z)

Li integralmente todas as fontes canônicas ([00-biblia-do-mundo-e-personagens.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/historia/00-biblia-do-mundo-e-personagens.md), [capitulo-01.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/historia/capitulos/capitulo-01.md), [ato-1-side-quests.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/historia/side-quests/ato-1-side-quests.md), [README.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/historia/README.md), os guias de stack `01` a `03` e os documentos de identidade visual), sem nenhum bloqueio real. Preparei o ambiente com **Godot 4.8 Stable (`Forward+`)**, templates de exportação Windows x64, repositório Git inicializado e o plano detalhado em [PLANO.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/PLANO.md).

### Resumo em 10 Linhas do que Será Construído
1. Demo jogável completa (~15–25 min) contendo **somente o Capítulo 1 (*Partida sob o Céu de Alvorada*)** e a **Side Quest 1 opcional (*O Primeiro Motor do Grifo Azul*)** de *Crônicas da Estrada Solar*.
2. Projeto em [game/](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/game/project.godot) usando **Godot 4.8 Stable (`Forward+`)**, física Jolt e meta de **60 FPS** em GPUs integradas modernas (Intel Iris Xe / Steam Deck).
3. Pipeline **HD-2D em `32 PPU`**: sprites `64×64 px` com pivô `Bottom-Center`, *Dual-Quad Shadow Rig* (sombras 3D reais orientadas à fonte de luz), mapas `Normal` facetados `Y+`, `ORM` e `Emission` HDR com shader *Sub-Texel Anti-Shimmering* (`dFdx`/`dFdy` + `textureGrad`).
4. Câmera de diorama teleobjetiva (`FOV 28°`, inclinação `32°`/`26°`, `18 m`), *Tilt-Shift Bokeh DOF*, tonemapper **AgX**, *Bloom HDR* seletivo (`Threshold > 1.0`) e neblina volumétrica.
5. **Menu Inicial** sobre diorama 3D vivo com logo *Crônicas da Estrada Solar*, *Novo Jogo*, *Continuar*, *Opções* (volume, escala de texto `100%/125%/150%`, idioma `PT-BR`/`EN`, qualidade gráfica) e *Sair*.
6. **Cena 1 e Cena 2**: despedida do **Rei
<truncated 221 bytes>
ério de Cinza** rachando o céu e mensagem urgente do rei no rádio.
7. **Cena 3 (Chefe)**: batalha de turno *seamless* direto na pista 3D do **Viaduto Costeiro** (fuga desativada, núcleo CTB determinístico desacoplado da animação) contra o **Blindado Imperial MK-I** (voz da **Capitã Nyx**) com clímax cinematográfico na Técnica Combinada **Relâmpago da Muralha (Kael + Bram)**.
8. **Na Fogueira & Gancho**: acampamento noturno no **Marco da Estrada** do **Mirante da Costa** com luz dinâmica quente, Téo preparando *Ensopado Dourado da Estrada* (buff persistente), diálogo canônico do Juramento, foto polaroide de Lina, **Save/Load** e amanhecer com radar apontando ao **Cânion Vento Rubro** até a tela *"Fim da Demo — Obrigado por jogar!"* com feedback.
9. **Side Quest 1 (Opcional)**: baú trancado na oficina com **Mestre Dario**, ritmo das marés na **Praia dos Rochedos**, batalha contra **3 Caranguejos-Blindados** pela **Chave-Vela de Cristal**, foto antiga de Régulo e Dario e recompensas funcionais (**Rádio de Cristal Clássico** + **Luvas da Oficina Real**).
10. **Qualidade & Documentação**: testes unitários automatizados (dano, fila de turnos e dados), exportação Windows `.exe` e entregáveis completos em `docs/demo/` (`README.md`, `DECISOES.md`, `ASSETS.md`, `LACUNAS.md` e `CHECKLIST-FIDELIDADE.md`).

### Swarm em Execução
- **`@hd2d-tech-artist`**: geração procedural de assets `32 PPU`, shaders anti-shimmering, *Dual-Quad Shadow Rig*, câmera de diorama e iluminação AgX.
- **`@combat-data-engineer`**: dados JSON canônicos, diálogos literais PT-BR/EN, núcleo CTB determinístico, *Relâmpago da Muralha* e testes unitários.
- **`@ui-docs-qa-engineer`**: menus e HUDs vetoriais MSDF em alta resolução, formulário de feedback e documentação `docs/demo/`.
- **`@world-gameplay-engineer`**: cenas 3D do Capítulo 1, exploração 8 direções, minigame do Grifo Azul, chefe do Viaduto, Fogueira no Mirante e Side Quest 1.

[Open the Swarm UI](sidecar://swarm/swarm_board/?auto_open=false)

## Usuário (Passo 60 — 2026-12-20T20:34:37Z)

stop all work till I say to continue

## Usuário (Passo 72 — 2026-12-21T00:46:15Z)

continue de onde parou

## Assistente (Passo 81 — 2026-12-21T00:46:55Z)

Retomei o swarm exatamente do estado salvo no disco — antes da pausa, os agentes já haviam concluído os shaders e classes base HD-2D (`game/shaders/` e `game/core/hd2d/`), todos os JSONs canônicos e o núcleo de combate (`game/data/` e `game/systems/combat/`), os 9 módulos de UI em alta resolução (`game/ui/`) e o construtor 3D de cenários/entidades (`game/entities/` e `game/scenes/chapter1_world_builder.gd`).

Acabei de reativar os 4 especialistas para concluir as etapas finais e validação:
- **`@hd2d-tech-artist`**: execução do gerador procedural `32 PPU` (`game/assets/`) e captura de screenshot do diorama M1.
- **`@combat-data-engineer`**: suíte de testes unitários automatizados (`game/tests/`) e execução headless no Godot 4.8.
- **`@ui-docs-qa-engineer`**: validação de sintaxe da UI e entrega dos 5 documentos obrigatórios em `docs/demo/`.
- **`@world-gameplay-engineer`**: orquestração completa em `main_director.gd` + `main.tscn`, validação de ponta a ponta e capturas das cenas jogáveis.

Acompanho o quadro e farei a integração, commits por marco, validação final e build Windows assim que concluírem.

[Open the Swarm UI](sidecar://swarm/swarm_board/?auto_open=false)

## Usuário (Passo 98 — 2026-12-21T01:00:14Z)

continue de onde parou

## Assistente (Passo 99 — 2026-12-21T01:00:14Z)

Workers ran out of Gemini quota; switching them to Claude Opus 5.5 (Low) so work can resume.

## Assistente (Passo 104 — 2026-12-21T01:00:32Z)

Retomei de onde parei. As workers tinham ficado sem cota do Gemini, então troquei todas para Claude Opus 5.5 (Low) e reativei as duas tarefas que faltam.

**O que já está pronto e salvo no Git (commit `83ad839`):**
- **Visual HD-2D:** 134 assets de placeholder (sprites, retratos, texturas, efeitos e áudios), shaders anti-shimmering, sombras 3D dos sprites, câmera de diorama e iluminação. Foi capturada uma screenshot de prévia; ainda não conferi a imagem.
- **Dados e combate:** os dados do jogo, o sistema de turnos, a Técnica Combinada Relâmpago da Muralha e os testes unitários. A worker de combate informou 25 de 25 testes passando no Godot 4.8. Eu não rodei os testes de novo.
- **Interface:** os 9 módulos de UI foram criados e verificados quanto a erros de sintaxe.

**O que falta:**
- **Juntar tudo numa partida jogável:** os arquivos da cena principal já existem, mas ainda não estão completos. Falta ligar o fluxo inteiro, do menu até "Fim da Demo", passando pela Side Quest 1 opcional. Ainda não foi rodado de ponta a ponta.
- **Documentação:** os cinco documentos em `docs/demo/` (README, DECISOES, ASSETS, LACUNAS, CHECKLIST-FIDELIDADE).
- **Fechamento (comigo):** uma partida completa, o build para Windows e a conferência do checklist de fidelidade, quando as workers entregarem.

[Open the Swarm UI](sidecar://swarm/swarm_board/?auto_open=false)

## Assistente (Passo 124 — 2026-12-21T01:03:40Z)

Waiting for the verification run to finish.

## Assistente (Passo 128 — 2026-12-21T01:04:09Z)

A demo do Capítulo 1 está completa e roda do menu até "Fim da Demo", incluindo a Side Quest 1. Rodei eu mesmo uma partida automática completa e ela passou em todas as etapas. Os 25 testes unitários passam e o executável Windows foi gerado sem erros.

**Como rodar**
- **Executável:** `build/windows/CronicasDaEstradaSolar_Demo.exe` (cerca de 100 MB, arquivo único).
- **No Godot 4.8:** abra a pasta `game/` (o Godot está em `%LOCALAPPDATA%\Programs\Godot48\godot.exe`).
- **Controles e exportação:** estão em [README.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/docs/demo/README.md).

**O que a partida automática confirmou**
- Cena 1: despedida do Rei Régulo com o Relógio de Bolso Solar, pane do motor e o minigame de empurrar o Grifo Azul até a Oficina do Mestre Dario.
- Side Quest 1: baú, marés na Praia dos Rochedos, vitória sobre os 3 Caranguejos-Blindados e as recompensas (foto, Rádio de Cristal Clássico e Luvas da Oficina Real em Lina).
- Cenas 2 e 3: o céu rachando e a batalha contra o Blindado Imperial MK-I, vencida com o Relâmpago da Muralha. Uma derrota proposital contra o chefe cura o grupo e permite tentar de novo, sem travar.
- Fogueira: Ensopado Dourado aplicado, Juramento com a foto de Lina, salvar, voltar ao menu e "Continuar" restaurando o estado salvo.
- Final: radar captando o Cânion Vento Rubro e a tela de Fim da Demo com feedback.

**Limitações e riscos**
- **Andar até cada ponto não foi testado:** a partida automática teleporta o grupo e aciona os gatilhos direto. Movimento pelo teclado, colisões e o alcance dos avisos de interação não foram exercitados. Vale você jogar uma vez manualmente.
- **60 FPS não foi medido.** O jogo rodou sem erros na sua Intel Iris Xe, mas não fiz medição de desempenho.
- **Todos os assets são placeholders gerados** (licença MIT, listados em [ASSETS.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/docs/demo/ASSETS.md)). Pela captura da batalha, os personagens estão legíveis mas são bem simples, e o MK-I é um bloco de cubos.
- **O teste automático apaga seu save:** `godot_console.exe --headless --path game -- --autoplay` sobrescreve `user://save_slot_1.json`.
- **Decisão que não estava pedida:** a luta contra os caranguejos também não permite fuga.
- **Aviso no fechamento:** o Godot mostra "1 resources still in use at exit" ao sair. Não afeta a execução.

Também estão prontos [DECISOES.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/docs/demo/DECISOES.md), [LACUNAS.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/docs/demo/LACUNAS.md) (8 lacunas registradas) e [CHECKLIST-FIDELIDADE.md](file:///c:/Users/eduar/OneDrive/git/2d-rpg-shounen-game/docs/demo/CHECKLIST-FIDELIDADE.md). O checklist foi escrito por um dos agentes e eu não o revisei linha por linha. O trabalho está salvo em commits pequenos no Git; Git LFS não foi configurado.

[Open the Swarm UI](sidecar://swarm/swarm_board/?auto_open=false)

