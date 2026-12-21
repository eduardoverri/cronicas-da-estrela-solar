# PLANO DE IMPLEMENTAÇÃO — Demo Jogável do Capítulo 1 (*Crônicas da Estrada Solar*)

## Resumo Executivo (10 Linhas)

1. Construiremos uma demo jogável completa (~15–25 min) contendo **exclusivamente o Capítulo 1 (*Partida sob o Céu de Alvorada*)** e a **Side Quest 1 opcional (*O Primeiro Motor do Grifo Azul*)** de *Crônicas da Estrada Solar*.
2. Utilizaremos **Godot Engine 4.8 Stable (`Forward+`)**, conforme recomendado pela Rota A do guia de stack (`docs/stack-tecnologica/01-engines-e-iluminacao-hd2d.md`), visando **60 FPS** em GPUs integradas modernas (Intel Iris Xe / Steam Deck).
3. Toda a estética seguirá o padrão **HD-2D em `32 PPU`**: sprites `64×64 px` com pivô `Bottom-Center`, *Dual-Quad Shadow Rig* (sombra 3D real orientada à luz), cenários 3D texturizados em pixel art com mapas PBR (`Normal` facetado `Y+`, `ORM` fosco/metálico e `Emission` HDR) e shader analítico *Sub-Texel Anti-Shimmering* (`dFdx`/`dFdy` + `textureGrad`).
4. A câmera de diorama operará com lente teleobjetiva (`FOV 28°`, inclinação `32°` exploração / `26°` combate, distância `18 m`), *Tilt-Shift Bokeh DOF* dinâmico, tonemapper **AgX**, *Bloom HDR* seletivo (`Threshold > 1.0`) e neblina volumétrica.
5. **Menu Inicial**: tela de título 3D em tempo real com logo caligráfico *sumi-e*, *Novo Jogo*, *Continuar*, *Opções* (volumes, tamanho de texto 100%/125%/150%, idioma PT-BR/EN, qualidade gráfica) e *Sair*.
6. **Cenas 1 e 2**: despedida do **Rei Régulo** em **Porto Alvorada** com entrega do **Relógio de Bolso Solar**, exploração livre 8 direções, minigame cooperativo de **empurrar o Grifo Azul** na **Rodovia Costeira do Sol** até a **Oficina do Mestre Dario**, e cutscene do ataque do **Império de Cinza** rachando o céu com a mensagem de rádio do rei.
7. **Cena 3 (Combate & Chefe)**: batalha de turno *seamless* direto no mapa 3D do **Viaduto Costeiro** (sem tela de carregamento e com fuga bloqueada) contra o **Blindado Imperial MK-I** (voz da **Capitã Nyx**), núcleo matemático desacoplado da apresentação e clímax cinematográfico com a Técnica Combinada **Relâmpago da Muralha (Kael + Bram)**.
8. **Na Fogueira & Gancho**: acampamento noturno no **Marco da Estrada** do **Mirante da Costa** com luz quente dinâmica, Téo cozinhando *Ensopado Dourado da Estrada* (buff persistente), diálogo canônico do Juramento, foto instantânea de Lina, *Save/Load* e amanhecer com radar apontando ao **Cânion Vento Rubro** até a tela *"Fim da Demo — Obrigado por jogar!"* com feedback.
9. **Side Quest 1 (Opcional)**: investigação do baú trancado na oficina com **Mestre Dario**, travessia das marés na **Praia dos Rochedos**, combate contra **3 Caranguejos-Blindados** pela **Chave-Vela de Cristal**, revelação da foto jovem de Régulo e Dario e recompensas funcionais (**Rádio de Cristal Clássico** + **Luvas da Oficina Real**).
10. **Qualidade & Entregáveis**: todos os assets procedurais/placeholders catalogados sob licença livre em `docs/demo/ASSETS.md`, decisões em `DECISOES.md`, lacunas em `LACUNAS.md`, auditoria 1:1 em `CHECKLIST-FIDELIDADE.md`, suíte de testes unitários automatizados e exportação executável Windows.

---

## Marcos de Execução

### Marco 1 (M1) — Projeto Base, Pipeline HD-2D (`32 PPU`), Câmera de Diorama e Iluminação
- Estrutura modular por feature em `game/` (`core/`, `data/`, `shaders/`, `assets/`, `entities/`, `systems/`, `scenes/`, `ui/`, `tests/`, `tools/`).
- Gerador determinístico de assets placeholder `32 PPU` (`Albedo`, `Normal` facetado `Y+`, `Emission` HDR, `ORM`, spritesheets `64×64`, retratos anime cel-shaded e áudio `.wav` livre de direitos).
- Shaders `hd2d_terrain_pbr.gdshader`, `hd2d_sprite.gdshader` (anti-shimmering + `ALPHA_SCISSOR_THRESHOLD = 0.5`) e `hd2d_water.gdshader` (espuma pixel-art quantizada).
- `HD2DCharacterRig` (*Dual-Quad Shadow Rig*), `DioramaCamera3D` (`FOV 28°`, *Tilt-Shift Bokeh DOF*) e `HD2DLightingDirector` (AgX, Volumetric Fog, GI escalável e 4 presets atmosféricos do Capítulo 1).
- **Validação M1**: execução em Godot 4.8 sem erros, verificação visual/captura de tela do diorama iluminado e sombras 3D.

