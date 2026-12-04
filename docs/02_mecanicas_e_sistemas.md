# 02 — Mecânicas e Sistemas

## Movimentação (FSM do Jogador)
- **Estados Implementados (11):** `Idle`, `Run`, `Jump`, `Fall`, `Dash`, `WallSlide`, `WallJump`, `Melee`, `Hurt`, `Dead`, `DuelQTE`.
- **Controles Padrão (`scr_input_manager` — Teclado + Gamepad com hot-plug):**
  - **Teclado (Action-Platformer clássico):** Setas (Mover) | `Z` / `Space` (Pulo) | `X` (Arma de Fogo / Saque no Duelo) | `C` / `Shift` (Dash) | `V` (Corpo-a-Corpo) | `B` / `S` (Rotacionar Arma de Fogo) | `Esc` / `Enter` (Pause).
  - **Gamepad:** D-Pad / Analógico E (Mover) | `A / Cross` (Pulo) | `X / Square` ou `RT` (Arma de Fogo / Saque) | `RB` / `LB` / `B` (Dash) | `Y / Triangle` (Corpo-a-Corpo) | `LT` (Rotacionar Arma) | `Start` (Pause).
- **Game Feel:** Coyote Time (chão + parede / Wall Coyote) e Input Buffering consumível ativos para pulo, dash, arma de fogo e corpo-a-corpo (`coyote_time_frames`, `input_buffer_frames` em `balanceamento_base.json`).
- **Regras de Mobilidade (validadas no Checkpoint 1):**
  - Resposta no primeiro frame: toda troca de estado já aplica velocidade no mesmo frame; pulo bufferizado dispara no exato frame da aterrissagem.
  - **Pulo variável:** soltar o botão corta a subida uma única vez (`jump_cut_multiplier`).
  - **Dash:** horizontal e sem gravidade. No ar é limitado (`air_dash_max`), recarregado ao tocar o chão ou uma parede.
  - **Dash-Jump (estilo Mega Man X):** pular durante o dash no chão (ou via Coyote Time ao sair de uma borda dashando) mantém `dash_speed` no ar até aterrissar.
  - **Wall Slide:** segurar na direção da parede durante a queda; a personagem vira para fora (pronta para atirar).
  - **Wall Jump:** possível em qualquer estado aéreo encostado na parede ou dentro do Wall Coyote Time. Chute com trava curta (`wall_jump_hspeed`, `wall_jump_lock_frames`); segurar dash no wall jump herda `dash_speed`.

## Sistema de Combate
- **Separação Física vs. Dano (`scr_combat_system`):**
  - A máscara física (`spr_player_mask`, `14×30px` simétrica) trata apenas de terreno via `move_and_collide`.
  - Dano usa exclusivamente `Hurtbox` (vulnerável, `10×24px` na Catslinger com i-frames) e `Hitbox` (ofensiva, contínua ou single-hit) gerenciadas pelo `CombatManager` em coordenadas de mundo AABB.
- **Sistema de Armas 100% Data-Driven (`scr_weapon_system` + `datafiles/config/armas.json`):**
  - Todas as armas de fogo e corpo-a-corpo são cadastradas em `/datafiles/config/armas.json` (dano, tipo de dano, pente, cadência, tempo de recarga individual, velocidade/alcance do projétil, leque/spread, cores de HUD e hitbox melee) e carregadas dinamicamente sem hardcode no GML.
- **Slot de Arma de Fogo (Botão Dedicado `X`):**
  - Começa com o **Revólver de 6 tiros** (`revolver_base`: munição infinita, entra em *cooldown* automático de recarga de `45f` após as 6 balas). Disparo paralelo à movimentação (Run & Gun).
  - Novas armas de fogo obtidas de chefes (ex.: protótipo `boss_shotgun` / `SCATTERGUN`, leque de 3 projéteis `±12°`, pente `3`, recarga `55f`) são alternadas/rotacionadas neste slot (`B`/`S` ou `LT`), cada uma preservando seu próprio pente e tempo de recarga.
- **Slot Corpo-a-Corpo (Botão Dedicado `V`):**
  - Gerenciado de forma independente do slot de arma de fogo (`melee_enabled`, rotação própria `next_melee()`). Na campanha inicia bloqueado até a obtenção da primeira arma corpo-a-corpo (ativo no protótipo para testes).
  - Segue fases `startup_frames` → `active_frames` (Hitbox dedicada ativa) → `recovery_frames` + `cooldown_frames`, utilizável no chão, no ar ou cancelando dash.

## Duelos do Velho Oeste (Finalizador de Chefes — `scr_duel_system`)
- **Gatilho:** HP do chefão chega a `0` (ou limiar final).
- **Fluxo:** `INTRO` (barras cinematográficas letterbox + close dramático nos olhos de ambos) → `WAIT` (countdown aleatório entre `countdown_min_frames` e `countdown_max_frames`; apertar antes gera queimada de largada `FOUL!`) → `DRAW!` (sinal visual com barra regressiva contra a CPU; padrão `45f / 750ms`, customizável por chefão/dificuldade via `_cpu_frames_override`) → `RESULT` (exibe `YOU ms | CPU ms`).
- **Vitória:** Chefão é derrotado definitivamente e desbloqueia sua arma de recompensa.
- **Derrota (ou Queimada de Largada):** Chefão recupera uma porcentagem do HP (`boss_heal_pct_on_fail` = `35%` na baseline) e o combate normal retoma com i-frames curtos de proteção.

## Progressão Secundária
- **Loja / Recompensas:** Dinheiro das caçadas compra itens e auxílios para aliviar a dificuldade.
- **Relíquias Egípcias (Ocultas):** Upgrades permanentes de poder, mobilidade, vida e resistência espalhados pelas fases.
