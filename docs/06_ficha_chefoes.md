# 06 — Ficha Técnica: Chefões (Wild Bunch + Anubis)

*The Catslinger • Fonte: `docs/06_ficha_chefoes.md` • Atualizado em 2026-12-31*

Elenco dos 8 alvos principais da Wild Bunch (cada um com arma recompensada e fraqueza), especificações técnicas de combate e estrutura do chefão final Anubis.

---

## Wild Bunch (8 Chefões Principais)

Tabela de definição dos contratos da Wild Bunch (preenchimento progressivo durante a pré-produção):

| # | Nome do Chefão | Tema da Fase | Arma Obtida (Tipo) | Fraqueza |
| :---: | :--- | :--- | :--- | :--- |
| 01 | **Ozzie "Stinky" O'Possum** *(PT-BR: a confirmar — ex.: Ozzie "Catinga" O'Gambá)* | Mina Vertical (Fundo Egípcio) | Dinamite (Ranged / Explosivo) | TBD |
| 02 | TBD *(Rascunho: Pavão)* | TBD *(Fazenda / Casa Grande)* | TBD *(Chicote — Melee)* | TBD |
| 03 | TBD *(Rascunho: Javali)* | TBD *(Forte)* | TBD *(Escopeta / Scattergun — Ranged)* | TBD |
| 04 | TBD | TBD | TBD | TBD |
| 05 | TBD | TBD | TBD | TBD |
| 06 | TBD | TBD | TBD | TBD |
| 07 | TBD | TBD | TBD | TBD |
| 08 | TBD | TBD | TBD | TBD |

---

## Ficha Técnica — Boss 01: Ozzie "Stinky" O'Possum

### 1. Identidade & Escala (480×270 · Tiles 16×16 · 60 FPS)
* **Espécie / Arquétipo:** Gambá (*Opossum* / saruê) minerador insano por isolamento e contato com metais pesados.
* **Escala & Colisões:** Sprite no padrão Wild Bunch (**50–68 px** de altura visual), com máscara física de terreno separada de `Hurtbox` e `Hitbox` via `scr_combat_system`.
* **Traços Visuais-Chave para Gameplay:** Cauda preênsil pelada (usada para se pendurar no gancho central do teto), macacão surrado sobre ceroula inteiriça, pelos ouriçados, chapéu amassado estilo *Stinky Pete* e brilho dourado no olho durante a transição de fase (prenúncio de Anubis).

### 2. Estrutura de Arena (Antessala + Combate em 2 Atos)
* **Antessala Pré-Boss (Estilo *Mega Man X*):**
  * Corredor horizontal antes da porta metálica do chefão com instruções de controles gravadas na parede acima do corredor (fixas no mundo — não acompanham o jogador ao entrar na arena).
  * Ao encostar na porta metálica, a folha sobe, a câmera desliza para a arena enquanto a Catslinger atravessa a passagem e a porta se fecha atrás dela, iniciando o combate e revelando a barra de HP do Ozzie.
* **Arena Fase 1 (100% → 50% HP):**
  * Sala retangular padrão de mineração com piso plano destrutível para leitura clara das parábolas, **gancho central** e **5 buracos estruturais** no teto.
  * Visualmente predominam elementos de Velho Oeste/mineração, com indícios egípcios discretos nas rochas de fundo.
* **Arena Fase 2 (50% → 0% HP — Subnível Egípcio):**
  * Acessada após Ozzie explodir o piso da Fase 1 (que era o teto do Ato 2 — portanto **não há mais teto intacto, gancho nem buracos** na Fase 2, apenas as bordas quebradas da queda).
  * **Piso liso/plano** (igual à Fase 1), garantindo leitura limpa das parábolas e das colunas de fogo sequenciais do *Chain Blast*.
  * Visualmente, as referências egípcias ficam explícitas (pilares quebrados, friso dourado no piso, hieróglifos gravados na rocha e relevos dourados).

