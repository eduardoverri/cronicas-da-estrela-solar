# Parte 1 — Game Engines e Pipeline de Iluminação Moderna para RPGs HD-2D (Panorama Dezembro de 2026)

> **Escopo deste documento:** Análise técnica de motores de jogo, pipelines de renderização em tempo real, iluminação global, sombras 3D em sprites 2D, pós-processamento cinematográfico e estratégia multiplataforma (PC, Steam Deck, Nintendo Switch / Switch 2, PS5 e Xbox Series X|S) para o desenvolvimento de **RPGs de turno com estética retrô em cenários 3D (HD-2D / 2.5D Pixel-in-3D)** no mercado atual (**dezembro de 2026**).

---

## 1. O Que Define a Estética "Retrô 3D + Iluminação Moderna" (HD-2D / 2.5D Moderno)

Popularizada originalmente pela Team Asano / Square Enix (*Octopath Traveler I & II*, *Triangle Strategy*, *Live A Live*, *Dragon Quest III HD-2D Remake* e *Dragon Quest I & II HD-2D Remake*) e expandida com identidades próprias por estúdios AA e independentes (*Star Ocean: The Second Story R*, *Wandering Sword*, *Eiyuden Chronicle: Hundred Heroes*, *Cassette Beasts*), a estética **HD-2D** (ou **2.5D Pixel-in-3D**) não é um mero filtro retrô aplicado sobre um jogo 2D. Trata-se de uma **arquitetura híbrida tridimensional de fato**, onde ativos de baixa resolução aparente habitam um palco 3D governado por física de luz moderna.

Em vez de esconder a pixel art sob efeitos modernos ou tentar imitar as limitações de hardware de 16/32 bits, o estilo celebra o contraste deliberado entre **abstração artesanal (texels nítidos)** e **realismo atmosférico (transporte de luz fisicamente plausível)**.

### 1.1. A Arquitetura Visual em Camadas

Um quadro renderizado em um RPG HD-2D moderno resulta da composição sincronizada de seis elementos técnicos:

1. **Sprites 2D *Billboard* em Espaço 3D (`Alpha Cutout`):** Personagens, NPCs, monstros e elementos orgânicos pontuais (arbustos, placas, fogueiras) são planos 2D com texturas em pixel art filtradas em modo *Nearest-Neighbor* (ou *Sharp Bilinear* anti-tremor), posicionados em coordenadas `(X, Y, Z)` reais e orientados em direção à câmera (geralmente com rotação travada apenas no eixo vertical Y ou paralelos ao plano da lente).
2. **Geometria 3D *Low/Mid-Poly* Texturizada em Pixel Art:** Terrenos, falésias, pontes, arquitetura urbana e interiores são malhas poligonais 3D reais revestidas por *tilesets* e texturas pixeladas com densidade de pixels por metro (*Texel Density* / PPU) rigorosamente alinhada à escala dos sprites 2D — tema aprofundado matematicamente na Parte 2 deste guia.
3. **Materiais PBR Estilizados sobre Pixel Art:** Tanto o cenário 3D quanto os próprios sprites 2D deixam de ser "adesivos chapados" (*unlit*) e passam a responder a shaders *Lit* alimentados por mapas auxiliares pixelados: **Normal Maps** (relevo direcional ao receber luz de tochas ou magias), **Roughness/Specular Maps** (reflexo úmido em paralelepípedos, lâminas metálicas e água) e **Emission Maps** (cristais, janelas acesas à noite, runas e faróis).
4. **Iluminação Global (GI) e Sombras 3D Dinâmicas:** A luz do sol ou da lua não apenas ilumina diretamente as superfícies, mas rebate indiretamente a cor do ambiente (ex.: o calor alaranjado de um cânion ou o brilho azulado de uma caverna cristalina tingindo suavemente as áreas de sombra), enquanto personagens 2D projetam e recebem sombras tridimensionais coerentes sobre escadas, paredes e desníveis.
5. **Atmosfera Volumétrica e Pós-Processamento HDR:** Neblina volumétrica (*Volumetric Fog*), feixes de luz direcionais (*God Rays / Light Shafts*), partículas 3D misturadas a *flipbooks* 2D e **Bloom HDR** calibrado criam separação imediata entre primeiro plano, plano médio jogável e horizonte.
6. **Câmera de Diorama com *Tilt-Shift* Bokeh Depth of Field (DOF):** O elemento que sela a sensação de "maquete viva". Combinando distância focal estreita (`FOV 25°–35°`) com desfoque de profundidade de campo tanto no primeiro plano extremo (*Near Blur*) quanto no fundo distante (*Far Blur*), o renderizador isola nitidamente a faixa onde o grupo explora ou luta em turnos — acompanhado por uma camada final de **UI/HUD em alta resolução vetorial limpa**, garantindo legibilidade impecável de textos e menus de turno sobre a arte pixelada.

```mermaid
flowchart LR
    subgraph Cena3D["Palco 3D Híbrido (Coordenadas Reais)"]
        A["Geometria 3D Low/Mid-Poly"]
        B["Sprites 2D Billboard (Alpha Cutout)"]
        C["Mapas PBR Pixelados (Albedo + Normal + Emission)"]
    end

    subgraph Luz["Transporte de Luz & Profundidade"]
        D["Luzes Direcionais + Pontuais Dinâmicas"]
        E["Shadow Pass (Proxies / Double-Sided)"]
        F["Global Illumination (GI / Probes)"]
        G["Volumetric Fog & God Rays"]
    end

    subgraph Post["Pós-Processamento HDR & Câmera"]
        H["Tilt-Shift Bokeh DOF (Near + Far Blur)"]
        I["HDR Bloom Seletivo + Tonemapping (AgX / ACES)"]
        J["UI / Tipografia Nítida em Alta Resolução"]
    end

    A --> D
    B --> E
    C --> D
    D --> F
    E --> F
    F --> G
    G --> H
    H --> I
    I --> J
```

---

## 2. Análise Profunda das 3 Grandes Engines em 2026

Em **dezembro de 2026**, o ecossistema de motores capazes de entregar HD-2D comercial com alto desempenho consolidou avanços decisivos: o amadurecimento da linha **Godot 4.6–4.8** (incluindo física Jolt padrão, tonemapping AgX e a doação histórica da tecnologia de consoles da W4 Games à Godot Foundation), o encerramento do ciclo da geração Unity 6 com a **Unity 6.7 LTS** (trazendo *Forward+*, *Render Graph*, *Adaptive Probe Volumes* e *Surface Cache GI* ao URP, sem qualquer taxa por instalação) e a maturidade máxima da geração UE5 nas versões **Unreal Engine 5.8 e 5.9** (com *MegaLights* pronto para produção e perfil leve de *Lumen* mirando 60 FPS em portáteis modernos como o Nintendo Switch 2).

Abaixo está a radiografia técnica e comercial de cada engine para construir um RPG de turno HD-2D hoje.

---

### 2.1. Godot Engine (Série 4.6 → 4.8 Stable)

- **Versão Recomendada (Dezembro de 2026):** **Godot 4.8 Stable** (lançada em 10 de dezembro de 2026, codinome *"Putting all the pieces together"*), ou **Godot 4.7.2 Stable** (junho/agosto de 2026, *"Lights, Camera, Action!"*) para equipes que preferem iniciar sobre uma subversão já maturada por meses de *patches* em produção. Ambas herdam os marcos da **Godot 4.6** (janeiro de 2026), que tornou o **Jolt Physics** o motor de física 3D nativo padrão.
- **Referência Comercial Notável em 2.5D Pixel-in-3D:** *Cassette Beasts* (Bytten Studio) provou comercialmente a viabilidade de RPGs de turno 2.5D com sprites em mundo 3D na Godot em PC e consoles, pavimentando um fluxo que na linha 4.7/4.8 ficou drasticamente mais poderoso.

