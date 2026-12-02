import 'package:adrianobank/core/widgets/app_theme.dart';
import 'package:adrianobank/core/widgets/loading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:adrianobank/l10n/l10n.dart';

void main() {
  Widget host(Widget child, {Duration minimum = LoadingTimings.app}) =>
      MaterialApp(
        theme: AppTheme.light,
        locale: defaultLocale,
        supportedLocales: L10n.supportedLocales,
        localizationsDelegates: appLocalizations,
        home: LoadingTimings(
          minimum: minimum,
          child: Scaffold(body: child),
        ),
      );

  double opacityOf(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('conteúdo'),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('mostra o indicador pelo tempo mínimo mesmo sem carregar', (
    tester,
  ) async {
    await tester.pumpWidget(host(const LoadingGate(child: Text('conteúdo'))));
    expect(find.byType(AppSpinner), findsOneWidget);
    expect(opacityOf(tester), 0);

    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AppSpinner), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AppSpinner), findsNothing);
    expect(opacityOf(tester), 1);
  });

  testWidgets('continua carregando enquanto os dados não chegam', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const LoadingGate(loading: true, child: Text('conteúdo'))),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(AppSpinner), findsOneWidget);

    await tester.pumpWidget(host(const LoadingGate(child: Text('conteúdo'))));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AppSpinner), findsNothing);
    expect(opacityOf(tester), 1);
  });

  testWidgets('repete a entrada e preserva o estado do conteúdo', (
    tester,
  ) async {
    final key = GlobalKey<_CounterState>();
    Widget gate(int entry) => host(
      LoadingGate(
        entry: entry,
        child: _Counter(key: key),
      ),
    );

    await tester.pumpWidget(gate(0));
    await tester.pump(const Duration(seconds: 1));
    key.currentState!.count = 7;

    await tester.pumpWidget(gate(1));
    expect(find.byType(AppSpinner), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AppSpinner), findsNothing);
    expect(key.currentState!.count, 7);
  });

  testWidgets('sem tempo mínimo, mostra o conteúdo direto', (tester) async {
    await tester.pumpWidget(
      host(const LoadingGate(child: Text('conteúdo')), minimum: Duration.zero),
    );
    expect(find.byType(AppSpinner), findsNothing);
    expect(opacityOf(tester), 1);
  });
}

class _Counter extends StatefulWidget {
  const _Counter({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => Text('conteúdo $count');
}
