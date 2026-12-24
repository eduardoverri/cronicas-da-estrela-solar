# Guia de Geração de Sprites — Padrão *Ragnarok Online*

> **Referência Visual:** Sprites clássicos 2D isométricos de ***Ragnarok Online* (Lee Myung-jin)** integrados ao traço anime/samurai de [01-quarteto-samurai-champloo.png](../identidade-visual/assets/01-quarteto-samurai-champloo.png) e [02-personagens-e-armas-samurai.md](../identidade-visual/02-personagens-e-armas-samurai.md).

---

## 1. Especificações Técnicas do Sprite *Ragnarok Online*

| Parâmetro | Padrão *Ragnarok Online* | Aplicação em *Crônicas da Estrada Solar* |
| :--- | :--- | :--- |
| **Célula / Canvas** | Até **`128×128 px`** | **`128×128 px`** (comporta armas samurai amplas sem corte). |
| **Altura Útil do Personagem** | **`~70–130 px`** (média **`88–104 px`**) | **`~96 px`** de altura útil (Bram ligeiramente mais largo/alto que Kael). |
| **Largura Típica** | **`45–80 px`** | **`50–76 px`** (excluindo pontas de arma). |
| **Proporção (Head-to-Body)** | **Super-Deformed / Semi-Chibi (`1:2.5` a `1:3`)** | Cabeça expressiva com cabelo grande e brilhante (~35–40% da altura) + tronco/membros compactos. |
| **Ângulo de Câmera** | **Isométrico 3/4 elevado (~30°–35°)** | 8 direções (usando a diagonal **Sudeste 3/4** como *seed* mestre). |
| **Pivô / Âncora** | **`Bottom-Center`** | Pés ancorados em `(64, 124)` dentro da célula `128×128`. |
| **Paleta e Sombreamento** | **256 cores** (índice 0 transparente), 3–4 tons por material | *Cel-shading* suave em *clusters* com luz vinda de **cima-esquerda**, sem *dithering* pesado de 15 cores. |
| **Contornos (*Outlines*)** | **Seletivos / Coloridos (*Sel-out*)** | Contorno externo escuro (não preto puro `#000000`); linhas internas na cor escura do próprio material (azul-escuro no *haori*, marrom no cabelo). |

---

## 2. Pipeline de Geração e Normalização

1. **Seed Mestre (3/4 Sudeste):** gerar o personagem isolado em pose *idle* olhando para baixo-direita (diagonal 3/4 de RO), sobre fundo sólido magenta `#FF00FF` sem sombra nem chão.
2. **Normalização Determinística (`normalize_ro_sprite.ps1`):**
   - Remove o fundo `#FF00FF` por *flood-fill* a partir das bordas + passadas de descontaminação de franja (zero halo rosa, alpha real `0` ou `255`).
   - Recorta o *bounding box* justo e redimensiona preservando proporção para ~`96 px` de altura dentro de **`128×128 px`**, ancorado em **`Bottom-Center`**.
   - Gera `ro_preview_sheet.png` em escala `1×` (`128×128`) e zoom `3×` (`384×384`) sobre fundo xadrez para inspeção.
3. **Expansão de Direções & Frames (após aprovação do Seed):**
   - A partir do *seed* aprovado (nunca em cadeia), derivar as demais direções (**Sul, Sudeste, Leste, Nordeste, Norte** + espelhamento horizontal para Oeste/Noroeste/Sudoeste) e ciclos de **Idle (2–4 frames)** e **Walk (4–6 frames)**.