#### Pipeline de Renderização Exato a Configurar
- **Renderizador Principal:** **`Forward+`** (baseado em Vulkan 1.2+, Direct3D 12 no Windows/Xbox e Metal nativo no macOS/iOS). É obrigatório para destravar *Clustered Forward Lighting* (dezenas de luzes dinâmicas sem custo proibitivo por malha), **Volumetric Fog**, **SDFGI / VoxelGI** e filtros avançados de **Depth of Field**.
- **Fallback Portátil (Opcional):** O renderizador **`Mobile`** compartilha a mesma base moderna, suporta `CameraAttributesPractical` (DOF) e *LightmapGI*, mas dispensa *Volumetric Fog* e *SDFGI* — útil apenas se o jogo também mirar celulares intermediários. Para PC, Steam Deck e Nintendo Switch 2, mantenha **`Forward+`** com escalonamento de qualidade.
- **Destaque de 2026 para Pixel Art 3D:** Desde o ciclo **4.7/4.8**, a Godot oferece suporte nativo aprimorado a escalonamento *nearest-neighbor* para *viewports* 3D, saída **HDR** e o nó **`Trail3D`** (introduzido na 4.8, excelente para rastros de espadas e projéteis mágicos em combates de turno).

#### Como Lida com `Sprite3D` / Billboards e Sombras 3D Reais
A Godot possui nós cidadãos de primeira classe para HD-2D: **`Sprite3D`** e **`AnimatedSprite3D`** (ambos herdeiros de `SpriteBase3D` e `GeometryInstance3D`).
- **Configuração Obrigatória de Recorte e Profundidade:** Por padrão, `Sprite3D` vem com `Alpha Cut = Disabled` e `Shaded = Off`. Para HD-2D com iluminação moderna, você **deve** alterar:
  1. `Flags > Shaded = On` (permite que o sprite receba luzes 3D, sombras e GI) e `Texture > Filter = Nearest` (no material ou *override*).
  2. `Flags > Alpha Cut = Discard` (`ALPHA_CUT_DISCARD`, com `Alpha Scissor Threshold` em `~0.5`). Isso descarta pixels transparentes e força o sprite a **escrever no Depth Buffer (Z-Buffer)**. Sem isso, o sprite sofre erros graves de ordenação de transparência (*alpha sorting*) contra água/partículas e não interage corretamente com o desfoque de *Depth of Field* nem com SSAO.
  3. `GeometryInstance3D > Cast Shadow = Double-Sided` (ou `On` com `Double Sided = true`).
- **Customização Avançada (Normal Maps + Shaders):** Para adicionar *Normal Maps*, *Emission* e filtragem *Sharp Bilinear* anti-shimmering a um `AnimatedSprite3D`, atribua um `StandardMaterial3D` ou `ShaderMaterial` customizado na propriedade `GeometryInstance3D > Material Override` (lendo a textura do frame ativo ou dirigindo coordenadas UV de um *sprite atlas* via `AnimationPlayer`).

#### Iluminação Global e Pós-Processamento
- **Opções de GI:**
  - **`VoxelGI`:** A melhor escolha para vilarejos murados, interiores, forjas e *dungeons* de RPG em Godot 4.8. Gera rebatimento indireto dinâmico em tempo real com alta fidelidade local e reflexos suaves, reagindo à abertura de portas ou explosões mágicas.
  - **`SDFGI` (Signed Distance Field GI):** Solução em tempo real com zero *baking* para mapas abertos extensos (*overworld* e estradas). Exige ajuste cuidadoso de cascatas para evitar *light leaking* em paredes finas (enquanto a arquitetura sucessora **HDDAGI** segue como evolução de engenharia de longo prazo do motor).
  - **`LightmapGI`:** GI assada na GPU com probes dinâmicas (`LightmapProbe`) para iluminar os personagens `Sprite3D` em movimento — ideal para cravar 60 FPS estáveis em hardware portátil de baixo consumo.
- **Pós-Processamento (`WorldEnvironment` + `CameraAttributesPractical`):**
  - **Tonemapper `AgX`** (consolidado e refinado até a 4.8 ao lado de `ACES` e `Filmic`): preserva a matiz das cores saturadas da pixel art mesmo sob luzes intensas, evitando o esbranquiçamento excessivo típico do ACES padrão.
  - **Bokeh DOF:** Configurado via recurso **`CameraAttributesPractical`** acoplado à `Camera3D`, combinando `DOF Blur Near` e `DOF Blur Far` simultâneos para o efeito *tilt-shift*.

#### Exportação Multiplataforma e Licenciamento em 2026
- **Licença:** **MIT (100% Open Source e Gratuita)**. Zero royalties, zero custo por assento, código-fonte integralmente auditável e modificável.
- **PC & Steam Deck:** Exportação nativa impecável para Windows (D3D12/Vulkan), Linux (Vulkan nativo — roda como uma luva no SteamOS do Steam Deck sem sequer depender do Proton, embora também funcione via Proton) e macOS (Metal).
- **Consoles (Switch, Switch 2, PS5, Xbox Series X|S) — O Marco de 2026:** Como consoles exigem SDKs proprietários sob NDA incompatíveis com a licença MIT pública, o porte não vem no binário padrão do site. Contudo, em **2026**, a **W4 Games doou oficialmente sua tecnologia proprietária `W4 Consoles` (incluindo suporte já validado para o Nintendo Switch 2, PS5 e Xbox Series X|S) para a Godot Foundation**. O código passa a ser disponibilizado **sem taxas de licenciamento de software** para desenvolvedores credenciados junto à Nintendo/Sony/Microsoft (com distribuição direta geral pela Fundação programada para 2027 e suporte comercial/empresarial imediato via W4 Games ou *publishers* parceiras durante a transição).

#### Plugins Indispensáveis, Prós e Contras
- **Plugins Essenciais (2026):** *Phantom Camera* (equivalente ao Cinemachine na Godot para câmeras de diorama e transições suaves de combate), *Dialogic 2* ou *Yarn Spinner for Godot* / *Godot Ink* (narrativa), *FMOD GDExtension* / *Wwise Godot Integration* (áudio adaptativo), *Terrain3D* (terrenos esculpíveis em C++ GDExtension com suporte a shaders pixelizados) e *LimboAI* / *Beehave* (máquinas de estado).
- **Prós Reais:** Leveza absurda do editor (abre em segundos), arquitetura de nós 2D/3D intuitiva, `Sprite3D` + `SubViewport` extremamente flexíveis para misturar HUD vetorial nítida sobre mundo 3D, zero risco contratual/financeiro e excelente performance em Steam Deck.
- **Contras Reais:** SDFGI ainda exige ajuste fino contra artefatos em geometrias finas; ecossistema de ferramentas prontas na Asset Library menor que o da Unity/Fab; pipeline de consoles, embora agora gratuita em licenciamento via doação da W4, ainda requer compilação separada mediante credenciamento oficial de *dev kit*.

---

### 2.2. Unity (Série Unity 6: 6.3 LTS → 6.7 LTS)

