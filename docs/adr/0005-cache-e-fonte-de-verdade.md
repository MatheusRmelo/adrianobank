# ADR 5: Cache e fonte única de verdade

**Decisão.** O banco local (Drift) é a única fonte das telas. A sincronização baixa o conjunto inteiro para a memória e o troca em uma transação do SQLite.

**Consistência.** O dashboard lê saldo, totais e recentes na mesma transação. O saldo soma todas as linhas, não a página visível. Os totais são derivados das barras do gráfico. Um teste compara o saldo do dashboard com o extrato completo.

**Dado inconsistente.** Item inválido é descartado, contado e avisado ao usuário.

**Cotações.** Cache de 5 min, histórico de 6 h e intervalo mínimo de 30 s entre atualizações manuais. Dado vencido aparece com aviso se a rede falhar.

**Trade-off.** Trocar tudo é simples e captura mudanças de status, mas cresce com o histórico. Próximo passo: sincronização incremental por `updated_at`.
