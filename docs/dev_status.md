# dev_status.md — Estado Atual de The Catslinger

_Última atualização: 2026-12-31_

## Concluído
- **Estrutura de pastas (Asset Browser):**
  - `00_System` → `Objects`, `Scripts`, `Sprites`
  - `01_Player` → `Objects`, `Scripts`, `Sprites`
  - `02_Greybox` → `Rooms`, `Sprites`, `Tilesets`
  - `03_Enemies` → `Boss_Ozzie` → `Objects`, `Scripts`, `Sprites` + `Dummy_Target` → `Objects`, `Sprites` *(seguindo a convenção de nível extra por inimigo/chefão)*
- **00_System**
  - `scr_config_loader` — `config_load()` lê `config/balanceamento_base.json` (`meta`, `player_movement`, `player_combat`, `duel_qte`), `config/armas.json` (`ranged` linear/arco explosivo e `melee` dinâmicos) e `config/bosses.json` (parâmetros data-driven de chefões, incluindo `ozzie`).
  - `scr_combat_system` — `CombatTeam`, `Hurtbox`, `Hitbox` e `CombatManager` (`global.combat` via `combat_init()`), separando totalmente detecção de dano (AABB em mundo, i-frames, single-hit/contínuo, remoção adiada segura em callbacks e `debug_draw()` no `F3`) da máscara física de terreno.
  - `scr_duel_system` — `DuelManager` (`global.duel` via `duel_init()`), máquina de fases do Duelo do Velho Oeste (`INTRO` → `WAIT` → `DRAW!` → `RESULT`) com suporte a duelo intermediário de transição de fase (`is_phase_transition`, `heal_pct_override` e cor de olho customizável).
  - `scr_input_manager` — `InputManager()` + `input_init()` centralizando **Teclado (Setas + Z/X/C/V/B) + Gamepad** (hot-plug automático, deadzone `0.25`, detecção de dispositivo ativo) e **Input Buffering** consumível (`held`, `pressed`, `released`, `buffered`, `buffer_time`, `consume`, `clear_buffers`) para `jump`, `fire`, `dash`, `melee`, `weapon_next` e `pause`, usando `input_buffer_frames` de `global.cfg`.
  - `scr_state_machine` — `StateMachine(_owner)` desacoplada de herança entre scripts (`add`, `change(_name, _force)`, `step`, `is_in`, `previous_name`, `time_in_state`). Hooks `enter`/`step`/`leave` garantidos uma única vez em `add()` (percorrendo `static_get`), zero checagens por frame.
  - `scr_weapon_system` — `RangedWeaponDef`, `MeleeWeaponDef` e `WeaponManager` (`global.weapons` via `weapons_init()`, persistente entre rooms): carrega dinamicamente todas as armas de `config/armas.json` (sem hardcode no GML), suporta projéteis lineares (`REVOLVER`, `SCATTERGUN`) e em arco explosivo AOE (`boss_dynamite` / `DYNAMITE`, recompensa do Ozzie), pente/recarga individual por arma, `damage_type`, cores no HUD/projétil e toast de aquisição.
  - `obj_game_controller` (Persistent, singleton) — carrega config, `input_init()`, `combat_init()`, `duel_init()` e `weapons_init()`, atualiza `global.input.update()`, `global.duel.update()`, `global.weapons.update()` e `global.combat.update()`, desenha HUD permanente, barra de HP de chefão com marcador de 50%, banners do *Playing Possum*, overlay do `DuelQTE`, Debug HUD (`F3`) e caixas no `Draw End`, além de câmera travável por ato com `screen_shake` e atalhos `1`/`F1` (`rm_test_greybox`), `2`/`F2` (`rm_test_boss`), `F4` (desbloquear `DYNAMITE` / `SCATTERGUN`), `R` (restart) e `F3` (HUD).
