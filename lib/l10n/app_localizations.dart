import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'AdrianoBank'**
  String get appTitle;

  /// No description provided for @failureNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a internet.'**
  String get failureNetwork;

  /// No description provided for @failureTimeout.
  ///
  /// In pt, this message translates to:
  /// **'A resposta demorou demais.'**
  String get failureTimeout;

  /// No description provided for @failureRateLimitWait.
  ///
  /// In pt, this message translates to:
  /// **'Muitas consultas em pouco tempo. Tente em {seconds} s.'**
  String failureRateLimitWait(int seconds);

  /// No description provided for @failureRateLimit.
  ///
  /// In pt, this message translates to:
  /// **'Muitas consultas em pouco tempo. Aguarde um pouco.'**
  String get failureRateLimit;

  /// No description provided for @failureUnauthorized.
  ///
  /// In pt, this message translates to:
  /// **'Acesso ao serviço não autorizado.'**
  String get failureUnauthorized;

  /// No description provided for @failureInsecure.
  ///
  /// In pt, this message translates to:
  /// **'Conexão não confiável. Tente outra rede, de preferência sem Wi-Fi público.'**
  String get failureInsecure;

  /// No description provided for @failureServer.
  ///
  /// In pt, this message translates to:
  /// **'O serviço está indisponível no momento.'**
  String get failureServer;

  /// No description provided for @failureInvalidData.
  ///
  /// In pt, this message translates to:
  /// **'Recebemos uma resposta inesperada.'**
  String get failureInvalidData;

  /// No description provided for @failureCache.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ler os dados do aparelho.'**
  String get failureCache;

  /// No description provided for @failureCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Consulta cancelada.'**
  String get failureCancelled;

  /// No description provided for @failureUnexpected.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado.'**
  String get failureUnexpected;

  /// No description provided for @offlineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você está sem conexão'**
  String get offlineTitle;

  /// No description provided for @loadFailedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar'**
  String get loadFailedTitle;

  /// No description provided for @retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando'**
  String get loading;

  /// No description provided for @hiddenValue.
  ///
  /// In pt, this message translates to:
  /// **'Valor oculto'**
  String get hiddenValue;

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// No description provided for @tabHome.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get tabHome;

  /// No description provided for @tabStatement.
  ///
  /// In pt, this message translates to:
  /// **'Extrato'**
  String get tabStatement;

  /// No description provided for @tabCrypto.
  ///
  /// In pt, this message translates to:
  /// **'Cripto'**
  String get tabCrypto;

  /// No description provided for @authDenied.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível confirmar que é você'**
  String get authDenied;

  /// No description provided for @authUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre uma biometria ou um bloqueio de tela no aparelho'**
  String get authUnavailable;

  /// No description provided for @authLockedOut.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Tente de novo mais tarde'**
  String get authLockedOut;

  /// No description provided for @authFailed.
  ///
  /// In pt, this message translates to:
  /// **'A verificação não abriu. Tente de novo'**
  String get authFailed;

  /// No description provided for @showValues.
  ///
  /// In pt, this message translates to:
  /// **'Exibir valores'**
  String get showValues;

  /// No description provided for @hideValues.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar valores'**
  String get hideValues;

  /// No description provided for @authReasonShow.
  ///
  /// In pt, this message translates to:
  /// **'Confirme para exibir seus valores'**
  String get authReasonShow;

  /// No description provided for @authReasonLockOn.
  ///
  /// In pt, this message translates to:
  /// **'Confirme para ligar o bloqueio'**
  String get authReasonLockOn;

  /// No description provided for @authReasonLockOff.
  ///
  /// In pt, this message translates to:
  /// **'Confirme para desligar o bloqueio'**
  String get authReasonLockOff;

  /// No description provided for @startupFailedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível iniciar o app'**
  String get startupFailedTitle;

  /// No description provided for @startupRestart.
  ///
  /// In pt, this message translates to:
  /// **'Feche o aplicativo e abra novamente.'**
  String get startupRestart;

  /// No description provided for @notFoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Página não encontrada'**
  String get notFoundTitle;

  /// No description provided for @goHome.
  ///
  /// In pt, this message translates to:
  /// **'Ir para o início'**
  String get goHome;

  /// No description provided for @period7Days.
  ///
  /// In pt, this message translates to:
  /// **'7 dias'**
  String get period7Days;

  /// No description provided for @period30Days.
  ///
  /// In pt, this message translates to:
  /// **'30 dias'**
  String get period30Days;

  /// No description provided for @periodThisMonth.
  ///
  /// In pt, this message translates to:
  /// **'Este mês'**
  String get periodThisMonth;

  /// No description provided for @period90Days.
  ///
  /// In pt, this message translates to:
  /// **'90 dias'**
  String get period90Days;

  /// No description provided for @periodAll.
  ///
  /// In pt, this message translates to:
  /// **'Tudo'**
  String get periodAll;

  /// No description provided for @dateRange.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end}'**
  String dateRange(String start, String end);

  /// No description provided for @pickDates.
  ///
  /// In pt, this message translates to:
  /// **'Escolher datas'**
  String get pickDates;

  /// No description provided for @typeCredit.
  ///
  /// In pt, this message translates to:
  /// **'Entrada'**
  String get typeCredit;

  /// No description provided for @typeDebit.
  ///
  /// In pt, this message translates to:
  /// **'Saída'**
  String get typeDebit;

  /// No description provided for @statusCompleted.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get statusCompleted;

  /// No description provided for @statusPending.
  ///
  /// In pt, this message translates to:
  /// **'Pendente'**
  String get statusPending;

  /// No description provided for @statusFailed.
  ///
  /// In pt, this message translates to:
  /// **'Falha'**
  String get statusFailed;

  /// No description provided for @statusRefunded.
  ///
  /// In pt, this message translates to:
  /// **'Estornada'**
  String get statusRefunded;

  /// No description provided for @statusUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Em análise'**
  String get statusUnknown;

  /// No description provided for @categorySalary.
  ///
  /// In pt, this message translates to:
  /// **'Salário'**
  String get categorySalary;

  /// No description provided for @categoryTransfer.
  ///
  /// In pt, this message translates to:
  /// **'Transferência'**
  String get categoryTransfer;

  /// No description provided for @categoryFood.
  ///
  /// In pt, this message translates to:
  /// **'Alimentação'**
  String get categoryFood;

  /// No description provided for @categoryTransport.
  ///
  /// In pt, this message translates to:
  /// **'Transporte'**
  String get categoryTransport;

  /// No description provided for @categoryHome.
  ///
  /// In pt, this message translates to:
  /// **'Moradia'**
  String get categoryHome;

  /// No description provided for @categoryLeisure.
  ///
  /// In pt, this message translates to:
  /// **'Lazer'**
  String get categoryLeisure;

  /// No description provided for @categoryHealth.
  ///
  /// In pt, this message translates to:
  /// **'Saúde'**
  String get categoryHealth;

  /// No description provided for @categoryCrypto.
  ///
  /// In pt, this message translates to:
  /// **'Cripto'**
  String get categoryCrypto;

  /// No description provided for @categoryOther.
  ///
  /// In pt, this message translates to:
  /// **'Outros'**
  String get categoryOther;

  /// No description provided for @explainCreditCompleted.
  ///
  /// In pt, this message translates to:
  /// **'O valor entrou no seu saldo.'**
  String get explainCreditCompleted;

  /// No description provided for @explainDebitCompleted.
  ///
  /// In pt, this message translates to:
  /// **'O valor saiu do seu saldo.'**
  String get explainDebitCompleted;

  /// No description provided for @explainCreditPending.
  ///
  /// In pt, this message translates to:
  /// **'O valor ainda não entrou no seu saldo.'**
  String get explainCreditPending;

  /// No description provided for @explainDebitPending.
  ///
  /// In pt, this message translates to:
  /// **'O valor já está reservado no seu saldo.'**
  String get explainDebitPending;

  /// No description provided for @explainFailed.
  ///
  /// In pt, this message translates to:
  /// **'A transação não foi concluída. Seu saldo não mudou.'**
  String get explainFailed;

  /// No description provided for @explainRefunded.
  ///
  /// In pt, this message translates to:
  /// **'O valor foi estornado. Seu saldo não mudou.'**
  String get explainRefunded;

  /// No description provided for @explainUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não sabemos o resultado. Seu saldo não mudou.'**
  String get explainUnknown;

  /// No description provided for @methodPix.
  ///
  /// In pt, this message translates to:
  /// **'Pix'**
  String get methodPix;

  /// No description provided for @methodTed.
  ///
  /// In pt, this message translates to:
  /// **'TED'**
  String get methodTed;

  /// No description provided for @methodBoleto.
  ///
  /// In pt, this message translates to:
  /// **'Boleto'**
  String get methodBoleto;

  /// No description provided for @methodDebit.
  ///
  /// In pt, this message translates to:
  /// **'Cartão de débito'**
  String get methodDebit;

  /// No description provided for @methodCredit.
  ///
  /// In pt, this message translates to:
  /// **'Cartão de crédito'**
  String get methodCredit;

  /// No description provided for @methodBalance.
  ///
  /// In pt, this message translates to:
  /// **'Saldo em conta'**
  String get methodBalance;

  /// No description provided for @methodOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get methodOther;

  /// No description provided for @syncOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão. Os dados são de {when} e podem estar desatualizados.'**
  String syncOffline(String when);

  /// No description provided for @syncFailed.
  ///
  /// In pt, this message translates to:
  /// **'{reason} Os dados são de {when} e podem estar desatualizados.'**
  String syncFailed(String reason, String when);

  /// No description provided for @syncIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Parte das transações não pôde ser lida ({count}). Saldo e totais podem estar incompletos.'**
  String syncIncomplete(int count);

  /// No description provided for @previousMonth.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In pt, this message translates to:
  /// **'Próximo mês'**
  String get nextMonth;

  /// No description provided for @rangeFrom.
  ///
  /// In pt, this message translates to:
  /// **'A partir de {start}: toque no último dia'**
  String rangeFrom(String start);

  /// No description provided for @usePeriod.
  ///
  /// In pt, this message translates to:
  /// **'Usar este período'**
  String get usePeriod;

  /// No description provided for @noResultsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum resultado'**
  String get noResultsTitle;

  /// No description provided for @noResultsMessage.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma transação corresponde aos filtros.'**
  String get noResultsMessage;

  /// No description provided for @clearFilters.
  ///
  /// In pt, this message translates to:
  /// **'Limpar filtros'**
  String get clearFilters;

  /// No description provided for @noTransactionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma transação ainda'**
  String get noTransactionsTitle;

  /// No description provided for @noTransactionsMessage.
  ///
  /// In pt, this message translates to:
  /// **'Suas movimentações vão aparecer aqui.'**
  String get noTransactionsMessage;

  /// No description provided for @searchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por descrição'**
  String get searchHint;

  /// No description provided for @filtersActive.
  ///
  /// In pt, this message translates to:
  /// **'Filtros (ativos)'**
  String get filtersActive;

  /// No description provided for @filters.
  ///
  /// In pt, this message translates to:
  /// **'Filtros'**
  String get filters;

  /// No description provided for @quoted.
  ///
  /// In pt, this message translates to:
  /// **'\"{text}\"'**
  String quoted(String text);

  /// No description provided for @chipAll.
  ///
  /// In pt, this message translates to:
  /// **'Tudo'**
  String get chipAll;

  /// No description provided for @chipReceived.
  ///
  /// In pt, this message translates to:
  /// **'Recebidos'**
  String get chipReceived;

  /// No description provided for @chipSent.
  ///
  /// In pt, this message translates to:
  /// **'Enviados'**
  String get chipSent;

  /// No description provided for @chipPending.
  ///
  /// In pt, this message translates to:
  /// **'Pendentes'**
  String get chipPending;

  /// No description provided for @clear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get clear;

  /// No description provided for @loadMoreFailed.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao carregar mais. Tentar novamente'**
  String get loadMoreFailed;

  /// No description provided for @loadingMore.
  ///
  /// In pt, this message translates to:
  /// **'Carregando mais…'**
  String get loadingMore;

  /// No description provided for @listEnd.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao início'**
  String get listEnd;

  /// No description provided for @filterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar extrato'**
  String get filterTitle;

  /// No description provided for @reset.
  ///
  /// In pt, this message translates to:
  /// **'Redefinir'**
  String get reset;

  /// No description provided for @filterPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Período'**
  String get filterPeriod;

  /// No description provided for @filterType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get filterType;

  /// No description provided for @filterStatus.
  ///
  /// In pt, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @filterCategory.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get filterCategory;

  /// No description provided for @applyFilters.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar filtros'**
  String get applyFilters;

  /// No description provided for @receiptTitle.
  ///
  /// In pt, this message translates to:
  /// **'Comprovante'**
  String get receiptTitle;

  /// No description provided for @txNotFoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Transação não encontrada'**
  String get txNotFoundTitle;

  /// No description provided for @txNotFoundMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela pode ter sido removida na última atualização.'**
  String get txNotFoundMessage;

  /// No description provided for @receiptFile.
  ///
  /// In pt, this message translates to:
  /// **'comprovante-{id}.png'**
  String receiptFile(String id);

  /// No description provided for @shareFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível compartilhar'**
  String get shareFailed;

  /// No description provided for @fieldType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get fieldType;

  /// No description provided for @fieldDateTime.
  ///
  /// In pt, this message translates to:
  /// **'Data e hora'**
  String get fieldDateTime;

  /// No description provided for @fieldCategory.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get fieldCategory;

  /// No description provided for @fieldMethod.
  ///
  /// In pt, this message translates to:
  /// **'Forma'**
  String get fieldMethod;

  /// No description provided for @fieldCounterparty.
  ///
  /// In pt, this message translates to:
  /// **'Origem/destino'**
  String get fieldCounterparty;

  /// No description provided for @fieldQuantity.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade'**
  String get fieldQuantity;

  /// No description provided for @fieldUnitPrice.
  ///
  /// In pt, this message translates to:
  /// **'Preço unitário'**
  String get fieldUnitPrice;

  /// No description provided for @fieldId.
  ///
  /// In pt, this message translates to:
  /// **'Identificador'**
  String get fieldId;

  /// No description provided for @shareReceipt.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar comprovante'**
  String get shareReceipt;

  /// No description provided for @copyId.
  ///
  /// In pt, this message translates to:
  /// **'Copiar identificador'**
  String get copyId;

  /// No description provided for @idCopied.
  ///
  /// In pt, this message translates to:
  /// **'Identificador copiado'**
  String get idCopied;

  /// No description provided for @similarTransactions.
  ///
  /// In pt, this message translates to:
  /// **'Ver transações parecidas'**
  String get similarTransactions;

  /// No description provided for @profileAndSettings.
  ///
  /// In pt, this message translates to:
  /// **'Perfil e ajustes'**
  String get profileAndSettings;

  /// No description provided for @availableBalance.
  ///
  /// In pt, this message translates to:
  /// **'Saldo disponível'**
  String get availableBalance;

  /// No description provided for @balanceUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Saldo ainda não disponível'**
  String get balanceUnavailable;

  /// No description provided for @pendingOutflows.
  ///
  /// In pt, this message translates to:
  /// **'Há saídas pendentes'**
  String get pendingOutflows;

  /// No description provided for @reservedAmount.
  ///
  /// In pt, this message translates to:
  /// **'{amount} já reservados'**
  String reservedAmount(String amount);

  /// No description provided for @recentTransactions.
  ///
  /// In pt, this message translates to:
  /// **'Últimas transações'**
  String get recentTransactions;

  /// No description provided for @seeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todas'**
  String get seeAll;

  /// No description provided for @myCrypto.
  ///
  /// In pt, this message translates to:
  /// **'Minha cripto'**
  String get myCrypto;

  /// No description provided for @income.
  ///
  /// In pt, this message translates to:
  /// **'Entradas'**
  String get income;

  /// No description provided for @expenses.
  ///
  /// In pt, this message translates to:
  /// **'Saídas'**
  String get expenses;

  /// No description provided for @chartHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque em uma barra para ver os valores'**
  String get chartHint;

  /// No description provided for @chartBucketHidden.
  ///
  /// In pt, this message translates to:
  /// **'{dates} · valores ocultos'**
  String chartBucketHidden(String dates);

  /// No description provided for @chartBucket.
  ///
  /// In pt, this message translates to:
  /// **'{dates} · entradas {income} · saídas {expense}'**
  String chartBucket(String dates, String income, String expense);

  /// No description provided for @chartSemanticsHidden.
  ///
  /// In pt, this message translates to:
  /// **'Gráfico de evolução, valores ocultos'**
  String get chartSemanticsHidden;

  /// No description provided for @chartSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Gráfico de evolução. Entradas {income}, saídas {expense}'**
  String chartSemantics(String income, String expense);

  /// No description provided for @compareDays.
  ///
  /// In pt, this message translates to:
  /// **'nos {days} dias anteriores'**
  String compareDays(int days);

  /// No description provided for @compareMonth.
  ///
  /// In pt, this message translates to:
  /// **'no mesmo período do mês passado'**
  String get compareMonth;

  /// No description provided for @comparePrevious.
  ///
  /// In pt, this message translates to:
  /// **'no período anterior'**
  String get comparePrevious;

  /// No description provided for @over999.
  ///
  /// In pt, this message translates to:
  /// **'mais de 999'**
  String get over999;

  /// No description provided for @spentSame.
  ///
  /// In pt, this message translates to:
  /// **'Você gastou o mesmo que {base}'**
  String spentSame(String base);

  /// No description provided for @spentMore.
  ///
  /// In pt, this message translates to:
  /// **'Você gastou {size}% mais que {base}'**
  String spentMore(String size, String base);

  /// No description provided for @spentLess.
  ///
  /// In pt, this message translates to:
  /// **'Você gastou {size}% menos que {base}'**
  String spentLess(String size, String base);

  /// No description provided for @whereMoneyWent.
  ///
  /// In pt, this message translates to:
  /// **'Para onde foi seu dinheiro'**
  String get whereMoneyWent;

  /// No description provided for @historyStale.
  ///
  /// In pt, this message translates to:
  /// **'Histórico de {when}; pode estar desatualizado.'**
  String historyStale(String when);

  /// No description provided for @priceAt.
  ///
  /// In pt, this message translates to:
  /// **'Preço em {when}'**
  String priceAt(String when);

  /// No description provided for @priceSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Preço nos últimos 30 dias. Mínima {low}, máxima {high}'**
  String priceSemantics(String low, String high);

  /// No description provided for @priceRange.
  ///
  /// In pt, this message translates to:
  /// **'Mínima {low} · máxima {high} em 30 dias'**
  String priceRange(String low, String high);

  /// No description provided for @coinGeckoAttribution.
  ///
  /// In pt, this message translates to:
  /// **'Data provided by CoinGecko'**
  String get coinGeckoAttribution;

  /// No description provided for @yourPosition.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição'**
  String get yourPosition;

  /// No description provided for @averagePrice.
  ///
  /// In pt, this message translates to:
  /// **'Preço médio'**
  String get averagePrice;

  /// No description provided for @totalInvested.
  ///
  /// In pt, this message translates to:
  /// **'Total investido'**
  String get totalInvested;

  /// No description provided for @worthToday.
  ///
  /// In pt, this message translates to:
  /// **'Vale hoje'**
  String get worthToday;

  /// No description provided for @result.
  ///
  /// In pt, this message translates to:
  /// **'Resultado'**
  String get result;

  /// No description provided for @positionUnexplained.
  ///
  /// In pt, this message translates to:
  /// **'As compras registradas não explicam toda a quantidade, então não calculamos o preço médio.'**
  String get positionUnexplained;

  /// No description provided for @unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Indisponível'**
  String get unavailable;

  /// No description provided for @noCryptoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não tem cripto'**
  String get noCryptoTitle;

  /// No description provided for @noCryptoMessage.
  ///
  /// In pt, this message translates to:
  /// **'Suas posições vão aparecer aqui.'**
  String get noCryptoMessage;

  /// No description provided for @quotesStale.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar. Cotações de {when}.'**
  String quotesStale(String when);

  /// No description provided for @yourAssets.
  ///
  /// In pt, this message translates to:
  /// **'Seus ativos'**
  String get yourAssets;

  /// No description provided for @seeMyPurchases.
  ///
  /// In pt, this message translates to:
  /// **'Ver minhas compras'**
  String get seeMyPurchases;

  /// No description provided for @estimatedValue.
  ///
  /// In pt, this message translates to:
  /// **'Valor estimado'**
  String get estimatedValue;

  /// No description provided for @calculating.
  ///
  /// In pt, this message translates to:
  /// **'Calculando…'**
  String get calculating;

  /// No description provided for @notInBalance.
  ///
  /// In pt, this message translates to:
  /// **'Não faz parte do saldo disponível.'**
  String get notInBalance;

  /// No description provided for @updatedAt.
  ///
  /// In pt, this message translates to:
  /// **'Atualizado em {when}.'**
  String updatedAt(String when);

  /// No description provided for @quoteUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Cotação indisponível'**
  String get quoteUnavailable;

  /// No description provided for @change24h.
  ///
  /// In pt, this message translates to:
  /// **'{change} em 24 h'**
  String change24h(String change);

  /// No description provided for @budgetExceededHidden.
  ///
  /// In pt, this message translates to:
  /// **'Passou do limite'**
  String get budgetExceededHidden;

  /// No description provided for @budgetExceeded.
  ///
  /// In pt, this message translates to:
  /// **'Passou {amount} do limite'**
  String budgetExceeded(String amount);

  /// No description provided for @budgetReached.
  ///
  /// In pt, this message translates to:
  /// **'Chegou ao limite'**
  String get budgetReached;

  /// No description provided for @budgetUsedHidden.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% usado'**
  String budgetUsedHidden(int percent);

  /// No description provided for @budgetUsed.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% usado, restam {amount}'**
  String budgetUsed(int percent, String amount);

  /// No description provided for @createBudgets.
  ///
  /// In pt, this message translates to:
  /// **'Crie limites de gasto'**
  String get createBudgets;

  /// No description provided for @monthBudgets.
  ///
  /// In pt, this message translates to:
  /// **'Limites do mês'**
  String get monthBudgets;

  /// No description provided for @chooseBudgets.
  ///
  /// In pt, this message translates to:
  /// **'Escolha quanto gastar em cada categoria'**
  String get chooseBudgets;

  /// No description provided for @budgetsOnTrack.
  ///
  /// In pt, this message translates to:
  /// **'Tudo dentro do planejado'**
  String get budgetsOnTrack;

  /// No description provided for @spentOfLimit.
  ///
  /// In pt, this message translates to:
  /// **'{spent} de {limit}'**
  String spentOfLimit(String spent, String limit);

  /// No description provided for @limitRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Limite removido'**
  String get limitRemoved;

  /// No description provided for @limitSaved.
  ///
  /// In pt, this message translates to:
  /// **'Limite salvo'**
  String get limitSaved;

  /// No description provided for @budgetsHelp.
  ///
  /// In pt, this message translates to:
  /// **'Valem do dia 1 ao fim do mês e incluem saídas pendentes. O aviso aparece a partir de {percent}%.'**
  String budgetsHelp(int percent);

  /// No description provided for @createLimit.
  ///
  /// In pt, this message translates to:
  /// **'Criar limite'**
  String get createLimit;

  /// No description provided for @seeSpending.
  ///
  /// In pt, this message translates to:
  /// **'Ver gastos'**
  String get seeSpending;

  /// No description provided for @change.
  ///
  /// In pt, this message translates to:
  /// **'Alterar'**
  String get change;

  /// No description provided for @limitTooLow.
  ///
  /// In pt, this message translates to:
  /// **'Informe um valor maior que zero'**
  String get limitTooLow;

  /// No description provided for @limitTooHigh.
  ///
  /// In pt, this message translates to:
  /// **'O máximo é {amount}'**
  String limitTooHigh(String amount);

  /// No description provided for @limitFor.
  ///
  /// In pt, this message translates to:
  /// **'Limite de {category}'**
  String limitFor(String category);

  /// No description provided for @perMonth.
  ///
  /// In pt, this message translates to:
  /// **'Valor por mês'**
  String get perMonth;

  /// No description provided for @saveLimit.
  ///
  /// In pt, this message translates to:
  /// **'Salvar limite'**
  String get saveLimit;

  /// No description provided for @removeLimit.
  ///
  /// In pt, this message translates to:
  /// **'Remover limite'**
  String get removeLimit;

  /// No description provided for @themeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Do sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @scenarioNormal.
  ///
  /// In pt, this message translates to:
  /// **'Normal'**
  String get scenarioNormal;

  /// No description provided for @scenarioSlow.
  ///
  /// In pt, this message translates to:
  /// **'Rede lenta'**
  String get scenarioSlow;

  /// No description provided for @scenarioRateLimited.
  ///
  /// In pt, this message translates to:
  /// **'Limite (429)'**
  String get scenarioRateLimited;

  /// No description provided for @scenarioServerError.
  ///
  /// In pt, this message translates to:
  /// **'Erro 500'**
  String get scenarioServerError;

  /// No description provided for @scenarioMalformed.
  ///
  /// In pt, this message translates to:
  /// **'Resposta inválida'**
  String get scenarioMalformed;

  /// No description provided for @scenarioOffline.
  ///
  /// In pt, this message translates to:
  /// **'Offline'**
  String get scenarioOffline;

  /// No description provided for @sectionPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get sectionPrivacy;

  /// No description provided for @hideValuesEverywhere.
  ///
  /// In pt, this message translates to:
  /// **'Em todas as telas do app'**
  String get hideValuesEverywhere;

  /// No description provided for @biometricLock.
  ///
  /// In pt, this message translates to:
  /// **'Pedir biometria para exibir'**
  String get biometricLock;

  /// No description provided for @biometricLockHint.
  ///
  /// In pt, this message translates to:
  /// **'Ou o bloqueio de tela do aparelho'**
  String get biometricLockHint;

  /// No description provided for @sectionPlanning.
  ///
  /// In pt, this message translates to:
  /// **'Planejamento'**
  String get sectionPlanning;

  /// No description provided for @budgetsHint.
  ///
  /// In pt, this message translates to:
  /// **'Quanto gastar em cada categoria'**
  String get budgetsHint;

  /// No description provided for @sectionAppearance.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get sectionAppearance;

  /// No description provided for @sectionData.
  ///
  /// In pt, this message translates to:
  /// **'Dados e ajuda'**
  String get sectionData;

  /// No description provided for @syncing.
  ///
  /// In pt, this message translates to:
  /// **'Atualizando…'**
  String get syncing;

  /// No description provided for @syncNow.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar agora'**
  String get syncNow;

  /// No description provided for @neverSynced.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não sincronizado'**
  String get neverSynced;

  /// No description provided for @lastSynced.
  ///
  /// In pt, this message translates to:
  /// **'Última vez em {when}'**
  String lastSynced(String when);

  /// No description provided for @reviewTutorial.
  ///
  /// In pt, this message translates to:
  /// **'Rever o tutorial'**
  String get reviewTutorial;

  /// No description provided for @tutorialHint.
  ///
  /// In pt, this message translates to:
  /// **'Conheça os principais recursos'**
  String get tutorialHint;

  /// No description provided for @sectionScenario.
  ///
  /// In pt, this message translates to:
  /// **'Cenário simulado (dev)'**
  String get sectionScenario;

  /// No description provided for @onboardingBalanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu dinheiro, sem conta de cabeça'**
  String get onboardingBalanceTitle;

  /// No description provided for @onboardingBalanceText.
  ///
  /// In pt, this message translates to:
  /// **'O saldo já desconta o que está pendente. O que você vê é o que pode usar.'**
  String get onboardingBalanceText;

  /// No description provided for @onboardingStatementTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ache qualquer transação'**
  String get onboardingStatementTitle;

  /// No description provided for @onboardingStatementText.
  ///
  /// In pt, this message translates to:
  /// **'Busque pelo nome, filtre com um toque e veja para onde foi cada real. Sem internet, o extrato continua aqui.'**
  String get onboardingStatementText;

  /// No description provided for @onboardingCryptoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cripto fica à parte'**
  String get onboardingCryptoTitle;

  /// No description provided for @onboardingCryptoText.
  ///
  /// In pt, this message translates to:
  /// **'A carteira acompanha o mercado e nunca se mistura com o saldo da sua conta.'**
  String get onboardingCryptoText;

  /// No description provided for @onboardingPrivacyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como você prefere começar?'**
  String get onboardingPrivacyTitle;

  /// No description provided for @onboardingPrivacyText.
  ///
  /// In pt, this message translates to:
  /// **'Dá para mudar quando quiser, no ícone de olho.'**
  String get onboardingPrivacyText;

  /// No description provided for @showMyValues.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar meus valores'**
  String get showMyValues;

  /// No description provided for @startHidden.
  ///
  /// In pt, this message translates to:
  /// **'Começar com valores ocultos'**
  String get startHidden;

  /// No description provided for @next.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get next;

  /// No description provided for @previousStep.
  ///
  /// In pt, this message translates to:
  /// **'Passo anterior'**
  String get previousStep;

  /// No description provided for @stepOf.
  ///
  /// In pt, this message translates to:
  /// **'Passo {step} de {total}'**
  String stepOf(int step, int total);

  /// No description provided for @skip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get skip;

  /// No description provided for @artAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get artAccount;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'pt':
      return L10nPt();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
