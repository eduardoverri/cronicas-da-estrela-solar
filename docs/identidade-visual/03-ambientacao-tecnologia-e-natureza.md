# Bíblia de Ambientação — Tecnonatureza Solarpunk, Eras e Direção Visual (32 PPU)

> **Documento Canônico de Ambientação & Cenários (Referência Oficial de Arte de Mundo)**  
> **Projeto:** [*Crônicas da Estrada Solar*](../../historia/00-biblia-do-mundo-e-personagens.md)  
> **Base Técnica:** [Pipeline de Arte 3D Retrô, Pixel Art & Shaders (HD-2D / 32 PPU)](../stack-tecnologica/02-pipeline-arte-retro-3d-e-shaders.md)  
> **Objetivo:** Definir a linguagem visual onde **alta tecnologia** e **natureza viva** coexistem em cada quadro HD-2D de **Solária**, estabelecendo diretrizes de arquitetura, ecologia, *Color Scripts* por era, iluminação, materiais PBR/ORM e catálogo modular `32 PPU` para **Crocotile 3D v2.7.5** e **Blockbench v5.2.4**.

---

## 1. Linguagem Arquitetônica & Ecológica: "Tecnonatureza Solarpunk"

Em **Solária**, a tecnologia nunca foi pensada para substituir a paisagem — ela **cresce junto com a geografia**. Inspirada no encontro entre o urbanismo solarpunk, engenharia neo-Edo e cenários clássicos de estrada (*Final Fantasy XV* + *Chrono Trigger*), a estética ambiental do jogo parte de uma regra visual inegociável: **toda estrutura tecnológica precisa mostrar sinais visíveis de integração orgânica (ou de conflito direto, no caso do Império de Cinza)**.

### 1.1. Os 5 Pilares da Tecnonatureza em Cena

| Elemento Tecnológico | Elemento Natural Entrelaçado | Leitura Visual em Diorama HD-2D (`FOV 28°`) |
| :--- | :--- | :--- |
| **Rodovias Elevadas de *Aerobronze*** | **Raízes Gigantes & Falésias Costeiras** | Viadutos curvos de liga dourado-acobreada apoiam-se em arcos de pedra calcária e troncos milenares, deixando cachoeiras passarem sob os vãos da pista. |
| **Pilares Solares em Forma de *Torii*** | **Bambuzais & Flores Solares** | Portais *torii* com placas fotovoltaicas de cristal âmbar e runas condutoras funcionam como postes de energia da **Grande Estrada Real**; trepadeiras e flores solares se enrolam nos pés de pedra. |
| **Turbinas Hidro-Cronais** | **Cachoeiras, Rios & Correntes Marítimas** | Rodas d'água e rotores verticais translúcidos giram dentro de quedas d'água naturais, gerando energia limpa sem barrar o curso dos peixes nem a espuma pixelizada (`step(0.55, foam_mask)`). |
| **Cabos de Fibra de Cristal** | **Musgo, Cipós & Copas de Árvores** | Linhas suspensas de transmissão luminosa correm entre copas e postes de madeira tratada, servindo de apoio para ninhos de pássaros e bromélias pendentes. |
| **Hologramas & Painéis de Tráfego** | **Brisa Marinha, Poeira Dourada & Névoa** | Projeções translúcidas ciano-âmbar flutuam sobre placas de madeira entalhada e marcos de pedra, com *dithering* sutil e granulação pixel-art para nunca parecerem plástico moderno estéril. |

### 1.2. Contraste Ideológico: Solarpunk vs. Brutalismo do Império de Cinza

A narrativa visual das três eras se apoia no contraste imediato entre dois modos de construir o mundo:

