# ADR 4: Dinheiro e tempo

**Dinheiro.** `Money` guarda centavos em `int`. Cotações e quantidades usam `Decimal`, com arredondamento half-up uma única vez, por ativo. `double` só aparece na geometria dos gráficos.

**Limite conhecido.** O decodificador JSON do Dart cria um `double` para números como `337487.46`. Ele é convertido pelo texto mais curto equivalente, exato para as duas casas pedidas com `precision=2`.

**Tempo.** Tudo em UTC. `CalendarDate` representa um dia sem hora, e `LocalZone` converte entre os dois. Períodos são `[início, fim)` e o dia seguinte vem do calendário, pois com horário de verão um dia pode ter 23 ou 25 horas. Relógio e fuso são injetados.
