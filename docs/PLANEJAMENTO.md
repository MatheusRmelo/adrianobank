# AdrianoBank: planejamento

Aplicativo Flutter de extrato e gestão financeira.
Base: "Desafio Técnico — Flutter" (BrasilCard, nível pleno).

**Status:** implementado. O resultado está no [README](../README.md) e as decisões finais, nos [ADRs](adr/).

## 1. Decisões principais

| Tema | Decisão | Alternativa descartada e motivo |
|---|---|---|
| Arquitetura | Clean Architecture por feature, com MVVM na apresentação | Pastas globais por camada: mais conflitos conforme a equipe cresce |
| Estado | `flutter_bloc`; cada Bloc/Cubit é o ViewModel | Riverpod também atende; Bloc deixa eventos explícitos e facilita cancelar buscas obsoletas |
| Conta e transações | API simulada, acessada por HTTP via Dio | Gerar transações a partir de preços: o histórico mudaria quando a cotação fosse revisada |
| CoinGecko | Cotações em BRL da carteira cripto | Usar como fonte do saldo: a API não tem conta nem extrato |
| Fonte de verdade | Banco local `drift`, alimentado por sincronização | Estado em memória por tela: permite valores divergentes |
| Dinheiro | `Money` com `int` em centavos | `double`: erro de representação |
| Erros | `sealed class Result<T>` e `sealed class Failure` | `dartz`: dependência desnecessária com sealed classes nativas |
| DI | `get_it`, com registro manual e só na composição | `injectable`: geração de código sem ganho neste tamanho |
| Rotas | `go_router` com rotas nomeadas | Navigator 1.0: pior para abas com estado preservado e deep link |

## 2. Integração de dados

### 2.1 O problema

A CoinGecko fornece dados do mercado cripto. Não há saldo, conta ou transações.
O enunciado permite combinar a API com um backend simulado ("e/ou"), então o app tem duas fontes com responsabilidades separadas:

| Fonte | Fornece | Afeta o saldo? |
|---|---|---|
| API simulada (ledger, o registro das transações) | Transações em BRL e posição em cripto | Sim, é a única origem |
| CoinGecko | Cotação, variação e histórico de preço | Não |

**Regra:** saldo em reais e valor estimado em cripto nunca são somados.
A cotação muda a cada minuto; o saldo só muda com uma transação.
Uma compra de cripto grava valor, quantidade e preço no momento da operação e não é recalculada.

### 2.2 API simulada

- Um `HttpClientAdapter` do Dio responde localmente. DTOs, paginação, retry e tratamento de erros são os mesmos de uma API real. Não há `localhost` nem HTTP sem TLS, e o APK funciona sozinho.
- Endpoints: `GET /v1/account` (saldo inicial), `GET /v1/transactions?cursor=&limit=` e `GET /v1/positions`.
- Os dados são fictícios e determinísticos: cada dia gera sempre as mesmas transações, a partir de uma data inicial fixa. O relógio é injetado.
- O ambiente `dev` permite simular offline, latência, 429, 500 e payload inválido.

### 2.3 CoinGecko

Base: `https://api.coingecko.com/api/v3`. Autenticação pelo header `x-cg-demo-api-key`, nunca pela query string.

| Uso | Endpoint | Cache |
|---|---|---|
| Cotações da carteira | `/simple/price?ids=bitcoin,ethereum,solana&vs_currencies=brl&include_24hr_change=true&include_last_updated_at=true&precision=2` | 5 min |
| Histórico do ativo | `/coins/{id}/market_chart?vs_currency=brl&days=30&interval=daily&precision=2` | 6 h |

Os dois endpoints foram chamados com a chave do projeto em 01/12/2026 e responderam 200.

Limites do plano Demo, segundo a documentação: **100 chamadas/min**, **10.000 chamadas/mês** e histórico de **365 dias**.
Respostas 4xx e 5xx também contam no limite por minuto. Como a cota é da chave, todos os avaliadores a compartilham (cerca de 333 chamadas/dia). Por isso:

