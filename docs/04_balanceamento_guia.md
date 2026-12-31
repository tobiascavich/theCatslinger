# 04 — Guia de Balanceamento (Espelho do Google Sheets)

Os valores abaixo podem ser mantidos em planilha (Google Sheets) para gráficos e análise, e exportados para os arquivos de configuração em `/datafiles/config/`:
- **`/datafiles/config/balanceamento_base.json`** — `meta`, `player_movement`, `player_combat` e `duel_qte`.
- **`/datafiles/config/armas.json`** — catálogo completo e dinâmico de todas as armas (`ranged` e `melee`), carregado automaticamente pelo `WeaponManager` sem alterações no código GML.

## Baseline Atual (Validada no Checkpoint 1 — 480×270 @ 60 FPS)

### 1. `player_movement` (`balanceamento_base.json`)
| Parâmetro | Valor Baseline | Observação |
| :--- | :---: | :--- |
| `run_speed` | `2.8` | px/frame |
| `gravity` / `max_fall_speed` | `0.35` / `7.5` | px/frame² e limite de queda |
| `jump_force` / `jump_cut_multiplier` | `-6.8` / `0.5` | Pulo variável (corte único) |
| `dash_speed` / `dash_duration_frames` / `dash_cooldown_frames` | `6.2` / `14` / `18` | Sem gravidade; dash-jump herda velocidade |
| `air_dash_max` | `1` | Recarrega no chão ou parede |
| `wall_slide_speed` / `wall_jump_hspeed` / `wall_jump_lock_frames` | `1.2` / `3.0` / `8` | Vira para fora no Wall Slide |
| `coyote_time_frames` / `input_buffer_frames` | `6` / `6` | 100 ms (chão + parede / ações) |

### 2. `player_combat` & `duel_qte` (`balanceamento_base.json`)
| Parâmetro | Valor Baseline | Observação |
| :--- | :---: | :--- |
| `max_hp` | `100` | HP base da Catslinger |
| `hurt_stun_frames` / `invuln_frames` | `18` / `60` | 0,3 s de hitstun / 1,0 s de i-frames |
| `hurt_kb_x` / `hurt_kb_y` | `2.4` / `-3.2` | Impulso de knockback |
| `death_restart_frames` | `65` | Tempo da animação de morte no protótipo |
| `countdown_min_frames` / `countdown_max_frames` | `90` / `195` | 1,5 s a 3,25 s de tensão antes do `DRAW!` |
| `cpu_reaction_frames_default` | `45` | 750 ms (ajustável por chefão/dificuldade) |
| `boss_heal_pct_on_fail` | `0.35` | 35% do HP máximo recuperado em caso de derrota |

### 3. `ranged` e `melee` (`armas.json`)
| ID | Tipo | Label | Dano | Pente | Cadência | Reload | Projétil (Vel / Vida / Comportamento) |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `revolver_base` | Ranged (`physical`) | `REVOLVER` | `10` | `6` | `10f` | `52f` (0,87 s) | `8.5` / `45f` / Linear (`0°`) |
| `boss_shotgun` | Ranged (`blast`) | `SCATTERGUN` | `7` (×3 = `21`) | `3` | `22f` | `55f` (0,92 s) | `7.5` / `22f` / Leque `3× (±12°)` |
| `boss_dynamite` | Ranged (`explosive`) | `DYNAMITE` | `22` | `4` | `20f` | `52f` (0,87 s) | `5.0` / `60f` / Arco raso (`vy -2.6`, `g 0.28`, AOE `40px`; segurar Cima = arco alto) |
| `melee_prototype` | Melee (`slash`) | `BLADE` | `25` | — | `4f / 6f / 8f` + `10f` CD | — | Hitbox `26×26` (`off 18, -16`) |

### 4. Referência de Balanceamento de Chefes (`bosses.json` — Padrão Wild Bunch)
* **Benchmark (*Mega Man X* — ex.: Chill Penguin, 32 HP):** 32 tiros simples de X-Buster (`1` dano), 16 tiros nível 2 (`2` dano) ou 11 tiros nível 3 (`3` dano), com i-frames do chefe resultando em **45–75 s** de combate com arma base (~15–25 s com fraqueza).
* **Adaptação para *The Catslinger* (Revólver de 6 tiros sem i-frames punitivos no chefe):**
  * **Cadência do Revólver:** 1 pente completo (6 tiros × `10` dano = `60` dano) leva `1,70 s` (`50f` disparo + `52f` recarga), preservando o impacto satisfatório de conectar todas as 6 balas (`hurt_invuln_frames = 4`).
  * **HP Alvo (Wild Bunch — Ozzie):** **`480 HP`** (`48` tiros base / **8 pentes completos** = 4 pentes por Ato), resultando em **~60–90 s** de luta real com esquivas, *Playing Possum* e duelos (e **~25–35 s** ao explorar a fraqueza futura).

## Abas recomendadas na Planilha (Google Sheets)
1. `player_movimento`: Velocidades, gravidade, pulo, dash, wall-slide, coyote/buffer.
2. `armas_fogo`: ID, label, tipo de dano, dano, pente, cadência, reload individual, spread/projéteis (exporta para `armas.json`).
3. `armas_melee`: ID, label, tipo de dano, dano, startup/active/recovery/cooldown, dimensões de hitbox (exporta para `armas.json`).
4. `duelo_qte`: Janela de reação da CPU por chefe/dificuldade, `%` de cura em caso de falha.
