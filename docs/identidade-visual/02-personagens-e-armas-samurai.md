# Identidade Visual — Personagens, Armas Samurai & Veículos

> **Projeto:** *Crônicas da Estrada Solar*  
> **Documento:** `02-personagens-e-armas-samurai.md`  
> **Padrão Técnico de Escala:** `32 PPU` (`32 px = 1,00 m` | `1 texel = 3,125 cm`)  
> **Direção de Estilo:** Estética *Samurai Champloo* (traço angular, silhuetas de alto contraste, fusão Edo-streetwear) aplicada a um JRPG HD-2D moderno com armamento 100% inspirado em armas tradicionais japonesas.

---

## 1. Diretrizes Gerais de Design (Estilo *Samurai Champloo* + Solarpunk)

1. **Silhuetas Imediatamente Legíveis em `32 PPU`:** Cada personagem ocupa uma célula base de `64×64 px` (ou `96×96 px` para chefes/golpes amplos) e deve ser reconhecível apenas pela sombra: *haori* curto assimétrico (Kael), ombros largos do *dō* e escudo-clava (Bram), óculos de aviadora e *ōzutsu* (Lina), *haori* longo e óculos retangulares (Téo).
2. **Fusão Edo-Streetwear:** Roupas tradicionais japonesas (*haori*, *hakama*, *obi*, *dō*, *waraji*, *tabi*) são cortadas e adaptadas para viagem de estrada e oficina mecânica — bolsos cargo, zíperes, fivelas de *aerobronze*, tênis *waraji-tech* e cintos de ferramentas.
3. **Armas 100% Baseadas em Armas Samurai:** Nenhuma arma genérica medieval europeia. Todas as armas nascem de tipologias japonesas reais (*Uchigatana/Tachi*, *Kanabō/Ōtsuchi + Tate*, *Ōzutsu/Tanegashima + Kagi*, *Tantō/Kodachi + Kusari*, *Shakujō/Naginata*, *Nodachi*), integrando cristais solares, engrenagens cronais e *aerobronze*.
4. **Leitura de Materiais e Emissão:** Áreas de cristal solar e *hamon* energizados recebem máscara de emissão dedicada (`Emission Mask`) para brilhar nos shaders HD-2D sem perder a nitidez do pixel.

---

## 2. O Quarteto Principal

### 2.1. Kael Valen (15 anos) — *O Príncipe da Estrada*

- **Referência de Silhueta (*Samurai Champloo*):** Ágil, despojada e felina à la *Mugen* combinada à postura natural de um príncipe andarilho. Centro de gravidade levemente inclinado para frente, pronto para arrancar em corrida ou *iaijutsu*.
- **Altura Canônica:** `1,60 m` (`51 px` úteis a `32 PPU` | célula `64×64 px`).
- **Vestuário & Acessórios:**
  - **Cabelo & Rosto:** Cabelo castanho-escuro espetado e desalinhado pelo vento da estrada, com uma mecha dourada/iluminada na franja; olhos âmbar-dourados vivos.
  - **Parte Superior:** Jaqueta *haori* curta assimétrica (corte na altura da cintura, manga esquerda arregaçada até o cotovelo, lapela com friso solar dourado) usada aberta sobre camiseta urbana branca/creme de gola canoa.
  - **Relógio de Bolso Solar:** Preso no peito por uma corrente curta de *aerobronze* presa à lapela esquerda do *haori* — mostrador em cristal solar com ponteiros duplos visíveis mesmo em sprite `64×64` (2–3 px brilhantes).
  - **Parte Inferior:** Calça *hakama* moderna ajustada nos tornozelos com bolsos cargo laterais e faixa *obi* azul-índigo amarrada de forma relaxada, com pontas soltas que balançam na corrida.
  - **Calçados:** Sandálias/tênis *waraji-tech* (solado robusto de borracha para estrada com amarrações cruzadas no tornozelo).