- uma única chamada busca todos os ativos;
- não há polling; a atualização ocorre ao abrir a tela ou no pull-to-refresh;
- o pull-to-refresh respeita intervalo mínimo de 30 s entre chamadas à CoinGecko;
- o histórico só é buscado ao abrir um ativo.

A interface mostrará "Data provided by CoinGecko" com link. A documentação exige isso dos planos comerciais; aqui é adotado por precaução.

### 2.4 Mapeamento para o domínio

| Origem | Domínio | Tratamento |
|---|---|---|
| `amount_cents` | `Money` | Inteiro obrigatório e não negativo; o sinal vem do tipo |
| `direction` | `TransactionType` | `credit` ou `debit`; outro valor rejeita o item |
| `status` | `TransactionStatus` | Desconhecido vira `unknown`: aparece no extrato e não entra em cálculos |
| `occurred_at` | `DateTime` UTC | ISO 8601 com fuso; sem fuso, rejeita |
| `brl` | `Decimal` | Convertido do texto de `num` no mapper; nenhum `double` passa dele |
| `last_updated_at` | `DateTime` UTC | Segundos Unix |
| `prices[][0]` | `DateTime` UTC | **Milissegundos** Unix |

Um item inválido não derruba a tela. Porém a sincronização fica marcada como incompleta e o app avisa, pois um saldo com item rejeitado ou status desconhecido não pode parecer confiável.

## 3. Regras financeiras

| Status | Entrada | Saída | Entra nos totais do período? |
|---|---|---|---|
| Concluída | soma ao saldo | subtrai do saldo | Sim |
| Pendente | não altera | reserva (subtrai do disponível) | Não |
| Falha | não altera | não altera | Não |
| Estornada | não altera | não altera | Não |
| Desconhecida | não altera | não altera | Não |

`saldo disponível = saldo inicial + entradas concluídas − saídas concluídas − saídas pendentes`

- O valor reservado aparece no dashboard, para que saldo e totais possam ser conferidos.
- Estorno é uma mudança de status da transação original. Não há lançamento compensatório, para não contar duas vezes.
- Estimativa cripto = `quantidade × cotação`, em `Decimal`, arredondada *half-up* para centavos **uma única vez, por ativo**. O total soma os valores já arredondados.
- Datas ficam em UTC. Um período local `[início, fim)` é convertido em instantes UTC; o próximo dia é obtido pelo calendário, não somando 24 h.
- O fuso é injetado para que os testes não dependam da máquina.

## 4. Arquitetura

```mermaid
flowchart TD
  V[View] -->|evento| B[Bloc / ViewModel]
  B -->|estado imutável| V
  B --> U[Caso de uso]
  U --> E[Entidades e cálculo]
  U --> C[Contrato do repositório]
  R[Repositório] -.implementa.-> C
  R --> L[(Drift: fonte de verdade)]
  R --> D[Datasource remoto]
  D --> I[Dio + interceptors]
  I --> M[API simulada]
  I --> G[CoinGecko]
```

Regras de dependência:

- `presentation` e `data` dependem de `domain`.
- `domain` não importa Flutter, Dio, Drift nem outra camada.
- Um caso de uso existe quando há regra ou orquestração. Não haverá classe só para repassar chamada.

```text
lib/
  app/            # composição: DI, rotas, tema, MaterialApp
  core/
    config/       # Env
    error/        # Failure
    result/       # Result
    money/        # Money
    time/         # Clock, fuso, período
    network/      # Dio, retry, dedup
    database/     # Drift e criptografia
    widgets/      # design system
  features/
    transactions/ # domain | data | presentation (extrato e detalhes)
    dashboard/    # domain | presentation (consome transactions)
    market/       # domain | data | presentation (carteira cripto)
    preferences/  # domain | data | presentation (ocultar saldo, tema)
    budgets/      # domain | data | presentation (limites por categoria)
    onboarding/   # presentation (tutorial inicial)
  main.dart
test/             # espelha lib/
integration_test/
```

