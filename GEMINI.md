# GEMINI.md — Contexto Técnico de The Catslinger

## Visão Rápida
- **Engine:** GameMaker Studio 2 (GML moderno)
- **Gênero:** Action-platformer / Run and Gun 2D
- **Resolução Base:** 480x270 (16:9) | **Tile Size:** 16x16 | **FPS:** 60
- **Escala Visual (Opção A — estilo Gravity Circuit / Mega Man X 16:9):** Personagem jogável com ~32–36px de altura visual (12%–13,3% da tela de 270px, dummy 1:1 em 29px) em canvas `64x64`, origem `BottomCentre` (`32, 64`) e máscara física simétrica `14x30px` (~0,9 × 1,9 tiles). Hierarquia de referência: inimigos comuns ~18–26px, chefões Wild Bunch ~50–68px, chefão final Anubis ~72–96px. Passagens mínimas recomendadas: ≥ 3 tiles de altura.

## Fluxo Obrigatório antes de Codar
1. Leia `/docs/dev_status.md` para saber o estado atual do projeto e pendências.
2. Consulte `/docs/02_mecanicas_e_sistemas.md`, `/datafiles/config/balanceamento_base.json` e `/datafiles/config/armas.json` antes de alterar física, combate ou armas.
3. Ao concluir uma tarefa, atualize `/docs/dev_status.md`.

## Padrões de Arquitetura GML
- **State Machine (FSM):** Baseada em Structs/Constructors. Cada estado (`Idle`, `Run`, `Jump`, `Dash`, `WallSlide`, `Hurt`, `DuelQTE`) deve ser isolado. Evite `switch` gigantes no Step Event.
- **Colisão Física:** Usar Tilemaps com `move_and_collide()` e controle sub-pixel. Nunca misture colisão de terreno com detecção de dano.
- **Combate:** Hitbox e Hurtbox separadas da máscara física do objeto.
- **Inputs & Game Feel:** Centralizar inputs em um único gerenciador (suporte a teclado e gamepad), com suporte nativo a *Coyote Time* e *Input Buffering*.
- **Data-Driven:** Carregar física, combate e duelo a partir de `/datafiles/config/balanceamento_base.json` e todas as armas (ranged e melee) dinamicamente a partir de `/datafiles/config/armas.json`. Não deixe números mágicos no código.

## Convenções de Nomenclatura
- Objetos: `obj_` | Sprites: `spr_` | Scripts: `scr_` | Rooms: `rm_` | Sons: `snd_` | Tilesets: `ts_` | Shaders: `shd_`
- Variáveis e funções: `snake_case`
- Construtores/Structs: `PascalCase`

## Organização do Asset Browser
- **Domínios gerais:** `<Pasta_Pai>/{Objects, Sprites, Scripts, ...}` — cada pasta pai (ex.: `00_System`, `01_Player`, `02_Greybox`) separa seus recursos em subpastas por tipo (`Objects`, `Sprites`, `Scripts`, e outras quando necessário, como `Rooms` e `Tilesets`).
- **Inimigos e Chefões (nível extra por entidade):** `<Pasta_Pai>/<Nome_do_Inimigo>/{Objects, Sprites, Scripts, ...}` — criar apenas as subpastas necessárias para cada inimigo/chefão.