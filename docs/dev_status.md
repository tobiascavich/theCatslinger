# dev_status.md — Estado Atual de The Catslinger

_Última atualização: 2026-12-02_

## Concluído
- **Estrutura de pastas (Asset Browser):** `00_System`, `01_Player` e `02_Greybox`.
- **00_System**
  - `scr_config_loader` — `config_load()` lê `config/balanceamento_base.json` (Included File) e popula `global.cfg` (`meta`, `player`, `revolver`) com fallbacks para valores `"TBD"`/ausentes.
  - `scr_state_machine` — `StateMachine(_owner)` desacoplada de herança entre scripts (`add`, `change(_name, _force)`, `step`, `is_in`, `previous_name`, `time_in_state`). Hooks `enter`/`step`/`leave` garantidos uma única vez em `add()` (percorrendo `static_get`), zero checagens por frame.
  - `obj_game_controller` (Persistent, singleton) — carrega config, configura display pixel-perfect (`480x270` escalado inteiro na janela, `application_surface` + GUI em `480x270`, `gpu_set_texfilter(false)`, centralização no `Alarm 0`), câmera suave pixel-snapped seguindo `obj_player` (`Room Start` / `End Step`), atalhos `F3` (debug HUD) e `R` (`room_restart()`).
- **01_Player**
  - `scr_player_states` — base autocontida `PlayerState()` (`name`, `uses_gravity`, `enter`/`step`/`leave` no-op e helpers compartilhados `air_control`, `ground_control`, `apply_jump_cut`, `try_dash`, `try_wall_jump`, `try_wall_slide`, `land`) e estados `Idle`, `Run`, `Jump`, `Fall`, `Dash`, `WallSlide`, `WallJump` herdando no mesmo script.
  - `obj_player` — sprite placeholder atribuído (`spr_player_placeholder`, 64x64 / ~44px visual, origem BottomCentre 32x64, máscara manual simétrica 18x40), Create (config defensiva, `solids` como array, variáveis sub-pixel, registro da FSM) e Step (inputs temporários WASD + J/Espaço + K/Shift → sensores → gravidade por flag → FSM → movimento sub-pixel com `move_and_collide` + `image_xscale = facing`).
- **02_Greybox (Setup Base — Validado no F5)**
  - `options/windows`: `interpolate_pixels = false`, `allow_fullscreen_switching = true` (FPS já em `60` em `options/main`).
  - `spr_player_placeholder` (64x64, altura visual ~44px estilo Mega Man X/Gunvolt, BottomCentre 32x64, máscara 18x40) e `spr_tiles_greybox` (64x16 — 4 tiles de 16x16: vazio, chão, parede, plataforma).
  - `ts_greybox` (16x16, 4 tiles).
  - `rm_test_greybox` (960x352 = 60x22 tiles, substituindo `Room1`, view 0 em `480x270`, grid `16x16`, layers `Instances` → `Tiles_Solid` → `Background`, arena proporcionada para hitbox `18x40` com passagens ≥ 4 tiles, degraus, gap de dash-jump, chaminé de wall-jump 5 tiles e pilar para escalada na mesma parede; `obj_game_controller` e `obj_player` posicionados).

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

## Decisões de Playtest (2026-12-02)
- **Setup validado no F5:** movimentação responsiva no estilo Mega Man moderno; 1º critério do Checkpoint 1 marcado como concluído.
- **Escala adotada (Opção A):** manter `480x270` (`16x16` tiles) e subir a personagem para `~40–48px` de altura (15%–18% da tela, canvas `64x64`, máscara `18x40px`), fugindo da proporção 8-bit e mirando Mega Man X / Azure Striker Gunvolt.
- **Calibragem de velocidade em espera:** segurar ajustes de `run_speed`/`dash_speed`/`jump_force` até testar com o sprite dummy animado.