- **Versão Recomendada (Dezembro de 2026):** **Unity 6.7 LTS (`6000.7`)**, lançada em **9 de dezembro de 2026** como o marco LTS definitivo de encerramento da geração Unity 6 (com 2 anos de suporte oficial padrão e 3 anos para Enterprise, servindo também como ponte estável para a futura Unity 7). Para equipes super conservadoras com código legado já trancado no início do ciclo, a **Unity 6.3 LTS** (suportada até dezembro de 2027) segue como alternativa validada, mas novos projetos iniciados hoje devem adotar diretamente a **Unity 6.7 LTS**.
- **Referências Comerciais Notáveis em HD-2D / 2.5D:** ***Star Ocean: The Second Story R*** (Gemdrops / Square Enix — considerado um dos visuais híbridos 2D-em-3D mais deslumbrantes já lançados comercialmente, construído inteiramente na Unity!), *Eiyuden Chronicle: Hundred Heroes* e *SacriFire*.

#### Pipeline de Renderização Exato a Configurar
- **Renderizador Principal:** **Universal Render Pipeline (URP)** com o caminho de renderização configurado explicitamente para **`Forward+`** no *URP Universal Renderer Data*.
  - *Por que URP Forward+ e não HDRP?* O HDRP carrega um *overhead* de memória, *shaders* físicos complexos e custo de GPU pensado para fotorrealismo AAA, penalizando portáteis como Switch 1/2 e Steam Deck. Já o **URP Forward+** na Unity 6.7 LTS utiliza *tiled/clustered light culling* na GPU para suportar **até 256 luzes dinâmicas visíveis por câmera** em PC/consoles sem estourar *draw calls*, operando nativamente sobre o **Render Graph** (que otimiza alocação de *framebuffers* e facilita *Custom Render Passes* para efeitos retrô) e o **GPU Resident Drawer** (reduzindo gargalos de CPU em cenários ricos em *props* 3D).

#### Como Lida com `SpriteRenderer` em 3D / Billboards e Sombras 3D Reais
Ao contrário do pacote *2D Renderer* do URP (que é puramente ortográfico 2D), um projeto HD-2D na Unity usa o **3D Universal Renderer (Forward+)** posicionando componentes **`SpriteRenderer`** (ou *Quads* com *Flipbook Shader*) diretamente no espaço 3D!
- **O Segredo do Shader no URP 3D:** O shader padrão `Sprites-Default` da Unity é *unlit* e não escreve profundidade nem projeta sombras 3D adequadas. Você deve criar (em 5 minutos no **Shader Graph** da Unity 6) um **`Universal Lit Shader Graph`** específico para Sprites HD-2D com:
  1. `Surface Type = Opaque` com **`Alpha Clipping = Enabled`** (`Threshold = 0.5`). Isso garante escrita limpa no Z-Buffer para Bokeh DOF, SSAO, sombras de contato e neblina.
  2. `Render Face = Both` (dupla face, permitindo virar o sprite horizontalmente via `flipX` ou escala negativa sem inverter o *culling* da sombra).
  3. Entradas de textura para `_MainTex` (Albedo pixel art com Sampler `Point / Nearest` ou nó customizado *Sharp Bilinear*), `_BumpMap` (Normal Map) e `_EmissionMap` (multiplicado por cor HDR).
- **Ativando Sombras no `SpriteRenderer`:** Por padrão, a Unity esconde a propriedade `Cast Shadows` no Inspector do `SpriteRenderer`! Basta mudar o Inspector para o modo **Debug** (ou definir via script de editor `spriteRenderer.shadowCastingMode = ShadowCastingMode.TwoSided; spriteRenderer.receiveShadows = true;`). Pronto: todo sprite animado pelo `Animator` 2D passa a lançar e receber sombras 3D dinâmicas reais no URP Forward+.

#### Iluminação Global e Pós-Processamento
A linha Unity 6 transformou completamente a iluminação indireta do URP, oferecendo duas abordagens complementares na **6.7 LTS**:
1. **Adaptive Probe Volumes (APV):** Substitui o antigo pesadelo manual de *Light Probe Groups*. O APV preenche automaticamente o cenário 3D com uma grade adaptativa de sondas de luz (densa em becos e cabanas, esparsa em estradas abertas), suportando *Sky Occlusion*, *Disk Streaming* e, crucialmente, **Lighting Scenario Blending** — recurso que permite interpolar suavemente na GPU entre diferentes estados de iluminação assados (manhã → pôr do sol → noite, ou variações temporais de um mesmo mapa!) iluminando perfeitamente os sprites 2D dinâmicos sem *light leaks*.
2. **Surface Cache Global Illumination (SCGI — Novidade da Unity 6.7 LTS):** Introduz iluminação indireta dinâmica (*bounce lighting* em tempo real) diretamente no URP sem exigir *baking* demorado nem abertura manual de *Lightmap UVs* em milhares de blocos modulares de pixel art 3D.
- **Pós-Processamento & Upscaling:** O *Volume Framework* do URP entrega **Depth of Field em modo `Bokeh`** (com controle físico de *Focal Length*, *Aperture f-stop* e *Blade Count* simulando lente *tilt-shift*), Bloom HDR, *Color Adjustments*, *Lift Gamma Gain* e o novo **Unified Upscaler Framework** da 6.7 LTS (abstraindo **DLSS, FSR, MetalFX e STP — Spatial-Temporal Post-Processing**). *Nota técnica:* ao usar upscalers temporais com pixel art, prefira renderizar em resolução nativa sempre que possível ou aplique nitidez controlada para não borrar bordas de texels em movimento.

#### Exportação Multiplataforma e Licenciamento em 2026
- **Licença em 2026 (Sem Runtime Fee!):** A polêmica *Runtime Fee* (taxa por instalação) foi **oficialmente cancelada e extinta pela Unity**. O modelo vigente em 2026 é 100% baseado em assentos por faixa de receita:
  - **Unity Personal (Gratuita):** Teto dobrado para **US$ 200.000 USD** de receita bruta ou financiamento nos últimos 12 meses — e a tela de abertura *"Made with Unity"* é totalmente **opcional** desde a Unity 6.
  - **Unity Pro:** Obrigatória acima de US$ 200 mil anuais, custando **US$ 2.310/assento/ano** (ou US$ 210/mês em plano anual). *Unity Enterprise* aplica-se apenas acima de US$ 25 milhões.
- **Suporte a Plataformas e Nintendo Switch 2:** É o ponto mais forte da Unity para indies comerciais. Além de Windows, Linux/Steam Deck e macOS, a Unity 6 possui suporte oficial *first-party* maduro para **PS5, Xbox Series X|S, Nintendo Switch 1 e Nintendo Switch 2** (via pacote oficial para desenvolvedores aprovados no *Nintendo Developer Portal*, já otimizado com URP Forward+, GPU Resident Drawer e STP).

