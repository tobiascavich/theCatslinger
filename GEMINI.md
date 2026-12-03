# GEMINI.md — Contexto Técnico de The Catslinger

## Visão Rápida
- **Engine:** GameMaker Studio 2 (GML moderno)
- **Gênero:** Action-platformer / Run and Gun 2D
- **Resolução Base:** 480x270 (16:9) | **Tile Size:** 16x16 | **FPS:** 60
- **Escala Visual (Opção A — estilo Mega Man X / Gunvolt):** Personagem jogável com ~40–48px de altura (15%–18% da tela) em canvas `64x64`, origem `BottomCentre` (`32, 64`) e máscara física simétrica `18x40px` (~1,1 × 2,5 tiles). Passagens mínimas recomendadas: ≥ 3–4 tiles de altura.

## Fluxo Obrigatório antes de Codar
1. Leia `/docs/dev_status.md` para saber o estado atual do projeto e pendências.
2. Consulte `/docs/02_mecanicas_e_sistemas.md` e `/datafiles/config/balanceamento_base.json` antes de alterar física ou combate.
3. Ao concluir uma tarefa, atualize `/docs/dev_status.md`.

## Padrões de Arquitetura GML
- **State Machine (FSM):** Baseada em Structs/Constructors. Cada estado (`Idle`, `Run`, `Jump`, `Dash`, `WallSlide`, `Hurt`, `DuelQTE`) deve ser isolado. Evite `switch` gigantes no Step Event.
- **Colisão Física:** Usar Tilemaps com `move_and_collide()` e controle sub-pixel. Nunca misture colisão de terreno com detecção de dano.
- **Combate:** Hitbox e Hurtbox separadas da máscara física do objeto.
- **Inputs & Game Feel:** Centralizar inputs em um único gerenciador (suporte a teclado e gamepad), com suporte nativo a *Coyote Time* e *Input Buffering*.
- **Data-Driven:** Carregar variáveis de física, dano e cooldowns a partir de `/datafiles/config/balanceamento_base.json`. Não deixe números mágicos no código.

## Convenções de Nomenclatura
- Objetos: `obj_` | Sprites: `spr_` | Scripts: `scr_` | Rooms: `rm_` | Sons: `snd_` | Tilesets: `ts_` | Shaders: `shd_`
- Variáveis e funções: `snake_case`
- Construtores/Structs: `PascalCase`