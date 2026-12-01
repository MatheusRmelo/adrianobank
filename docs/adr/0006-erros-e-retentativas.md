# ADR 6: Erros e retentativas

**Decisão.** `Result<T>` e `Failure` são `sealed`: o compilador obriga a tratar cada caso. Exceções são convertidas no `ApiClient` e nos repositórios.

| Situação | Ação |
|---|---|
| 429, 5xx, 408, timeout, conexão caída | até 3 retentativas: 1, 2, 4 s ± 20% |
| `Retry-After` até 10 s | espera o tempo pedido |
| `Retry-After` maior | falha na hora e pausa a fonte |
| 429/5xx esgotado | pausa de 60 s, sem tocar na rede |
| 4xx | não repete |
| Aparelho offline | falha na hora |

Requisições iguais compartilham uma chamada; ela só é cancelada quando ninguém mais espera. Cada fonte tem seu `ApiClient`, então a pausa da CoinGecko não afeta o extrato.

**Descartado.** Interceptor de retry pronto: não cobre pausa por fonte nem deduplicação com cancelamento por interessado.