### ViewModels

| Classe | Responsabilidade |
|---|---|
| `DashboardBloc` | Saldo, totais, gráfico e recentes do período |
| `StatementBloc` | Filtros, busca e paginação |
| `TransactionDetailCubit` | Observa uma transação por id |
| `MarketCubit` | Posições e cotações |
| `SyncCubit` | Sincronização, offline e idade dos dados |
| `PreferencesCubit` | Ocultar/exibir saldo e tema, persistidos |
| `AssetPositionCubit` | Quantidade, preço médio e resultado em um ativo |
| `BudgetCubit` | Limites por categoria e avisos |
| `AssetHistoryCubit` | Histórico de um ativo, cancelado ao fechar |

### Fluxo de dados

1. A tela assina um stream do banco local e exibe o que já existe.
2. A sincronização baixa todas as páginas para a memória.
3. Ao terminar, uma transação do SQLite substitui os dados. Se falhar no meio, o conjunto anterior permanece intacto.
4. Dashboard, extrato e detalhes são notificados pelo mesmo banco.

O saldo é calculado sobre **todas** as transações, nunca sobre as páginas visíveis.
Substituir o conjunto inteiro é simples e captura mudanças de status, mas não escala indefinidamente. Evolução: sync incremental por `updated_at`.

### Extrato

- Paginação local por cursor `(occurred_at, id)`, 30 itens por página; o id desempata datas iguais.
- Busca com debounce de 400 ms e `restartable()`, que descarta a consulta anterior. Não diferencia maiúsculas e acentos; limite de 80 caracteres.
- Próxima página com `droppable()`, para não carregar a mesma página duas vezes.
- Filtros e scroll preservados com `StatefulShellRoute` e `PageStorageKey`.
- `CustomScrollView` com slivers e cabeçalho por data.

| Rota | Nome |
|---|---|
| `/boas-vindas` | `onboarding` |
| `/perfil` | `profile` |
| `/limites` | `budgets` |
| `/` | `dashboard` |
| `/extrato` | `statement` |
| `/extrato/:id` | `transaction-detail` |
| `/cripto` | `market` |
| `/cripto/:id` | `asset-detail` |

## 5. Rede, cache e erros

| Cenário | Comportamento |
|---|---|
| Sem conexão, com cache | Mostra os dados e um aviso com a hora da última sincronização |
| Sem conexão, sem cache | Tela de offline com "Tentar novamente" |
| 429 | Respeita `Retry-After` se houver; senão, backoff exponencial com jitter (1, 2, 4 s; máximo 3 retentativas) |
| Timeout, 408, 500, 503 | Mesma política, somente em `GET` |
| 400, 401, 403 | Não tenta de novo |
| Retentativas esgotadas | Dados em cache e pausa de 60 s para a fonte que falhou |
| Requisições iguais simultâneas | Compartilham o mesmo `Future` |
| Requisição obsoleta | `CancelToken`; cancelamento não vira erro na tela |

A requisição compartilhada só é cancelada quando ninguém mais a aguarda.
Uma falha da CoinGecko afeta apenas a área cripto; saldo e extrato continuam disponíveis.

O ledger é simulado dentro do app, então o modo avião não o interromperia de verdade. O adaptador consulta o estado de conectividade e responde como offline, para que o comportamento demonstrado seja o de uma API remota.

Falhas: `NetworkFailure`, `TimeoutFailure`, `RateLimitFailure`, `UnauthorizedFailure`, `ServerFailure`, `InvalidDataFailure`, `CacheFailure`, `UnexpectedFailure`.
As exceções são convertidas no repositório e a interface recebe apenas mensagens em pt-BR.

## 6. Ambiente e segurança

A configuração usa `--dart-define-from-file`, com valores reais ignorados pelo Git e exemplos versionados.

| Arquivo | Versionado | Uso |
|---|---|---|
| `env/dev.example.json` | Sim | Modelo |
| `env/dev.json` | Não | Tudo simulado, sem consumir cota |
| `env/remote.example.json` | Sim | Modelo |
| `env/remote.json` | Não | CoinGecko com chave real |