- **Solária Livre (Tecnonatureza / Solarpunk):** curvas suaves, madeira laqueada, pedra clara, *aerobronze* quente, cristais solares expostos, telhados inclinados com jardins verticais, sombra filtrada por folhas e água cristalina. A arquitetura **acompanha o relevo**.
- **Império de Cinza (Brutalismo Industrial de Vesper):** blocos monolíticos de aço chumbo e concreto fosco, ângulos retos agressivos de 90°, tubulações que drenam calor do solo, holofotes frios branco-azulados e antenas que perfuram a paisagem sem respeitar árvores ou rios. A arquitetura **esmagadora ignora o relevo**.

### 1.3. Composição de Camadas no Diorama HD-2D

Para que a coexistência de tecnologia e natureza respire dentro da câmera de diorama (`FOV 28°`, `Pitch 32°` em exploração e `26°` em combate, distância `18–20 m`), todo cenário é montado em **4 planos de profundidade**:
1. **Primeiro Plano (*Foreground* `< 12 m`):** galhos com flores solares, cabos de fibra de cristal e beirais de *torii* com leve *Tilt-Shift DOF* e **Bayer 4×4 Dithered Alpha** automático quando cruzam na frente do quarteto.
2. **Plano Jogável (`14–22 m`):** pista da estrada, calçadas de pedra, pontes de *aerobronze*, oficinas e vegetação rasteira com *Vertex Color R* animado pelo vento.
3. **Plano Médio (`22–35 m`):** fachadas verticais, turbinas hidro-cronais, copas da **Árvore-Farol** e paredões de cânion ou falésia.
4. **Horizonte (*Skyline* `> 35 m`):** oceano, cordilheiras, pilares de luz das **Fendas Temporais** ou a silhueta distante da **Torre do Eclipse** / **Pico da Eternidade**.

---

## 2. Detalhamento Visual das 3 Eras + Zona Final

Seguindo a regra *"A Semente e a Árvore"*, os mesmos pontos geográficos de Solária reaparecem em eras distintas para que o jogador **leia a passagem do tempo diretamente no cenário**, sem depender de textos longos.

### 2.1. Passado Ancestral (Ano 400 — Era dos Forjadores)

**Tema Visual:** *Alta tecnologia bio-forjada em berço de selva intocada.*  
Neste período, a **Grande Estrada Real** ainda é uma trilha antiga de terra batida e lajes brancas, e os **Ferreiros do Sol** (liderados pela **Mestra Lyra**) forjam o *aerobronze* em harmonia com a floresta.

- **Floresta Esmeralda:**
  - Mata fechada de copas altas, troncos cobertos de musgo espesso e feixes de luz solar (*god rays*) atravessando a folhagem.
  - **Tecnologia integrada:** totens *torii* primitivos de pedra branca com núcleos de cristal bruto guiando os primeiros viajantes por trilhas de raízes entrelaçadas; pequenas rodas d'água de madeira e cobre nos riachos.
- **Bosque da Árvore-Mãe:**
  - Clareira circular sagrada com nascente de água pura azul-esverdeada e flores solares bioluminescentes.
  - No centro, o solo fértil onde o **Broto da Árvore-Farol** é protegido e replantado pelo grupo — cercado por anéis de pedra rúnica que canalizam a mana da terra.
- **Cidadela-Forja de Solis:**
  - Construída diretamente dentro das paredes de um cânion verdejante com cachoeiras térmicas.
  - **Arquitetura:** terraços brancos escalonados, grandes foles movidos por turbinas de água, bigornas monumentais de *aerobronze* incandescente e rampas inclinadas usadas como pistas de lançamento. Faíscas *stepped* a 12 FPS sobem pelo ar misturadas a folhas verdes.
- **Santuário da Primeira Estrada:**
  - Ilha flutuante ancestral nas nuvens (acessível no Ato 3 com o **Modo Voo "Asas do Tempo"**), sustentada por cristais solares brutos e raízes aéreas petrificadas.
  - Pisos de mármore branco com frisos dourados intactos, arcos *torii* celestiais sem fios elétricos (energia pura por ressonância) e horizonte limpo acima do mar de nuvens.

### 2.2. Presente Solar (Ano 1000 — Era das Estradas)