### 3. Gatilho de Transição — "Fingindo de Morto" (*Playing Possum*)
* **Condição de Disparo:** Ao atingir **50% de HP** na Fase 1, um impacto em **câmera lenta dramática (slow-mo)** empurra Ozzie num recuo cambaleante até o canto oposto da tela, seguido de uma breve pausa tensa antes de acionar `scr_duel_system` em modo intermediário (`is_phase_transition = true`).
* **Resultado A — Jogador VENCE o Duelo (50% HP):**
  1. Em **slow-mo teatral**, Ozzie gira para trás e "cai duro" de costas no chão (futuro sprite de queda giratória), disparando então a falsa vitória da Catslinger (~1,65s para não cansar em re-tentativas).
  2. No encerramento da pose, o olho de Ozzie brilha em dourado; ele salta rindo e arremessa uma dinamite contra o chão.
  3. O piso da Fase 1 é destruído, ambos caem para o subnível da Fase 2 e a luta recomeça com Ozzie em **50% HP**.
* **Resultado B — Jogador PERDE o Duelo (ou `FOUL!`):**
  1. Ozzie recupera vida até **75% do HP máximo** (override de `+25%` em vez dos `35%` da baseline em `balanceamento_base.json`).
  2. O combate retoma na Fase 1 e o evento de duelo volta a disparar assim que Ozzie retornar a **50% HP**.
* **Finalização Real (0% HP na Fase 2):** Slow-mo breve de impacto + Duelo QTE definitivo padrão, derrotando o chefe e desbloqueando a Dinamite no `WeaponManager`.
* **Precedentes Históricos:** Quebra de regra de UI/vitória estilo **King K. Rool** (*Donkey Kong Country*) e **Guardian Ape** (*Sekiro*).

### 4. Padrões de Ataque (Física, Regras de IA & Precedentes)

#### Ataque 1A — Pavio Curto (Parábola) `[Ataque Principal — Fases 1 e 2]`
* **Física:** Ozzie lança 2 a 3 bananas de dinamite em arcos parabólicos com velocidades horizontais escalonadas (`vx` curto/médio/longo + gravidade própria).
* **Colisão & Detonação:** Dano reservado individual por banana. Se atingir a Catslinger ou ela esbarrar na dinamite, detona imediatamente aplicando dano; caso contrário, percorre/rola até o limite lateral da tela e detona no final.
* **Lógica Anti-Corner / Anti-Abuso:** Antes de iniciar o arremesso, a IA verifica a distância até a parede na direção atual (`facing`). Se Ozzie estiver muito próximo de um dos lados da tela virado para a parede, ele gira automaticamente (com breve *telegraph* de ~12–15 frames) para cobrir mais tela e impedir que o jogador abuse continuamente das suas costas.
* **Precedentes Históricos:** **Bomb Man** (*Mega Man 1*), **Grenade Man** (*Mega Man 8*) e **Paco Loco** (*Sunset Riders*).

#### Ataque 1B — Salto Dinamite (`JumpBomb`) `[Variação Aérea — Fases 1 e 2]`
* **Física:** De forma alternada/aleatória no seletor de ataques, Ozzie se agacha e dá um salto alto vertical. No ponto mais alto do pulo (*apex hang* breve), arremessa **2 dinamites em linha reta** (sem gravidade) diretamente para **2 dos 3 terços da sala**, deixando sempre **1/3 da arena seguro** para posicionamento.
* **Leitura & Detonação:** Linhas curtas de mira e marcações no solo indicam os dois terços visados; ao tocar o piso, cada dinamite gera uma explosão ampla cobrindo seu terço sem invadir a zona segura.

#### Ataque 2 — Gancho no Teto / Desabamento Estilo Guts Man (`CeilingSwing`) `[Exclusivo Fase 1]`
* **Física:** Ozzie salta e se pendura pelo rabo em um **gancho central no teto**, balançando como um pêndulo de lado a lado enquanto arremessa 3 dinamites dentro de **5 buracos estruturais no teto** (sempre preservando 2 colunas inteiras livres).
* **Detonação em Sequência & Fragmentação Guts Man:** As dinamites encaixadas nos buracos explodem na ordem arremessada, derrubando **rochas grandes (`36×36px`)**. Ao atingir o piso, cada rocha grande se quebra em **4 pedras menores (`12×12px`)** que saltam em arcos curtos na região de impacto e também ferem a Catslinger.
* **Coerência de Arena:** Não é usado na Fase 2, pois o teto do Subnível Egípcio já foi destruído por Ozzie na transição do Ato 1 — dando lugar ao *Chain Blast*.
* **Intenção de Design:** Combina memorização da sequência de queda com controle de espaço local nos estilhaços.
* **Precedentes Históricos:** **Guts Man** (*Mega Man 1*), **Mole Knight** (*Shovel Knight*) e **Blast Hornet / Tunnel Rhino** (*Mega Man X3*).

