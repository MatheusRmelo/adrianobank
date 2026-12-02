import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_icons.dart';
import '../core/widgets/app_theme.dart';
import '../core/widgets/loading.dart';
import '../core/widgets/state_views.dart';
import '../features/budgets/presentation/budget_cubit.dart';
import '../features/preferences/domain/preferences.dart';
import '../features/preferences/presentation/preferences_cubit.dart';
import '../features/transactions/presentation/statement/statement_bloc.dart';
import '../features/transactions/presentation/sync/sync_cubit.dart';
import 'router.dart';

const _locale = Locale('pt', 'BR');

class AdrianoBankApp extends StatefulWidget {
  const AdrianoBankApp({required this.dependencies, super.key});

  final GetIt dependencies;

  @override
  State<AdrianoBankApp> createState() => _AdrianoBankAppState();
}

class _AdrianoBankAppState extends State<AdrianoBankApp> {
  late final PreferencesCubit _preferences = widget
      .dependencies<PreferencesCubit>();
  late final GoRouter _router = buildRouter(widget.dependencies, _preferences);
  late final SyncCubit _sync = widget.dependencies<SyncCubit>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    unawaited(_sync.start());
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_sync.refreshIfStale()),
      onHide: _preferences.onBackground,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    unawaited(_sync.close());
    unawaited(_preferences.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _sync),
      BlocProvider.value(value: _preferences),
      // Acima das abas: atalhos de outras telas filtram o mesmo extrato.
      BlocProvider(create: (_) => widget.dependencies<StatementBloc>()),
      BlocProvider(create: (_) => widget.dependencies<BudgetCubit>()),
    ],
    child: BlocSelector<PreferencesCubit, Preferences, AppThemeMode>(
      selector: (preferences) => preferences.theme,
      builder: (context, theme) => MaterialApp.router(
        title: 'AdrianoBank',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: switch (theme) {
          AppThemeMode.system => ThemeMode.system,
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
        },
        locale: _locale,
        supportedLocales: const [_locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: _router,
        builder: (context, child) =>
            LoadingTimings(minimum: LoadingTimings.app, child: child!),
      ),
    ),
  );
}

/// Exibida quando o app não pode iniciar (ex.: ambiente mal configurado).
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: MessageView(
            icon: AppIcons.warning,
            title: 'Não foi possível iniciar o app',
            message: message,
          ),
        ),
      ),
    ),
  );
}
