// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AdrianoBank';

  @override
  String get failureNetwork => 'No internet connection.';

  @override
  String get failureTimeout => 'The response took too long.';

  @override
  String failureRateLimitWait(int seconds) {
    return 'Too many requests in a short time. Try again in $seconds s.';
  }

  @override
  String get failureRateLimit =>
      'Too many requests in a short time. Please wait a moment.';

  @override
  String get failureUnauthorized => 'Access to the service was not authorized.';

  @override
  String get failureInsecure =>
      'Untrusted connection. Try another network, preferably not public Wi-Fi.';

  @override
  String get failureServer => 'The service is unavailable right now.';

  @override
  String get failureInvalidData => 'We received an unexpected response.';

  @override
  String get failureCache => 'Could not read the data stored on this device.';

  @override
  String get failureCancelled => 'Request cancelled.';

  @override
  String get failureUnexpected => 'Something went wrong.';

  @override
  String get offlineTitle => 'You are offline';

  @override
  String get loadFailedTitle => 'Could not load';

  @override
  String get retry => 'Try again';

  @override
  String get loading => 'Loading';

  @override
  String get hiddenValue => 'Hidden value';

  @override
  String get back => 'Back';

  @override
  String get tabHome => 'Home';

  @override
  String get tabStatement => 'Statement';

  @override
  String get tabCrypto => 'Crypto';

  @override
  String get authDenied => 'We could not confirm it is you';

  @override
  String get authUnavailable =>
      'Set up biometrics or a screen lock on this device';

  @override
  String get authLockedOut => 'Too many attempts. Try again later';

  @override
  String get authFailed => 'Verification did not open. Try again';

  @override
  String get showValues => 'Show values';

  @override
  String get hideValues => 'Hide values';

  @override
  String get authReasonShow => 'Confirm to show your values';

  @override
  String get authReasonLockOn => 'Confirm to turn on the lock';

  @override
  String get authReasonLockOff => 'Confirm to turn off the lock';

  @override
  String get startupFailedTitle => 'The app could not start';

  @override
  String get startupRestart => 'Close the app and open it again.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get goHome => 'Go to home';

  @override
  String get period7Days => '7 days';

  @override
  String get period30Days => '30 days';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get period90Days => '90 days';

  @override
  String get periodAll => 'All';

  @override
  String dateRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get pickDates => 'Pick dates';

  @override
  String get typeCredit => 'Income';

  @override
  String get typeDebit => 'Expense';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusRefunded => 'Refunded';

  @override
  String get statusUnknown => 'Under review';

  @override
  String get categorySalary => 'Salary';

  @override
  String get categoryTransfer => 'Transfer';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryHome => 'Housing';

  @override
  String get categoryLeisure => 'Leisure';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryCrypto => 'Crypto';

  @override
  String get categoryOther => 'Other';

  @override
  String get explainCreditCompleted => 'The amount was added to your balance.';

  @override
  String get explainDebitCompleted => 'The amount was taken from your balance.';

  @override
  String get explainCreditPending =>
      'The amount has not reached your balance yet.';

  @override
  String get explainDebitPending =>
      'The amount is already reserved from your balance.';

  @override
  String get explainFailed =>
      'The transaction was not completed. Your balance did not change.';

  @override
  String get explainRefunded =>
      'The amount was refunded. Your balance did not change.';

  @override
  String get explainUnknown =>
      'We do not know the outcome yet. Your balance did not change.';

  @override
  String get methodPix => 'Pix';

  @override
  String get methodTed => 'Wire transfer (TED)';

  @override
  String get methodBoleto => 'Boleto (bank slip)';

  @override
  String get methodDebit => 'Debit card';

  @override
  String get methodCredit => 'Credit card';

  @override
  String get methodBalance => 'Account balance';

  @override
  String get methodOther => 'Other';

  @override
  String syncOffline(String when) {
    return 'No connection. The data is from $when and may be outdated.';
  }

  @override
  String syncFailed(String reason, String when) {
    return '$reason The data is from $when and may be outdated.';
  }

  @override
  String syncIncomplete(int count) {
    return 'Some transactions could not be read ($count). Balance and totals may be incomplete.';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String rangeFrom(String start) {
    return 'From $start: tap the last day';
  }

  @override
  String get usePeriod => 'Use this period';

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsMessage => 'No transaction matches the filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noTransactionsTitle => 'No transactions yet';

  @override
  String get noTransactionsMessage => 'Your transactions will show up here.';

  @override
  String get searchHint => 'Search by description';

  @override
  String get filtersActive => 'Filters (active)';

  @override
  String get filters => 'Filters';

  @override
  String quoted(String text) {
    return '\"$text\"';
  }

  @override
  String get chipAll => 'All';

  @override
  String get chipReceived => 'Received';

  @override
  String get chipSent => 'Sent';

  @override
  String get chipPending => 'Pending';

  @override
  String get clear => 'Clear';

  @override
  String get loadMoreFailed => 'Could not load more. Try again';

  @override
  String get loadingMore => 'Loading more…';

  @override
  String get listEnd => 'You reached the beginning';

  @override
  String get filterTitle => 'Filter statement';

  @override
  String get reset => 'Reset';

  @override
  String get filterPeriod => 'Period';

  @override
  String get filterType => 'Type';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterCategory => 'Category';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get txNotFoundTitle => 'Transaction not found';

  @override
  String get txNotFoundMessage =>
      'It may have been removed in the last update.';

  @override
  String receiptFile(String id) {
    return 'receipt-$id.png';
  }

  @override
  String get shareFailed => 'Could not share';

  @override
  String get fieldType => 'Type';

  @override
  String get fieldDateTime => 'Date and time';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldMethod => 'Method';

  @override
  String get fieldCounterparty => 'From/to';

  @override
  String get fieldQuantity => 'Quantity';

  @override
  String get fieldUnitPrice => 'Unit price';

  @override
  String get fieldId => 'Identifier';

  @override
  String get shareReceipt => 'Share receipt';

  @override
  String get copyId => 'Copy identifier';

  @override
  String get idCopied => 'Identifier copied';

  @override
  String get similarTransactions => 'See similar transactions';

  @override
  String get profileAndSettings => 'Profile and settings';

  @override
  String get availableBalance => 'Available balance';

  @override
  String get balanceUnavailable => 'Balance not available yet';

  @override
  String get pendingOutflows => 'There are pending expenses';

  @override
  String reservedAmount(String amount) {
    return '$amount already reserved';
  }

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get seeAll => 'See all';

  @override
  String get myCrypto => 'My crypto';

  @override
  String get income => 'Income';

  @override
  String get expenses => 'Expenses';

  @override
  String get chartHint => 'Tap a bar to see the values';

  @override
  String chartBucketHidden(String dates) {
    return '$dates · values hidden';
  }

  @override
  String chartBucket(String dates, String income, String expense) {
    return '$dates · income $income · expenses $expense';
  }

  @override
  String get chartSemanticsHidden => 'Evolution chart, values hidden';

  @override
  String chartSemantics(String income, String expense) {
    return 'Evolution chart. Income $income, expenses $expense';
  }

  @override
  String compareDays(int days) {
    return 'in the previous $days days';
  }

  @override
  String get compareMonth => 'in the same period last month';

  @override
  String get comparePrevious => 'in the previous period';

  @override
  String get over999 => 'over 999';

  @override
  String spentSame(String base) {
    return 'You spent the same as $base';
  }

  @override
  String spentMore(String size, String base) {
    return 'You spent $size% more than $base';
  }

  @override
  String spentLess(String size, String base) {
    return 'You spent $size% less than $base';
  }

  @override
  String get whereMoneyWent => 'Where your money went';

  @override
  String historyStale(String when) {
    return 'History from $when; it may be outdated.';
  }

  @override
  String priceAt(String when) {
    return 'Price on $when';
  }

  @override
  String priceSemantics(String low, String high) {
    return 'Price over the last 30 days. Low $low, high $high';
  }

  @override
  String priceRange(String low, String high) {
    return 'Low $low · high $high in 30 days';
  }

  @override
  String get coinGeckoAttribution => 'Data provided by CoinGecko';

  @override
  String get yourPosition => 'Your position';

  @override
  String get averagePrice => 'Average price';

  @override
  String get totalInvested => 'Total invested';

  @override
  String get worthToday => 'Worth today';

  @override
  String get result => 'Result';

  @override
  String get positionUnexplained =>
      'The recorded purchases do not explain the full quantity, so we did not calculate the average price.';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get noCryptoTitle => 'You do not have crypto yet';

  @override
  String get noCryptoMessage => 'Your positions will show up here.';

  @override
  String quotesStale(String when) {
    return 'Could not update. Quotes from $when.';
  }

  @override
  String get yourAssets => 'Your assets';

  @override
  String get seeMyPurchases => 'See my purchases';

  @override
  String get estimatedValue => 'Estimated value';

  @override
  String get calculating => 'Calculating…';

  @override
  String get notInBalance => 'Not part of the available balance.';

  @override
  String updatedAt(String when) {
    return 'Updated on $when.';
  }

  @override
  String get quoteUnavailable => 'Quote unavailable';

  @override
  String change24h(String change) {
    return '$change in 24 h';
  }

  @override
  String get budgetExceededHidden => 'Over the limit';

  @override
  String budgetExceeded(String amount) {
    return '$amount over the limit';
  }

  @override
  String get budgetReached => 'Limit reached';

  @override
  String budgetUsedHidden(int percent) {
    return '$percent% used';
  }

  @override
  String budgetUsed(int percent, String amount) {
    return '$percent% used, $amount left';
  }

  @override
  String get createBudgets => 'Create spending limits';

  @override
  String get monthBudgets => 'Monthly limits';

  @override
  String get chooseBudgets => 'Choose how much to spend in each category';

  @override
  String get budgetsOnTrack => 'Everything on track';

  @override
  String spentOfLimit(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String get limitRemoved => 'Limit removed';

  @override
  String get limitSaved => 'Limit saved';

  @override
  String budgetsHelp(int percent) {
    return 'They run from the 1st to the end of the month and include pending expenses. The warning shows up from $percent%.';
  }

  @override
  String get createLimit => 'Create limit';

  @override
  String get seeSpending => 'See spending';

  @override
  String get change => 'Change';

  @override
  String get limitTooLow => 'Enter an amount greater than zero';

  @override
  String limitTooHigh(String amount) {
    return 'The maximum is $amount';
  }

  @override
  String limitFor(String category) {
    return '$category limit';
  }

  @override
  String get perMonth => 'Amount per month';

  @override
  String get saveLimit => 'Save limit';

  @override
  String get removeLimit => 'Remove limit';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get scenarioNormal => 'Normal';

  @override
  String get scenarioSlow => 'Slow network';

  @override
  String get scenarioRateLimited => 'Rate limit (429)';

  @override
  String get scenarioServerError => 'Error 500';

  @override
  String get scenarioMalformed => 'Invalid response';

  @override
  String get scenarioOffline => 'Offline';

  @override
  String get sectionPrivacy => 'Privacy';

  @override
  String get hideValuesEverywhere => 'On every screen of the app';

  @override
  String get biometricLock => 'Require biometrics to show';

  @override
  String get biometricLockHint => 'Or the device screen lock';

  @override
  String get sectionPlanning => 'Planning';

  @override
  String get budgetsHint => 'How much to spend in each category';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionData => 'Data and help';

  @override
  String get syncing => 'Updating…';

  @override
  String get syncNow => 'Update now';

  @override
  String get neverSynced => 'Not synced yet';

  @override
  String lastSynced(String when) {
    return 'Last time on $when';
  }

  @override
  String get reviewTutorial => 'Review the tutorial';

  @override
  String get tutorialHint => 'Learn the main features';

  @override
  String get sectionScenario => 'Simulated scenario (dev)';

  @override
  String get onboardingBalanceTitle => 'Your money, no mental math';

  @override
  String get onboardingBalanceText =>
      'The balance already subtracts what is pending. What you see is what you can use.';

  @override
  String get onboardingStatementTitle => 'Find any transaction';

  @override
  String get onboardingStatementText =>
      'Search by name, filter with a tap and see where every real went. Offline, the statement is still here.';

  @override
  String get onboardingCryptoTitle => 'Crypto stays separate';

  @override
  String get onboardingCryptoText =>
      'The wallet follows the market and never mixes with your account balance.';

  @override
  String get onboardingPrivacyTitle => 'How would you like to start?';

  @override
  String get onboardingPrivacyText =>
      'You can change it anytime with the eye icon.';

  @override
  String get showMyValues => 'Show my values';

  @override
  String get startHidden => 'Start with values hidden';

  @override
  String get next => 'Continue';

  @override
  String get previousStep => 'Previous step';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get skip => 'Skip';

  @override
  String get artAccount => 'Account';
}
