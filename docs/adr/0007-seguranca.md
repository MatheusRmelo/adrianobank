# ADR 7: Segurança

| Risco | Mitigação | O que resta |
|---|---|---|
| Chave no Git | `env/*.json` ignorado, exemplos versionados | — |
| Chave no APK | Chave Demo gratuita | Pode ser extraída; produção exige backend intermediário |
| Dados no aparelho | SQLite3 Multiple Ciphers; chave de 256 bits no Keystore/Keychain; backup desativado | Aparelho com root |
| Extensão de cifra ausente | O app se recusa a abrir o banco | — |
| Interceptação | HTTPS obrigatório, cleartext bloqueado, sem redirecionamento (levaria a chave a outro host), certificate pinning nas autoridades da CoinGecko ([ADR 10](0010-flavors-pinning-e-observabilidade.md)) | Troca de autoridade pela Cloudflare fora da lista |
| Logs | Nenhum interceptor de log; o Sentry não recebe tela, toques, headers, query nem usuário | — |
| Entrada e resposta | Busca sanitizada e parametrizada, id validado, parsing defensivo | — |
| Valor visto por outra pessoa | Ocultar valores em todas as telas e bloqueio por biometria ([ADR 9](0009-privacidade-e-planejamento.md)) | Captura de tela |
| Engenharia reversa | `--obfuscate` e `--split-debug-info` | Ofuscação só dificulta |

**Antes de produção:** autenticação, backend intermediário, bloqueio de captura de tela e detecção de root.
