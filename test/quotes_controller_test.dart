import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:graficos_investimentos/data/quote_repository.dart';
import 'package:graficos_investimentos/models/asset.dart';
import 'package:graficos_investimentos/models/quote_history.dart';
import 'package:graficos_investimentos/state/quotes_controller.dart';

import 'helpers/fixtures.dart';

void main() {
  test(
    'descarta a resposta de um ativo que não está mais selecionado',
    () async {
      final pending = {
        for (final asset in Asset.values)
          asset.symbol: Completer<QuoteHistory>(),
      };
      final controller = QuotesController(
        repository: FakeRepository((symbol) => pending[symbol]!.future),
      );
      addTearDown(controller.dispose);

      final first = controller.load();
      final second = controller.select(Asset.petrobras);
      pending['PETR4.SA']!.complete(historyOf([10, 11]));
      await second;
      pending['AAPL']!.complete(historyOf([10, 20], currency: 'USD'));
      await first;

      expect(controller.asset, Asset.petrobras);
      expect((controller.state as QuotesLoaded).history.currency, 'BRL');
    },
  );

  test('expõe a falha e se recupera ao tentar novamente', () async {
    final repository = FakeRepository(
      (_) async => throw const QuoteException('indisponível'),
    );
    final controller = QuotesController(repository: repository);
    addTearDown(controller.dispose);

    await controller.load();
    expect((controller.state as QuotesFailure).message, 'indisponível');

    repository.onFetch = (_) async => historyOf([10, 11]);
    await controller.load();
    expect(controller.state, isA<QuotesLoaded>());
  });
}
