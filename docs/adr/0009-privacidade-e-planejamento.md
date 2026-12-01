# ADR 9: Privacidade, limites e comparação

**Bloqueio por biometria.** Opcional. Com ele ligado, o app sempre abre oculto e volta a ocultar ao sair da tela. Exibir, ligar, desligar e compartilhar o comprovante exigem biometria ou o bloqueio de tela. Ocultar vale para todas as telas: exibir valores no extrato anularia o bloqueio do saldo.

*Limite:* protege contra quem pega o aparelho desbloqueado. Não cifra nada além do que o banco local já cifra.

**Comparação.** Duração igual, imediatamente antes; no mês, os mesmos dias do mês anterior. Se o período termina hoje, o anterior para na mesma hora: comparar um dia pela metade com um inteiro faria o gasto parecer menor. Sem histórico completo, não compara.

**Limites por categoria.** Mensais, com aviso a partir de 80%. Contam saídas concluídas e pendentes. Ficam no armazenamento seguro, e não no banco: ele é cache e pode ser recriado, mas os limites foram digitados pela pessoa. O aviso aparece dentro do app; notificação do sistema ficou fora.

**Posição no ativo.** Custo médio com `Rational`, arredondado uma única vez, no fim. Se as operações não explicam a quantidade, preço médio e resultado aparecem como indisponíveis. Não inclui taxas nem imposto.

**Comprovante.** A imagem é gerada no aparelho e entregue ao painel do sistema. O plugin grava um arquivo temporário no cache privado do app.

**Golden tests.** 12 telas em dois temas, com dados, relógio e fuso fixos. As referências são do Windows, e o CI as compara em um job Windows: a suavização de fontes muda entre sistemas.
