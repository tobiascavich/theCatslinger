# 02 — Mecânicas e Sistemas

## Movimentação (FSM do Jogador)
- **Estados Base:** `Idle`, `Run`, `Jump`, `Fall`, `Dash`, `WallSlide`, `WallJump`, `Hurt`.
- **Game Feel:** Coyote Time e Input Buffering ativos para pulo, dash e ataques.

## Sistema de Combate
- **Slot de Arma de Fogo (Botão Dedicado):**
  - Começa com o **Revólver de 6 tiros** (munição infinita, mas entra em *cooldown* de recarga após disparar as 6 balas).
  - Novas armas de fogo obtidas de chefes são alternadas/rotacionadas neste slot.
- **Slot Corpo-a-Corpo (Botão Dedicado):**
  - Inicia bloqueado até a obtenção da primeira arma corpo-a-corpo.
  - Armas corpo-a-corpo obtidas são alternadas/rotacionadas neste slot, independente da arma de fogo equipada.

## Duelos do Velho Oeste (Finalizador de Chefes)
- **Gatilho:** HP do chefão chega a 0 (ou limiar final).
- **Fluxo:** Transição dramática (close nos olhos de ambos) -> Countdown -> Quick Time Event (QTE) de reação contra a CPU.
- **Vitória:** Chefão é derrotado definitivamente.
- **Derrota:** Chefão recupera uma porcentagem do HP (`duel_boss_heal_pct` no JSON) e o combate normal retoma.

## Progressão Secundária
- **Loja / Recompensas:** Dinheiro das caçadas compra itens e auxílios para aliviar a dificuldade.
- **Relíquias Egípcias (Ocultas):** Upgrades permanentes de poder, mobilidade, vida e resistência espalhados pelas fases.