**Tema Visual:** *Auge solarpunk urbano-natural rasgado pela invasão brutalista do Império de Cinza.*  
É a era natal de Kael, Bram, Lina e Téo: estradas pavimentadas, oficinas vibrantes e cidades costeiras luminosas sob ameaça mecânica.

- **Porto Alvorada:**
  - Capital marítima em anfiteatro voltada para o mar turquesa. Telhados de cerâmica azul-índigo e cobre esverdeado, passarelas elevadas com bondes solares, docas de madeira clara e torres-farol brancas com anéis de cristal.
  - Jardins suspensos nos terraços e buganvílias douradas caindo sobre muros de pedra clara.
- **Rodovia Costeira do Sol (incluindo *Oficina do Mestre Dario* e *Praia dos Rochedos*):**
  - Pista de asfalto mineral claro emoldurada por guard-rails de *aerobronze*, painéis solares curvos inclinados para o oceano e postes *torii* com placas holográficas de quilometragem.
  - De um lado, falésias alaranjadas com gramíneas ao vento; do outro, água cristalina com espuma pixel-art batendo nos rochedos. A **Oficina do Mestre Dario** mistura garagem retrô-mecânica (elevadores hidráulicos, letreiro luminoso, ferramentas penduradas) com um pátio aberto sombreado por uma figueira costeira.
- **Vila Parada do Vento:**
  - Posto-vilarejo de beira de estrada em estilo *road-trip* neo-Edo: estalagem de madeira com lanternas solares, bomba de recarga de mana solar para veículos, cata-ventos eólicos coloridos no topo dos telhados e varais de pimentas-solares secando ao sol.
- **Cânion Vento Rubro:**
  - Desfiladeiro de arenito terracota e ocre cortado por pontes antigas que **piscam em *flicker* temporal** entre ruína de 600 anos e passarela restaurada.
  - Vegetação árida resistente (cactos floridos, arbustos secos) e grutas cristalinas com veios luminosos expostos nas paredes de rocha.
- **Represa Relógio:**
  - Megaestrutura hidráulica onde enormes engrenagens de latão e turbinas hidro-cronais controlam o fluxo do lago norte.
  - **Contraste em cena:** metade da represa exibe o acabamento clássico de Solária (pedra clara e bronze); a outra metade está tomada por andaimes cinzentos, holofotes frios e cabos pesados do **Império de Cinza**.
- **Ponte Viva da Árvore-Farol:**
  - Marco visual do efeito *causa e efeito*: onde antes havia apenas um vale intransponível, o broto salvo no Ano 400 ergue-se agora como uma árvore colossal de 600 anos.
  - Suas raízes luminosas entrelaçam-se a passarelas suspensas de *aerobronze* e plataformas naturais de casca dourada, formando uma rodovia orgânica viva acima das nuvens baixas.
- **Torre do Eclipse:**
  - Fortaleza aérea e terrestre do **Chanceler Vesper**. Puro brutalismo industrial: placas de aço escovado escuro, geometria piramidal invertida, colunas hexagonais sem nenhuma planta, fumaça densa e iluminação fria ciano-chumbo que apaga o azul do céu ao redor.

### 2.3. Futuro Silencioso (Ano 1400 — Era das Cinzas)

**Tema Visual:** *Megastruturas tecnológicas soterradas por cinza e gelo + milagre bioluminescente no Domo-Farol.*  
Sem o calor do **Coração Solar**, o mundo entra num crepúsculo parado: neve de cinzas prateadas cai devagar em 12 FPS sobre um mar congelado e cidades silenciosas.

- **Ruínas Congeladas de Porto Alvorada (e *Guarita Congelada*):**
  - Os mesmos viadutos e torres da Rodovia Costeira aparecem tombados, partidos ao meio e cobertos por dunas de cinza compacta e estalactites de gelo pálido.
  - Placas enferrujadas semi-enterradas, carcaças de autômatos antigos e postes *torii* apagados criam forte reconhecimento emocional imediato.