- **01_Player**
  - `scr_player_states` — base autocontida `PlayerState()` e 11 estados (`Idle`, `Run`, `Jump`, `Fall`, `Dash`, `WallSlide`, `WallJump`, `Melee`, `Hurt`, `Dead`, `DuelQTE`), cada um disparando sua animação via `_p.anim_play(...)` no `enter` e utilizando **Coyote Time** (chão + parede) e **Input Buffering**.
  - `spr_player_mask` (`64x64`, origem `BottomCentre 32x64`, máscara manual simétrica `14x30`: `x=25..38, y=34..63`) — máscara física dedicada e imutável em `spriteMaskId`/`mask_index` do `obj_player`.
  - Sprites dummy animados (1:1 nativo, 29px visuais sem mixels dentro de `64x64`, `BottomCentre 32x64`): `spr_player_idle` (10f, 10 FPS), `spr_player_run` (8f, 14 FPS), `spr_player_jump` (3f, 14 FPS), `spr_player_fall` (3f, 12 FPS), `spr_player_dash` (5f, 20 FPS), `spr_player_wall_slide` (3f, 10 FPS), `spr_player_hurt` (4f, 14 FPS), `spr_player_death` (10f, 12 FPS), `spr_player_shoot_idle` (5f, 18 FPS), `spr_player_shoot_run` (8f, 14 FPS), `spr_player_melee` (6f, 20 FPS) e `spr_bullet_revolver` (`12x6`, `MiddleCentre 6x3`).
  - `obj_bullet_revolver` (`01_Player/Objects`) — projétil vetorial (`vx/vy`, `image_angle`, `tint`) usado tanto pelo Revólver quanto pela Scattergun, com `Hitbox` dedicada (`CombatTeam.PLAYER`, `single_hit = true`, `on_confirm` destrói ao atingir alvo), destruição em terreno sólido (`Tiles_Solid`) e alcance configurável.
  - `obj_player` — `spriteId = spr_player_idle`, `spriteMaskId = spr_player_mask`, Hurtbox dedicada (`10x24`), Hitbox Melee dedicada (`26x26` à frente, ativa só durante `active_frames`), disparo e rotação de armas via `global.weapons` (`try_fire()`, `weapon_next` com `B`/`S`), leitura via `global.input`, sensores + Coyote/Wall Coyote, FSM completa (11 estados) e limpeza em `CleanUp_0.gml`.
