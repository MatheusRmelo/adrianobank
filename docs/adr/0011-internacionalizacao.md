# ADR 11: Internacionalização

**Decisão.** Português do Brasil (padrão) e inglês, com `gen-l10n` e arquivos ARB em `lib/l10n`. O app segue o idioma do aparelho: inglês se ele estiver em inglês, português em qualquer outro caso. Todo texto de interface sai de `context.l10n`, inclusive rótulos de acessibilidade e o texto do diálogo de biometria, que é do sistema e por isso usa o idioma do aparelho.

**Dinheiro e datas.** A conta é em real nos dois idiomas; mudam só a pontuação (`R$ 1.234,56` e `R$ 1,234.56`) e as datas (`28/11/2026` e `11/28/2026`, "Hoje" e "Today"). `Formatters` recebe o idioma, e as rotas criam a formatação a partir do idioma da tela. A digitação de valores aceita só dígitos e funciona igual nos dois.

**O que não traduz.** Descrições de transações e nomes de estabelecimentos vêm do extrato (aqui, o simulado) e aparecem como chegaram. Mensagens de configuração inválida são para quem desenvolve e ficam em português.

**Mensagens fora da árvore de widgets.** Funções como `failureText` e `statusExplanation` recebem `L10n`, para ViewModels e domínio continuarem sem textos. `MessageView.failure` resolve título e mensagem no build.

**Testes.** Os testes fixam o português, porque as telas são conferidas pelos textos. Um teste compara as chaves dos dois ARB, outro abre o início em inglês, e há testes da formatação nos dois idiomas. Os golden tests continuam só em português.