`APP_ENV` aceita `dev` ou `remote` (padrão). `API_KEY` é obrigatória em `remote`.
A classe `Env` valida os valores no início e o app mostra uma tela de configuração inválida em vez de quebrar.

```bash
flutter run --dart-define-from-file=env/dev.json
flutter run --dart-define-from-file=env/remote.json
```

> **Limitação:** `--dart-define` tira a chave do Git, mas não a torna secreta. Ela pode ser extraída do APK, e ofuscação não impede isso. Para esta entrega: chave Demo gratuita, revogada após a avaliação. Em produção, a chave ficaria em um backend que também centralizaria cache e limite.

| Risco | Mitigação |
|---|---|
| Segredo no repositório | `.gitignore`, exemplos sem valor real e secret scanning |
| Dados no aparelho | Banco criptografado; chave em `flutter_secure_storage`; backup do Android desativado |
| Perda da chave do banco | Descarta o cache e sincroniza de novo |
| Tráfego | Somente HTTPS; `usesCleartextTraffic=false` e ATS padrão no iOS |
| Logs | Nunca registram headers, corpo, valores ou descrições |
| Entrada e resposta | Validação de filtros, ids e intervalo; parsing defensivo |
| Engenharia reversa | `--obfuscate` e `--split-debug-info` |
| Saldo exposto | Ocultar valor, inclusive para o leitor de tela |

## 7. Interface

Identidade própria, descrita no [ADR 8](adr/0008-identidade-visual-e-fluxo.md). As cores ficam em `AppColors`.

- **Tutorial:** quatro passos no primeiro uso; pode ser pulado e revisto.
- **Início:** saldo, pendências, atalhos, período, gráfico, gastos por categoria e últimas transações.
- **Extrato:** busca, filtros de um toque, filtros completos e dias fixos no topo ao rolar.
- **Comprovante:** valor, efeito do status no saldo, cópia e transações parecidas.
- **Cripto:** estimativa, ativos, gráfico de 30 dias e compras.
- **Perfil:** privacidade, tema, atualização e tutorial.

Regras: direção por ícone e sinal (e falada pelo leitor de tela), além da cor; contraste mínimo de 4,5:1; alvos de 48 dp; fonte em até 200%; animações desligadas quando o sistema pede.

## 8. Testes

| Nível | O que cobre |
|---|---|
| Domínio | `Money`, saldo por status, totais, períodos, arredondamento |
| Dados | DTOs inválidos, mappers, repositórios com `mocktail`, retry com tempo falso, dedup, cancelamento |
| Banco | SQLite em memória: filtros, cursor, troca atômica, migração |
| ViewModel | `bloc_test`: todos os estados, debounce, página duplicada |
| Widget | Dashboard, extrato e detalhes em carregamento, vazio, erro, offline e fonte 200% |
| Integração | Dashboard → extrato → filtro → detalhe → copiar → voltar com filtro e posição |

Casos financeiros obrigatórios:

- valor zero, lista vazia e só transações pendentes ou com falha;
- 100.000 transações e somas em trilhões de reais;
- arredondamento em `.004`, `.005` e `.995`;
- 23:59 e 00:00 locais em UTC−3, ano bissexto, virada de ano e dia com horário de verão (23 h e 25 h);
- duas transações no mesmo instante, na fronteira entre páginas;
- **invariante:** saldo do dashboard = saldo recalculado a partir do extrato completo.

Cobertura: meta de 85% e **mínimo de 70%** no domínio e nos ViewModels, com falha no CI. Testes não acessam a rede.

## 9. CI e entrega

- **CI:** formatação, `flutter analyze --fatal-infos`, testes, cobertura mínima, relatório como artefato e build. Usa versão fixa do Flutter e `dev.example.json`, sem segredo.
- **Integração:** emulador Android em job separado.
- **APK:** assinatura própria via `key.properties` (ignorado pelo Git).