#### Ataque 3 — Chain Blast (`ChainBlast`) `[Exclusivo Fase 2 — Substitui Gancho no Teto, Obrigatório na 1ª rotação]`
* **Histórico de Design (Revisão de Playtest 2026-12-31):** Substituiu o antigo conceito de *Carrinho Explosivo* (considerado deslocado da identidade pirotécnica do Ozzie e visualmente estranho sobre piso escalonado).
* **Física:** Ozzie corre para o canto mais próximo, faz um agachamento de *telegraph* (`22f` — `"CHAIN!"`) e salta em um arco amplo de um canto da arena até o outro, deixando um rastro de **6 dinamites** espaçadas uniformemente (`70 px` entre centros) pelo piso liso.
* **Explosões em Cadeia (Colunas de Fogo):** Após pousarem no chão, as dinamites detonam em sequência na ordem do salto (`1 → 6`, intervalo de `16f` entre explosões), erguendo **colunas verticais de fogo** (`34 px` visuais / `28 px` hitbox justa × `168 px` de altura, ativas por `14f` + `10f` de dissipação segura).
* **Duas Rotas de Esquiva (Skill Expression):**
  1. **Posicionamento de Precisão (Mais difícil):** Encaixar a Catslinger nos vãos livres entre duas colunas adjacentes (`42 px` de hitbox livre para `10 px` de hurtbox).
  2. **Leitura de Timing / Travessia:** Como cada coluna desliga sua hitbox `2f` antes da próxima acender, o jogador pode cruzar a onda com dash/corrida passando pelo espaço que acabou de explodir.
* **Garantia na FSM:** A Fase 2 inicia com flag `chain_blast_used = false`, garantindo o disparo do ataque logo na primeira rotação pós-queda, entrando depois no seletor ponderado com anti-repetição (e aguardando as colunas apagarem antes do próximo ataque).
* **Precedentes Históricos:** **Flame Mammoth / Magma Dragoon** (*Mega Man X / X4*), **Fire Man / Heat Man** (*Mega Man 1 / 2*) e **Grim Matchstick / Cagney** (*Cuphead*).

### 5. Arma Recompensa — Dinamite (`config/armas.json`)
* **Identificador & Slot:** `boss_dynamite` | Slot: `ranged` | `damage_type`: `explosive`.
* **Comportamento Base:** Projétil em **arco raso e ágil** (`bullet_speed = 5.0`, `arc_vy = -2.6`, `arc_gravity = 0.28`) que atravessa a altura de inimigos comuns (~24 px) sem passar por cima e detona imediatamente ao atingir inimigo, parede ou chão, gerando explosão AOE generosa (`explosion_radius = 40 px`, dano `22`, pente `4`). Segurar **CIMA** ao disparar lança um arco alto (`arc_vy × 1.65`) para atingir alvos no teto ou plataformas elevadas.
* **Interação Sistêmica:** Destrói blocos rachados (acesso a Relíquias Egípcias ocultas) e coberturas leves de inimigos/chefes entrincheirados.

### 6. Referência de Balanceamento (`bosses.json`)
* **HP do Ozzie:** **`480 HP`** (`240 HP` por Ato = **24 tiros de Revólver / 4 pentes** na Fase 1 + **24 tiros / 4 pentes** na Fase 2 → **48 tiros base no total**, ~60–90 s de combate considerando esquivas, transições e duelos).

---

## Chefão Final: Anubis
* **Estrutura:** 2 a 3 fases distintas.
* **Detalhes das Fases:** TBD

*The Catslinger — Espelho oficial de `docs/06_ficha_chefoes.md` • GameMaker Studio 2 (480×270 · 16×16 · 60 FPS)*