## Pendências / Próximos Passos
- [ ] Revalidar proporção em tela no **F5** com o novo placeholder `64x64` em `rm_test_greybox`.
- [ ] Integrar o sprite dummy animado do player (canvas `64x64`, origem `BottomCentre`) + controlador de animações por estado da FSM.
- [ ] Calibrar os valores `TBD` de movimentação com o sprite animado (planilha → `balanceamento_base.json`).
- [ ] Input Manager centralizado (teclado + gamepad) com Coyote Time e Input Buffering (`coyote_time_frames`, `input_buffer_frames` já estão em `global.cfg`).
- [ ] Estado `Hurt` (herdando `PlayerState`) e `DuelQTE`; sistema de Hitbox/Hurtbox separado da máscara física.
- [ ] Combate do Checkpoint 1: Revólver de 6 tiros (disparo + cooldown de recarga) e ataque corpo-a-corpo em botão dedicado.

## Observações Técnicas
- O MCP do GameMaker não aceita nomes de pasta que começam com dígito; as pastas foram criadas como `System`/`Player`/`Greybox` e renomeadas para `00_System`/`01_Player`/`02_Greybox` diretamente nos arquivos `.yyp`, `.resource_order` e `.yy`.
- `exit` é palavra reservada em GML: nunca usar como nome de membro de struct.
- **Herança entre scripts (`GM1054`):** evitar `: Parent()` entre arquivos `.gml` diferentes — o GameMaker ordena recursos alfabeticamente (`scr_player_states` antes de `scr_state_machine`) e o Feather pode falhar ao resolver a herança ou ao reindexar edições externas. Cada domínio (`PlayerState`, futuros `EnemyState`/`BossState`/`DuelState`) mantém sua base autocontida no próprio script.
- **Compilação e colisão validadas no F5:** `move_and_collide` com `max_x_move`/`max_y_move = 0` e acumuladores sub-pixel rodou limpo e responsivo na arena greybox.

## Espelho de Documentação (Google Docs)
- **Pasta no Google Drive:** `GameDev / The Catslinger` (Folder ID: `1qeKNx4KjMG4A8TPUqc3O0xmRKW3b4mrt`)
- **Última sincronização:** 2026-12-03

### Doc 1 — Direção Criativa, Arte, Áudio & Lançamento *(Game Design + Direção de Arte)*
- **Documento:** [The Catslinger — Direção Criativa, Arte, Áudio & Lançamento](https://docs.google.com/document/d/1dbxwxzPYGkuRpJEuCNfE8iXpWRzomjamo1mMVnGnysU/edit?tab=t.0)
- **Document ID:** `1dbxwxzPYGkuRpJEuCNfE8iXpWRzomjamo1mMVnGnysU`

| Aba no Google Docs | Tab ID | Escopo |
| :--- | :--- | :--- |
| `01 — Conceito, Tom & Lore` | `t.0` | Premissa, pilares criativos, referências e universo |
| `02 — Direção de Arte & Visual` | `t.p5cfhx6rcyd8` | Padrões técnicos (`480×270`, `64×64`), animações FSM, paletas, HUD e moodboards |
| `03 — Personagens, Chefões & Mundo` | `t.leryt7nn7knh` | Conceito visual/lore da Catslinger, NPCs, 8 chefões Wild Bunch, sub-chefes e Anubis |
| `04 — Áudio & Trilha Sonora` | `t.40bp8wqz5skm` | Direção musical, mapa de BGM e biblioteca de SFX (`snd_`) |
| `05 — Marketing & Lançamento (Futuro)` | `t.k89jjxflly48` | Posicionamento, loja Steam/itch.io, trailer, demo e planejamento futuro |

### Doc 2 — Documentação do Projeto (GDD & Status) *(Espelho 1:1 de `docs/*.md`)*
- **Documento:** [The Catslinger — Documentação do Projeto (GDD & Status)](https://docs.google.com/document/d/1HXqDWDZ0R33Tz2CeFOtBQexUsGAmrRQExylBnAPx2iY/edit?tab=t.0)
- **Document ID:** `1HXqDWDZ0R33Tz2CeFOtBQexUsGAmrRQExylBnAPx2iY`
- **Última sincronização do espelho técnico:** 2026-12-02 (fechamento do setup & escala Opção A)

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
