import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_theme.dart';
import '../core/widgets/state_views.dart';
import '../features/preferences/domain/preferences.dart';
import '../features/preferences/presentation/preferences_cubit.dart';
import '../features/transactions/presentation/sync/sync_cubit.dart';
import 'router.dart';

const _localizations = <LocalizationsDelegate<Object>>[
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];
const _locale = Locale('pt', 'BR');

class AdrianoBankApp extends StatefulWidget {
  const AdrianoBankApp({required this.dependencies, super.key});

  final GetIt dependencies;

  @override
  State<AdrianoBankApp> createState() => _AdrianoBankAppState();
}

class _AdrianoBankAppState extends State<AdrianoBankApp> {
  late final GoRouter _router = buildRouter(widget.dependencies);
  late final SyncCubit _sync = widget.dependencies<SyncCubit>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    unawaited(_sync.start());
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_sync.refreshIfStale()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    unawaited(_sync.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _sync),
      BlocProvider(create: (_) => widget.dependencies<PreferencesCubit>()),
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
        localizationsDelegates: _localizations,
        routerConfig: _router,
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
            icon: Icons.settings_suggest_outlined,
            title: 'Não foi possível iniciar o app',
            message: message,
          ),
        ),
      ),
    ),
  );
}
