import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graficos_investimentos/app.dart';
import 'package:graficos_investimentos/data/quote_repository.dart';

import 'helpers/fixtures.dart';

void main() {
  final opens = [for (var i = 0; i < 40; i++) 100.0 + (i % 7) * 3];

  void useSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('navega por gráficos e tabela em ${size.width}', (
      tester,
    ) async {
      useSize(tester, size);
      await tester.pumpWidget(
        App(repository: FakeRepository((_) async => historyOf(opens))),
      );

      await tester.tap(find.text('Gráficos'));
      await tester.pumpAndSettle();
      expect(find.byType(LineChart), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tabela'));
      await tester.pumpAndSettle();
      final table = tester.widget<Table>(find.byType(Table));
      expect(table.children, hasLength(31));
    });
  }

  testWidgets('troca de ativo e mostra a moeda correta', (tester) async {
    await tester.pumpWidget(
      App(
        repository: FakeRepository(
          (symbol) async => symbol == 'PETR4.SA'
              ? historyOf([10, 11])
              : historyOf([200, 210], currency: 'USD'),
        ),
      ),
    );
    await tester.tap(find.text('Gráficos'));
    await tester.pumpAndSettle();
    expect(find.text(r'US$ 210,00'), findsOneWidget);

    await tester.tap(find.text('Petrobras'));
    await tester.pumpAndSettle();
    expect(find.text(r'R$ 11,00'), findsOneWidget);
    expect(find.text('+10,00%'), findsOneWidget);
  });

  testWidgets('mostra a falha e permite tentar novamente', (tester) async {
    final repository = FakeRepository(
      (_) async => throw const QuoteException('Sem conexão.'),
    );
    await tester.pumpWidget(App(repository: repository));
    await tester.tap(find.text('Tabela'));
    await tester.pumpAndSettle();
    expect(find.text('Sem conexão.'), findsOneWidget);

    repository.onFetch = (_) async => historyOf([10, 11]);
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.byType(Table), findsOneWidget);
  });
}
