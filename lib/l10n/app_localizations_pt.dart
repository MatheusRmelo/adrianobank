// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class L10nPt extends L10n {
  L10nPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'AdrianoBank';

  @override
  String get failureNetwork => 'Sem conexão com a internet.';

  @override
  String get failureTimeout => 'A resposta demorou demais.';

  @override
  String failureRateLimitWait(int seconds) {
    return 'Muitas consultas em pouco tempo. Tente em $seconds s.';
  }

  @override
  String get failureRateLimit =>
      'Muitas consultas em pouco tempo. Aguarde um pouco.';

  @override
  String get failureUnauthorized => 'Acesso ao serviço não autorizado.';

  @override
  String get failureInsecure =>
      'Conexão não confiável. Tente outra rede, de preferência sem Wi-Fi público.';

  @override
  String get failureServer => 'O serviço está indisponível no momento.';

  @override
  String get failureInvalidData => 'Recebemos uma resposta inesperada.';

  @override
  String get failureCache => 'Não foi possível ler os dados do aparelho.';

  @override
  String get failureCancelled => 'Consulta cancelada.';

  @override
  String get failureUnexpected => 'Algo deu errado.';

  @override
  String get offlineTitle => 'Você está sem conexão';

  @override
  String get loadFailedTitle => 'Não foi possível carregar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get loading => 'Carregando';

  @override
  String get hiddenValue => 'Valor oculto';

  @override
  String get back => 'Voltar';

  @override
  String get tabHome => 'Início';

  @override
  String get tabStatement => 'Extrato';

  @override
  String get tabCrypto => 'Cripto';

  @override
  String get authDenied => 'Não foi possível confirmar que é você';

  @override
  String get authUnavailable =>
      'Cadastre uma biometria ou um bloqueio de tela no aparelho';

  @override
  String get authLockedOut => 'Muitas tentativas. Tente de novo mais tarde';

  @override
  String get authFailed => 'A verificação não abriu. Tente de novo';

  @override
  String get showValues => 'Exibir valores';

  @override
  String get hideValues => 'Ocultar valores';

  @override
  String get authReasonShow => 'Confirme para exibir seus valores';

  @override
  String get authReasonLockOn => 'Confirme para ligar o bloqueio';

  @override
  String get authReasonLockOff => 'Confirme para desligar o bloqueio';

  @override
  String get startupFailedTitle => 'Não foi possível iniciar o app';

  @override
  String get startupRestart => 'Feche o aplicativo e abra novamente.';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get goHome => 'Ir para o início';

  @override
  String get period7Days => '7 dias';

  @override
  String get period30Days => '30 dias';

  @override
  String get periodThisMonth => 'Este mês';

  @override
  String get period90Days => '90 dias';

  @override
  String get periodAll => 'Tudo';

  @override
  String dateRange(String start, String end) {
    return '$start a $end';
  }

  @override
  String get pickDates => 'Escolher datas';

  @override
  String get typeCredit => 'Entrada';

  @override
  String get typeDebit => 'Saída';

  @override
  String get statusCompleted => 'Concluída';

  @override
  String get statusPending => 'Pendente';

  @override
  String get statusFailed => 'Falha';

  @override
  String get statusRefunded => 'Estornada';

  @override
  String get statusUnknown => 'Em análise';

  @override
  String get categorySalary => 'Salário';

  @override
  String get categoryTransfer => 'Transferência';

  @override
  String get categoryFood => 'Alimentação';

  @override
  String get categoryTransport => 'Transporte';

  @override
  String get categoryHome => 'Moradia';

  @override
  String get categoryLeisure => 'Lazer';

  @override
  String get categoryHealth => 'Saúde';

  @override
  String get categoryCrypto => 'Cripto';

  @override
  String get categoryOther => 'Outros';

  @override
  String get explainCreditCompleted => 'O valor entrou no seu saldo.';

  @override
  String get explainDebitCompleted => 'O valor saiu do seu saldo.';

  @override
  String get explainCreditPending => 'O valor ainda não entrou no seu saldo.';

  @override
  String get explainDebitPending => 'O valor já está reservado no seu saldo.';

  @override
  String get explainFailed =>
      'A transação não foi concluída. Seu saldo não mudou.';

  @override
  String get explainRefunded => 'O valor foi estornado. Seu saldo não mudou.';

  @override
  String get explainUnknown =>
      'Ainda não sabemos o resultado. Seu saldo não mudou.';

  @override
  String get methodPix => 'Pix';

  @override
  String get methodTed => 'TED';

  @override
  String get methodBoleto => 'Boleto';

  @override
  String get methodDebit => 'Cartão de débito';

  @override
  String get methodCredit => 'Cartão de crédito';

  @override
  String get methodBalance => 'Saldo em conta';

  @override
  String get methodOther => 'Outro';

  @override
  String syncOffline(String when) {
    return 'Sem conexão. Os dados são de $when e podem estar desatualizados.';
  }

  @override
  String syncFailed(String reason, String when) {
    return '$reason Os dados são de $when e podem estar desatualizados.';
  }

  @override
  String syncIncomplete(int count) {
    return 'Parte das transações não pôde ser lida ($count). Saldo e totais podem estar incompletos.';
  }

  @override
  String get previousMonth => 'Mês anterior';

  @override
  String get nextMonth => 'Próximo mês';

  @override
  String rangeFrom(String start) {
    return 'A partir de $start: toque no último dia';
  }

  @override
  String get usePeriod => 'Usar este período';

  @override
  String get noResultsTitle => 'Nenhum resultado';

  @override
  String get noResultsMessage => 'Nenhuma transação corresponde aos filtros.';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get noTransactionsTitle => 'Nenhuma transação ainda';

  @override
  String get noTransactionsMessage => 'Suas movimentações vão aparecer aqui.';

  @override
  String get searchHint => 'Buscar por descrição';

  @override
  String get filtersActive => 'Filtros (ativos)';

  @override
  String get filters => 'Filtros';

  @override
  String quoted(String text) {
    return '\"$text\"';
  }

  @override
  String get chipAll => 'Tudo';

  @override
  String get chipReceived => 'Recebidos';

  @override
  String get chipSent => 'Enviados';

  @override
  String get chipPending => 'Pendentes';

  @override
  String get clear => 'Limpar';

  @override
  String get loadMoreFailed => 'Falha ao carregar mais. Tentar novamente';

  @override
  String get loadingMore => 'Carregando mais…';

  @override
  String get listEnd => 'Você chegou ao início';

  @override
  String get filterTitle => 'Filtrar extrato';

  @override
  String get reset => 'Redefinir';

  @override
  String get filterPeriod => 'Período';

  @override
  String get filterType => 'Tipo';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterCategory => 'Categoria';

  @override
  String get applyFilters => 'Aplicar filtros';

  @override
  String get receiptTitle => 'Comprovante';

  @override
  String get txNotFoundTitle => 'Transação não encontrada';

  @override
  String get txNotFoundMessage =>
      'Ela pode ter sido removida na última atualização.';

  @override
  String receiptFile(String id) {
    return 'comprovante-$id.png';
  }

  @override
  String get shareFailed => 'Não foi possível compartilhar';

  @override
  String get fieldType => 'Tipo';

  @override
  String get fieldDateTime => 'Data e hora';

  @override
  String get fieldCategory => 'Categoria';

  @override
  String get fieldMethod => 'Forma';

  @override
  String get fieldCounterparty => 'Origem/destino';

  @override
  String get fieldQuantity => 'Quantidade';

  @override
  String get fieldUnitPrice => 'Preço unitário';

  @override
  String get fieldId => 'Identificador';

  @override
  String get shareReceipt => 'Compartilhar comprovante';

  @override
  String get copyId => 'Copiar identificador';

  @override
  String get idCopied => 'Identificador copiado';

  @override
  String get similarTransactions => 'Ver transações parecidas';

  @override
  String get profileAndSettings => 'Perfil e ajustes';

  @override
  String get availableBalance => 'Saldo disponível';

  @override
  String get balanceUnavailable => 'Saldo ainda não disponível';

  @override
  String get pendingOutflows => 'Há saídas pendentes';

  @override
  String reservedAmount(String amount) {
    return '$amount já reservados';
  }

  @override
  String get recentTransactions => 'Últimas transações';

  @override
  String get seeAll => 'Ver todas';

  @override
  String get myCrypto => 'Minha cripto';

  @override
  String get income => 'Entradas';

  @override
  String get expenses => 'Saídas';

  @override
  String get chartHint => 'Toque em uma barra para ver os valores';

  @override
  String chartBucketHidden(String dates) {
    return '$dates · valores ocultos';
  }

  @override
  String chartBucket(String dates, String income, String expense) {
    return '$dates · entradas $income · saídas $expense';
  }

  @override
  String get chartSemanticsHidden => 'Gráfico de evolução, valores ocultos';

  @override
  String chartSemantics(String income, String expense) {
    return 'Gráfico de evolução. Entradas $income, saídas $expense';
  }

  @override
  String compareDays(int days) {
    return 'nos $days dias anteriores';
  }

  @override
  String get compareMonth => 'no mesmo período do mês passado';

  @override
  String get comparePrevious => 'no período anterior';

  @override
  String get over999 => 'mais de 999';

  @override
  String spentSame(String base) {
    return 'Você gastou o mesmo que $base';
  }

  @override
  String spentMore(String size, String base) {
    return 'Você gastou $size% mais que $base';
  }

  @override
  String spentLess(String size, String base) {
    return 'Você gastou $size% menos que $base';
  }

  @override
  String get whereMoneyWent => 'Para onde foi seu dinheiro';

  @override
  String historyStale(String when) {
    return 'Histórico de $when; pode estar desatualizado.';
  }

  @override
  String priceAt(String when) {
    return 'Preço em $when';
  }

  @override
  String priceSemantics(String low, String high) {
    return 'Preço nos últimos 30 dias. Mínima $low, máxima $high';
  }

  @override
  String priceRange(String low, String high) {
    return 'Mínima $low · máxima $high em 30 dias';
  }

  @override
  String get coinGeckoAttribution => 'Data provided by CoinGecko';

  @override
  String get yourPosition => 'Sua posição';

  @override
  String get averagePrice => 'Preço médio';

  @override
  String get totalInvested => 'Total investido';

  @override
  String get worthToday => 'Vale hoje';

  @override
  String get result => 'Resultado';

  @override
  String get positionUnexplained =>
      'As compras registradas não explicam toda a quantidade, então não calculamos o preço médio.';

  @override
  String get unavailable => 'Indisponível';

  @override
  String get noCryptoTitle => 'Você ainda não tem cripto';

  @override
  String get noCryptoMessage => 'Suas posições vão aparecer aqui.';

  @override
  String quotesStale(String when) {
    return 'Não foi possível atualizar. Cotações de $when.';
  }

  @override
  String get yourAssets => 'Seus ativos';

  @override
  String get seeMyPurchases => 'Ver minhas compras';

  @override
  String get estimatedValue => 'Valor estimado';

  @override
  String get calculating => 'Calculando…';

  @override
  String get notInBalance => 'Não faz parte do saldo disponível.';

  @override
  String updatedAt(String when) {
    return 'Atualizado em $when.';
  }

  @override
  String get quoteUnavailable => 'Cotação indisponível';

  @override
  String change24h(String change) {
    return '$change em 24 h';
  }

  @override
  String get budgetExceededHidden => 'Passou do limite';

  @override
  String budgetExceeded(String amount) {
    return 'Passou $amount do limite';
  }

  @override
  String get budgetReached => 'Chegou ao limite';

  @override
  String budgetUsedHidden(int percent) {
    return '$percent% usado';
  }

  @override
  String budgetUsed(int percent, String amount) {
    return '$percent% usado, restam $amount';
  }

  @override
  String get createBudgets => 'Crie limites de gasto';

  @override
  String get monthBudgets => 'Limites do mês';

  @override
  String get chooseBudgets => 'Escolha quanto gastar em cada categoria';

  @override
  String get budgetsOnTrack => 'Tudo dentro do planejado';

  @override
  String spentOfLimit(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String get limitRemoved => 'Limite removido';

  @override
  String get limitSaved => 'Limite salvo';

  @override
  String budgetsHelp(int percent) {
    return 'Valem do dia 1 ao fim do mês e incluem saídas pendentes. O aviso aparece a partir de $percent%.';
  }

  @override
  String get createLimit => 'Criar limite';

  @override
  String get seeSpending => 'Ver gastos';

  @override
  String get change => 'Alterar';

  @override
  String get limitTooLow => 'Informe um valor maior que zero';

  @override
  String limitTooHigh(String amount) {
    return 'O máximo é $amount';
  }

  @override
  String limitFor(String category) {
    return 'Limite de $category';
  }

  @override
  String get perMonth => 'Valor por mês';

  @override
  String get saveLimit => 'Salvar limite';

  @override
  String get removeLimit => 'Remover limite';

  @override
  String get themeSystem => 'Do sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get scenarioNormal => 'Normal';

  @override
  String get scenarioSlow => 'Rede lenta';

  @override
  String get scenarioRateLimited => 'Limite (429)';

  @override
  String get scenarioServerError => 'Erro 500';

  @override
  String get scenarioMalformed => 'Resposta inválida';

  @override
  String get scenarioOffline => 'Offline';

  @override
  String get sectionPrivacy => 'Privacidade';

  @override
  String get hideValuesEverywhere => 'Em todas as telas do app';

  @override
  String get biometricLock => 'Pedir biometria para exibir';

  @override
  String get biometricLockHint => 'Ou o bloqueio de tela do aparelho';

  @override
  String get sectionPlanning => 'Planejamento';

  @override
  String get budgetsHint => 'Quanto gastar em cada categoria';

  @override
  String get sectionAppearance => 'Aparência';

  @override
  String get sectionData => 'Dados e ajuda';

  @override
  String get syncing => 'Atualizando…';

  @override
  String get syncNow => 'Atualizar agora';

  @override
  String get neverSynced => 'Ainda não sincronizado';

  @override
  String lastSynced(String when) {
    return 'Última vez em $when';
  }

  @override
  String get reviewTutorial => 'Rever o tutorial';

  @override
  String get tutorialHint => 'Conheça os principais recursos';

  @override
  String get sectionScenario => 'Cenário simulado (dev)';

  @override
  String get onboardingBalanceTitle => 'Seu dinheiro, sem conta de cabeça';

  @override
  String get onboardingBalanceText =>
      'O saldo já desconta o que está pendente. O que você vê é o que pode usar.';

  @override
  String get onboardingStatementTitle => 'Ache qualquer transação';

  @override
  String get onboardingStatementText =>
      'Busque pelo nome, filtre com um toque e veja para onde foi cada real. Sem internet, o extrato continua aqui.';

  @override
  String get onboardingCryptoTitle => 'Cripto fica à parte';

  @override
  String get onboardingCryptoText =>
      'A carteira acompanha o mercado e nunca se mistura com o saldo da sua conta.';

  @override
  String get onboardingPrivacyTitle => 'Como você prefere começar?';

  @override
  String get onboardingPrivacyText =>
      'Dá para mudar quando quiser, no ícone de olho.';

  @override
  String get showMyValues => 'Mostrar meus valores';

  @override
  String get startHidden => 'Começar com valores ocultos';

  @override
  String get next => 'Continuar';

  @override
  String get previousStep => 'Passo anterior';

  @override
  String stepOf(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get skip => 'Pular';

  @override
  String get artAccount => 'Conta';
}