#### Plugins Indispensáveis, Prós e Contras
- **Pacotes e Plugins Essenciais (2026):** **Cinemachine 3** (`3.1+`, arquitetura remodelada na Unity 6 — obrigatória para câmeras de diorama com *framing* dinâmico e cortes de habilidades de turno), **Yarn Spinner 3** ou **Dialogue System for Unity** (Pixel Crushers), **DOTween Pro** / **PrimeTween** (animações procedurais de UI e combate com zero alocação de GC), **FMOD / Wwise Unity Integration** e **Odin Inspector** (produtividade para bancos de dados `ScriptableObject` de RPG).
- **Prós Reais:** Equilíbrio imbatível entre fidelidade visual (*Star Ocean R* é a prova viva), performance escalável em portáteis (Switch 2 / Steam Deck), produtividade em C#, riqueza de ferramentas maduras de RPG e facilidade de aprovação/portabilidade para todos os consoles.
- **Contras Reais:** Neblina volumétrica verdadeira com *light shafts* no URP ainda exige *Render Feature* customizada via Render Graph ou ativos consagrados da Asset Store (ex.: * Kronnect Volumetric Fog & Mist 2* / *Buto*), já que o URP nativo traz apenas neblina global simples; tempos de compilação de domínio/shaders exigem disciplina modular (*Assembly Definitions*).

---

### 2.3. Unreal Engine 5 (Série 5.8 → 5.9 + PaperZD)

- **Versão Recomendada (Dezembro de 2026):** **Unreal Engine 5.8** (lançada em 23 de junho de 2026 — versão que graduou o sistema **MegaLights** para *Production-Ready* e introduziu um caminho otimizado de **Lumen a 60 FPS** pensando em plataformas como o **Nintendo Switch 2**) ou **Unreal Engine 5.9** (lançada em 10 de dezembro de 2026, trazendo integração profunda com *FabToolset*, *Unreal Assistant/MCP* e melhorias de *workflow*, desde que você valide a compilação do módulo C++ do **PaperZD** para a 5.9 no início do projeto).
- **Referências Comerciais Notáveis em HD-2D:** A Unreal Engine é literalmente o **berço histórico do HD-2D**: toda a linhagem da Square Enix (*Octopath Traveler I & II*, *Triangle Strategy*, *Live A Live*, *Dragon Quest III HD-2D Remake* e *Dragon Quest I & II HD-2D Remake*) e o sucesso indie/AA chinês ***Wandering Sword*** foram forjados sobre a arquitetura da Unreal (iniciando na UE4 e migrando fluxos modernos para a UE5).

#### Pipeline de Renderização Exato a Configurar
- **Renderizador Principal:** **Deferred Shading Renderer** padrão da UE5 com **Lumen Global Illumination & Reflections**, **Virtual Shadow Maps (VSM)** (ou sombras estocásticas via **MegaLights** na 5.8/5.9) e **Temporal Super Resolution (TSR)** ajustado (ou *FXAA / SMAA / Native Resolution* caso o TSR suavize excessivamente micro-pixels em movimento rápido).
- **Nanite em HD-2D?** Para a geometria 3D *low/mid-poly* opaca do cenário (montanhas, muralhas, ruínas), o **Nanite** funciona perfeitamente com texturas *Nearest-Neighbor*! Porém, **não ative Nanite em planos de sprites animados com recorte alfa (*Masked*)**, pois *overdraw* e avaliação por pixel de máscaras dinâmicas em malhas minúsculas de 2 triângulos são mais rápidos no caminho *Non-Nanite* tradicional.

#### Como Lida com Sprites 2D (`Paper2D` + `PaperZD`) e a Armadilha do VSM
O módulo nativo **`Paper2D`** da Epic continua funcional, porém congelado em recursos básicos. Por isso, **100% dos projetos comerciais HD-2D modernos na UE5 utilizam o plugin gratuito `PaperZD`** (disponível diretamente via **Fab**, a loja unificada da Epic que substituiu a antiga Unreal Marketplace).
- **O que o `PaperZD` resolve:** Ele traz **Animation Blueprints completos para 2D**, *State Machines*, suporte nativo a **Multi-Directional Flipbooks** (sprites de 4 ou 8 direções trocados automaticamente conforme o ângulo entre o personagem e a câmera 3D!) e *Anim Notifies* precisos por frame (para disparar sons de passos, *hitboxes* e partículas **Niagara** no exato quadro do golpe).
- **Configuração do Material HD-2D na UE5:** Crie um Material Mestre para os `PaperFlipbookComponents` com:
  - `Blend Mode = Masked` (recorte binário nítido via `Opacity Mask Clip Value = 0.33–0.5`, garantindo escrita no G-Buffer e Depth Buffer).
  - `Shading Model = Default Lit` (ou `Two Sided Foliage` para vegetação/mantos que devem deixar a luz solar atravessar suavemente por trás — *Subsurface Scattering* estilizado!).
  - `Two Sided = True` e, no componente do sprite, **`Cast Shadow = True`** + **`Cast Shadow as Two Sided = True`**.
- **Atenção Crítica — Virtual Shadow Maps (VSM) vs. Sprites Animados `Masked`:** Na UE5, malhas *Non-Nanite* com materiais `Masked` que se movem ou trocam frames de *flipbook* invalidam continuamente as páginas de cache do **VSM**, o que pode gerar picos severos de GPU se houver 50 árvores 2D balançando e 20 NPCs na mesma vila. **Como resolver em produção:**
  1. Em *props* 2D estáticos (placas, rochas, cercas), mantenha `Shadow Cache Invalidation Behavior = Static`.
  2. Em vegetação 2D animada por *World Position Offset* (vento), configure `Shadow Cache Invalidation Behavior = Rigid` ou substitua a sombra detalhada de cada folha por um *shadow proxy* geométrico simples invisível.
  3. Para dezenas de luzes pontuais simultâneas (fogueiras, lanternas de rua e explosões mágicas de turno), aproveite o **MegaLights** (estável para produção na **UE 5.8+**), que avalia sombras diretas por amostragem estocástica de custo fixo por pixel em Hardware Ray Tracing!

#### Iluminação Global e Pós-Processamento (`CineCameraActor`)
É aqui que a Unreal brilha sem esforço:
- **Lumen GI:** Entrega iluminação indireta em tempo real de cair o queixo sem precisar assar *lightmaps* (com **Software Ray Tracing** otimizado na 5.8+ para rodar a 60 FPS em hardware do porte do Switch 2 / Steam Deck, e **Hardware Ray Tracing** para fidelidade máxima em PC/PS5/Xbox). Quando um personagem conjura uma magia de fogo numa caverna escura, a luz alaranjada rebate instantaneamente nas paredes pixeladas e nos rostos dos aliados.
- **`CineCameraActor` (O Segredo da Square Enix):** Diferente de câmeras virtuais comuns, o `CineCameraActor` da UE5 simula fisicamente o tamanho do sensor (*Filmback*, ex.: *Super 35mm* ou *Full Frame*), a distância focal em milímetros (`50mm–85mm`) e as lâminas do diafragma (`Current Aperture f/1.4 – f/2.8`). Isso produz o **Bokeh Depth of Field (Tilt-Shift)** mais orgânico e cinematográfico da indústria praticamente sem código customizado, acompanhado por **Exponential Height Fog** com `Volumetric Fog = True` e o sistema de partículas **Niagara** (capaz de pixelizar e iluminar efeitos 3D complexos em tempo real).

#### Exportação Multiplataforma e Licenciamento em 2026
- **Licença em 2026:** Gratuita para desenvolvimento e **isenta de royalties até US$ 1.000.000 (US$ 1 milhão USD)** de receita bruta vitalícia por jogo comercial. Acima do primeiro milhão:
  - **Royalty Padrão:** **5%** sobre a receita bruta excedente.
  - **Programa *"Launch Everywhere with Epic"*:** Reduz o royalty de 5% para **3,5%** caso o jogo seja lançado na **Epic Games Store** simultaneamente (ou antes) das demais lojas de PC/plataformas equivalentes. *(Na UE 5.9, a Epic também flexibilizou cláusulas de EULA para distribuição de forks customizados e limites corporativos).*
