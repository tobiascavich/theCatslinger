# 06 — Ficha Técnica: Chefões (Wild Bunch + Anubis)

*The Catslinger • Fonte: `docs/06_ficha_chefoes.md` • Atualizado em 2026-12-22*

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
* **Traços Visuais-Chave para Gameplay:** Cauda preênsil pelada (usada para se pendurar no trilho/vigas do teto), macacão surrado sobre ceroula inteiriça, pelos ouriçados, chapéu amassado estilo *Stinky Pete* e brilho dourado no olho durante a transição de fase (prenúncio de Anubis).

### 2. Estrutura de Arena (Combate em 2 Atos)
* **Arena Fase 1 (100% → 50% HP):**
  * Sala retangular padrão de mineração (proporção semelhante à `rm_test_boss`) com piso plano para leitura clara das parábolas e viga/trilho superior contínuo.
  * Visualmente predominam elementos de Velho Oeste/mineração, com indícios egípcios discretos nas rochas de fundo.
* **Arena Fase 2 (50% → 0% HP — Subnível):**
  * Acessada após Ozzie explodir o piso da Fase 1.
  * **Piso irregular/escalonado**, projetado para manter a Catslinger permanentemente alinhada à linha de colisão dos trilhos (eliminando pontos seguros onde o jogador poderia ignorar o carrinho sem desviar).
  * Contém **1 alavanca central** e **4 saídas de túneis** com trilhos que se cruzam passando pelo meio da tela.
  * Visualmente, as referências egípcias ficam explícitas (pilares quebrados, hieróglifos gravados na rocha e relevos dourados).

### 3. Gatilho de Transição — "Fingindo de Morto" (*Playing Possum*)
* **Condição de Disparo:** Ao atingir **50% de HP** na Fase 1, Ozzie recua para o canto da tela e aciona `scr_duel_system` em modo de duelo intermediário (`is_phase_transition = true`), sem finalizar o combate.
* **Resultado A — Jogador VENCE o Duelo (50% HP):**
  1. Ozzie cai fingindo-se de morto e dispara a animação/jingle de vitória da Catslinger (manter duração enxuta de ~1,5s a 2,0s para não cansar em re-tentativas).
  2. No encerramento da pose, o olho de Ozzie brilha em dourado; ele salta rindo e arremessa uma dinamite contra o chão.
  3. O piso da Fase 1 é destruído, ambos caem para o subnível da Fase 2 e a luta recomeça com Ozzie em **50% HP**.
* **Resultado B — Jogador PERDE o Duelo (ou `FOUL!`):**
  1. Ozzie recupera vida até **75% do HP máximo** (override de `+25%` em vez dos `35%` da baseline em `balanceamento_base.json`).
  2. O combate retoma na Fase 1 e o evento de duelo volta a disparar assim que Ozzie retornar a **50% HP**.
* **Finalização Real (0% HP na Fase 2):** Dispara o Duelo QTE definitivo padrão, derrotando o chefe e desbloqueando a Dinamite no `WeaponManager`.
* **Precedentes Históricos:** Quebra de regra de UI/vitória estilo **King K. Rool** (*Donkey Kong Country*) e **Guardian Ape** (*Sekiro*).

### 4. Padrões de Ataque (Física, Regras de IA & Precedentes)

#### Ataque 1 — Pavio Curto (Parábola) `[Ataque Principal — Fases 1 e 2]`
* **Física:** Ozzie lança 2 a 3 bananas de dinamite em arcos parabólicos com velocidades horizontais escalonadas (`vx` curto/médio/longo + gravidade própria).
* **Colisão & Detonação:** Dano reservado individual por banana. Se atingir a Catslinger ou ela esbarrar na dinamite, detona imediatamente aplicando dano; caso contrário, percorre/rola até o limite lateral da tela e detona no final.
* **Lógica Anti-Corner / Anti-Abuso:** Antes de iniciar o arremesso, a IA verifica a distância até a parede na direção atual (`facing`). Se Ozzie estiver muito próximo de um dos lados da tela virado para a parede, ele gira automaticamente (com breve *telegraph* de ~12–15 frames) para cobrir mais tela e impedir que o jogador abuse continuamente das suas costas.
* **Precedentes Históricos:** **Bomb Man** (*Mega Man 1*), **Grenade Man** (*Mega Man 8*) e **Paco Loco** (*Sunset Riders*).

#### Ataque 2 — Trilho Aéreo / Desabamento Programado `[Fases 1 e 2]`
* **Física:** Ozzie se pendura no teto/trilho superior com a cauda e escolhe posições aleatórias para encaixar 3 a 4 bananas de dinamite.
* **Regra de Coluna Segura:** O sorteio de posições impõe espaçamento mínimo garantindo ao menos 1 vão livre de 48 px (3 tiles), evitando padrões impossíveis de desviar.
* **Detonação em Sequência:** As dinamites explodem após um tempo na ordem em que foram encaixadas, provocando a queda de pedras do teto sobre a posição correspondente.
* **Intenção de Design:** Obriga o jogador a ler e memorizar a sequência de queda das pedras em vez de apenas correr para frente desviando no reflexo.
* **Precedentes Históricos:** **Guts Man** (*Mega Man 1*), **Mole Knight** (*Shovel Knight*) e **Blast Hornet / Tunnel Rhino** (*Mega Man X3*).

#### Ataque 3 — Carrinho Explosivo `[Exclusivo Fase 2 — Obrigatório ao menos 1x por combate]`
* **Física:** Ozzie se desloca até a **alavanca no centro da sala** e a aciona. Um *telegraph* claro (~36–48 frames: som metálico + sinal luminoso na boca do túnel sorteado) indica qual das **4 saídas** será ativada. Um carrinho carregado de dinamite cruza o meio da tela em alta velocidade pelos trilhos.
* **Interação com o Piso Irregular & Dano:** Como o piso irregular mantém o jogador sempre em linha de colisão com a rota do carrinho, a evasão ativa (pulo, *wall-jump* ou *air-dash*) é obrigatória. O impacto aplica **dano alto** (superior ao de uma banana de Pavio Curto).
* **Garantia na FSM:** A Fase 2 inicia com flag `minecart_used = false`, garantindo o disparo do ataque logo na primeira rotação pós-queda (ou com prioridade máxima até ocorrer ao menos uma vez), entrando depois no seletor ponderado com anti-repetição.
* **Precedentes Históricos:** **Charge Man** (*Mega Man 5*), **Slash Beast** (*Mega Man X4*), **Fase do Trem de *Sunset Riders*** e **Phantom Express** (*Cuphead*).

### 5. Rascunho Técnico da Arma Recompensa — Dinamite (`config/armas.json`)
* **Identificador & Slot:** `boss_dynamite` | Slot: `ranged` | `damage_type`: `explosive`.
* **Comportamento Base:** Projétil com gravidade (arco parabólico) que detona no impacto com Hurtbox inimiga ou ao final da trajetória/quique, gerando Hitbox breve de explosão em área (AOE).
* **Interação Sistêmica:** Destrói blocos rachados (acesso a Relíquias Egípcias ocultas) e coberturas leves de inimigos/chefes entrincheirados.

---

## Chefão Final: Anubis
* **Estrutura:** 2 a 3 fases distintas.
* **Detalhes das Fases:** TBD

*The Catslinger — Espelho oficial de `docs/06_ficha_chefoes.md` • GameMaker Studio 2 (480×270 · 16×16 · 60 FPS)*