- **03_Enemies / Boss_Ozzie** *(Boss 01 — Wild Bunch, validado no F5 e mesclado na `main`)*
  - `scr_ozzie_states` — base autocontida `OzzieState()` + 10 estados (`WaitEntrance`, `Intro`, `Idle`, `TurnTelegraph`, `ShortFuse`, `JumpBomb`, `CeilingSwing`, `ChainBlast`, `PlayingPossum`, `Defeated`):
    - `WaitEntrance`: antessala estilo *Mega Man X* (corredor de largura total com teto baixo, porta esquerda `<< ENTRADA`, porta direita dupla `BOSS >>` com pan suave de câmera `0 → 480`, caminhada automática para a arena e quadro de controles fixo acima do corredor que não acompanha o jogador na luta).
    - `JumpBomb`: salto alto + pausa breve no ápice arremessando 2 dinamites em linha reta sobre 2/3 da arena (deixando sempre 1/3 seguro).
    - `CeilingSwing` *(exclusivo Fase 1)*: pendura-se pelo rabo no gancho central do teto, balança em pêndulo e lança bombas em 5 buracos estruturais; cada detonação derruba uma rocha grande estilo Guts Man (`36×36`) que se fragmenta em 4 pedras menores (`12×12`) em arcos curtos na região de impacto.
    - `ChainBlast` *(exclusivo Fase 2 — substitui `CeilingSwing` após o teto colapsar)*: Ozzie salta de um canto ao outro deixando um rastro de 6 dinamites que detonam em sucessão (`16f` de intervalo) erguendo colunas verticais de fogo (`34px` visuais / `28px` hitbox, `14f` ativas), permitindo esquiva tanto nos vãos entre colunas (`42px` livres) quanto atravessando no timing entre uma explosão e a próxima.
    - `PlayingPossum`: transição dramática com slow-mo no impacto de 50% HP + recuo cambaleante + pausa pré-duelo + queda teatral girando em slow-mo antes de "cair duro" na falsa vitória.
  - **Rebalanceamento (benchmark Mega Man X):** Ozzie ajustado para **`480 HP`** (48 tiros base / 8 pentes de Revólver ≈ 60–90 s de luta), Revólver calibrado para `fire_rate_frames = 10` e `reload_cooldown_frames = 52`, e arma `DYNAMITE` do jogador (`boss_dynamite`) ajustada para arco raso ágil (`spd 5.0`, `arc_vy -2.6`, `g 0.28`, detonação imediata no chão/inimigo com AOE `40px` e opção de arco alto segurando CIMA).
  - `obj_boss_ozzie` (`spr_boss_ozzie_mask`, máscara física `24×54` em `64×64` `BottomCentre`), `obj_ozzie_dynamite` (modos `thrown`, `straight`, `chain_bomb`, `ceiling_flight`/`ceiling` e `floor_breaker`) e `obj_ozzie_rock` (rocha grande `36×36` + 4 fragmentos `is_shard = true` em arcos curtos).
  - Setup de teste rápido ativo: `rm_test_boss` definida como room inicial em `TheCatslinger.yyp` e `show_debug = false` por padrão no `obj_game_controller` (`F3` continua alternando o HUD de debug/hitboxes).
- **03_Enemies / Dummy_Target**
  - `spr_dummy_target` (`32x32`, `BottomCentre 16x32`, boneco-alvo de faroeste ~24px dentro da hierarquia de inimigos comuns, máscara `14x24`).
  - `obj_dummy_target` — adapta-se automaticamente à sala: em `rm_test_greybox` opera em modo treino (`60 HP`, respawn 1s sem Duelo QTE); em `rm_test_boss` opera como Boss Dummy (`1.5x`, `100 HP`, dispara o **Duelo QTE** ao chegar a `0 HP`, onde vitória finaliza definitivamente e desbloqueia a `SCATTERGUN`, e derrota cura `%` do HP com flash verde).