- **Domo-Farol Esperança (e *Jardim do Domo-Farol Esperança*):**
  - Abrigo subterrâneo e semienterrado sob uma cúpula geodésica de vidro espesso e ferro rebitado, banhado por **luz âmbar quente de fornalhas solares**.
  - Antes do Capítulo 5/7: estufas metálicas modestas com lâmpadas de cultivo lutando para manter raízes comestíveis vivas.
  - **Após salvar a Árvore-Farol no Ano 400:** raízes milenares envolvem toda a cúpula externa como um escudo vivo, fazendo brotar musgo verde-esmeralda, flores bioluminescentes e o primeiro jardim aberto no meio das cinzas.
- **Santuário das Horas:**
  - Complexo cronométrico subterrâneo de precisão extrema: anéis concêntricos de aço escuro e cristal congelado, relógios gigantes com ponteiros imóveis e poeira prateada em suspensão, iluminados apenas por feixes frios vindos de fendas no teto.

### 2.4. Pico da Eternidade (Zona Final — Capítulos 8 e 9)

- **Arquitetura de Convergência Fragmentada:** cidadela flutuante acima das tempestades onde **plataformas de três eras orbitam no mesmo plano 3D**:
  - Fragmentos de templos brancos e raízes vivas do **Ano 400**;
  - Trechos partidos de rodovia de *aerobronze* e faróis do **Ano 1000**;
  - Placas metálicas congeladas e engrenagens paradas do **Ano 1400**.
- A **Sala do Pêndulo Infinito** combina um observatório astronômico gigantesco (anéis de latão dourado girando em torno de um núcleo de cristal) com passarelas flutuantes que alternam de era durante o combate contra **Chanceler Vesper**.
- No **Horizonte da Hora Zero**, o cenário se abre em anéis de cristal e nuvens tempestuosas violeta-douradas ao redor da silhueta colosal do **Cronófago**.

### 2.5. Marcos da Estrada & Acampamento na Fogueira (Assinatura Visual)

Espalhados em pontos estratégicos das três eras, os **Marcos da Estrada** são imediatamente reconhecíveis pela silhueta mesmo à distância:
- **Estrutura Física:** círculo de lajes de pedra rúnica (~`4 m` de diâmetro, `128×128 px` no chão a `32 PPU`) com um **mini-poste *torii* solar** cravado na borda (exibindo um cristal guia quente que indica zona segura).
- **Composição de Cena:** área plana contígua para estacionar o **Grifo Azul** (cujos faróis se apagam suavemente quando o grupo acampa), tronco ou caixotes de madeira para sentar, e o **anel central de fogueira** com a panela de ferro de Téo suspensa em tripé.
- **Mudança por Era:** no Ano 400, o marco é de pedra limpa cercado por samambaias; no Ano 1000, possui placa de sinalização da estrada e lanterna elétrica auxiliar; no Ano 1400, aparece parcialmente coberto de cinzas até a fogueira derreter o gelo ao redor em um raio acolhedor de `5 m`.

---

## 3. Color Scripts (Paletas Hex Oficiais por Era)

Cada era possui uma **tríade de leitura imediata** (Céu/Atmosfera, Terreno/Arquitetura, Destaque Emissivo) para garantir que uma captura de tela de 1 segundo identifique em que época o jogador está.

### 3.1. Passado Ancestral (Ano 400 — Era dos Forjadores)
*Sensação: manhã eterna, pureza vegetal, ouro antigo e pedra calcária.*

