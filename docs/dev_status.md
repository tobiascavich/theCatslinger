# dev_status.md — Estado Atual de The Catslinger

_Última atualização: 2026-12-02_

## Concluído
- **Estrutura de pastas (Asset Browser):** `00_System` e `01_Player`.
- **00_System**
  - `scr_config_loader` — `config_load()` lê `config/balanceamento_base.json` (Included File) e popula `global.cfg` com fallbacks para valores `"TBD"`/ausentes (aceita qualquer tipo numérico).
  - `scr_state_machine` — `StateMachine(_owner)` desacoplada de herança entre scripts (`add`, `change(_name, _force)`, `step`, `is_in`, `previous_name`, `time_in_state`). Hooks `enter`/`step`/`leave` garantidos uma única vez em `add()` (percorrendo `static_get`), zero checagens por frame.
  - `obj_game_controller` (Persistent) — Create: `config_load();`.
- **01_Player**
  - `scr_player_states` — base autocontida `PlayerState()` (`name`, `uses_gravity`, `enter`/`step`/`leave` no-op e helpers compartilhados `air_control`, `ground_control`, `apply_jump_cut`, `try_dash`, `try_wall_jump`, `try_wall_slide`, `land`) e estados `Idle`, `Run`, `Jump`, `Fall`, `Dash`, `WallSlide`, `WallJump` herdando no mesmo script.
  - `obj_player` — Create (config defensiva, `solids` como array, variáveis sub-pixel, registro da FSM) e Step (inputs temporários → sensores → gravidade por flag → FSM → movimento sub-pixel com `move_and_collide`).

## Refatoração (2026-12-02) — itens resolvidos
1. **Air dash infinito** → limite `air_dash_max`, recarregado no chão e ao tocar parede.
2. **Wall jump sem impulso** → novo estado `WallJump` com trava de input (`wall_jump_lock_frames`) e impulso próprio (`wall_jump_hspeed`); wall jump encadeado via `change(..., true)`.
3. **Corte de pulo exponencial** → corta uma vez por pulo (`jump_cut_multiplier`).
4. **Layer ausente** → `layer_get_id` + aviso no log; `solids = []` evita crash.
5. **Estados com checagem por frame** → constructors com herança e métodos `static` (sem closures por instância, sem `struct_exists` no loop).
6. **Gravidade acoplada ao nome** → flag `uses_gravity` por estado.
7. **Jitter sub-pixel** → acumuladores `x_rem`/`y_rem`; `x`/`y` sempre inteiros, `move_and_collide` com 1 iteração por pixel e sem deslize perpendicular.
- Extras alinhados ao pilar "Mobilidade Precisa": `enter` aplica velocidade no mesmo frame (sem 1 frame de atraso), dash-jump com momentum, dash-wall-jump, dash a partir da parede sai para fora, wall slide vira a personagem para fora (preparação para o combate).
- Chaves novas no JSON (como `"TBD"`): `jump_cut_multiplier`, `air_dash_max`, `wall_jump_hspeed`, `wall_jump_lock_frames`.

## Pendências / Próximos Passos
- [ ] Criar a Tile Layer `Tiles_Solid` (e um tileset `ts_`) em `Room1`.
- [ ] Atribuir sprite/máscara de colisão ao `obj_player` (sem máscara, `place_meeting`/`move_and_collide` não detectam nada).
- [ ] Colocar `obj_game_controller` na primeira room (o player já chama `config_load()` se necessário, mas o controller é o dono do sistema).
- [ ] Testar no IDE e calibrar os valores `TBD` (planilha → JSON).
- [ ] Input Manager centralizado (teclado + gamepad) com Coyote Time e Input Buffering (`coyote_time_frames`, `input_buffer_frames` já estão em `global.cfg`).
- [ ] Estado `Hurt` (herdando `PlayerState`) e `DuelQTE`; sistema de Hitbox/Hurtbox separado da máscara física.
- [ ] Debug overlay (nome do estado, hsp/vsp, dashes) para calibragem.

## Observações Técnicas
- O MCP do GameMaker não aceita nomes de pasta que começam com dígito; as pastas foram criadas como `System`/`Player` e renomeadas para `00_System`/`01_Player` diretamente nos arquivos `.yyp`, `.resource_order` e `.yy`.
- `exit` é palavra reservada em GML: nunca usar como nome de membro de struct.
- **Herança entre scripts (`GM1054`):** evitar `: Parent()` entre arquivos `.gml` diferentes — o GameMaker ordena recursos alfabeticamente (`scr_player_states` antes de `scr_state_machine`) e o Feather pode falhar ao resolver a herança ou ao reindexar edições externas. Cada domínio (`PlayerState`, futuros `EnemyState`/`BossState`/`DuelState`) mantém sua base autocontida no próprio script.
- Não verificado em compilação: os argumentos `max_x_move`/`max_y_move = 0` do `move_and_collide` (para bloquear deslize perpendicular) devem ser confirmados no primeiro teste.

## Espelho de Documentação (Google Docs)
- **Documento:** [The Catslinger — Documentação do Projeto (GDD & Status)](https://docs.google.com/document/d/1HXqDWDZ0R33Tz2CeFOtBQexUsGAmrRQExylBnAPx2iY/edit)
- **Document ID:** `1HXqDWDZ0R33Tz2CeFOtBQexUsGAmrRQExylBnAPx2iY`
- **Pasta no Google Drive:** `GameDev / The Catslinger` (Folder ID: `1qeKNx4KjMG4A8TPUqc3O0xmRKW3b4mrt`)
- **Última sincronização:** 2026-12-02

| Arquivo Local | Aba no Google Docs | Tab ID |
| :--- | :--- | :--- |
| `docs/dev_status.md` | `00 — Status Atual` | `t.0` |
| `docs/01_visao_geral.md` | `01 — Visão Geral` | `t.f1gjnm63f4bz` |
| `docs/02_mecanicas_e_sistemas.md` | `02 — Mecânicas e Sistemas` | `t.m05bqug0izh4` |
| `docs/03_roadmap_checkpoints.md` | `03 — Roadmap e Checkpoints` | `t.paowbxeawycm` |
| `docs/04_balanceamento_guia.md` | `04 — Balanceamento` | `t.6fyxrg5tyo7f` |
| `docs/05_ficha_personagem_npcs.md` | `05 — Catslinger e NPCs` | `t.5kn8tj20qbnw` |
| `docs/06_ficha_chefoes.md` | `06 — Chefões` | `t.yn5f2iusxeru` |
| `docs/07_matriz_viloes_armas.md` | `07 — Matriz de Fraquezas` | `t.apeccnb0a41h` |
| `docs/08_inimigos_e_subchefoes.md` | `08 — Inimigos e Sub-chefes` | `t.2oasiqn5tgoa` |
| `docs/09_itens_e_reliquias.md` | `09 — Itens e Relíquias` | `t.qoi6izbl73ej` |
