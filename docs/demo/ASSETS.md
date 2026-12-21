# Catálogo Completo de Assets e Licenciamento — Demo Capítulo 1

> **Status de Produção:** Todos os ativos visuais e sonoros desta demo são **`placeholder`** gerados proceduralmente de forma 100% determinística e autoral pelo script `game/tools/generate_assets.gd` (com fallbacks em tempo real em `HD2DCharacterRig`, `UIThemeBuilder` e `AudioManager`).  
> **Padrão de Escala:** **`32 PPU`** (`32 pixels = 1,00 m` | `1 texel = 3,125 cm`), sem `#000000` ou `#FFFFFF` puros em mapas Albedo.  
> **Licença Global dos Assets:** **`MIT / Procedural Autoral`** (100% livre de direitos autorais de terceiros; zero uso de rips comerciais ou bancos restritos).

---

## 1. Spritesheets de Personagens e Inimigos (`game/assets/sprites/`)

Cada entidade possui um trio PBR sincronizado de **6 quadros horizontais (`6×1`)**: `idle_0`, `idle_1`, `walk_0`, `walk_1`, `attack`, `special_or_sit`, com `2 px` de margem transparente anti-*bleeding* por célula e pivô na sola dos pés (`Bottom-Center`).

| Caminho Base (`res://assets/sprites/`) | Mapas Gerados | Resolução Total (Célula) | Escala Física (`32 PPU`) | Status | Licença |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `kael_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `51 px` (`1,60 m`) — Kael Valen + *Espada Astral* | `placeholder` | `MIT / Procedural Autoral` |
| `bram_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `57 px` (`1,78 m`) — Bram Rocha + *Escudo-Martelo Titã* | `placeholder` | `MIT / Procedural Autoral` |
| `lina_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `48 px` (`1,50 m`) — Lina Faísca + *Chave-Canhão Solar* | `placeholder` | `MIT / Procedural Autoral` |
| `teo_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `53 px` (`1,65 m`) — Téo Mistral + *Adagas-Pêndulo* | `placeholder` | `MIT / Procedural Autoral` |
| `rei_regulo_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `58 px` (`1,82 m`) — Rei Régulo (Porto Alvorada) | `placeholder` | `MIT / Procedural Autoral` |
| `mestre_dario_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `54 px` (`1,70 m`) — Mestre Dario (Oficina) | `placeholder` | `MIT / Procedural Autoral` |
| `capita_nyx_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `54 px` (`1,68 m`) — Capitã Nyx + *Lâmina de Mercúrio* | `placeholder` | `MIT / Procedural Autoral` |
| `soldado_cinza_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `54 px` (`1,68 m`) — Tropas de bloqueio do Império de Cinza | `placeholder` | `MIT / Procedural Autoral` |
| `caranguejo_blindado_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `384×64 px` (`64×64`) | `34×44 px` (`1,06×1,38 m`) — Caranguejo-Blindado (SQ1) | `placeholder` | `MIT / Procedural Autoral` |
| `blindado_mk1_sheet.png` | `+_normal.png` (`Y+`), `+_emission.png` | `576×96 px` (`96×96`) | `84×66 px` (`2,62×2,06 m`) — Chefe Blindado Imperial MK-I | `placeholder` | `MIT / Procedural Autoral` |

*(Total da seção: 30 arquivos `.png`).*

---

## 2. Retratos de Diálogo Estilo *Samurai Champloo* (`game/assets/portraits/`)

Retratos `256×256 px` com contorno expressivo *sumi-e*, sombreamento duro cel-shaded em 2 planos e *rim light* solar, renderizados na UI com filtragem nítida (`TEXTURE_FILTER_NEAREST`).

| Personagem (`<id>`) | Variantes de Humor Geradas (`<id>_<mood>.png`) | Resolução | Escala UI | Status | Licença |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `kael` | `neutral`, `determined`, `smile`, `emotional`, `comic` | `256×256 px` | `1:1 / Nearest` | `placeholder` | `MIT / Procedural Autoral` |
| `bram` | `neutral`, `determined`, `smile`, `emotional`, `comic` | `256×256 px` | `1:1 / Nearest` | `placeholder` | `MIT / Procedural Autoral` |
| `lina` | `neutral`, `determined`, `smile`, `emotional`, `comic` | `256×256 px` | `1:1 / Nearest` | `placeholder` | `MIT / Procedural Autoral` |
| `teo` | `neutral`, `determined`, `smile`, `emotional`, `comic` | `256×256 px` | `1:1 / Nearest` | `placeholder` | `MIT / Procedural Autoral` |
| `rei_regulo` | `neutral`, `determined`, `smile`, `emotional`, `comic` | `256×256 px` | `1:1 / Nearest` | `placeholder` | `MIT / Procedural Autoral` |
| `mestre_dario` | `neutral`, `determined`, `smile`, `emotional`, `comic` | `256×256 px` | `1:1 / Nearest` | `placeholder` | `MIT / Procedural Autoral` |
| `capita_nyx` | `neutral`, `determined`, `smile`, `emotional`, `comic` | `256×256 px` | `1:1 / Nearest` | `placeholder` | `MIT / Procedural Autoral` |

*(Total da seção: 35 arquivos `.png`).*

---

## 3. Texturas 3D Modulares PBR / ORM (`game/assets/textures/`)

Cada material 3D de cenário gera 4 mapas alinhados ao texel: `*_albedo.png` (`sRGB`), `*_normal.png` (chanfrado OpenGL `Y+`, `Linear`), `*_orm.png` (`R=AO`, `G=Roughness`, `B=Metallic`, `Linear`) e `*_emission.png` (`HDR Mask`).

| ID do Material (`res://assets/textures/<id>_*.png`) | Mapas | Resolução | Cobertura Física (`32 PPU`) | Parâmetros PBR (`Rough` / `Metal`) | Status | Licença |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| `asphalt_solar` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.78` / `0.00` (guias solares `0.36` / `0.85`) | `placeholder` | `MIT / Procedural Autoral` |
| `cobble_alvorada` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.80` / `0.00` (calçamento de Porto Alvorada) | `placeholder` | `MIT / Procedural Autoral` |
| `cliff_rubro` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.84` / `0.00` (falésias costeiras ocre/terracota) | `placeholder` | `MIT / Procedural Autoral` |
| `wood_workshop` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.88` / `0.00` (madeira fosca da Oficina de Dario) | `placeholder` | `MIT / Procedural Autoral` |
| `aerobronze_trim` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.33` / `1.00` (liga metálica + runas `#FFE066`) | `placeholder` | `MIT / Procedural Autoral` |
| `imperial_steel` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.42` / `0.95` (aço brutalista + frestas `#67E8F9`) | `placeholder` | `MIT / Procedural Autoral` |
| `grass_coastal` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.94` / `0.00` (grama costeira e flores solares) | `placeholder` | `MIT / Procedural Autoral` |
| `sand_reef` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.88` / `0.00` (areia e recifes da Praia dos Rochedos) | `placeholder` | `MIT / Procedural Autoral` |
| `marco_stone` | `albedo`, `normal`, `orm`, `emission` | `128×128 px` | `4,0 m × 4,0 m` | `0.82` / `0.00` (lajes rúnicas do Marco da Estrada) | `placeholder` | `MIT / Procedural Autoral` |
| `water_foam_noise` | `albedo`, `normal`, `orm`, `emission` | `64×64 px` | `2,0 m × 2,0 m` | `0.20` / `0.00` (ruído celular Voronoi *tileable*) | `placeholder` | `MIT / Procedural Autoral` |