- **02_Greybox (Setup Base — Validado no F5)**
  - `options/windows`: `interpolate_pixels = false`, `allow_fullscreen_switching = true` (FPS já em `60` em `options/main`).
  - `spr_player_placeholder` e `spr_tiles_greybox` (64x16 — 4 tiles de 16x16: vazio, chão, parede, plataforma).
  - `ts_greybox` (16x16, 4 tiles).
  - `rm_test_greybox` (`960x352`, sala de movimentação + tiro em movimento com 3 `obj_dummy_target` em modo treino no final da sala em 3 alturas distintas: `(864, 320)`, `(872, 240)` e `(856, 112)`).
  - `rm_test_boss` (`960x544`, antessala clássica estilo *Mega Man X* em `0..480` com placa de controles gravada no corredor e porta metálica + arena em 2 Atos do Boss 01 **Ozzie "Stinky" O'Possum** em `480..960`: Ato 1 superior com piso plano destrutível, gancho central e 5 buracos no teto; Ato 2 subnível egípcio com piso plano/liso, friso dourado e teto colapsado).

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

## Decisões de Playtest (2026-12-02 / revisão 2026-12-03)
- **Setup validado no F5:** movimentação responsiva no estilo Mega Man moderno; 1º critério do Checkpoint 1 marcado como concluído.
- **Escala adotada (Opção A revisada — 2026-12-03):** manter `480x270` (`16x16` tiles, 4× exato em 1080p e 8× em 4K) e ajustar a personagem para **~32–36px** de altura visual (**12%–13,3%** da tela, estilo *Gravity Circuit* / *Mega Man X* em 16:9; dummy 1:1 em 29px sem mixels), mantendo canvas `64x64` (`BottomCentre 32x64`) para folga de armas/melee e máscara física simétrica `14x30px`. Garante hierarquia clara de tamanhos (inimigos comuns `~18–26px` < Catslinger `~32–36px` < chefões Wild Bunch `~50–68px` < Anubis `~72–96px`), amplo FOV horizontal (30 tiles) e custo de pixel art viável.
- **Calibragem de velocidade em espera:** segurar ajustes de `run_speed`/`dash_speed`/`jump_force` até testar com o sprite dummy animado.

## Pendências / Próximos Passos
- [x] Integrar o sprite dummy animado do player (canvas `64x64`, origem `BottomCentre`, 1:1 nativo na Opção A revisada) + máscara fixa `spr_player_mask` (`14x30`) + controlador de animações por estado da FSM.
- [x] Input Manager centralizado (teclado + gamepad) com Coyote Time (chão + parede) e Input Buffering (`coyote_time_frames`, `input_buffer_frames` lidos de `global.cfg`).
- [x] Sistema de Hitbox/Hurtbox desacoplado (`scr_combat_system`), estados `Hurt`/`Dead` com sprites dummy e alvo de teste `obj_dummy_target` em `03_Enemies/Dummy_Target`.
- [x] Combate do Checkpoint 1: Revólver de 6 tiros (`obj_bullet_revolver`, cadência + recarga automática + HUD de cartuchos) e ataque corpo-a-corpo dedicado (`PlayerStateMelee` com startup/active/recovery + Hitbox dedicada).
- [x] Protótipo jogável do Duelo QTE (`scr_duel_system` + `PlayerStateDuelQTE`) contra `obj_dummy_target` (vitória finaliza / derrota ou queimada de largada cura o alvo e retoma combate) — **Checkpoint 1 concluído e validado no F5!**
- [x] Baseline oficial gravada em `balanceamento_base.json` + arquivo dedicado `datafiles/config/armas.json` (carregamento 100% dinâmico em `scr_config_loader` / `scr_weapon_system`) + 1ª Arma de Chefe funcional (`SCATTERGUN`, desbloqueada ao vencer o Boss Dummy na `rm_test_boss` ou via `F4`).
- [ ] **Checkpoint 2 (Vertical Slice):**
  - [x] 1ª IA de Chefão real (**Ozzie "Stinky" O'Possum**, antessala *Mega Man X* + 2 Atos + `ShortFuse`, `JumpBomb`, `CeilingSwing` estilo *Guts Man*, `ChainBlast` + *Playing Possum* dramático + arma `DYNAMITE`) implementada, calibrada e validada no F5!
  - [ ] Inimigos comuns com FSM + 1 sub-chefe.
  - [ ] 1 Relíquia Egípcia oculta funcional (upgrade permanente).
  - [ ] 1ª fase completa da Wild Bunch (level design conectando inimigos, segredo, sub-chefe e chefão).
- [x] Sincronizar espelhos do Google Docs (Doc 2 GDD/Status: Status, Balanceamento e Chefões) com a conclusão e rebalanceamento do Boss 01 (Ozzie).

## Handoff para o Próximo `/bora-coda` (2026-12-31)
- **Estado atual:** **Finalizado** — Boss 01 (**Ozzie "Stinky" O'Possum**) validado no `F5`, mesclado na `main` e enviado para `origin/main`.
- **Branch / Checkout ativo:** `main` limpa direto na raiz do repositório (`c:\Users\gelad\GameMakerProjects\TheCatslinger`; sem worktrees paralelas abertas).
- **Entregas da sessão:**
  - Refinamento completo do Ozzie em múltiplas rodadas de playtest: slow-mo cinematográfico no *Playing Possum* (impacto + queda girando), novo `JumpBomb` (2 dinamites retas deixando 1/3 seguro), `CeilingSwing` com gancho central/5 buracos + rochas grandes estilo *Guts Man* fragmentando em 4 pedras menores, substituição do Carrinho Explosivo por `ChainBlast` (exclusivo Ato 2 sobre piso liso, substituindo `CeilingSwing` após o teto colapsar).
  - Rebalanceamento (*Mega Man X* benchmark): Ozzie `480 HP`, Revólver `10f`/`52f` e `DYNAMITE` do jogador (`boss_dynamite`) com arco raso certeiro + detonação imediata (`40 px` AOE) + arco alto segurando CIMA.
  - Antessala clássica estilo *Mega Man X* em `rm_test_boss` (`960×544`, corredor horizontal completo com porta de entrada fechada, porta dupla do chefão com pan de câmera e quadro de controles fixo acima do corredor), `rm_test_boss` como room inicial e `show_debug = false` por padrão.
  - Documentação local (`dev_status.md`, `04_balanceamento_guia.md`, `06_ficha_chefoes.md`) e espelho Google Docs (Doc 2) sincronizados.
- **Próximo passo imediato:** Iniciar a próxima entrega do **Checkpoint 2 (Vertical Slice)** a partir da `main`: **Inimigos comuns com FSM + 1º sub-chefe** (ex.: branch `feat/enemies-subboss`) ou **1ª Relíquia Egípcia oculta** (`feat/egyptian-relic`). *(Opcional: remover posteriormente o recurso não utilizado `obj_ozzie_minecart` via IDE/MCP do GameMaker.)*

## Observações Técnicas
- O MCP do GameMaker não aceita nomes de pasta que começam com dígito; as pastas foram criadas como `System`/`Player`/`Greybox` e renomeadas para `00_System`/`01_Player`/`02_Greybox` diretamente nos arquivos `.yyp`, `.resource_order` e `.yy`. Novos recursos criados via MCP entram na raiz e têm o `parent` ajustado para `folders/01_Player.yy` no `.yy`.
- O comando `sprite_addframe` do MCP com `FRAME: LAST` insere os `Keyframes` da `sequence` em ordem invertida (`frameN..frame0`); após importar múltiplos frames, sempre verificar/reordenar `Key 0..N-1 → frame0..frame(N-1)` no `.yy`.
- `exit` é palavra reservada em GML: nunca usar como nome de membro de struct.
- **Herança entre scripts (`GM1054`):** evitar `: Parent()` entre arquivos `.gml` diferentes — o GameMaker ordena recursos alfabeticamente (`scr_player_states` antes de `scr_state_machine`) e o Feather pode falhar ao resolver a herança ou ao reindexar edições externas. Cada domínio (`PlayerState`, futuros `EnemyState`/`BossState`/`DuelState`) mantém sua base autocontida no próprio script.
- **Compilação e colisão validadas no F5:** `move_and_collide` com `max_x_move`/`max_y_move = 0` e acumuladores sub-pixel rodou limpo e responsivo na arena greybox.

## Espelho de Documentação (Google Docs)
- **Pasta no Google Drive:** `GameDev / The Catslinger` (Folder ID: `1qeKNx4KjMG4A8TPUqc3O0xmRKW3b4mrt`)
- **Última sincronização:** 2026-12-31 *(Doc 2 Abas 00, 04 e 06 sincronizadas com fechamento/rebalanceamento do Boss 01 — Ozzie "Stinky" O'Possum, Chain Blast e antessala Mega Man X)*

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
- **Última sincronização do espelho técnico:** 2026-12-31 (Boss 01 Ozzie validado e mesclado na `main`: `ChainBlast`, `JumpBomb`, `CeilingSwing` estilo Guts Man, *Playing Possum* com slow-mo, antessala *Mega Man X* e rebalanceamento `480 HP` + `DYNAMITE`)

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
