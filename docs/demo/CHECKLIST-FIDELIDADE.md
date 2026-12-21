# Checklist de Fidelidade Canônica e Bloqueio de Escopo — Demo Capítulo 1

> **Ordem Estrita de Precedência Auditada:**  
> 1. `historia/00-biblia-do-mundo-e-personagens.md`  
> 2. `historia/capitulos/capitulo-01.md`  
> 3. `historia/side-quests/ato-1-side-quests.md` (exclusivamente Side Quest 1)  
> 4. `docs/identidade-visual/01..04-*.md` & `docs/stack-tecnologica/01..03-*.md`

---

## 1. Auditoria Narrativa Cena por Cena e Fala por Fala (`pt_BR`)

| Item / Cena Canônica | Texto / Requisito Exato nos Documentos-Fonte | Implementação Real no Projeto | Status |
| :--- | :--- | :--- | :---: |
| **Título & Subtítulo** | **Crônicas da Estrada Solar** — *Capítulo 1: Partida sob o Céu de Alvorada* | `game/ui/title_menu_ui.gd`, `game/data/ui_strings.json`, `game/project.godot` | ✅ 100% Fiel |
| **Cena 1 — Ambientação** | Confetes dourados nos portões de **Porto Alvorada** no Festival da Partida; conversível azul-cobalto **Grifo Azul**; entrega do **Relógio de Bolso Solar** pelo **Rei Régulo** a **Kael**. | `chapter1_world_builder.gd`, `main_director.gd`, `dialogues_pt_BR.json` (`scene1_farewell`), `GameState.add_key_item("relogio_de_bolso_solar")` | ✅ 100% Fiel |
| **Cena 1 — Fala do Rei Régulo** | *"A coroa pode esperar, filho. A estrada ensina o que nenhum trono consegue. Cuidem uns dos outros até o Cânion Vento Rubro."* | `game/data/dialogues_pt_BR.json` (`scene1_farewell`, linha 2 — idêntica palavra por palavra) | ✅ 100% Fiel |
| **Cena 1 — Pane na Rodovia Costeira** | Rádio de cristal na **Rodovia Costeira do Sol**; motor engasga numa subida e apaga com um suspiro azulado. | `grifo_azul_vehicle.gd`, `AudioManager.play_sfx("engine_sputter")`, `dialogues_pt_BR.json` (`scene1_engine_stall`) | ✅ 100% Fiel |
| **Cena 1 — Fala de Lina** | *"Eu avisei que você esqueceu de aquecer a bobina, Alteza Dorminhoca!"* | `game/data/dialogues_pt_BR.json` (`scene1_engine_stall`, retrato `lina_comic` — idêntica palavra por palavra) | ✅ 100% Fiel |
| **Cena 1 — Fala de Bram** | *"Menos bronca e mais braço!"* | `game/data/dialogues_pt_BR.json` (`scene1_engine_stall` e `scene1_push_barks` — idêntica palavra por palavra) | ✅ 100% Fiel |
| **Cena 1 — Minigame de Empurrar** | Os quatro empurram o **Grifo Azul** pelo asfalto ensolarado entre risadas e piadas secas de **Téo** até a **Oficina do Mestre Dario**. | `game/systems/exploration/push_car_minigame.gd` + `game/ui/push_minigame_ui.gd` | ✅ 100% Fiel |
| **Cena 2 — Ataque Imperial** | Chão treme; esquadrilha de navios voadores negros do **Império de Cinza** sobre Porto Alvorada; feixe escuro parte a luz do **Coração Solar** ao meio; pequenas cicatrizes brilhantes no céu; explosões derrubam a ponte de retorno. | `HD2DLightingDirector.apply_preset("sky_cracked_attack")`, `DioramaCamera3D.shake()`, `dialogues_pt_BR.json` (`scene2_sky_cracked`) | ✅ 100% Fiel |
| **Cena 2 — Grito de Kael** | *"Meu pai!"* | `game/data/dialogues_pt_BR.json` (`scene2_sky_cracked`, retrato `kael_emotional` — idêntica) | ✅ 100% Fiel |
| **Cena 2 — Rádio do Rei Régulo** | *"Kael, não volte! O Chanceler Vesper roubou metade do Coração Solar! Siga para o Cânion Vento Rubro com o relógio... encontre a força dos antigos antes do Império!"* + corte estático. | `game/data/dialogues_pt_BR.json` (`scene2_sky_cracked`) + `DialogueBoxUI` (`radio_static` SFX + badge de rádio) | ✅ 100% Fiel |
| **Cena 3 — Bloqueio & Fala de Nyx** | **Viaduto Costeiro** fechado pelo **Blindado Imperial MK-I**; voz da **Capitã Nyx** no alto-falante: *"Entreguem o príncipe e o Relógio de Bolso Solar, e ninguém se machuca."* | `game/data/dialogues_pt_BR.json` (`scene3_viaduct_intro` — idêntica palavra por palavra) | ✅ 100% Fiel |
| **Cena 3 — Resposta de Téo** | *"Acabei de descobrir a receita para passar por cima dessa lata!"* (ajeitando os óculos e sacando as **Adagas-Pêndulo**). | `game/data/dialogues_pt_BR.json` (`scene3_viaduct_intro`, retrato `teo_determined` com brilho nos óculos — idêntica) | ✅ 100% Fiel |
| **Cena 3 — Clímax & Fala de Bram** | Blindagem frontal resiste; Bram crava o **Escudo-Martelo Titã** como rampa: *"Agora, Kael! Sobe!"* → Técnica Combinada **Relâmpago da Muralha** parte o Blindado! | `dialogues_pt_BR.json` (`scene3_bram_ramp_cue`, `scene3_viaduct_victory`) + coreografia 3D em `battle_presentation_controller.gd` + cut-in *sumi-e* em `combat_hud_ui.gd` | ✅ 100% Fiel |
| **Na Fogueira — Mirante da Costa** | Noite no **Marco da Estrada**; Téo serve *Ensopado Dourado da Estrada*; Kael empurra os legumes para o canto olhando a fumaça distante e murmura: *"Eu devia estar lá com ele"* | `campfire_ui.gd`, `GameState.apply_campfire_recipe("ensopado_dourado_da_estrada")`, `dialogues_pt_BR.json` (`scene4_campfire_cook`, `scene4_campfire_oath`) | ✅ 100% Fiel |
| **Na Fogueira — Foto & Juramento de Bram** | Mão de Bram no ombro; foto instantânea de Lina; fala de Bram: *"Seu pai confiou você a nós. Rei nenhum caminha sozinho nesta estrada, irmão. Onde você for, vamos juntos."* + meio-sorriso de Kael. | `dialogues_pt_BR.json` (`scene4_campfire_oath` — idêntica palavra por palavra), `AudioManager.play_sfx("camera_shutter")`, álbum polaroide em `campfire_ui.gd` | ✅ 100% Fiel |
| **Gancho para o Cap. 2** | Ao raiar do sol no mirante, radar de Lina no painel do **Grifo Azul** apita captando eco do **Coração Solar** no **Cânion Vento Rubro**; Kael gira a chave de cristal e o quarteto acelera estrada adentro. | `HD2DLightingDirector.apply_preset("dawn_mirante")`, `AudioManager.play_sfx("radar_beep")` & `"engine_roar"`, `dialogues_pt_BR.json` (`scene5_dawn_hook`) → `DemoEndUI` | ✅ 100% Fiel |