*(Total da seção: 40 arquivos `.png`).*

---

## 4. VFX Flipbooks Pixelizados & Ilustrações Polaroide (`game/assets/vfx/` & Runtime)

| Caminho / Identificador | Formato & Quadros | Escala (`32 PPU`) | Uso na Cena | Status | Licença |
| :--- | :--- | :---: | :--- | :---: | :---: |
| `res://assets/vfx/slash_astral.png` | Flipbook `384×64 px` (`6×1` de `64×64`, `12–15 FPS`) | `32 PPU` (`2,0×2,0 m`) | Arcos de corte da *Espada Astral* e *Passo Relâmpago* | `placeholder` | `MIT / Procedural Autoral` |
| `res://assets/vfx/campfire_flame.png` | Flipbook `384×64 px` (`6×1` de `64×64`, `12 FPS`) | `32 PPU` (`2,0×2,0 m`) | Chama *stepped* e fagulhas no Marco da Estrada (Mirante) | `placeholder` | `MIT / Procedural Autoral` |
| `res://assets/vfx/lightning_pillar.png` | Flipbook `384×128 px` (`6×1` de `64×128`, `15 FPS`) | `32 PPU` (`2,0×4,0 m`) | Coluna elétrica + onda quadrada do *Relâmpago da Muralha* | `placeholder` | `MIT / Procedural Autoral` |
| `UIThemeBuilder.build_polaroid_texture("campfire_mirante_oath")` | `ImageTexture` runtime `320×200 px` | UI Polaroide | Foto instantânea do *Juramento sob as Estrelas* no Mirante | `placeholder` | `MIT / Procedural Autoral` |
| `UIThemeBuilder.build_polaroid_texture("foto_antiga_regulo_dario")` | `ImageTexture` runtime `320×200 px` | UI Polaroide | Fotografia amarelada do jovem Rei Régulo e Mestre Dario com o Grifo Azul | `placeholder` | `MIT / Procedural Autoral` |