#### Paleta Hex — Kael Valen
| Elemento | Cor | Hex | Uso no Sprite / Textura |
| :--- | :--- | :---: | :--- |
| **Jaqueta *Haori* (Base)** | Índigo Alvorada | `#1E3A6D` | Corpo do *haori* e faixa *obi* |
| **Jaqueta *Haori* (Sombra)** | Azul Noturno | `#122140` | Dobras e contorno interno |
| **Friso Real / Relógio** | Ouro Solar | `#F5B73B` | Bordado da lapela, aro do relógio, *tsuba* |
| **Camiseta Urbana** | Creme Estrada | `#F4EFE6` | Camada interna e ataduras de punho |
| **Calça *Hakama* Cargo** | Grafite Quente | `#2C303A` | Pernas largas presas na canela |
| **Cabelo** | Castanho Brasa | `#3B241C` | Base do cabelo espetado |
| **Pele** | Pêssego Solar | `#E8B896` | Rosto, braços e tornozelos |
| **Olhos & Emissão Astral** | Âmbar / Ciano Solar | `#FFB830` / `#5CF2FF` | Olhos (#FFB830); *hamon* e *Passo Relâmpago* (#5CF2FF) |

#### Expressões Faciais (Retratos de Diálogo `96×96 px`)
1. **Padrão (Sorriso Despojado):** Meio sorriso confiante, sobrancelhas relaxadas; transmite leveza mesmo em apuros.
2. **Sonolento de Viagem:** Pálpebras semicerradas, bocejo contido e cabelo ainda mais amassado (manhãs no Grifo Azul).
3. **Determinação em Combate:** Olhar cerrado e angular estilo *Champloo*, boca firme antes do *Passo Relâmpago*.
4. **Chocado / Preocupado:** Pupilas contraídas ao pensar no Rei Régulo ou em Porto Alvorada.
5. **Aversão Cômica:** Careta exagerada ao encarar legumes amargos no prato de Téo.

#### Ficha Técnica da Arma: **Espada Astral** (*Uchigatana / Tachi Solar*)
- **Tipologia Samurai:** *Uchigatana* curva (evoluindo para proporções de *Tachi Solar: Alvorada Plena* na Side Quest 8), forjada para saque rápido (*iaijutsu*) e arremesso energético.
- **Dimensões em Escala (`32 PPU`):** Comprimento total `1,05 m` (`34 px` — lâmina `75 cm / 24 px`, cabo `30 cm / 10 px`).
- **Componentes Visuais:**
  - **Lâmina (*Nagasa*):** Aço claro azulado (`#D7E6F5`) com curvatura elegante (*sori*). O fio exibe um ***hamon* emissivo astral** (`#5CF2FF` com núcleo branco `#FFFFFF`) que pulsa em ritmo com o *Relógio de Bolso Solar*.
  - **Guarda (*Tsuba*):** Disco vazado em *aerobronze* e ouro (`#F5B73B`) modelado exatamente como a engrenagem e os ponteiros do **Relógio de Bolso Solar**; no centro, um micro-cristal encaixável.
  - **Cabo (*Tsuka*):** Envoltório trançado (*tsuka-ito*) em índigo (`#1E3A6D`) sobre pele de arraia sintética creme, com *kashira* (pomo) dourado.
  - **Bainha (*Saya*):** Lacada em índigo profundo (`#122140`) com braçadeiras de *aerobronze* e frisos dourados, presa à esquerda na faixa *obi* com inclinação para saque rápido.
- **Assinatura em Combate 2D (*Passo Relâmpago*):** Kael adota postura baixa de *iaijutsu* (mão esquerda na *saya*, direita no punho), projeta a lâmina energizada pela tela 2D deixando um rastro de ponteiros e faíscas ciano-douradas, e se teletransporta instantaneamente para o ponto de impacto. Na forma **Alvorada Plena**, o *hamon* ganha chamas solares douradas envoltas em aura ciano.

---

### 2.2. Bram Rocha (16 anos) — *O Escudo Inabalável*

- **Referência de Silhueta (*Samurai Champloo*):** Imponente, larga nos ombros e ancorada no chão — um tanque protetor com carisma de irmão mais velho. Contrasta com a esguiez de Kael e Téo.
- **Altura Canônica:** `1,78 m` (`57 px` úteis a `32 PPU` | célula `64×64 px`, largura de ombros ampliada).
- **Vestuário & Acessórios:**
  - **Cabelo & Rosto:** Cabelo curto castanho-avermelhado com topete bagunçado, sobrancelhas grossas expressivas, queixo quadrado e curativo pequeno no nariz ou bochecha (marca de treino na Guarda Real).
  - **Parte Superior:** Colete blindado estilo ***dō* samurai modular** (placas lamelares de aço escovado e *aerobronze* presas por cordões grossos carmesim/terracota) sobre camisa de trabalho robusta com **mangas enroladas** nos antebraços musculosos.
  - **Faixa *Obi* & Brasão:** Faixa *obi* larga em couro e tecido terracota com fivela hexagonal exibindo o **Brasão dos Rocha** (montanha partida por um pilar solar).
  - **Parte Inferior & Calçados:** Calças largas resistentes presas em grevas *suneate-tech* nos tornozelos e botas pesadas com biqueira reforçada.

#### Paleta Hex — Bram Rocha
| Elemento | Cor | Hex | Uso no Sprite / Textura |
| :--- | :--- | :---: | :--- |
| **Colete *Dō* (Placas)** | Aço Granito | `#4A525D` | Blindagem torácica e grevas |
| **Reforço & Pinos** | Aerobronze Quente | `#C88A3B` | Rebites, fivela do brasão, aros |
| **Faixa *Obi* & Cordões** | Terracota Guarda | `#B84A2E` | *Obi* largo, amarrações do *dō* |
| **Camisa (Mangas Enroladas)** | Areia Robusta | `#D9CBB8` | Tronco interno e mangas |
| **Calça** | Marrom Rocha | `#3E312B` | Calça de combate reforçada |
| **Cabelo** | Ruivo-Castanho | `#6E3224` | Cabelo curto e sobrancelhas |
| **Pele** | Bronzeado Quente | `#D69B72` | Antebraços, rosto e pescoço |
| **Emissão Solar do Martelo** | Laranja Forja | `#FF7A1A` | Pinos solares e trincas de impacto |

#### Expressões Faciais (Retratos de Diálogo `96×96 px`)
1. **Gargalhada Franca:** Boca aberta num sorriso gigante e olhos fechados em arco (irmão mais velho acolhedor).
2. **Guarda Inabalável:** Maxilar travado e olhar firme ao fincar o escudo diante dos amigos.
3. **Pavor Cômico ("Fantasmas!"):** Suor frio em gota grande, rosto pálido e olhos arregalados em lugares assombrados.
4. **Emoção Contida:** Sorriso suave e olhos marejados ao provar seu valor (Cap 3 / SQ 4).

#### Ficha Técnica da Arma: **Escudo-Martelo Titã** (*Kanabō-Tate*)
- **Tipologia Samurai:** Híbrido inédito de **clava de guerra *Kanabō* / martelo de cerco *Ōtsuchi*** com **escudo de infantaria samurai *Tate / Tedate* dobrável**.
- **Dimensões em Escala (`32 PPU`):** Comprimento da clava-martelo `1,40 m` (`45 px`); quando as placas *Tate* se abrem em modo muralha, formam uma barreira de `1,55 m` de altura × `1,15 m` de largura (`50×37 px`).
- **Componentes Visuais:**
  - **Núcleo (*Kanabō / Ōtsuchi*):** Corpo octogonal pesado em aço escuro (`#4A525D`) e madeira reforçada, cravejado com **pinos solares hexagonais** em *aerobronze* que se acendem em laranja (`#FF7A1A`) quando Bram carrega um golpe sísmico.
  - **Placas Dobráveis (*Tate / Tedate*):** Quatro asas blindadas articuladas ao longo do eixo do martelo, com acabamento em laca terracota e bordas de bronze. Em repouso/ataque, ficam recolhidas atrás da cabeça do martelo como abas aerodinâmicas; ao defender, deslizam para os lados e **se travam mecanicamente com estalo metálico** formando um escudo-muralha retangular samurai.
  - **Empunhadura:** Cabo longo envolto em couro trançado terracota para uso com uma ou duas mãos.
- **Assinatura em Combate 2D:** No mapa, o modo *Tate* bloqueia feixes inteiros do Império de Cinza criando faíscas; no modo *Kanabō*, Bram gira o martelo sobre o ombro e racha barreiras de pedra. Nas Técnicas Combinadas, serve de rampa para Kael (*Relâmpago da Muralha*) ou é superaquecido por Lina (*Muralha de Fogo Solar*) e congelado por Téo (*Bastião de Gelo e Aço*).

---

### 2.3. Lina Faísca (14 anos) — *A Mecânica do Tempo*

- **Referência de Silhueta (*Samurai Champloo*):** Compacta, elétrica e cheia de ângulos vivos (óculos na testa, tranças/rabo curto dinâmico, ferramentas na cintura, canhão proporcionalmente grande que cria contraste visual shounen delicioso).
- **Altura Canônica:** `1,50 m` (`48 px` úteis a `32 PPU` | célula `64×64 px`).
- **Vestuário & Acessórios:**
  - **Cabeça:** Cabelo ruivo-acobreado preso em dois coques baixos/rabos curtos espetados que balançam ao correr; **óculos de aviadora de latão e vidro turquesa** sempre apoiados na testa (descem para os olhos ao soldar ou atirar).
  - **Parte Superior:** **Avental-kimono curto de oficina** (corte cruzado tradicional de kimono na gola, encurtado acima dos joelhos com fechos de fivela) sobre regata escura; mangas curtas deixando livres as **luvas de mecânica manchadas de graxa** (*Luvas da Oficina Real*).
  - **Cinto de Ferramentas & Câmera:** Cinto duplo inclinado com chaves de fenda, bobinas e uma bolsa acolchoada; **Câmera Instantânea retrô-tech** (corpo de *aerobronze* e baquelite verde-água com flash de cristal) pendurada a tiracolo.
  - **Parte Inferior & Calçados:** Shorts de lona resistentes, meias assimétricas e botas curtas de oficina com biqueira de bronze.

#### Paleta Hex — Lina Faísca
| Elemento | Cor | Hex | Uso no Sprite / Textura |
| :--- | :--- | :---: | :--- |
| **Avental-Kimono** | Amarelo Oficina | `#E89B2D` | Peça principal vibrante (leitura rápida) |
| **Gola & Forro** | Turquesa Cristal | `#2CA6A4` | Gola kimono, lentes dos óculos, câmera |
| **Regata & Shorts** | Carvão Graxa | `#2B2A2F` | Base escura para destacar ferramentas |
| **Luvas & Cinto** | Couro Café / Graxa | `#5C3D2E` | Luvas com pontas escurecidas (`#221D1A`) |
| **Aerobronze (Óculos/Canhão)** | Bronze Polido | `#C98A42` | Armação dos óculos e corpo do *ōzutsu* |
| **Cabelo** | Cobre Vivo | `#C84B28` | Coques espetados e franja |
| **Pele** | Clara Rosada | `#F2C6A7` | Rosto com sardas sutis no retrato |
| **Emissão Elemental** | Fogo / Raio Solar | `#FF5E36` / `#FFE64D` | Núcleo do canhão e descargas elétricas |

#### Expressões Faciais (Retratos de Diálogo `96×96 px`)
1. **Entusiasmo Inventivo:** Olhos brilhantes e sorriso aberto apontando uma solução mecânica.
2. **Foco de Oficina:** Óculos baixados nos olhos, língua ligeiramente para fora apertando um parafuso.
3. **Orgulho Fotográfico:** Segurando a Câmera Instantânea com brilho de lente.
4. **Indignação Protetora:** Bochechas infladas quando alguém chama o Grifo Azul de "sucata".

#### Ficha Técnica da Arma: **Chave-Canhão Solar** (*Ōzutsu / Tanegashima Mecânico*)
- **Tipologia Samurai:** Inspirada no ***ōzutsu*** (canhão portátil de mão usado por artilheiros samurais) e nos mecanismos de fecho do ***tanegashima***, fundidos a uma **mandíbula de chave-inglesa articulada estilo *kagi*** (gancho/chave tática japonesa).
- **Dimensões em Escala (`32 PPU`):** Comprimento `0,95 m` (`30 px`), diâmetro do cano `0,22 m` (`7 px`).
- **Componentes Visuais:**
  - **Cano (*Tsutsu*):** Cilindro facetado em *aerobronze* (`#C98A42`) com anéis de resfriamento em laca turquesa e gravações geométricas solares.
  - **Câmara de Cristal:** Tambor lateral transparente onde gira um **cristal solar** (alterna brilho entre vermelho-fogo `#FF5E36` e amarelo-raio `#FFE64D` conforme o elemento selecionado).
  - **Mandíbula *Kagi*:** Na boca/lateral inferior do cano, duas garras dentadas de aço temperado abrem e fecham por pistão hidráulico — permitindo travar a arma em engrenagens gigantes, pontes quebradas e válvulas no mapa 2D para reparos instantâneos.
  - **Coronha (*Dai*):** Coronha curva tradicional de *tanegashima* adaptada com apoio de antebraço para absorver o recuo.
- **Assinatura em Combate 2D:** Lina apoia o *ōzutsu* no quadril ou ombro (e no ombro de Bram no *Disparo Forja-Estrela*), gira o tambor de cristal e dispara feixes de fogo/raio com recuo acrobático.

---

### 2.4. Téo Mistral (15 anos) — *O Estrategista & Chef da Fogueira*

- **Referência de Silhueta (*Samurai Champloo*):** Esguia, ereta e disciplinada à la *Jin* — movimentos econômicos, precisos e elegantes, quebrados apenas pelo humor seco e pela paixão culinária.
- **Altura Canônica:** `1,65 m` (`53 px` úteis a `32 PPU` | célula `64×64 px`).
- **Vestuário & Acessórios:**
  - **Cabeça & Óculos:** Cabelo liso preto-azulado na altura da nuca, preso em rabo baixo solto com franja dividida; **óculos retangulares de meia-armação** (lente que reflete um brilho branco diagonal no clássico gesto *"Acabei de descobrir a receita!"*).
  - **Parte Superior:** ***Haori* longo de chef-estrategista** com **gola alta estruturada** (estilo uniforme culinário + *haori* Edo), abotoadura lateral assimétrica e bordado sutil dos *Guardiões Mistral* na barra.
  - **Faixa *Obi*, Temperos & Caderno:** Faixa *obi* verde-sálvia larga com **estojo cilíndrico de temperos** (frascos em miniatura presos em coldre lateral) e o **Caderno de Receitas** (capa de couro com marcador dourado) preso à cintura.
  - **Parte Inferior & Calçados:** *Hakama* fluida com caimento limpo e meias/botas *tabi-tech* divididas nos dedos para agilidade silenciosa.

#### Paleta Hex — Téo Mistral
| Elemento | Cor | Hex | Uso no Sprite / Textura |
| :--- | :--- | :---: | :--- |
| ***Haori* Longo (Base)** | Marfim / Branco Chef | `#EDEAE2` | Corpo do *haori* e gola alta |
| ***Haori* (Forro & Sombra)** | Cinza-Azulado Frio | `#8C9BAE` | Dobras e interior das mangas |
| **Faixa *Obi* & Detalhes** | Verde Sálvia Mistral | `#2F6B5E` | *Obi*, estojo de temperos, fita do cabelo |
| **Calça *Hakama*** | Ardósia Profunda | `#1E242E` | Base escura elegante nas pernas |
| **Caderno de Receitas** | Couro Castanho | `#7A4B2A` | Capa do caderno na cintura |
| **Cabelo** | Preto-Azulado | `#181E29` | Cabelo liso e sobrancelhas finas |
| **Pele** | Clara Neutra | `#EED0BA` | Rosto e mãos finas |
| **Emissão Vento / Gelo** | Turquesa / Ciano Gelo | `#3CE8B5` / `#99F0FF` | Cortes de vento e gelo das adagas |

#### Expressões Faciais (Retratos de Diálogo `96×96 px`)
1. **Sereno / Analítico:** Expressão calma, sobrancelha levemente erguida observando o campo.
2. **Ideia Brilhante (Brilho nos Óculos):** Mão direita ajustando a ponte dos óculos, lentes completamente brancas de reflexo e meio sorriso confiante.
3. **Exasperado (Cozinha/Kael):** Veia discreta na têmpora ao ver Kael roubando comida da panela ou deixando legumes no canto do prato.
4. **Sorriso Sutil na Fogueira:** Olhar gentil e relaxado ao servir o grupo.

#### Ficha Técnica da Arma: **Adagas-Pêndulo** (*Tantō / Kodachi Duplas com Kusari-Pêndulo*)
- **Tipologia Samurai:** Par assimétrico de ***Tantō / Kodachi*** (uma lâmina curta de empunhadura direta e outra ligeiramente mais longa para pegada invertida) equipadas com ***kusari-fundo*** (correntes curtas com contrapeso) na base do cabo.
- **Dimensões em Escala (`32 PPU`):** Lâmina `0,48 m` (`15 px`) cada + corrente *kusari* de `0,35 m` (`11 px`) com pêndulo.
- **Componentes Visuais:**
  - **Lâmina Direita (Vento):** Aço polido com *hamon* esmeralda-turquesa (`#3CE8B5`) e sulco aerodinâmico que assobia ao cortar o ar.
  - **Lâmina Esquerda (Gelo):** Aço frio azulado com *hamon* ciano-gelo (`#99F0FF`) que deixa microcristais de geada no rastro.
  - **Correntes *Kusari* & Contrapesos:** Presas aos *kashira* (pomos) de ambas as lâminas, duas correntes finas de aço terminam em **pêndulos de relógio de *aerobronze*** em forma de gota/ampulheta. Téo gira as correntes pelos dedos para estender o alcance do golpe e criar vórtices.
- **Assinatura em Combate 2D:** Cortes em "X" ultrarrápidos que aplicam desaceleração de turno (efeito visual de ponteiros girando para trás sobre o inimigo). No *Turbilhão Gourmet*, os pêndulos giram em órbita criando o ciclone que puxa os inimigos para o centro da tela.

---

## 3. Veículos Icônicos

### 3.1. O Grifo Azul (Conversível Real — 3 Fases)

- **Conceito Visual:** Fusão de **conversível clássico retrô-futurista de 4 lugares** (linhas alongadas de roadster dos anos 50/60) com **artesanato samurai em laca japonesa (*urushi*) e *aerobronze***. Construído pelo Rei Régulo e Mestre Dario.
- **Dimensões em Escala (`32 PPU`):** Comprimento `4,20 m` (`134 px`) × Largura `1,80 m` (`58 px`) × Altura `1,25 m` (`40 px` com capota aberta).
- **Paleta Hex do Grifo Azul:**
  - **Lataria Principal (Laca Azul-Cobalto):** `#1B499C` (sombra `#0F295C` / brilho `#457BE0`)
  - **Frisos & Emblema do Grifo:** Ouro Real `#F5B73B`
  - **Aerobronze (Turbinas / Para-choque Cronal):** `#C88A3B`
  - **Estofamento (Couro de Estrada):** Caramelo `#8F5432`
  - **Faróis & Propulsores Solares:** Ciano Cristal `#5CF2FF` / Branco `#FFFFFF`

#### Evolução nas 3 Fases Canônicas:
1. **Fase 1 — Modo Estrada (Capítulos 1 a 4):**
   - Capota conversível aberta revelando os 4 assentos (Kael no volante, Bram no passageiro dianteiro, Lina e Téo atrás).
   - Grade frontal larga em ouro e *aerobronze* com o emblema alado do Grifo; faróis redondos de cristal solar; escapamentos laterais duplos que soltam pequenas faíscas douradas; rádio de cristal brilhante no painel.
2. **Fase 2 — Planador Cronal (Capítulos 5 a 7):**
   - Aprimorado por Mestra Lyra e Lina no Ano 400: recebe o **Para-choque Cronal** em *aerobronze* curvo na dianteira (com runas solares que brilham em ciano ao atravessar Fendas Temporais).
   - Nas laterais, instalam-se as **Turbinas Planadoras de Aerobronze** — carenagens aerodinâmicas que desdobram **asas laterais retráteis** em formato de lâminas de leque japonês (*sensu*), permitindo planar sobre abismos e rios no mapa 2D.
3. **Fase 3 — Modo Voo "Asas do Tempo" (Capítulos 7 a 9):**
   - Com as **Três Centelhas do Coração Solar** (Passado esmeralda, Presente dourado, Futuro prateado) encaixadas no capô/motor, o núcleo brilha como um pequeno sol.
   - As quatro rodas **dobram-se horizontalmente** sob os para-lamas e convertem-se em **propulsores luminosos** apontados para baixo; das turbinas laterais brotam **grandes asas de energia dourada** translúcida com penas geométricas de luz, permitindo voo livre pelos céus das três eras.

### 3.2. Sombra-Veloz (Moto-Planadora da Capitã Nyx)

- **Conceito Visual:** Moto-planadora monoposto de alta velocidade dos *Dragoons de Cinza*, mesclando carenagem esportiva retrô-futurista afilada com linhas de elmo samurai (*kabuto*) e acabamento em **laca negra/prateada** com filetes de mercúrio luminoso.
- **Dimensões em Escala (`32 PPU`):** Comprimento `2,40 m` (`77 px`) × Altura `1,05 m` (`34 px`).
- **Paleta Hex:** Prata Mercúrio `#B8C2CC`, Laca Negra `#181B20`, Detalhes Aerobronze Escuro `#7A5C3E`, Propulsor Violeta-Mercúrio `#9D6BFF`.
- **Diferenciais Visuais:** Roda dianteira coberta por escudo aerodinâmico em bico de corvo; propulsor traseiro sem aro (*hubless*) que bascula para baixo em modo planagem aérea.

---

## 4. Antagonistas & Aliados-Chave

### 4.1. Antagonistas

#### Chanceler Vesper — *Líder do Império de Cinza*
- **Altura:** `1,84 m` (`59 px` a `32 PPU`).
- **Silhueta & Visual:** Figura alta, magra e aristocrática de frieza imóvel. Veste um **manto longo cronomante** cinza-ardósia (`#2A2F3A`) e prata fria (`#9AA5B4`), com gola alta rígida em formato de mostrador partido e ombreiras angulares inspiradas em *sode* samurai. Sob o manto, engrenagens paradas e um medalhão fechado com o retrato de sua irmã **Íris**. Rosto pálido, cabelo longo prateado preso atrás e expressão serenamente melancólica (nunca caricatural).
- **Arma — Cajado-Naginata Cronal (*Shakujō / Naginata* Temporal):** Haste longa escura terminada em uma lâmina curva de *naginata* prateada envolta por **anéis metálicos de *shakujō*** (bastão de monge japonês) que funcionam como astrolábio/relógio parado; no centro, um cristal cinzento-âmbar que racha no Capítulo 6.

#### Capitã Nyx, a Lâmina de Mercúrio (17 anos) — *Rival / Aliada no Ato 3*
- **Altura:** `1,68 m` (`54 px` a `32 PPU`).
- **Silhueta & Visual:** Ágil e cortante. Veste **jaqueta militar neo-samurai** curta em prata escovada (`#A7B2BF`) e grafite (`#22262E`) com ombreira assimétrica no braço esquerdo, lenço tático escuro cobrindo o pescoço (ou queixo nas perseguições) e calça justa com botas de pilotagem magnéticas. Cabelo curto branco-prateado com franja lateral cobrindo parcialmente um olho; olhos violeta-frio. Nos Atos 1–2 carrega insígnia do Império de Cinza; no Ato 3 remove o brasão imperial e luta com o lenço solto ao vento.
- **Arma — Lâmina de Mercúrio (*Nodachi / Naginata* de Mercúrio):** Espada longa *nodachi* de empunhadura estendida (permitindo golpes amplos como *naginata* em cima da moto *Sombra-Veloz*), com sulco central preenchido por **mercúrio líquido luminescente** (`#C2D6FF` / `#9D6BFF`) que deixa rastros prateados no ar.

#### Cronófago, a Serpente das Horas — *O Devorador do Amanhã*
- **Escala Colossal (`32 PPU`):** Comprimento total superior a `18,0 m` (`576+ px` segmentado em múltiplas partes no diorama 2D/3D); cabeça sozinha mede `3,20 m` (`102 px`).
- **Silhueta & Visual:** Serpente mecânico-orgânica colossal composta por **anéis segmentados de engrenagens ancestrais corrompidas** (bronze enegrecido `#2B241F` e ferro oxidado `#3B3F47`) entremeados por placas de **cristal escuro corrompido** (`#1A0F24` com veios violeta-carmesim `#D92B6B`).
- **Detalhes-Chave:** A cabeça remete a uma máscara *oni* / dragão mecânico cuja mandíbula inferior forma metade de uma ampulheta quebrada; no peito/garganta brilha o núcleo distorcido da energia solar devorada, visível quando o Grifo Azul racha sua couraça no Capítulo 9.

---

### 4.2. Notas Visuais Concisas — Aliados-Chave

| Personagem | Era | Altura (`32 PPU`) | Paleta & Assinatura Visual |
| :--- | :---: | :---: | :--- |
| **Rei Régulo** | Ano 1000 | `1,82 m` (`58 px`) | Sobretudo real azul-cobalto e ouro (`#1E3A6D` / `#F5B73B`) com corte prático de viajante (lembra um Kael maduro); barba curta bem cuidada, sorriso caloroso e **anel da Centelha do Presente**. |
| **Mestre Dario** | Ano 1000 | `1,70 m` (`54 px`) | Macacão de mecânico cáqui manchado de óleo (`#8C7355`), camisa xadrez/listrada arregaçada, bigode branco espesso, lente de aumento articulada num olho e chave mestra na cintura. |
| **Mestra Lyra** | Ano 400 | `1,72 m` (`55 px`) | Avental pesado de couro de forja sobre *hakama* verde-esmeralda (`#237A57`), braçadeiras de *aerobronze* brilhante, cabelo castanho trançado com presilhas solares e martelo de forja sagrado. |
| **Anciã Clara** | Ano 1400 | `1,56 m` (`50 px`) | Xale grosso em lã cinza-prata (`#6F7785`) com forro âmbar de farol (`#F29F3D`), cabelo branco preso em coque firme, lanterna de cristal solar na mão e olhar resiliente. |
| **Nico (13 anos)** | Ano 1400 | `1,46 m` (`47 px`) | Casaco acolchoado grande demais em azul-noturno (`#24324A`) com remendos âmbar (`#F29F3D`), gorro com óculos de proteção contra neve de cinzas e mochila de sucata útil. |

---

## 5. Tabela Comparativa Mestre (`32 PPU`)

> Fórmula de conversão: `Altura (px) = arredondar(Altura (m) × 32)`.

| Personagem / Entidade | Idade / Papel | Altura (m) | Altura (`32 PPU`) | Silhueta Dominante | Cores-Assinatura (Hex) | Arma Samurai / Veículo |
| :--- | :---: | :---: | :---: | :--- | :--- | :--- |
| **Kael Valen** | 15 / Herói 1 | `1,60 m` | **`51 px`** | Ágil, *haori* curto assimétrico + *hakama* ajustada | `#1E3A6D` / `#F5B73B` / `#5CF2FF` | **Espada Astral** (*Uchigatana / Tachi Solar*) |
| **Bram Rocha** | 16 / Herói 2 | `1,78 m` | **`57 px`** | Larga/tanque, colete *dō* modular + *obi* largo | `#4A525D` / `#B84A2E` / `#FF7A1A` | **Escudo-Martelo Titã** (*Kanabō-Tate*) |
| **Lina Faísca** | 14 / Herói 3 | `1,50 m` | **`48 px`** | Compacta/elétrica, óculos na testa + avental-kimono | `#E89B2D` / `#2CA6A4` / `#C98A42` | **Chave-Canhão Solar** (*Ōzutsu / Kagi*) |
| **Téo Mistral** | 15 / Herói 4 | `1,65 m` | **`53 px`** | Esguia/ereta, *haori* longo gola alta + óculos | `#EDEAE2` / `#2F6B5E` / `#3CE8B5` | **Adagas-Pêndulo** (*Tantō / Kodachi + Kusari*) |
| **Capitã Nyx** | 17 / Rival-Aliada | `1,68 m` | **`54 px`** | Cortante, jaqueta militar neo-samurai + lenço | `#A7B2BF` / `#22262E` / `#9D6BFF` | **Lâmina de Mercúrio** (*Nodachi/Naginata*) + *Sombra-Veloz* |
| **Chanceler Vesper** | Antagonista | `1,84 m` | **`59 px`** | Vertical/fria, manto longo cronomante | `#2A2F3A` / `#9AA5B4` / `#D6A954` | **Cajado-Naginata Cronal** (*Shakujō/Naginata*) |
| **Rei Régulo** | Aliado (1000) | `1,82 m` | **`58 px`** | Nobre/prática, sobretudo real de estrada | `#1E3A6D` / `#F5B73B` | *Escudo Real de Cristal* |
| **Mestra Lyra** | Aliada (400) | `1,72 m` | **`55 px`** | Robusta/artesã, avental de forja + trança | `#237A57` / `#C88A3B` | *Martelo dos Ferreiros do Sol* |
| **Mestre Dario** | Aliado (1000) | `1,70 m` | **`54 px`** | Atarracada, macacão de oficina + lente | `#8C7355` / `#C98A42` | *Chave Mestra de Oficina* |
| **Anciã Clara** | Aliada (1400) | `1,56 m` | **`50 px`** | Encolhida/firme, xale pesado + lanterna | `#6F7785` / `#F29F3D` | *Lanterna do Domo-Farol* |
| **Nico** | 13 / Aliado (1400) | `1,46 m` | **`47 px`** | Pequena, casaco largo + gorro com visor | `#24324A` / `#F29F3D` | *Estilingue / Ferramenta de Sucata* |
| **Grifo Azul** | Veículo Grupo | `1,25 m` (alt.) / `4,20 m` (comp.) | **`40×134 px`** | Roadster longo + asas retráteis/energia | `#1B499C` / `#F5B73B` / `#C88A3B` | *Modo Estrada -> Planador -> Asas do Tempo* |
| **Sombra-Veloz** | Veículo Nyx | `1,05 m` (alt.) / `2,40 m` (comp.) | **`34×77 px`** | Carenagem afilada estilo *kabuto* | `#B8C2CC` / `#181B20` / `#9D6BFF` | *Moto-Planadora Imperial* |
| **Cronófago** | Chefe Final | `3,20 m` (cabeça) / `18+ m` (corpo) | **`102 px` / `576+ px`** | Serpente segmentada de engrenagens e cristal | `#2B241F` / `#1A0F24` / `#D92B6B` | *Devorador do Amanhã (Multi-partes)* |