| Papel Cromático | Cor | Hex | Uso Principal |
| :--- | :--- | :---: | :--- |
| **Céu / Luz Solar** | Azul Celeste Limpo | `#58B4E8` | Céu aberto, reflexos de rio e *rim light* suave |
| **Vegetação Dominante** | Verde Esmeralda Vivo | `#1E8A4C` | Copas da Floresta Esmeralda, musgos e bambuzais |
| **Sombra Orgânica** | Verde Pinho Profundo | `#0F3D2E` | Oclusão de mata fechada e sombras de folhagem |
| **Arquitetura Base** | Pedra Calcária Clara | `#ECE6D8` | Templos brancos, degraus do Santuário e Solis |
| **Tecnologia Bio-Forjada** | *Aerobronze* Ancestral | `#D49B3B` | Frisos de forja, rodas d'água e totens *torii* |
| **Destaque Emissivo** | Ouro Solar Puro | `#FFE066` | Cristal bruto, faíscas de forja e flores solares |

### 3.2. Presente Solar (Ano 1000 — Era das Estradas)
*Sensação: viagem de verão na costa, energia vibrante vs. aço frio invasor.*

| Papel Cromático | Cor | Hex | Uso Principal |
| :--- | :--- | :---: | :--- |
| **Céu / Mar** | Turquesa Costeiro | `#26B5C9` | Oceano de Porto Alvorada e céu de meio-dia |
| **Estrada & Rochas** | Arenito Vento Rubro | `#D97338` | Penhascos do cânion, acostamentos e terra batida |
| **Asfalto / Pavimento** | Mineral Solar Claro | `#6B7380` | Pista da Grande Estrada Real com faixas douradas |
| **Tech Solarpunk** | Cobre & Laca Azul | `#1D4ED8` | Painéis, postes *torii*, detalhes do **Grifo Azul** |
| **Contraste Imperial** | Aço Cinza-Chumbo | `#2C3038` | Blindados, andaimes da Represa e **Torre do Eclipse** |
| **Destaque Imperial** | Ciano Frio Estéril | `#67E8F9` | Holofotes do Império de Cinza e barreiras cronais |

### 3.3. Futuro Silencioso (Ano 1400 — Era das Cinzas)
*Sensação: inverno perpétuo sem sol, melancolia prateada quebrada pelo calor humano âmbar.*

| Papel Cromático | Cor | Hex | Uso Principal |
| :--- | :--- | :---: | :--- |
| **Céu Imóvel** | Chumbo Tempestuoso | `#272D38` | Nuvens pesadas paradas e neblina distante |
| **Neve de Cinzas** | Prata Pálido | `#CBD5E1` | Depósitos de cinza no chão e partículas caindo |
| **Ruínas & Gelo** | Azul-Noturno Glacial | `#1A2436` | Sombras longas, aço congelado e mar sólido |
| **Calor do Domo-Farol** | Âmbar de Fornalha | `#F59E0B` | Janelas do abrigo, aquecedores e luz de segurança |
| **Milagre Orgânico** | Verde Bioluminescente | `#34D399` | Jardim da Árvore-Farol brotando no Domo (Cap. 7+) |
| **Destaque Emissivo** | Brasa Esperança | `#FF6B35` | Núcleo da fornalha e fogueira sobre a neve |

### 3.4. Pico da Eternidade (Convergência das 3 Eras)
*Sensação: tempestade cósmica de relojoaria onde o tempo se parte.*

| Papel Cromático | Cor | Hex | Uso Principal |
| :--- | :--- | :---: | :--- |
| **Vazio Temporal** | Índigo Astral Escuro | `#141026` | Fundo espacial da cidadela flutuante |
| **Tempestade de Horas** | Violeta Cronal | `#7C3AED` | Raios de distorção e auréola do Cronófago |
| **Relojoaria** | Latão Envelhecido | `#B8860B` | Engrenagens monumentais do Pêndulo Infinito |
| **Energia Unida** | Dourado Alvorada | `#FDE047` | Pilares das Três Centelhas e **Asas do Tempo** |

---

## 4. Guia de Iluminação e Atmosfera (4 Estados Canônicos)

Todas as luzes devem respeitar a leitura limpa dos *clusters* de pixel art (sem *Normal Maps* borrados) e manter `Bloom Threshold >= 1.0` para que apenas pixels emissivos estourem em brilho.

