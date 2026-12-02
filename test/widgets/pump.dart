import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/format/formatters.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/core/widgets/app_theme.dart';
import 'package:adrianobank/features/preferences/domain/preferences.dart';
import 'package:adrianobank/features/preferences/presentation/preferences_cubit.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/presentation/sync/sync_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fakes.dart';
import '../helpers/mocks.dart';

import 'package:adrianobank/l10n/l10n.dart';

class MockSync extends MockCubit<SyncState> implements SyncCubit {}

const zone = FakeZone();

/// Textos em português, para conferir mensagens fora de uma tela.
final pt = lookupL10n(defaultLocale);
const formatters = Formatters(zone);
final periods = PeriodResolver(FakeClock(), zone);

MockSync syncWith(SyncState state) {
  final sync = MockSync();
  when(() => sync.state).thenReturn(state);
  when(sync.refresh).thenAnswer((_) async {});
  return sync;
}

Future<void> pumpPage(
  WidgetTester tester,
  Widget page, {
  SyncCubit? sync,
  List<BlocProvider<dynamic>> blocs = const [],
  Preferences preferences = const Preferences(),
  FakeAuthenticator? authenticator,
  bool dark = false,
  double textScale = 1,
  Locale locale = defaultLocale,
}) async {
  await initializeDateFormatting();
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<SyncCubit>.value(
          value: sync ?? syncWith(SyncState(meta: testMeta)),
        ),
        BlocProvider(
          create: (_) => PreferencesCubit(
            MemoryPreferences(preferences),
            authenticator ?? FakeAuthenticator(),
          ),
        ),
        ...blocs,
      ],
      child: MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: locale,
        supportedLocales: L10n.supportedLocales,
        localizationsDelegates: appLocalizations,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: page,
      ),
    ),
  );
  await tester.pump();
}

/// Tela de celular comum, para detectar estouro de layout.
void usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 740)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const Result<LedgerMeta?> cacheError = Err(CacheFailure());
