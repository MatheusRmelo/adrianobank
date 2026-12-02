# ADR 8: Identidade visual e fluxo

**Contexto.** A primeira versão usava os componentes padrão do Material e parecia um app Flutter genérico. O início também não levava a nenhuma análise.

**Decisão visual.** Componentes próprios em `core/widgets/kit.dart` e todas as cores em `AppColors`. Fonte Plus Jakarta Sans (OFL, empacotada), ícones Lucide, petróleo como base e amarelo-manga só para o que deve ser notado primeiro. Sem ondulação, SnackBar, NavigationBar ou date picker do Material. Valores de saída ficam neutros: o sinal e o selo indicam a direção, e o verde destaca só o que entrou.

**Decisão de fluxo.**
- Tutorial de quatro passos no primeiro uso, que pode ser pulado e revisto no perfil. O último passo aplica uma preferência de privacidade.
- Tudo no início é atalho para o extrato já filtrado: pendências, recebidos, enviados e categorias.
- O comprovante explica o efeito do status no saldo e leva a transações parecidas.
- Voltar do sistema retorna ao início antes de sair do app.

**Consequência.** `StatementBloc` fica acima das abas, para que os atalhos filtrem o mesmo extrato. `MaterialApp` e `Scaffold` continuam como infraestrutura (acessibilidade, rotas e teclado).

**Referências.** Padrões públicos de apps bancários brasileiros (saldo no topo, atalhos, extrato a um toque). Nenhuma marca, cor ou tela foi copiada.

**Movimento.** Um único indicador desliza na barra inferior até a aba escolhida. Ao entrar numa aba ou numa tela, um indicador de carregamento aparece por 600 ms, mesmo com os dados já em cache, e o conteúdo entra deslizando do lado de onde veio. Sem esse tempo mínimo, a troca era instantânea e parecia um corte. As abas continuam montadas por baixo, então filtros e rolagem se mantêm. Com "remover animações" ligado no sistema, nada desliza e o indicador fica parado. Testes de widget e goldens rodam sem o tempo mínimo.