- **Suporte a Plataformas:** Suporte AAA nativo de primeira linha para **Windows, Steam Deck, Nintendo Switch 1, Nintendo Switch 2** (beneficiado diretamente pelas otimizações de CPU/Lumen leve da UE 5.8), **PS5 e Xbox Series X|S**.

#### Plugins Indispensáveis, Prós e Contras
- **Plugins Essenciais (via Fab em 2026):** **PaperZD** (obrigatório), **Paper2D Plus** / utilitários de importação direta de JSON/Aseprite, **CommonUI** (nativo da Epic, ideal para menus de RPG de turno com troca instantânea entre Gamepad, Teclado e Touch), **Gameplay Ability System (GAS)** (ou variante enxuta para atributos, *buffs*, custos de turno e *Dual Techs*), e **FMOD / Wwise UE5 Plugin**.
- **Prós Reais:** O teto visual HD-2D mais alto do mercado *out-of-the-box* (*Lumen* + *MegaLights* + *CineCameraActor* + *Niagara* entregam estética de estúdio AA/AAA nos primeiros dias de protótipo); ferramentas visuais maduras (*Sequencer* para *cutscenes* dramáticas de habilidades especiais de turno).
- **Contras Reais:** Editor pesado (exige SSD NVMe amplo, 32–64 GB de RAM recomendados para compilar C++/shaders com conforto); arquitetura pensada originalmente para shooters/ação 3D (exige disciplina para não complicar sistemas simples de menu/turno 2D); binários finais maiores e necessidade de otimização atenta para manter autonomia de bateria e 60 FPS no Steam Deck e Switch 2.

---

### 2.4. Alternativas Emergentes ou Nichadas em 2026 (E Por Que o Trio Principal Domina)

 É fundamental avaliar com honestidade técnica três caminhos alternativos frequentemente cogitados em 2026:

1. **Bevy Engine (Rust — v0.19 / v0.20 em 2026):**
   - *Estado atual:* Motor *open-source* (MIT/Apache 2.0) *code-first* baseado em um **ECS (Entity Component System)** limpíssimo em Rust. Em 2026, avançou fortemente nas versões **0.19 e 0.20** com a chegada da notação declarativa de cenas **BSN (`bsn!`)**, kit de interface *Bevy Feathers*, suporte Metal aprimorado e evoluções no renderizador *path-traced* experimental **Solari**.
   - *Por que ainda não desbanca o trio no HD-2D comercial?* Um RPG de turno de 25–40 horas é uma fábrica intensiva de **conteúdo artesanal** (centenas de mapas em diorama, posicionamento fino de luzes/neblina, *timelines* de *cutscenes*, árvores de diálogo e mixagem de áudio). A ausência de um editor visual unificado maduro para artistas de cenário/iluminação, as quebras periódicas de API a cada ~3 meses e a falta de SDKs prontos *plug-and-play* para consoles fechados (Switch 2 / PS5) transformam a produção de conteúdo em engenharia braçal. Excelente para programadores Rust construindo sistemas sistêmicos enxutos; arriscado para RPGs narrativos densos.
2. **RPG Developer Bakin (Smile Boom):**
   - *Estado atual:* De longe a ferramenta *no-code/low-code* mais simpática ao estilo HD-2D pronta de fábrica. Já nasce com editor de terrenos 3D em blocos/malhas, personagens *billboard* 2D, iluminação pontual, *tilt-shift DOF*, neblina, *bloom* e integração opcional com *Live2D*.
   - *Por que não domina produções comerciais ambiciosas?* Ao sair do feijão-com-arroz do banco de dados interno — por exemplo, para criar combates coreografados diretamente no mapa 3D sem corte de tela, mecânicas de veículos com voo livre, *Dual/Triple Techs* posicionais ou *shaders* customizados anti-shimmering —, o desenvolvedor esbarra em tetos rígidos de arquitetura, gargalos severos de performance em cenas densas e ausência de uma pipeline aberta e soberana de portabilidade multiplataforma para consoles. É ótimo para *prototipagem visual rápida* ou projetos *hobby/indie* curtos para PC, mas limitante para um RPG comercial escalável.
3. **RPG Maker MZ (com plugins `MZ3D` / `MZero3D Studio`) & RPG Maker Unite:**
   - *Estado atual:* Enquanto o *RPG Maker Unite* (rodando dentro da Unity) teve uma trajetória turbulenta — chegando ao encerramento de seus fóruns dedicados em 2025 e permanecendo focado em 2D tradicional —, a comunidade do clássico **RPG Maker MZ** criou façanhas impressionantes como o plugin **MZ3D** (Cutievirus) e o kit **MZero3D Studio** (baseado em *Babylon.js*), traduzindo mapas de tiles 2D para espaço 3D.
   - *Por que não é o caminho ideal para HD-2D moderno?* Empilhar iluminação global 3D moderna, sombras *two-sided*, PBR em pixel art e pós-processamento HDR pesado sobre uma pilha JavaScript/WebGL projetada para tiles 2D obriga a equipe a lutar diariamente contra a engine, sacrificando performance em portáteis e depuração de GPU. Se você deseja cenários 3D reais e iluminação moderna em 2026, partir de um motor 3D nativo (**Godot 4.8**, **Unity 6.7 LTS** ou **UE 5.8/5.9**) economiza meses de retrabalho.

---

## 3. Setup Prático da Pipeline de Iluminação Moderna (Checklist de Engenharia)

Escolhida a engine, 80% da diferença entre um protótipo amador ("sprites escuros colados num chão 3D borrado com cores lavadas") e um visual digno de *Octopath Traveler II* ou *Star Ocean: The Second Story R* reside na calibração fina de cinco subsistemas de iluminação e câmera.

### 3.1. Iluminação Global (GI), Probes e Prevenção de *Light Leaking*

Paredes modulares em jogos retrô 3D costumam ser finas (às vezes planos simples ou blocos de `0.2m` de espessura). Sistemas modernos de GI baseados em campos de distância ou grades de sondas sofrem de **vazamento de luz (*light leaking*)** — a luz forte do sol exterior atravessa o teto fino e ilumina indevidamente o fundo de uma caverna ou casa.

- **Regra de Geometria (Todas as Engines):** Paredes externas, tetos de cavernas e muralhas que bloqueiam o sol devem ter **espessura volumétrica mínima de `0.5m a 1.0m`** (ou um *shell* caixa opaco oculto envolvendo interiores). Nunca construa interiores apenas com planos de face única voltados para dentro.
- **Calibração por Engine:**
  - **Godot 4.8:** Em cidades, forjas e *dungeons*, prefira **`VoxelGI`** (`Subdiv = 128` ou `256`) com *baked data* ajustado ao volume exato da sala, evitando o vazamento típico das cascatas largas do `SDFGI`. Se usar `SDFGI` na estrada aberta, ative `Use Occlusion` e ajuste `Min Cell Size` proporcionalmente à escala do diorama.
  - **Unity 6.7 LTS (URP):** Ative **Adaptive Probe Volumes (APV)** com as opções de *Rendering Layers / Anti-Leak (Validity & Dilation)* habilitadas para que sondas presas dentro de paredes não contaminem o interior, ou combine com o **SCGI** para rebatimentos dinâmicos de tochas e magias. Para mapas que mudam radicalmente de clima/hora, asse múltiplos *Lighting Scenarios* no APV e interpole via código (`ProbeReferenceVolume.instance.BlendLightingScenario`).
  - **Unreal 5.8 / 5.9:** Com **Lumen**, garanta que cada peça modular de parede/piso tenha uma representação limpa de **Mesh Distance Field** (evite escalas não-uniformes extremas como `Scale X=50, Y=0.05` e nunca agrupe uma vila inteira numa única malha monolítica, pois o Lumen precisa de *Surface Cache Cards* individuais por peça modular!).

