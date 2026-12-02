# 04 — Guia de Balanceamento (Espelho do Google Sheets)

Os valores abaixo devem ser mantidos em planilha (Google Sheets) para facilitar gráficos e testes, e exportados para `/datafiles/config/balanceamento_base.json`.
Todos os valores marcados como `TBD` serão calibrados durante o Checkpoint 1.

## Abas recomendadas na Planilha
1. `player_movimento`: Velocidades, gravidade, pulo, dash, wall-slide, coyote/buffer.
2. `armas_fogo`: Dano, tamanho do pente, cadência, tempo de recarga (cooldown).
3. `armas_melee`: Dano, alcance, frames ativos, cooldown.
4. `duelo_qte`: Janela de reação da CPU por chefe, % de cura em caso de falha.