### Marco 2 (M2) — Menu Inicial, Exploração 3D, Diálogos Localizáveis, Cena 1 e Cena 2
- Banco de dados `data/` JSON + sistema de localização (`pt_BR` padrão, `en` preparado) e `WorldBlackboard` tipado.
- Tela de Título & Menu Inicial (*Novo Jogo*, *Continuar*, *Opções*, *Sair*) + Menu de Pausa e HUD vetorial nítida (MSDF).
- Controlador de exploração 3D em 8 direções com seguidores do grupo, interação contextual, colisões e `AudioManager` com barramentos `Master`/`BGM`/`SFX` e *crossfade* sem corte seco.
- **Cena 1**: Porto Alvorada (confetes dourados, despedida do Rei Régulo, Relógio de Bolso Solar) → Rodovia Costeira do Sol (pane do motor, falas canônicas de Lina/Bram/Téo e minigame interativo de empurrar o **Grifo Azul** até a **Oficina do Mestre Dario**).
- **Cena 2**: Cutscene *O Dia em que o Céu Rachou* (navios do Império de Cinza, feixe no Coração Solar, faíscas temporais no céu, queda da ponte e rádio de emergência do Rei Régulo).
- **Validação M2**: travessia completa do Menu até o fim da Cena 2 com 100% das falas canônicas conferidas.

### Marco 3 (M3) — Combate de Turno *Seamless* no Mapa 3D, Chefe MK-I e *Relâmpago da Muralha*
- Núcleo determinístico puro (`DamageCalculator`, `TurnScheduler` CTB com preview de próximo turno e atraso de turno das *Adagas-Pêndulo*, `ComboEvaluator`, `BattleCore`) 100% desacoplado de nós 3D.
- `ComboTechData` com **Relâmpago da Muralha (Kael + Bram)** desbloqueada e as demais Técnicas Combinadas registradas apenas como dados bloqueados (sem *Alvorada dos Quatro Caminhos*).
- `BattlePresentationQueue` assíncrona (suporte 1x / 2x Turbo) + `EncounterArena3D` com *Battle Anchors* direto na pista 3D do **Viaduto Costeiro** sem tela de carregamento.
- **Cena 3**: diálogo da **Capitã Nyx** pelo alto-falante e resposta de **Téo**, batalha completa do quarteto contra o **Blindado Imperial MK-I** (fuga desativada, blindagem frontal, barra de Sincronia e coreografia cinematográfica de câmera + *Battle Dimmer* do **Relâmpago da Muralha**).
- Testes unitários automatizados para fórmula de dano, fila de turnos e carregamento/integridade dos dados.
- **Validação M3**: execução headless da suíte de testes unitários (100% verde) + vitória contra o chefe no Viaduto Costeiro.

### Marco 4 (M4) — Na Fogueira (Mirante da Costa), Save/Load, Gancho e Fim da Demo
- Cenário noturno do **Mirante da Costa** com **Marco da Estrada**, **Grifo Azul** estacionado, panela de ferro de Téo e fogueira com `OmniLight3D` quente pulsante projetando sombras 3D.
- Fluxo interativo **Na Fogueira**: cozinhar *Ensopado Dourado da Estrada* (aplicando buff real no grupo), cena canônica *Juramento sob as Estrelas* (Kael e os legumes, mão de Bram, flash da **Câmera Instantânea** de Lina gerando polaroide, juramento de Bram), visualização de fotos e **Save/Load** funcional (`user://save_slot_1.json`).
- **Gancho**: transição de iluminação para o raiar do sol, radar de Lina no painel do Grifo Azul captando o **Cânion Vento Rubro**, partida na estrada e tela **"Fim da Demo — Obrigado por jogar!"** com formulário de feedback.
- **Validação M4**: fluxo principal completo do Menu Inicial até "Fim da Demo" + teste de *Salvar* na fogueira e *Continuar* pelo Menu Inicial.

### Marco 5 (M5) — Side Quest 1 Opcional, Polimento 60 FPS, Documentação e Exportação Windows
- Implementação completa da **Side Quest 1: O Primeiro Motor do Grifo Azul**: baú trancado na Oficina do Mestre Dario, trilha da **Praia dos Rochedos** com desafio de ritmo das marés, combate *on-map* contra os **3 Caranguejos-Blindados**, obtenção da **Chave-Vela de Cristal**, abertura do baú (foto antiga do jovem Rei Régulo e Dario + fala emocionante de Dario) e entrega das recompensas funcionais (**Rádio de Cristal Clássico** + **Luvas da Oficina Real**).
- Otimização e auditoria de performance (60 FPS em GPU integrada Intel Iris Xe), polimento de SFX/música/UI e revisão da documentação obrigatória (`docs/demo/README.md`, `DECISOES.md`, `ASSETS.md`, `LACUNAS.md`, `CHECKLIST-FIDELIDADE.md`).
- Exportação do executável Windows (`build/windows/CronicasDaEstradaSolar_Demo.exe`) e validação de ponta a ponta sem erros.