### 3.2. Sombras Dinâmicas, *Shadow Bias* e o Problema da Sombra de Perfil em Sprites 2D

Sprites 2D em um mundo 3D criam dois artefatos clássicos de sombra que todo engenheiro HD-2D precisa eliminar no primeiro *vertical slice*:

#### Problema A: *Shadow Acne* vs. *Peter Panning* em Planos 2D Finos
Como um sprite é um plano de espessura zero que simultaneamente **projeta** e **recebe** sombras (`Double-Sided`), imprecisões de ponto flutuante no *Shadow Map* fazem o próprio sprite sombrear a si mesmo com listras pretas serrilhadas (**Shadow Acne**). Se você aumentar demais o *Depth Bias* para limpar as listras, a sombra descola dos pés do personagem no chão, fazendo-o parecer flutuar (**Peter Panning**).

- **Solução Prática de Calibração:**
  1. Use **Cascaded Shadow Maps (CSM)** curtos e concentrados! Como a câmera de diorama enxerga uma área contida (`15m a 45m`), reduza a `Max Shadow Distance` da luz direcional para **`40m–60m`** (em vez dos `150m–500m` padrão das engines). Isso multiplica drasticamente a resolução real de texels de sombra nos pés dos personagens sem gastar um megabyte extra de VRAM!
  2. Mantenha o **`Depth Bias` muito baixo** (`0.01 a 0.03` na Godot / `0.05 a 0.15` na Unity URP) para cravar a sombra nos calcanhares do sprite, e zere ou reduza o **`Normal Bias`** especificamente nos planos 2D (ou desative *Self-Shadowing* no sprite mantendo apenas o recebimento de sombras projetadas pelo cenário 3D através de *Shadow Layers / Receive Shadows* controlado no shader).

#### Problema B: A Sombra que "Some" Quando o Sol Bate de Lado (*Edge-On Billboard Shadow*)
Se o sprite `Billboard` está sempre virado para a câmera (eixo Sul) e a luz do sol da manhã ou de uma tocha incide lateralmente (Leste → Oeste, a `90°` da câmera), os raios de luz passam **paralelos** à folha de papel do sprite. Resultado: a sombra projetada no chão encolhe até virar um risco da espessura de 1 pixel e desaparece!

- **A Solução Padrão da Indústria (*Dual-Quad Shadow Proxy*):**
  Separe a representação visual da representação de sombra no *prefab/cena* do personagem em dois nós sincronizados no mesmo frame do *sprite sheet*:
  - **Quad 1 (Visual):** Virado para a **Câmera** (`Y-Billboard`), `Cast Shadows = Off`, `Receive Shadows = On`.
  - **Quad 2 (Shadow Caster Invisível):** Configurado como **`Shadows Only`** (`GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY` na Godot; `ShadowCastingMode.ShadowsOnly` na Unity; `Render in Main Pass = False` + `Cast Hidden Shadow = True` na UE5), com um script de 3 linhas que rotaciona seu eixo Y para **encarar a Luz Direcional dominante** (ou a fonte luminosa mais forte próxima)!
  - *Resultado:* O jogador vê o sprite perfeitamente voltado para a tela, enquanto no chão projeta-se uma silhueta completa, larga e nítida da animação do personagem independentemente do ângulo do sol!

### 3.3. Color Grading, HDR e Tonemapping sem "Lavar" as Cores da Pixel Art

O erro visual mais comum ao colocar pixel art sob iluminação 3D moderna é perder a vivacidade cromática dos clássicos de 16/32 bits: vermelhos rubros viram salmão pálido, gramados esmeralda ficam acinzentados e áreas iluminadas estouram para branco leitoso.

Isso acontece por três motivos combinados — e eis como corrigir cada um:

1. **Escolha Correta do Tonemapper (`AgX` ou `ACES Compensado`):**
   - A curva *ACES Filmic* padrão de cinema dessatura agressivamente cores intensas conforme a luminância sobe (*hue shift* do vermelho para o amarelo/branco).
   - **Na Godot 4.8:** Prefira o tonemapper **`AgX`** com um leve reforço de `Color Correction > Saturation = 1.08–1.15` e `Contrast = 1.05`. O AgX lida com luzes HDR intensas de magias preservando a identidade da cor original da pixel art.
   - **Na Unity 6.7 LTS e UE 5.8/5.9:** Se utilizar **ACES**, adicione obrigatoriamente no *Global Volume / Post Process Volume* um ajuste de **`Saturation (+10% a +18%)`** e um leve **`Contrast (+5% a +10%)`** antes/durante o *Color Grading* (ou utilize uma **LUT 3D** autoral gerada a partir da paleta base dos artistas de pixel art, com `Slope/Toe` ajustados para sombras ricas e profundas, nunca cinzentas).
2. **Domando a Exposição Automática (*Auto-Exposure / Eye Adaptation*):**
   - Em cenas de FPS realista, a câmera adapta a pupila entre claro e escuro. Em um RPG HD-2D, a auto-exposição solta destrói a direção de arte: cavernas escuras são clareadas artificialmente até ficarem cinzas, e magias solares escurecem o resto da tela abruptamente.
   - **Regra de Ouro:** **Trave a exposição em modo Manual (`Fixed Exposure`)** por bioma/cena via *Volumes* locais, ou restrinja a faixa de *Auto-Exposure* a uma janela curtíssima (ex.: `Min EV = -0.3`, `Max EV = +0.3`) apenas para acomodar transições suaves.
3. **Regra de Albedo PBR + Threshold de Bloom HDR:**
   - Oriente a arte para que o branco das roupas/nuvens na pixel art **não seja `RGB(255, 255, 255)` puro** no mapa *Albedo/BaseColor* (limite brancos difusos a `~RGB(215, 215, 215)` em sRGB). Assim sobra *headroom* para que a luz solar e os destaques especulares iluminem o personagem sem estourar!
   - Configure o **`Bloom Threshold` acima de `1.0` (`1.05 a 1.25` em HDR linear)**. Dessa forma, paredes brancas e camisas claras ao sol **não borram com halo esbranquiçado**; apenas o que possui energia HDR real (> 1.0, como o sol refletido na água, lâminas astrais, faróis, brasas de fogueira e *Emission Maps*) emitirá aquele brilho suave e mágico característico do HD-2D.

### 3.4. *Tilt-Shift* Bokeh Depth of Field (DOF) sem Borrar o Combate

O efeito de miniatura exige uma câmera posicionada mais longe do grupo usando uma **lente teleobjetiva estreita (`FOV vertical entre 25° e 35°`)**, inclinada entre **`25° e 40°`** para baixo, em vez do `FOV 60°–75°` grande-angular comum em jogos 3D em terceira pessoa.