| Estado Atmosférico | Luz Direcional (Sol / Lua) | Luz Ambiente / *Sky* | Neblina (*Fog*) | Regras para Sprites `Dual-Quad` & VFX |
| :--- | :--- | :--- | :--- | :--- |
| **Manhã (Alvorada Costeira)** | Branco-dourado quente (`#FFF3D1`), elevação `38°–45°`, sombras médias e nítidas. | Azul-celeste suave (`#8FD3F4`), intensidade moderada para sombras nunca ficarem pretas. | Neblina leve azulada distante (`> 32 m`), preservando contraste do primeiro plano. | `SpriteShadowCaster` projeta silhueta diagonal limpa; brisa leve (`Vertex Color R`) em copas e gramas. |
| **Pôr do Sol (Hora Dourada na Estrada)** | Laranja-ouro intenso (`#FF9E44`), elevação baixa `14°–22°`, sombras longas dramáticas. | Violeta-rosado suave (`#7A4988`) preenchendo o lado oposto à luz. | Névoa dourada baixa (`#FBBF24` a 15%) nas fendas dos cânions e horizonte do mar. | *Rim light* quente nos contornos do quarteto e do **Grifo Azul**; faróis de cristal ligam com `HDR 2.5`. |
| **Fogueira (Marcos da Estrada)** | Luz direcional noturna azul-prateada baixa (`#3B4C73`, elevação `55°`) ou desligada em grutas. | Azul-noite profundo (`#162038`) para isolar o acampamento como ilha de calor. | Escurecimento radial suave além de `12 m` do Marco da Estrada. | **Luz Pontual da Fogueira** (`#FF7B29`, alcance `6,5 m`, leve *flicker* senoidal de 6–8 Hz) banha rostos e panela; sombras radiais suaves nos pés. |
| **Fenda Temporal (Portal Ativo)** | Redução global (*dimmer*) de `25%` na luz ambiente próxima ao vórtice (`raio 8 m`). | Contraste frio ciano/violeta dependendo da era de destino. | Distorção térmica sutil + partículas *stepped* a `12–15 FPS` em espiral. | Núcleo da ampulheta em `HDR 4.5–6.0` (azul `#38BDF8` + dourado `#FACC15` no Passado/Presente; prata `#E2E8F0` no Futuro). |

---

## 5. Tabela de Materiais PBR / ORM (`32 PPU`)

Seguindo o padrão técnico do projeto:
- Texturas **`Albedo`** e **`Emission`**: importadas como **`sRGB = On`**.
- Texturas **`Normal`** (estilo *pixel-beveled* `1–2 px`, orientação `Y+` para Godot/Blender) e **`ORM`** (`R = Ambient Occlusion`, `G = Roughness`, `B = Metallic`): importadas como **`Linear / Non-Color (sRGB = Off)`**.
- **Regra anti-plástico:** nenhum material orgânico ou pedra seca pode ter `Roughness < 0.75`.

