# 02 — Mecânicas e Sistemas

## Movimentação (FSM do Jogador)
- **Estados Base:** `Idle`, `Run`, `Jump`, `Fall`, `Dash`, `WallSlide`, `WallJump`, `Hurt`.
- **Game Feel:** Coyote Time e Input Buffering ativos para pulo, dash e ataques.
- **Regras de Mobilidade (implementadas no Checkpoint 1):**
  - Resposta no primeiro frame: toda troca de estado já aplica velocidade no mesmo frame.
  - **Pulo variável:** soltar o botão corta a subida uma única vez (`jump_cut_multiplier`).
  - **Dash:** horizontal e sem gravidade. No ar é limitado (`air_dash_max`), recarregado ao tocar o chão ou uma parede.
  - **Dash-Jump (estilo Mega Man X):** pular durante o dash no chão, ou sair de uma borda dashando, mantém `dash_speed` no ar até aterrissar.
  - **Wall Slide:** segurar na direção da parede durante a queda; a personagem vira para fora (pronta para atirar).
  - **Wall Jump:** possível em qualquer estado aéreo encostado na parede. Chute com trava curta (`wall_jump_hspeed`, `wall_jump_lock_frames`); depois da trava, segurar para a parede permite escalar a mesma parede. Segurar dash no wall jump herda `dash_speed`.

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