- **Como calibrar o Foco Dinâmico:**
  - Amarre via script a **`Focus Distance`** da câmera à distância exata em tempo real entre a lente e o **pivô do líder do grupo** (na exploração) ou ao **centroide da arena / alvo ativo** (durante o combate de turno).
  - Garanta uma **Faixa Nítida Segura (*In-Focus Region*) de `5m a 9m` de profundidade**: em um combate de turno onde 4 heróis enfrentam 3 inimigos espalhados diagonalmente no palco 3D, todos os combatentes e seus números de dano flutuantes precisam estar 100% nítidos! O desfoque *Far Blur* deve começar *atrás* da linha inimiga (suavizando árvores distantes, montanhas e horizontes), enquanto o *Near Blur* deve atuar apenas nos primeiros metros bem próximos da lente (desfocando artisticamente telhados, galhos e cercas que passam na borda inferior da tela).
  - **Lembrete Técnico:** A UI de combate, retratos de diálogo, barras de HP/MP e números de dano devem ser renderizados em um **Canvas Screen-Space Overlay / SubViewport separado *após* o passe de pós-processamento 3D**, para que jamais sofram *Depth of Field*, *Bloom* ou *Motion Blur*!

### 3.5. Volumetric Fog, *God Rays* e Orçamento de Performance

A neblina volumétrica preenche o vazio entre os planos 2D/3D e reage fisicamente aos cones de luz (*Spotlights* de postes/faróis e feixes solares filtrados pelas copas das árvores):

| Parâmetro Volumétrico | Valor Recomendado para HD-2D | Impacto Visual e Técnico |
| :--- | :--- | :--- |
| **Densidade Global (*Density*)** | Baixa (`0.005 – 0.02` em campo aberto; `0.03 – 0.06` em névoa/cinzas) | Cria perspectiva atmosférica suave sem esconder os texels do plano médio. |
| **Anisotropia (*Scattering / Mie G*)** | Alta positiva (`0.65 – 0.85`) | Concentra o brilho da neblina na direção da fonte de luz, gerando **God Rays** dramáticos através de janelas, árvores e cânions. |
| **Alcance do Volume (*Max Distance*)** | Curto/Médio (`45m – 80m` da câmera) | Concentra a resolução da grade *Froxel* (voxels de frustum) onde o jogador enxerga, eliminando *flickering* nas sombras volumétricas. |
| **Escalabilidade Portátil (Switch 2 / Steam Deck)** | Resolução de *Froxel Grid* reduzida em 50% + *Temporal Reprojection* ativo | Mantém o custo do passe volumétrico abaixo de `0.8 ms – 1.2 ms` de GPU a 60 FPS. |

### 3.6. Checklist Rápido de Auditoria Visual (Pré-Vertical Slice)

- [ ] Todos os sprites 2D no mundo 3D usam recorte alfa com escrita no Depth Buffer (`Alpha Cut = Discard` / `Alpha Clipping` / `Masked`)?
- [ ] Nenhum sprite perde sua sombra no chão quando o sol ou uma tocha incide a `90°` de perfil (*Dual-Quad Shadow Proxy* implementado)?
- [ ] As paredes e tetos modulares 3D possuem espessura volumétrica (`>= 0.5m`) para impedir vazamento de GI nas bordas do piso?
- [ ] A exposição da câmera está travada ou estritamente contida, o `Bloom Threshold` é `> 1.0` e o tonemapping (`AgX` ou `ACES + Saturação/LUT`) preserva as cores originais da paleta pixel art?
- [ ] A câmera opera em `FOV 25°–35°` com `Focus Distance` rastreando o grupo, mantendo toda a formação de combate de turno dentro da zona focal nítida?
- [ ] Toda a camada de HUD, fontes e caixas de diálogo é renderizada limpa em alta resolução fora da pipeline de *DOF/Bloom*?

---

## 4. Matriz Comparativa e Recomendação por Perfil de Equipe (Dezembro de 2026)

### 4.1. Matriz Comparativa Direta (Estado do Mercado — Dez/2026)

| Critério Técnico / Comercial | Godot Engine 4.8 (Forward+) | Unity 6.7 LTS (URP Forward+) | Unreal Engine 5.8 / 5.9 (+ PaperZD) |
| :--- | :--- | :--- | :--- |
| **Pipeline Recomendado** | `Forward+` (Vulkan / D3D12 / Metal) | `URP` com `Forward+` + `Render Graph` | `Deferred` + `Lumen` + `VSM / MegaLights` |
| **Fluxo de Sprites 2D em 3D** | Nativo (`Sprite3D` / `AnimatedSprite3D` com `Alpha Cut: Discard`) | Nativo (`SpriteRenderer` 3D + `Lit Shader Graph` com `Alpha Clip`) | Bom via plugin obrigatório **`PaperZD`** (Fab) sobre `Paper2D` |
| **Iluminação Global (GI)** | `VoxelGI` (excelente local), `SDFGI` (aberto) e `LightmapGI` | **`APV`** (*Scenario Blending*) + **`SCGI`** (tempo real na 6.7 LTS) | **`Lumen`** (referência absoluta em tempo real, com modo 60 FPS na 5.8+) |
| **Múltiplas Luzes Dinâmicas** | Muito bom (*Clustered Forward+*) | Excelente (*Forward+* até 256 luzes/câmera + *GPU Resident Drawer*) | Estado da arte (**`MegaLights`** *Production-Ready* na 5.8+) |
| **Bokeh DOF (*Tilt-Shift*) & Fog** | Muito bom (`CameraAttributesPractical` + *Volumetric Fog* nativo) | Ótimo (`Bokeh DOF` nativo; *Volumetric Fog* real requer Render Pass/Asset) | Insuperável (`CineCameraActor` físico + *Volumetric Fog* + *Niagara*) |
| **Leveza do Editor & Iteração** | **Instantânea** (~150 MB, compila e abre em segundos) | Moderada (melhorou na linha 6.x com *Fast Enter Play Mode*) | Pesada (exige hardware robusto de desenvolvimento e dezenas de GB) |
| **Linguagens Principais** | GDScript, C# (.NET) e C++ (GDExtension) | C# | C++ e Blueprints |
| **Performance em Steam Deck** | **Excelente** (binário Linux/Vulkan nativo ultraleve) | **Excelente** (Proton ou Linux nativo, baixo consumo de bateria) | Boa a Muito Boa (requer disciplina de *scalability* no Lumen/TSR) |
| **Consoles & Nintendo Switch 2** | Viável e gratuito em licença via doação **`W4 Consoles` → Godot Foundation** (rollout geral 2027 / suporte W4) | **Suporte oficial *first-party* imediato** (Switch 1/2 com URP+STP, PS5, Xbox) | **Suporte oficial AAA imediato** (Switch 1/2 com Lumen 60 FPS da 5.8, PS5, Xbox) |
| **Licença e Royalties (2026)** | **100% Gratuita (MIT)** — zero royalties, sempre | **Sem Runtime Fee**; Grátis até **US$ 200 mil/ano** (Pro: US$ 2.310/assento/ano) | Grátis até **US$ 1 milhão vitalício**; depois **5%** (ou **3,5%** via *Launch Everywhere*) |
| **Jogos HD-2D / 2.5D de Referência** | *Cassette Beasts* | *Star Ocean: The Second Story R*, *Eiyuden Chronicle*, *SacriFire* | *Octopath Traveler I & II*, *Dragon Quest III / I&II HD-2D*, *Wandering Sword* |

---

### 4.2. Recomendação por Perfil de Equipe