```bash
flutter build apk --release --obfuscate --split-debug-info=symbols \
  --dart-define-from-file=env/remote.json
```

Commits em Conventional Commits. APK publicado em GitHub Releases, e símbolos guardados fora do repositório.

### ADRs a escrever junto com o código

1. Clean Architecture + MVVM
2. Bloc
3. Ledger simulado e papel da CoinGecko
4. Dinheiro e tempo
5. Cache e fonte de verdade
6. Erros e retentativas
7. Segurança e gestão de segredos

## 10. Etapas

| # | Etapa | Pronto quando |
|---|---|---|
| 0 | Fundação: Git, Flutter estável vigente, lint, CI, `Env`, permissão de internet | CI verde e app abre nos dois ambientes |
| 1 | Core e domínio: `Money`, tempo, `Result`, cálculos | Casos financeiros passando |
| 2 | Dados: API simulada, banco, rede, sincronização | 429, offline e troca atômica testados |
| 3 | Design system e navegação | Temas claro/escuro e contraste verificados |
| 4 | Dashboard | Saldo, totais, gráfico e estados completos |
| 5 | Extrato e detalhes | Filtros, busca, paginação e retorno preservado |
| 6 | Cripto / CoinGecko | Cotações com cache e falha isolada |
| 7 | Qualidade | Integração, acessibilidade e DevTools em modo profile |
| 8 | Entrega | APK testado em aparelho, README, ADRs e cobertura |

Testes são escritos dentro de cada etapa. Diferenciais feitos: golden tests e biometria. Não feitos: flavors Android, internacionalização e observabilidade. Certificate pinning fica fora: em API de terceiros, a rotação do certificado pode derrubar o app.

### Pendências encontradas no projeto

- [x] `.gitignore` não protegia `env/remote.json`
- [x] Arquivos de exemplo e `launch.json` ausentes
- [x] Repositório Git ainda não iniciado
- [x] Permissão `INTERNET` só existe em debug/profile; **o APK de release ficaria sem rede**
- [x] Release assinado com a chave de debug
- [x] `applicationId` ainda é `com.example.adrianobank`
- [x] Flutter 3.44.4 substituído pela estável vigente, 3.50.1
- [x] Criptografia do Drift: SQLite3 Multiple Ciphers, via hooks do `sqlite3` 3.x

## 11. Rastreabilidade do enunciado

| Requisito | Seção | Etapa |
|---|---|---|
| Dashboard, saldo ocultável, gráfico | 4, 7 | 4 |
| Extrato, filtros, busca, paginação | 4 | 5 |
| Detalhes e copiar id | 4, 7 | 5 |
| API, mapeamento e limites | 2, 5 | 2, 6 |
| Cache, offline, dedup, 429 | 4, 5 | 2 |
| Consistência e cálculos | 3, 4 | 1, 2 |
| MVVM, DI, Bloc, erros tipados | 1, 4, 5 | 0 a 6 |
| Segurança e ofuscação | 6, 9 | 0, 2, 8 |
| Testes e cobertura de 70% | 8 | todas |
| Acessibilidade e temas | 7 | 3, 7 |
| CI, APK, README, ADRs | 9 | 0, 8 |

## 12. Limitações assumidas

- Conta e transações fictícias, sem autenticação e somente leitura.
- Cada sincronização baixa todo o ledger.
- A chave no APK pode ser extraída.
- Quem tiver root no aparelho ainda pode acessar os dados.
- Android é a plataforma de entrega; iOS não terá binário publicado.

## Fontes

- [Endpoints e planos](https://www.coingecko.com/en/api)
- [Erros e limites](https://docs.coingecko.com/docs/common-errors-rate-limit)
- [Autenticação Demo](https://docs.coingecko.com/demo/reference/authentication.md)
- [Simple Price](https://docs.coingecko.com/v3.0.1/reference/simple-price)
- [Market Chart](https://docs.coingecko.com/demo/reference/coins-id-market-chart.md)