---

## 2. Auditoria da Side Quest 1 Opcional (*O Primeiro Motor do Grifo Azul*)

| Elemento da Side Quest 1 | Especificação em `ato-1-side-quests.md` | Implementação Real no Projeto | Status |
| :--- | :--- | :--- | :---: |
| **Gatilho Opcional na Oficina** | Lina encontra baú de ferro trancado com encaixe luminoso na **Oficina do Mestre Dario**; Dario conta que um caranguejo gigante levou a **Chave-Vela de Cristal** para a **Praia dos Rochedos**. | `dialogues_pt_BR.json` (`sq1_chest_discovery`), `ExplorationHudUI` indicando objetivo principal e trilha lateral opcional sem risco de *soft-lock* | ✅ 100% Fiel |
| **Desafio de Ritmo das Marés** | Ondas sobem e descem nos recifes da **Praia dos Rochedos**, exigindo avançar no tempo certo das marés. | `game/systems/exploration/tide_hazard_controller.gd` + `hd2d_water.gdshader` | ✅ 100% Fiel |
| **Combate na Gruta Final** | **3 Caranguejos-Blindados** (o maior exibindo a **Chave-Vela de Cristal** presa na pinça). | `enemies.json` (`2x caranguejo_blindado` + `1x caranguejo_blindado_lider` com `keyItemDrop: "chave_vela_de_cristal"`), `dialogues_pt_BR.json` (`sq1_crab_encounter`) | ✅ 100% Fiel |
| **Segredo da Lore & Fala de Dario** | Baú revela primeiro pistão artesanal, rádio antigo e fotografia amarelada do jovem **Rei Régulo** e **Mestre Dario** cobertos de graxa ao lado do chassi do Grifo Azul. Fala exata: *"Seu pai apertou cada parafuso comigo. Ele dizia que nenhum príncipe aprende a amar Solária trancado num salão."* | `dialogues_pt_BR.json` (`sq1_chest_opened` — idêntica palavra por palavra) + ilustração sépia dedicada no visualizador Polaroide (`UIThemeBuilder.build_polaroid_texture("foto_antiga_regulo_dario")`) | ✅ 100% Fiel |
| **Recompensas Funcionais** | **Rádio de Cristal Clássico** para o **Grifo Azul** + **Luvas da Oficina Real** para **Lina**. | `GameState.vehicle_state["classic_radio_unlocked"] = true` (habilita `bgm_radio_cristal_classico.wav` na tecla `[R]`) + `GameState.equip_accessory("lina", "luvas_da_oficina_real")` (`+6 MAG / +3 ATK`) | ✅ 100% Fiel |

