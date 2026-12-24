# PLANO DE IMPLEMENTAÇÃO — Demo Jogável do Capítulo 1 (*Crônicas da Estrada Solar*)

## Resumo Executivo (10 Linhas)

1. Construiremos uma demo jogável completa (~15–25 min) contendo **exclusivamente o Capítulo 1 (*Partida sob o Céu de Alvorada*)** e a **Side Quest 1 opcional (*O Primeiro Motor do Grifo Azul*)** de *Crônicas da Estrada Solar*.
2. Utilizaremos **Godot Engine 4.8 Stable (`GL Compatibility`, 2D/2.5D nativo, viewport `960×540` escalando `2×` inteiro para `1920×1080`)**, visando **60 FPS** em GPUs integradas modernas (Intel Iris Xe / Steam Deck) e visual fiel à stack documentada em [docs/stack-ragnarok-2d/README.md](./docs/stack-ragnarok-2d/README.md).
3. Toda a estética seguirá o padrão ***Ragnarok Online* 2D/2.5D com traço anime/*Samurai Champloo***: cenários 2D pintados com 100% arte real (`CollisionPolygon2D`, `Y-Sort`, travessas superiores em `_overhead_layer`, pétalas físicas e 8 shaders reativos).
4. Os personagens usarão sprites `128×128` e tiras de movimento `512×128` (`4 frames`: `Idle | WalkA | WalkB | Run`) com pivô `Bottom-Center`, sombra dupla (elipse + silhueta 2.5D / radial 360° à noite), balão flutuante estilo RO, iluminação noturna em passo único (`ro_night_atmosphere`) e segmentos da Estrada Real em **2D pseudo-3D** estilo *Top Gear* (`mode7_road` + `seamless_horizon`).
5. **Menu Inicial**: tela de título 2D ilustrada com logo caligráfico *sumi-e*, *Novo Jogo*, *Continuar*, *Opções* (volumes, tamanho de texto 100%/125%/150%, idioma PT-BR/EN, qualidade gráfica) e *Sair*.
6. **Cenas 1 e 2**: despedida do **Rei Régulo** em **Porto Alvorada** com entrega do **Relógio de Bolso Solar**, exploração livre 8 direções, trecho na **Rodovia Costeira do Sol** com pane do motor e minigame cooperativo de **empurrar o Grifo Azul** até a **Oficina do Mestre Dario**, e cutscene do ataque do **Império de Cinza** rachando o céu com a mensagem de rádio do rei.
7. **Cena 3 (Combate & Chefe)**: batalha de turno *seamless* direto no mapa 2D do **Viaduto Costeiro** (sem tela de carregamento e com fuga bloqueada) contra o **Blindado Imperial MK-I** (voz da **Capitã Nyx**), núcleo matemático desacoplado da apresentação e clímax cinematográfico com a Técnica Combinada **Relâmpago da Muralha (Kael + Bram)**.
8. **Na Fogueira & Gancho**: acampamento noturno no **Marco da Estrada** do **Mirante da Costa** com luz quente 2D (`PointLight2D`), Téo cozinhando *Ensopado Dourado da Estrada* (buff persistente), diálogo canônico do Juramento, foto instantânea de Lina, *Save/Load* e amanhecer com radar apontando ao **Cânion Vento Rubro** até a tela *"Fim da Demo — Obrigado por jogar!"* com feedback.
9. **Side Quest 1 (Opcional)**: investigação do baú trancado na oficina com **Mestre Dario**, travessia das marés na **Praia dos Rochedos**, combate contra **3 Caranguejos-Blindados** pela **Chave-Vela de Cristal**, revelação da foto jovem de Régulo e Dario e recompensas funcionais (**Rádio de Cristal Clássico** + **Luvas da Oficina Real**).
10. **Qualidade & Entregáveis**: validação visual prévia no **Marco 0 (Porto Alvorada)** antes da expansão completa; assets catalogados em `docs/demo/ASSETS.md`, decisões em `DECISOES.md`, lacunas em `LACUNAS.md`, auditoria 1:1 em `CHECKLIST-FIDELIDADE.md`, suíte de testes unitários automatizados e exportação executável Windows.

---

## Marcos de Execução

### Marco 0 (M0) — Protótipo Visual *Ragnarok Online* 2D/2.5D: Porto Alvorada + Estrada Mode 7 `[CONCLUÍDO E APROVADO — 2026-12-23]`
- Implementação jogável validada em `game/` (`PortoAlvorada.tscn` + `Mode7RoadTest.tscn`) e documentada oficialmente em [docs/stack-ragnarok-2d/README.md](./docs/stack-ragnarok-2d/README.md).
- Cenário pintado em 100% arte real com `Y-Sort`, Torii Solar fatiado em camadas, `24` pétalas físicas no piso, `CollisionPolygon2D` isométrico, Kael + Bram/Lina/Téo em fila (*caterpillar*) com tiras 4-frames (`Idle | WalkA | WalkB | Run`) e sombra dupla 2.5D.
- Balão flutuante estilo *Ragnarok Online* (`FloatingSpeechBubble`) com `!` contextual e anel dourado no piso, modo noturno da fogueira (`F2`) com sombras radiais 360° e Rodovia Costeira Mode 7 (`F3`) com Turbo (`Shift`) e horizonte contínuo.
- **Validação M0 (Concluída):** `22 passed, 0 failed` em `game/tests/verify_m0.gd` e executável Windows validado em [build/windows/CronicasDaEstradaSolar_Demo.exe](./build/windows/CronicasDaEstradaSolar_Demo.exe).

### Marco 1 (M1) — Base do Projeto 2D Full HD, Sistema de Mapas em Camadas e Atmosfera
- Estrutura modular por feature em `game/` (`core/`, `data/`, `entities/`, `systems/`, `scenes/`, `ui/`, `assets/`, `tests/`).
- Sistema reutilizável de mapas 2D Full HD em 4 camadas (`MapLayer2D` + `WorldYSort` + `Camera2D` com limites e *shake*).
- `AtmosphereDirector2D` (`CanvasModulate`, `PointLight2D`, `WorldEnvironment` com Glow sutil e presets atmosféricos do Capítulo 1: manhã dourada, céu rachado, combate e noite na fogueira).
- **Validação M1**: execução na Godot 4 sem erros, troca fluida entre presets atmosféricos e 60 FPS estáveis.

### Marco 2 (M2) — Menu Inicial, Exploração 2D em 8 Direções, Diálogos Localizáveis, Cena 1 e Cena 2
- Banco de dados `data/` JSON + sistema de localização (`pt_BR` padrão, `en` preparado) e `WorldBlackboard` tipado.
- Tela de Título & Menu Inicial (*Novo Jogo*, *Continuar*, *Opções*, *Sair*) + Menu de Pausa e HUD vetorial nítida.
- Controlador de exploração 2D em 8 direções com seguidores do grupo em `Y-Sort`, interação contextual, colisões `CollisionPolygon2D` e `AudioManager` com barramentos `Master`/`BGM`/`SFX` e *crossfade* sem corte seco.
- **Cena 1**: Porto Alvorada (pétalas/confetes dourados, despedida do Rei Régulo, Relógio de Bolso Solar) → Rodovia Costeira do Sol (trecho 2D pseudo-3D estilo *Top Gear*, pane do motor, falas canônicas de Lina/Bram/Téo e minigame interativo de empurrar o **Grifo Azul** até a **Oficina do Mestre Dario**).
- **Cena 2**: Cutscene *O Dia em que o Céu Rachou* (navios do Império de Cinza no parallax, feixe no Coração Solar, faíscas temporais no céu, queda da ponte e rádio de emergência do Rei Régulo).
- **Validação M2**: travessia completa do Menu até o fim da Cena 2 com 100% das falas canônicas conferidas.

### Marco 3 (M3) — Combate de Turno *Seamless* no Mapa 2D, Chefe MK-I e *Relâmpago da Muralha*
- Núcleo determinístico puro (`DamageCalculator`, `TurnScheduler` CTB com preview de próximo turno e atraso de turno das *Adagas-Pêndulo*, `ComboEvaluator`, `BattleCore`) 100% desacoplado dos nós de apresentação 2D.
- `ComboTechData` com **Relâmpago da Muralha (Kael + Bram)** desbloqueada e as demais Técnicas Combinadas registradas apenas como dados bloqueados (sem *Alvorada dos Quatro Caminhos*).
- `BattlePresentationQueue` assíncrona (suporte 1x / 2x Turbo) + `EncounterArena2D` com *Battle Anchors* direto no mapa 2D do **Viaduto Costeiro** sem tela de carregamento, barra rápida de habilidades e números de dano flutuantes.
- **Cena 3**: diálogo da **Capitã Nyx** pelo alto-falante e resposta de **Téo**, batalha completa do quarteto contra o **Blindado Imperial MK-I** (sprite/recorte articulado 2D, fuga desativada, blindagem frontal, barra de Sincronia e coreografia cinematográfica de câmera 2D + escurecimento dramático do **Relâmpago da Muralha**).
- Testes unitários automatizados para fórmula de dano, fila de turnos e carregamento/integridade dos dados.
- **Validação M3**: execução headless da suíte de testes unitários (100% verde) + vitória contra o chefe no Viaduto Costeiro.

### Marco 4 (M4) — Na Fogueira (Mirante da Costa), Save/Load, Gancho e Fim da Demo
- Cenário noturno 2D do **Mirante da Costa** com **Marco da Estrada**, **Grifo Azul** estacionado, panela de ferro de Téo e fogueira com `PointLight2D` quente pulsante + `GPUParticles2D` de brasas.
- Fluxo interativo **Na Fogueira**: cozinhar *Ensopado Dourado da Estrada* (aplicando buff real no grupo), cena canônica *Juramento sob as Estrelas* (Kael e os legumes, mão de Bram, flash da **Câmera Instantânea** de Lina gerando polaroide, juramento de Bram), visualização de fotos e **Save/Load** funcional (`user://save_slot_1.json`).
- **Gancho**: transição de iluminação para o raiar do sol, trecho final na Estrada Real em 2D pseudo-3D com radar de Lina no painel do Grifo Azul captando o **Cânion Vento Rubro** e tela **"Fim da Demo — Obrigado por jogar!"** com formulário de feedback.
- **Validação M4**: fluxo principal completo do Menu Inicial até "Fim da Demo" + teste de *Salvar* na fogueira e *Continuar* pelo Menu Inicial.

### Marco 5 (M5) — Side Quest 1 Opcional, Polimento 60 FPS, Documentação e Exportação Windows
- Implementação completa da **Side Quest 1: O Primeiro Motor do Grifo Azul**: baú trancado na Oficina do Mestre Dario, trilha da **Praia dos Rochedos** com desafio de ritmo das marés, combate *on-map* 2D contra os **3 Caranguejos-Blindados**, obtenção da **Chave-Vela de Cristal**, abertura do baú (foto antiga do jovem Rei Régulo e Dario + fala emocionante de Dario) e entrega das recompensas funcionais (**Rádio de Cristal Clássico** + **Luvas da Oficina Real**).
- Otimização e auditoria de performance (60 FPS em GPU integrada Intel Iris Xe), polimento de SFX/música/UI e criação/revisão da documentação obrigatória (`docs/demo/README.md`, `DECISOES.md`, `ASSETS.md`, `LACUNAS.md`, `CHECKLIST-FIDELIDADE.md`).
- Exportação do executável Windows (`build/windows/CronicasDaEstradaSolar_Demo.exe`) e validação de ponta a ponta sem erros.
