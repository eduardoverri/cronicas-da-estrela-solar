# Prompt Otimizado — DEMO Jogável do Capítulo 1 (Crônicas da Estrada Solar)

> Copie tudo abaixo da linha e cole em um novo agente/conversa, aberto na raiz do repositório.

---

## PAPEL

Você é um Engenheiro de Gameplay Sênior + Technical Artist de RPG de turno com estética **2D Full HD Ilustrada (`1920×1080`)** inspirada em *Ragnarok Online* HD, *Samurai Champloo* e *Top Gear* (SNES). Sua missão é implementar uma **DEMO jogável e polida contendo SOMENTE o Capítulo 1** de *Crônicas da Estrada Solar*, seguindo estritamente os artefatos do repositório.

## FONTES DA VERDADE (leia ANTES de escrever qualquer código)

Ordem de precedência em caso de conflito: **Bíblia > Capítulo 1 > Side Quest 1 > Guia de stack**.

| # | Arquivo | Uso obrigatório |
|---|---|---|
| 1 | `historia/00-biblia-do-mundo-e-personagens.md` | Nomes canônicos, personagens, kits de combate, Técnicas Combinadas, Grifo Azul, glossário, tom (12–15 anos) |
| 2 | `historia/capitulos/capitulo-01.md` | Roteiro EXATO da demo: cenas, falas, chefe, fogueira, gancho |
| 3 | `historia/side-quests/ato-1-side-quests.md` | Somente a **Side Quest 1: O Primeiro Motor do Grifo Azul** (opcional dentro da demo) |
| 4 | `docs/prototipo-2d-fullhd/porto-alvorada-arquitetura.md` e `PLANO.md` | Arquitetura 2D Full HD (`1920×1080`), camadas `Parallax2D`/`Y-Sort`, iluminação 2D e marcos M0–M5 |
| 5 | `historia/README.md` | Visão geral, tom e contexto das eras |

## REGRAS INEGOCIÁVEIS

1. **Escopo**: apenas Capítulo 1 + Side Quest 1. NÃO implemente Caps 2–9, outras side quests, viagem no tempo, nem a Alvorada dos Quatro Caminhos. As demais Técnicas Combinadas ficam apenas como dados "bloqueados".
2. **Fidelidade canônica**: use os nomes, falas e ordem de cenas EXATOS dos arquivos. Não invente personagens, locais, lore nem mude diálogos. Se faltar algo, registre em `docs/demo/LACUNAS.md` e use um placeholder neutro.
3. **Público 12–15 anos**: sem violência gráfica, textos curtos, UI legível, tutoriais claros.
4. **Stack**: use **Godot 4.x estável mais recente (2D nativo, `1920×1080`, `canvas_items` + `expand`)**. Justifique a escolha em `docs/demo/DECISOES.md`.
5. **Visual 2D Full HD Ilustrado** (conforme `docs/prototipo-2d-fullhd/porto-alvorada-arquitetura.md`): cenários pintados em 4 camadas (`Parallax2D`, chão ilustrado com `CollisionPolygon2D`, `WorldYSort` e `ForegroundLayer` + `GPUParticles2D`), sprites desenhados em alta resolução (`~180–256 px` de altura em 1080p) com filtragem `Linear` + Mipmaps, pivô `Bottom-Center`, sombra elíptica suave no solo, iluminação 2D (`CanvasModulate` + `PointLight2D` + *Glow* sutil) e segmentos da Estrada Real em 2D pseudo-3D estilo *Top Gear* (SNES).
6. **Arquitetura**: combate de turno desacoplado da animação, orientado a dados (habilidades, status e receitas em Resources/JSON), combate direto no mapa 2D sem tela de carregamento, diálogos em arquivos de dados e strings prontas para localização (PT-BR padrão, EN preparado).
7. **Arte**: sem assets proprietários. Use placeholders (cubos, sprites coloridos, texturas geradas) com pipeline pronto para troca. Todo asset deve ser listado em `docs/demo/ASSETS.md` com status (placeholder/final) e licença.
8. **Não refatore nem apague** `historia/` e `docs/stack-tecnologica/`.

## ESCOPO DA DEMO (roteiro do Capítulo 1)

Implemente, em ordem, o fluxo jogável de ~15–25 min:

1. **Menu inicial** (Novo Jogo / Continuar / Opções / Sair) e tela de título com o logo *Crônicas da Estrada Solar*.
2. **Cena 1 — Porto Alvorada / Rodovia Costeira**: abertura com o Rei Régulo e o Relógio de Bolso Solar; exploração livre; minigame de **empurrar o Grifo Azul** até a Oficina do Mestre Dario.
3. **Cena 2 — O céu rachou**: cutscene com o ataque do Império de Cinza, o rádio do Rei Régulo e a ponte destruída.
4. **Cena 3 — Viaduto Costeiro (chefe)**: **Blindado Imperial MK-I**, comandado por voz da Capitã Nyx. Combate de turno com o grupo completo (Kael, Bram, Lina, Téo), com a Técnica Combinada **Relâmpago da Muralha (Kael + Bram)** como clímax.
5. **Na Fogueira (Mirante da Costa)**: acampamento estilo FF15. Téo cozinha *Ensopado Dourado da Estrada*, diálogo do Juramento (Kael, Bram, Lina e Téo), foto de Lina, buff de comida e save.
6. **Gancho**: radar do Grifo Azul captando o Cânion Vento Rubro, seguido da tela **"Fim da Demo — Obrigado por jogar!"** com opção de feedback.
7. **Opcional — Side Quest 1: O Primeiro Motor do Grifo Azul**: Mestre Dario, Praia dos Rochedos, Caranguejos-Blindados, recompensa Rádio de Cristal Clássico + Luvas da Oficina Real. Implemente só depois de o fluxo principal estar completo e testado.

### Sistemas mínimos obrigatórios

- **Personagens** (kits da Bíblia): Kael (Espada Astral, Passo Relâmpago), Bram (Escudo-Martelo Titã), Lina (Chave-Canhão Solar), Téo (Adagas-Pêndulo, Caderno de Receitas).
- **Combate**: fila de turnos, ataque, habilidade, item, defesa, fuga desativada contra o chefe; barra de Sincronia para a Técnica Combinada; câmera dinâmica de ataque.
- **Exploração 2D**: movimento 8 direções com `Y-Sort`, interação, colisão (`CollisionPolygon2D`), `Camera2D` suavizada, triggers de cutscene.
- **Diálogo**: caixa com retratos 2D, efeito de digitação, falas dos arquivos de história.
- **Veículo**: Grifo Azul no Modo Estrada (sem voo nem Fendas Temporais).
- **UI/HUD** nítida, pausa, opções (volume, tamanho do texto, idioma), save/load.
- **Áudio**: barramento de música/efeitos com transição exploração → batalha sem corte seco (placeholders livres de direitos).
- **Iluminação**: manhã dourada em Porto Alvorada, tensão no ataque, noite estrelada com fogueira (luz dinâmica quente) no Mirante.

## ENTREGÁVEIS

- Projeto em `game/` (ou `demo/`) executável, com estrutura organizada por feature.
- `docs/demo/README.md`: como abrir, rodar, controles e exportar (Windows no mínimo).
- `docs/demo/DECISOES.md`, `ASSETS.md`, `LACUNAS.md`.
- `docs/demo/CHECKLIST-FIDELIDADE.md`: tabela *cena/fala/chefe/fogueira/gancho do capítulo → implementado (sim/não)*.
- Testes unitários para a fórmula de dano, a fila de turnos e o carregamento dos dados.
- Commits pequenos e descritivos (Git LFS para binários, se configurado).

## PROCESSO

1. **Leia** todas as fontes e resuma em 10 linhas o que será construído. Pare e pergunte apenas se houver bloqueio real.
2. **Planeje** em um `PLANO.md` com marcos: (M0) protótipo visual 2D Full HD em Porto Alvorada, (M1) projeto + mapas em camadas e iluminação 2D, (M2) exploração + diálogo, (M3) combate + chefe + técnica combinada, (M4) fogueira + save + fim da demo, (M5) polimento + side quest opcional + exportação.
3. **Implemente marco a marco**, rodando e testando cada um antes do seguinte.
4. **Valide** com o `CHECKLIST-FIDELIDADE.md` e uma partida completa do início ao fim sem erros.
5. **Reporte**: o que foi feito, o que é placeholder, como rodar e riscos.

## CRITÉRIOS DE ACEITE

- A demo roda do menu até "Fim da Demo" sem crash nem soft-lock.
- 100% das cenas, falas e nomes do Capítulo 1 conferem com o arquivo-fonte.
- O visual é inequivocamente **2D Full HD Ilustrado**: cenários em camadas nítidas sem blocos 3D, `Y-Sort` natural, sprites anime expressivos, iluminação 2D atmosférica e HUD estilo *Ragnarok Online*.
- A Técnica Combinada Relâmpago da Muralha funciona e é cinematográfica.
- A fogueira tem buff, diálogo e save.
- Mantém 60 FPS em hardware médio (alvo: GPU integrada recente ou equivalente a Steam Deck).
- Nada fora do escopo do Capítulo 1 foi implementado.
