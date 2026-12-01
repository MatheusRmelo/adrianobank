# ADR 3: Extrato simulado e papel da CoinGecko

**Contexto.** A API indicada só tem dados de mercado cripto: não há conta, saldo nem transações.

**Decisão.** O extrato vem de uma API simulada por um `HttpClientAdapter` do Dio. A CoinGecko fornece cotação e histórico em BRL da carteira cripto. O valor estimado nunca é somado ao saldo.

**Descartado.**
- Gerar transações a partir de preços: a CoinGecko revisa valores, e o passado do extrato mudaria.
- `json-server`: exigiria servidor e HTTP sem TLS no aparelho do avaliador.

**Consequência.** Para usar um backend real, basta trocar o adaptador e a URL em `dependencies.dart`. O mapeamento dos campos está na seção 2.4 do [planejamento](../PLANEJAMENTO.md).