| Material de Cenário | Era Principal | `Roughness (G)` | `Metallic (B)` | `Emission (sRGB / HDR)` | Comportamento Visual na Cena |
| :--- | :--- | :---: | :---: | :--- | :--- |
| **Solo, Grama, Musgo & Neve de Cinzas** | Todas | `0.90 – 1.00` | `0.00` | `0` (exceto musgo do Domo: `#10B981` a `1.5`) | 100% fosco; preserva a cor pura da pixel art sem reflexo especular branco. |
| **Madeira de Oficinas & Tronco da Árvore-Farol** | 400 / 1000 | `0.85 – 0.92` | `0.00` | `0` (veios dourados da Árvore-Farol: `#FBBF24` a `2.2`) | Textura quente e seca; os veios da Árvore-Farol guiam o olhar pela ponte viva. |
| **Pedra Branca Ancestral & Arenito** | 400 / 1000 | `0.78 – 0.85` | `0.00` | `0` | Chanfros *pixel-snapped* captam luz lateral da manhã/pôr do sol. |
| **Asfalto Mineral da Grande Estrada** | 1000 | `0.72 – 0.82` | `0.00` | Faixas guia laterais: `#F59E0B` a `1.8` | Leve resposta direcional sob os faróis do **Grifo Azul** à noite. |
| **Poças de Chuva & Água Rasa Costeira** | 400 / 1000 | `0.12 – 0.22` | `0.00` | `0` | Espelha o céu, postes *torii* e golpes elétricos com nitidez de pixel. |
| ***Aerobronze* (Viadutos, Pilares, Forja)** | 400 / 1000 | `0.28 – 0.40` | `1.00` | Runas opcionais: `#FFE066` a `3.0` | Brilho metálico quente colorido pelo albedo dourado-acobreado. |
| **Aço Brutalista do Império de Cinza** | 1000 / 1400 | `0.38 – 0.50` | `0.90 – 1.00` | Frestas frias: `#67E8F9` a `2.5` | Reflexo frio e duro; contrasta imediatamente com o bronze quente de Solária. |
| **Vidro Polarizado / Painéis Solares** | 1000 / 1400 | `0.08 – 0.18` | `0.10` | `0` (células ativas: `#38BDF8` a `1.6`) | Reflexo especular alto para leitura imediata de tecnologia limpa. |
| **Cristais do Coração Solar & Fendas** | Todas | `0.10 – 0.20` | `0.00` | `#FFD166` / `#38BDF8` a `3.5 – 6.0` | Gatilho principal de *Bloom* HDR e iluminação indireta (GI) no piso ao redor. |

---

## 6. Catálogo Modular de Props & Tiles (`32 PPU`)

Toda peça abaixo segue estritamente a escala **`32 PPU` (`32 pixels = 1,00 metro`, `1 texel = 3,125 cm`)**, com margem anti-*bleeding* de `2 px` nos atlas e vértices UV travados em grade (`Round to Pixels > Corner`).

### 6.1. Módulos de Arquitetura e Terreno — **Crocotile 3D v2.7.5**

| ID do Módulo | Descrição | Dimensão 3D (m) | Tile 2D (px) | Notas de Construção & *Vertex Color* |
| :--- | :--- | :---: | :---: | :--- |
| `TILE_ROAD_01` | Faixa reta da **Grande Estrada Real** (asfalto + guia *aerobronze*) | `2,0 × 2,0 m` | `64 × 64 px` | Variante limpa (1000) e variante rachada/coberta de cinza (1400) via *Texture Blending*. |
| `TILE_ROAD_CURVE` | Curva suave `90°` de viaduto elevado | `4,0 × 4,0 m` | `128 × 128 px` | Arcos inferiores vazados para deixar cachoeiras e raízes passarem por baixo. |
| `TILE_TRAIL_400` | Trilha ancestral de terra batida e lajes brancas | `1,0 × 1,0 m` | `32 × 32 px` | Bordas com musgo; encaixe modular na **Floresta Esmeralda**. |
| `TILE_CLIFF_WALL` | Paredão modular de falésia / cânion (`2 m` altura) | `1,0 × 2,0 m` | `32 × 64 px` | Paleta intercambiável por atlas: calcário verde (400), ocre rubro (1000), gelo cinza (1400). |
| `TILE_WATER_EDGE` | Margem rasa de rio/praia para *Depth-Buffer Foam* | `1,0 × 1,0 m` | `32 × 32 px` | Malha subdividida para shader de água híbrida com espuma `step(0.55, foam_mask)`. |
| `TILE_LIVING_BRIDGE` | Tabuleiro orgânico da **Ponte Viva da Árvore-Farol** | `2,0 × 2,0 m` | `64 × 64 px` | Casca dourada entrelaçada a corrimãos de *aerobronze* e veios emissivos. |
| `TILE_IMP_WALL` | Painel brutalista modular da **Torre do Eclipse** | `2,0 × 3,0 m` | `64 × 96 px` | Chanfros rígidos 90°, rebites escuros e friso emissivo ciano frio. |

