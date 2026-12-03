# AdrianoBank

Aplicativo Flutter de extrato e gestão financeira: saldo, evolução, extrato com filtros, detalhes e carteira cripto.

> Conta e transações são **fictícias**, servidas por uma API simulada dentro do app. A [CoinGecko](https://www.coingecko.com/en/api) fornece as cotações. O motivo está no [ADR 3](docs/adr/0003-ledger-e-coingecko.md).

## Baixar

**[Baixar o APK (v1.0.0)](https://github.com/MatheusRmelo/adrianobank/releases/download/v1.0.0/app-prod-release.apk)**: flavor `prod`, Android 7.0 ou superior. Detalhes e SHA-256 na [página da release](https://github.com/MatheusRmelo/adrianobank/releases/tag/v1.0.0).

## Pré-requisitos

| Ferramenta | Versão |
|---|---|
| Flutter (estável) | 3.50.1 (definida em `.fvmrc`) |
| Dart | 3.14.0 |
| JDK | 17 |
| Android SDK / NDK | 36 / 28.2.13676358 |
| Android mínimo | 7.0 (API 24) |

Com FVM: `fvm install` e prefixe os comandos com `fvm`.

## Ambiente

Valores reais ficam em `env/*.json`, ignorados pelo Git.

```bash
cp env/dev.example.json env/dev.json
cp env/remote.example.json env/remote.json   # preencha API_KEY (e SENTRY_DSN, opcional)
flutter pub get
```

| Ambiente | Extrato | Cotações | Chave |
|---|---|---|---|
| `dev` | simulado | simuladas | não precisa |
| `remote` | simulado | CoinGecko | [chave Demo](https://docs.coingecko.com/docs/setting-up-your-api-key) |

No Android, cada ambiente é um flavor com pacote próprio, e os dois podem ficar instalados juntos:

| Flavor | Pacote | Nome | Arquivo de ambiente |
|---|---|---|---|
| `dev` | `br.com.adrianobank.app.dev` | AdrianoBank Dev | `env/dev.json` |
| `prod` | `br.com.adrianobank.app` | AdrianoBank | `env/remote.json` |

O flavor `prod` se recusa a abrir com dados simulados. `SENTRY_DSN` vazio desliga o envio de erros ([ADR 10](docs/adr/0010-flavors-pinning-e-observabilidade.md)).

## Executar

```bash
flutter run --flavor dev --dart-define-from-file=env/dev.json
flutter run --flavor prod --dart-define-from-file=env/remote.json
flutter run -d windows --dart-define-from-file=env/dev.json   # desktop não tem flavor
```

Em `dev`, **Início → Perfil e ajustes** permite simular rede lenta, 429, erro 500, resposta inválida e offline.

Depois de alterar as tabelas do banco: `dart run build_runner build`.

## Testes

```bash
flutter analyze --fatal-infos
flutter test --exclude-tags golden --coverage
dart run tool/check_coverage.dart 70      # gera coverage/summary.md
flutter test --tags golden                 # somente no Windows
flutter test integration_test -d <android> --flavor dev --dart-define-from-file=env/dev.json
```

| Camada | Linhas | Cobertura |
|---|---|---|
| Domínio | 344/370 | 93.0% |
| ViewModels | 321/326 | 98.5% |
| Dados | 697/779 | 89.5% |
| Total | 4185/4924 | 85.0% |

O CI publica o relatório completo como artefato e falha abaixo de 70% no domínio ou nos ViewModels. Ele também repete os testes em outros fusos.

**Sem cobertura automatizada:** detecção de rede do sistema (os testes usam um monitor controlado), Keystore real, diálogo de biometria, painel de compartilhamento, abertura do navegador, inicialização em `main.dart` e a CoinGecko real (não determinística; os testes usam o formato observado na API).

## APK de release

1. Gere a chave de assinatura, uma única vez, e guarde-a fora do repositório:

   ```bash
   keytool -genkeypair -v -keystore android/adrianobank-release.jks -alias adrianobank -keyalg RSA -keysize 4096 -validity 10000
   ```

2. Copie `android/key.properties.example` para `android/key.properties` e preencha.
3. Gere o APK:

   ```bash
   flutter build apk --release --flavor prod --obfuscate --split-debug-info=symbols --dart-define-from-file=env/remote.json
   ```

Saída: `build/app/outputs/flutter-apk/app-prod-release.apk`. Guarde `symbols/` para decodificar erros com `flutter symbolize`. Para o Sentry mostrar a pilha legível, envie `symbols/` com o [sentry-cli](https://docs.sentry.io/platforms/dart/guides/flutter/upload-debug/) (`sentry-cli debug-files upload --include-sources symbols`).

## Documentação

- [Planejamento, mapeamento da API e regras financeiras](docs/PLANEJAMENTO.md)
- ADRs: [arquitetura](docs/adr/0001-clean-architecture-mvvm.md) · [Bloc](docs/adr/0002-bloc.md) · [dados](docs/adr/0003-ledger-e-coingecko.md) · [dinheiro e tempo](docs/adr/0004-dinheiro-e-tempo.md) · [cache](docs/adr/0005-cache-e-fonte-de-verdade.md) · [erros](docs/adr/0006-erros-e-retentativas.md) · [segurança](docs/adr/0007-seguranca.md) · [visual e fluxo](docs/adr/0008-identidade-visual-e-fluxo.md) · [privacidade e planejamento](docs/adr/0009-privacidade-e-planejamento.md) · [flavors, pinning e observabilidade](docs/adr/0010-flavors-pinning-e-observabilidade.md) · [internacionalização](docs/adr/0011-internacionalizacao.md)

## Limitações

- Somente leitura e sem login: a biometria protege a exibição dos valores, não a conta.
- Cada sincronização baixa o extrato inteiro. Com um backend real, seria incremental (só o que mudou desde a última versão).
- A chave da CoinGecko vai no APK e pode ser extraída. Em produção, as chamadas passariam por um backend próprio, que guarda a chave.
- Testado em Android; o projeto iOS existe, mas não foi compilado.