---

## 5. Trilhas Musicais e Efeitos Sonoros (`game/assets/audio/`)

Todos os arquivos `.wav` são sintetizados em PCM 16-bit (`22.050 Hz`, mono, com *zero-click edge fade* nos loops musicais):

| Caminho (`res://assets/audio/`) | Categoria | Duração / Loop | Uso no Jogo | Status | Licença |
| :--- | :---: | :---: | :--- | :---: | :---: |
| `bgm_title_alvorada.wav` | BGM | `4,8 s` (Loop) | Tela de Título e manhã festiva em Porto Alvorada | `placeholder` | `MIT / Procedural Autoral` |
| `bgm_estrada_solar.wav` | BGM | `4,8 s` (Loop) | Exploração e Rádio de Cristal (Sintonia Estrada Solar) | `placeholder` | `MIT / Procedural Autoral` |
| `bgm_radio_cristal_classico.wav` | BGM | `4,8 s` (Loop) | Sintonia **Rádio de Cristal Clássico** (Recompensa da Side Quest 1) | `placeholder` | `MIT / Procedural Autoral` |
| `bgm_imperio_cinza.wav` | BGM | `4,8 s` (Loop) | Cena 2 (*O Dia em que o Céu Rachou*) e bloqueio imperial | `placeholder` | `MIT / Procedural Autoral` |
| `bgm_combate_costa.wav` | BGM | `4,0 s` (Loop) | Combate contra os Caranguejos-Blindados na Praia dos Rochedos | `placeholder` | `MIT / Procedural Autoral` |
| `bgm_chefe_blindado_mk1.wav` | BGM | `4,0 s` (Loop) | Combate de chefe contra o **Blindado Imperial MK-I** no Viaduto | `placeholder` | `MIT / Procedural Autoral` |
| `bgm_fogueira_mirante.wav` | BGM | `6,4 s` (Loop) | Acampamento noturno **Na Fogueira** no Mirante da Costa | `placeholder` | `MIT / Procedural Autoral` |
| `bgm_amanhecer_estrada.wav` | BGM | `4,8 s` (Loop) | Gancho do amanhecer rumo ao Cânion Vento Rubro e Fim da Demo | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_ui_move.wav` | SFX | `0,05 s` | Navegação de foco em menus e barra CTB | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_ui_confirm.wav` | SFX | `0,12 s` | Confirmação de comando, interação e avanço de diálogo | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_ui_cancel.wav` | SFX | `0,12 s` | Voltar submenu / tentativa de fuga bloqueada | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_type_blip.wav` | SFX | `0,045 s` | Blip suave de digitação na caixa de diálogo | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_battle_stinger.wav` | SFX | `0,42 s` | *Stinger* de transição *seamless* Exploração → Combate | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_sword_astral.wav` | SFX | `0,20 s` | Golpe da *Espada Astral* de Kael | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_warp_lightning.wav` | SFX | `0,24 s` | Arremesso e teleporte do *Passo Relâmpago* | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_shield_slam.wav` | SFX | `0,28 s` | Impacto e fincada do *Escudo-Martelo Titã* de Bram | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_cannon_solar.wav` | SFX | `0,30 s` | Disparo da *Chave-Canhão Solar* de Lina / mísseis | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_wind_dagger.wav` | SFX | `0,18 s` | Cortes de vento e gelo das *Adagas-Pêndulo* de Téo | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_combo_relampago.wav` | SFX | `0,62 s` | Impacto clímax da Técnica Combinada *Relâmpago da Muralha* | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_camera_shutter.wav` | SFX | `0,14 s` | Obturador/flash da *Câmera Instantânea* de Lina na fogueira | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_engine_sputter.wav` | SFX | `0,45 s` | Engasgo e suspiro azulado do motor na subida da Rodovia Costeira | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_engine_roar.wav` | SFX | `0,52 s` | Ronco de partida do motor de mana solar do **Grifo Azul** | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_radio_static.wav` | SFX | `0,30 s` | Chiado estático na mensagem urgente de rádio do Rei Régulo | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_campfire_cook.wav` | SFX | `0,38 s` | Fervura na panela de ferro ao cozinhar o *Ensopado Dourado* | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_radar_beep.wav` | SFX | `0,18 s` | Bip do radar de Lina captando o eco no Cânion Vento Rubro | `placeholder` | `MIT / Procedural Autoral` |
| `sfx_push_heave.wav` | SFX | `0,22 s` | Impulso coletivo no minigame de empurrar o **Grifo Azul** | `placeholder` | `MIT / Procedural Autoral` |

*(Total da seção: 26 arquivos `.wav`).*