---

## 3. Auditoria de Identidade Visual, Armas Samurai & Stack HD-2D

| Requisito Visual / Técnico | Especificação (`docs/identidade-visual/` & `docs/stack-tecnologica/`) | Implementação Real no Projeto | Status |
| :--- | :--- | :--- | :---: |
| **Arsenal Samurai do Quarteto** | **Espada Astral** (*Uchigatana Solar*), **Escudo-Martelo Titã** (*Kanabō-Tate*), **Chave-Canhão Solar** (*Ōzutsu/Kagi*), **Adagas-Pêndulo** (*Tantō/Kodachi + Kusari*). | `characters.json`, `generate_assets.gd` (`_draw_canonical_weapon`) e `pause_options_ui.gd` | ✅ 100% Fiel |
| **Escala `32 PPU` & Zero `#000000`/`#FFFFFF`** | `pixel_size = 0.03125`, padding `2 px`, `safe_albedo` travando canais em `[10..244]`, Normal `Y+` facetado e ORM anti-plástico. | `generate_assets.gd`, `hd2d_character_rig.gd`, `hd2d_mesh_builder.gd`, `hd2d_terrain_pbr.gdshader`, `hd2d_sprite.gdshader` | ✅ 100% Fiel |
| **Dual-Quad Shadow Rig** | `SpriteVisual` sem auto-sombra + `SpriteShadowCaster` (`SHADOWS_ONLY`) orientado à luz dominante via `atan2(L_x, L_z)`. | `game/core/hd2d/hd2d_character_rig.gd` | ✅ 100% Fiel |
| **Molduras Holográficas, HUD Duplo (*Ragnarok*/*Top Gear*), Fogueira & Relógio Solar** | Painéis `#0F172A` 85% chanfrados a `45°` com bordas `#FBBF24` e `#38BDF8`; HUD a pé (*Ragnarok* `06` com Minimapa Regional) e HUD no Grifo Azul (*Top Gear* `07`/`10` com `[C]` câmera, velocímetro *Relógio de Bolso Solar*, *Rádio Cristal* e radar *Eco Solar*); barra rápida `F1–F8`/`1–8` + medidor circular *Relógio de Bolso Solar* + Object Pool de 24 Labels em combate (`08`); UI quente `#F59E0B` e polaroides na Fogueira (`09`); *Galeria Conceitual*; fontes MSDF `100%/125%/150%`. | `ui_theme_builder.gd`, `title_menu_ui.gd`, `exploration_hud_ui.gd`, `combat_hud_ui.gd` (`_PocketWatchGauge`), `campfire_ui.gd`, `dialogue_box_ui.gd`, `pause_options_ui.gd`, `demo_end_ui.gd` | ✅ 100% Fiel |

---

## 4. Auditoria Estrita de Bloqueio de Escopo (Proibição de Conteúdo dos Caps. 2–9)

| Regra Inegociável de Escopo | Verificação no Código e nos JSONs | Status |
| :--- | :--- | :---: |
| **Apenas Capítulo 1 e Side Quest 1 jogáveis** | Nenhum mapa, NPC ou quest dos Capítulos 2 a 9 ou das Side Quests 2 a 9 foi exposto como conteúdo jogável; o Capítulo 2 aparece exclusivamente como gancho narrativo final rumo ao *Cânion Vento Rubro*. | ✅ Bloqueado e Auditado |
| **Grifo Azul exclusivamente na Fase 1 (*Modo Estrada*)** | `GameState.vehicle_state["mode"] == "MODO_ESTRADA"`. Não há *Turbinas Planadoras de Aerobronze / Planador Cronal* (Cap. 5) nem *Modo Voo "Asas do Tempo"* (Cap. 7). | ✅ Bloqueado e Auditado |
| **Apenas Presente Solar (Ano 1000) acessível** | Não há travessia de Fendas Temporais para o *Passado Ancestral (Ano 400)* nem para o *Futuro Silencioso (Ano 1400)* — apenas as pequenas cicatrizes brilhantes no céu durante o ataque da Cena 2. | ✅ Bloqueado e Auditado |
| **Técnicas Combinadas futuras bloqueadas + Ausência total de *Alvorada dos Quatro Caminhos*** | Em `game/data/combo_techs.json`, somente `combo_relampago_da_muralha` possui `"unlocked": true`; as demais técnicas canônicas constam apenas como metadados com `"unlocked": false` (`"unlockConditionFlag": "locked_future_chapter"`), e a Sincronia Quádrupla Suprema **Alvorada dos Quatro Caminhos** (exclusiva do Cap. 9) **não foi implementada**. | ✅ Bloqueado e Auditado |