#### 1. Solo Dev ou Dupla Indie (Orçamento Enxuto, Iteração Rápida, Foco Inicial PC / Steam Deck)
- **Escolha Recomendada:** **Godot Engine 4.8 (`Forward+`)**.
- **Por quê:** Quando uma ou duas pessoas acumulam programação, *level design*, *shaders*, UI de RPG e integração narrativa, **atrito zero de ferramenta é sobrevivência**. Na Godot 4.8, montar uma cena com `AnimatedSprite3D`, terreno *low-poly*, `VoxelGI`, `Volumetric Fog`, tonemapper `AgX` e HUD nítida em alta resolução leva poucas horas, sem esperas de recompilação de domínio, sem projetos de 40 GB no SSD e com garantia perpétua de custo zero sob licença MIT. Se o jogo explodir na Steam/Steam Deck, o caminho para Nintendo Switch 2 e PS5 está pavimentado pela transição do *W4 Consoles* para a Godot Foundation (ou via *publisher* indie).

#### 2. Estúdio Indie Enxuto (2 a 6 Pessoas — Meta Comercial Multiplataforma PC + Nintendo Switch 2 / Consoles)
- **Escolha Recomendada:** **Unity 6.7 LTS (`URP Forward+` + `APV / SCGI` + `Cinemachine 3`)**.
- **Por quê:** Para uma equipe pequena com financiamento ou meta comercial clara de lançamento simultâneo em **PC/Steam Deck e Nintendo Switch 2**, a Unity 6.7 LTS oferece hoje a **menor distância entre ambição visual e engenharia de entrega**. Com o fim definitivo da *Runtime Fee* e o teto gratuito de US$ 200 mil no plano Personal, você obtém a mesma base arquitetural que fez *Star Ocean: The Second Story R* brilhar a 60 FPS, somada a **Cinemachine 3** para coreografar câmeras de turno, **APV Scenario Blending + SCGI** para iluminação indireta moderna, C# produtivo para sistemas complexos de RPG e SDKs oficiais *first-party* maduros para Switch 2, PS5 e Xbox.

#### 3. Estúdio Indie Veterano ou AA (6 a 25+ Pessoas — Máxima Fidelidade Cinematográfica HD-2D)
- **Escolha Recomendada:** **Unreal Engine 5.8 / 5.9 (`Lumen` + `MegaLights` + `PaperZD` + `CineCameraActor`)**.
- **Por quê:** Se a equipe já domina C++/Blueprints, conta com artistas técnicos dedicados de ambiente/VFX e quer que cada captura de tela rivalize diretamente com *Octopath Traveler II*, *Dragon Quest III HD-2D* e *Wandering Sword*, a UE 5.8/5.9 entrega um patamar de iluminação indireta (*Lumen*), sombras massivas de partículas/magias (*MegaLights* + *Niagara*) e ótica física (*CineCameraActor*) que exigiria meses de engenharia gráfica customizada em outras engines — com isenção total de custos até o primeiro **US$ 1 milhão** faturado.

---

### 4.3. Recomendação Aplicada ao Projeto Deste Repositório: *Crônicas da Estrada Solar*

Analisando os pilares narrativos e mecânicos definidos em [`historia/README.md`](../../historia/README.md) para ***Crônicas da Estrada Solar***, o jogo apresenta quatro exigências técnicas muito específicas para a engine e sua pipeline de iluminação:

1. **Contraste Atmosférico Radical entre as Três Eras de Solária (na mesma geografia, pela *Regra da Semente e da Árvore*):**
   - *Passado Ancestral (Ano 400 — Era dos Forjadores):* Selvas esmeraldas úmidas, cachoeiras com refração e o brilho incandescente do *Aerobronze* na **Cidadela-Forja de Solis** (exige *Bloom HDR* seletivo, *Emission Maps* quentes e especularidade em água/metais).
   - *Presente Solar (Ano 1000 — Era das Estradas):* Céu vibrante de **Porto Alvorada**, poeira aquecida com *god rays* no **Cânion Vento Rubro** e escala arquitetônica na **Represa Relógio** (exige luz direcional solar cristalina, GI limpa sem lavar a paleta shounen luminosa e *Tilt-Shift DOF* de diorama).
   - *Futuro Silencioso (Ano 1400 — Era das Cinzas):* Mundo sem sol coberto por neve de cinzas perpétua, rasgado pelos holofotes do abrigo subterrâneo **Domo-Farol Esperança** (exige *Volumetric Fog* denso reagindo a *Spotlights* dramáticos e partículas 3D de cinzas iluminadas).
2. **Travessia em 3 Modos com o Conversível Mecânico *Grifo Azul*:** Evolui do *Modo Estrada* para o *Planador Cronal* e finalmente para o *Modo Voo "Asas do Tempo"* sobrevoando as três eras — demandando física/colisão 3D sólida, terrenos 3D contínuos com bom *streaming/culling* e transição fluida da câmera de diorama para câmera de voo livre.
3. **Cenas Noturnas de Fogueira nos Marcos da Estrada:** Kael, Bram, Lina e Téo cozinhando receitas, rindo e revendo as **fotografias instantâneas de Lina** (mecânica que inclusive se beneficia diretamente de captura limpa de `Viewport / RenderTexture` da câmera 3D!) sob luz quente pontual projetando sombras dinâmicas suaves dos quatro sprites 2D.
4. **Combates de Turno com *Técnicas Combinadas* (*Dual/Triple Techs* estilo *Chrono Trigger*):** Pede transições ágeis de câmera no próprio cenário 3D e explosões luminosas (como a *Espada Astral* de Kael combinada à *Chave-Canhão Solar* de Lina) iluminando dinamicamente chão, inimigos e partículas ao redor.

#### Veredito Direto para Tirar *Crônicas da Estrada Solar* do Papel:

- **Rota A — Se desenvolvido por Criador Solo ou Pequeno Coletivo Independente (1 a 3 pessoas):** Vá de **Godot Engine 4.8 (`Forward+`)**. A facilidade de construir a HUD shounen limpa + sistema de fotos instantâneas da Lina via `SubViewport`, somada ao *Volumetric Fog* nativo para o *Ano 1400 (Era das Cinzas)*, `Trail3D` para o *Passo Relâmpago* de Kael, física **Jolt** padrão para dirigir/planar o *Grifo Azul* e tonemapper **AgX** para manter as cores vibrantes de *Solária*, permitirá prototipar o Capítulo 1 (*Porto Alvorada* → *Grande Estrada Real*) em poucas semanas com zero burocracia.
- **Rota B — Se estruturado como Produção Indie Comercial Multiplataforma (Equipe de 3 a 8 pessoas mirando PC/Steam Deck + Nintendo Switch 2):** Vá de **Unity 6.7 LTS (`URP Forward+`)**. O recurso de **Lighting Scenario Blending dos Adaptive Probe Volumes (APV)** combinado ao **SCGI** encaixa como uma luva na mecânica central das **Três Eras**: você pode compartilhar a base geométrica modular de um marco de Solária e alternar/interpolar cenários de iluminação radicalmente distintos (Sol Dourado → Forja Ancestral → Inverno de Cinzas), enquanto o **Cinemachine 3** orquestra sem esforço a mudança entre a exploração a pé, a estrada/voo do *Grifo Azul* e os ângulos cinematográficos das *Técnicas Combinadas*, já com pipeline oficial pronta para o **Nintendo Switch 2**.