### 6.2. Props Modulares — **Blockbench v5.2.4**

| ID do Prop | Descrição | Dimensão 3D (L×P×A) | Área UV (`32 PPU`) | Comportamento / Canal Especial |
| :--- | :--- | :---: | :---: | :--- |
| `PROP_TORII_SOLAR` | Pilar solar em forma de *torii* com painel fotovoltaico e fio de cristal | `2,5 × 0,5 × 3,0 m` | `80 × 96 px` (frente) | *Emission* nos cristais guia (`HDR 2.5`); encaixa sobre a calçada da estrada. |
| `PROP_HYDRO_TURBINE` | Turbina hidro-cronal vertical de *aerobronze* | `1,5 × 1,5 × 2,5 m` | `48 × 80 px` | Pivô central no eixo Y para rotação contínua suave junto às cachoeiras. |
| `PROP_CAMP_MARCO` | **Marco da Estrada** (círculo de pedra + mini-*torii* + anel de fogueira) | `4,0 × 4,0 × 1,5 m` | `128 × 128 px` (base) | Inclui *Point Light* acoplada (`#FF7B29`) + flipbook de fogo `12 FPS`. |
| `PROP_CAMP_POT` | Panela de ferro e tripé culinário do Téo | `0,75 × 0,75 × 1,0 m` | `24 × 32 px` | Ativado apenas durante cenas **Na Fogueira**; fumaça *stepped* em partículas. |
| `PROP_SOLAR_FLOWER` | Tufo de flores solares e samambaia gigante | `1,0 × 1,0 × 1,0 m` | `32 × 32 px` | `Vertex Color R = 1.0` nas pontas das pétalas para balanço orgânico no vento. |
| `PROP_CRYSTAL_CABLE` | Poste de madeira/bronze com cabo de fibra de cristal e cipós | `0,5 × 0,5 × 3,5 m` | `16 × 112 px` | Catenária feita por *spline* no Blockbench com *Emission* pulsante suave. |
| `PROP_HOLO_SIGN` | Placa de parada de estrada com holograma pixelado flutuante | `1,0 × 0,5 × 2,0 m` | `32 × 64 px` | Plano do holograma usa *alpha cutout* + leve *scanline* sem *blur*. |
| `PROP_TIME_RIFT` | **Fenda Temporal** (ampulheta de energia flutuante) | `2,0 × 0,5 × 3,0 m` | `64 × 96 px` | *Camera-facing* ou *Y-billboard* com `HDR 5.0` e anéis orbitais 3D. |
| `PROP_DOME_HEATER` | Aquecedor solar âmbar do **Domo-Farol Esperança** | `1,5 × 1,5 × 2,0 m` | `48 × 64 px` | Grade metálica escura + núcleo emissivo `#F59E0B` (`HDR 3.5`) derretendo cinzas. |

---

## 7. Checklist de Coerência Visual Antes de Fechar Qualquer Cenário

- [ ] **Coexistência visível:** há pelo menos um elemento tecnológico e um elemento natural interagindo fisicamente no mesmo enquadramento da câmera (`FOV 28°`)?
- [ ] **Leitura de Era em 1 segundo:** o *Color Script* da cena bate exatamente com a paleta do Ano 400, 1000, 1400 ou Pico da Eternidade?
- [ ] **Escala `32 PPU` intacta:** nenhum prop do Blockbench ou módulo do Crocotile 3D foi reescalado arbitrariamente na engine?
- [ ] **Materiais ORM corretos:** superfícies orgânicas e pedras secas permanecem foscas (`Roughness >= 0.75`), reservando brilho para água, poças, cristais e metais?
- [ ] **Marco da Estrada completo:** todo ponto de acampamento tem espaço livre para o **Grifo Azul**, luz quente da fogueira e contraste acolhedor contra a noite ou as cinzas?
