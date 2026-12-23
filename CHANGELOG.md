# Histórico de versões

## v2.0.0 - 2026-12-23

- Unifica o cálculo de XP em um único livro-caixa com histórico, estorno exato e divisão 70/30 entre recompensas e prêmios.
- Substitui o XP fixo por tipo e o bônus antigo de minutos por dificuldade escolhida no formulário (Banal, Normal, Difícil e Extrema), com blocos completos de 5 minutos até 180 minutos e prévia no formulário.
- Adiciona timer e tempo manual para tarefas e hábitos, edição de tarefas e hábitos, quantidade por unidade e ausência de penalidade por falha em hábitos.
- Adiciona a aba **Prêmios** com carteira, reserva, foco, progresso por prêmio, estimativa em dias, resgate no mesmo histórico, preços congelados e recálculo manual pelo D.
- Adiciona seletor de ícones em grade de emojis, até 3 prêmios fixados no topo com anel de progresso e botão de troféu em telas estreitas.
- Preserva dados antigos na migração: XP e resgates ficam intactos, o saldo atual vai para recompensas e atividades antigas recebem Normal para revisão.
- Mantém o funcionamento offline, o backup JSON, o sync por arquivo e a sincronização opcional pelo Supabase.

## v1.0.0 - 2026-12-22

- Publica o Jornada Hub em arquivo único, com funcionamento offline.
- Inclui correção do aviso de XP ao marcar itens do checklist.
- Inclui sincronização opcional entre aparelhos pelo Supabase, com fila offline e resolução de conflitos.
- Inclui tutorial de configuração e script SQL de segurança.
