# ADR 1: Clean Architecture por feature, com MVVM

**Contexto.** O desafio pede MVVM com camadas separadas e uma base que possa crescer em equipe.

**Decisão.** Cada feature tem `domain`, `data` e `presentation`. A View só conhece o ViewModel (Bloc/Cubit). O domínio não importa Flutter, Dio ou Drift. `lib/app/dependencies.dart` é o único lugar que conhece as implementações.

**Descartado.** Pastas globais por camada (conflitos entre pessoas e features) e um caso de uso por método do repositório. Só existe caso de uso onde há orquestração (`GetDashboard`); regra pura fica em `LedgerCalculator` e `Portfolio`.

**Consequência.** Mais arquivos que um app em uma camada. `dashboard` e `preferences` não têm as três camadas completas porque não precisam.
