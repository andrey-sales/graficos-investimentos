import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:graficos_investimentos/data/quote_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/fixtures.dart';

void main() {
  YahooQuoteRepository repositoryWith(MockClientHandler handler) =>
      YahooQuoteRepository(
        client: MockClient(handler),
        baseUrl: 'https://example.test',
        timeout: const Duration(milliseconds: 50),
      );

  Matcher failsWith(String text) => throwsA(
    isA<QuoteException>().having((e) => e.message, 'message', contains(text)),
  );

  test('consulta o ativo com intervalo diário', () async {
    late Uri requested;
    await repositoryWith((request) async {
      requested = request.url;
      return http.Response(
        yahooBody(timestamps: [1798030800, 1798117200], opens: [10, 11]),
        200,
      );
    }).fetchHistory('PETR4.SA');

    expect(requested.path, '/v8/finance/chart/PETR4.SA');
    expect(requested.queryParameters, {'range': '3mo', 'interval': '1d'});
  });

  test('ignora aberturas nulas sem desalinhar as datas', () async {
    final history = await repositoryWith(
      (_) async => http.Response(
        yahooBody(
          timestamps: [1797858000, 1797944400, 1798030800],
          opens: [10, null, 12],
        ),
        200,
      ),
    ).fetchHistory('PETR4.SA');

    expect(history.currency, 'BRL');
    expect(history.sessions.map((s) => s.open), [10, 12]);
    expect(history.sessions.last.date, DateTime.utc(2026, 12, 23, 10));
    expect(history.totalChange, closeTo(20, 0.01));
  });

  test('informa o código de erro do servidor', () {
    final repository = repositoryWith((_) async => http.Response('', 429));

    expect(repository.fetchHistory('AAPL'), failsWith('429'));
  });

  test('rejeita respostas inválidas', () async {
    for (final body in ['<html>', '{}', '{"chart":{"result":[]}}']) {
      final repository = repositoryWith((_) async => http.Response(body, 200));
      await expectLater(repository.fetchHistory('AAPL'), failsWith('inválida'));
    }
  });

  test('rejeita histórico com menos de dois pregões', () {
    final repository = repositoryWith(
      (_) async =>
          http.Response(yahooBody(timestamps: [1798030800], opens: [10]), 200),
    );

    expect(repository.fetchHistory('AAPL'), failsWith('suficientes'));
  });

  test('converte falha de rede e tempo esgotado', () async {
    await expectLater(
      repositoryWith((_) async => throw http.ClientException('offline'))
          .fetchHistory('AAPL'),
      failsWith('conectar'),
    );
    await expectLater(
      repositoryWith((_) => Completer<http.Response>().future)
          .fetchHistory('AAPL'),
      failsWith('demorou'),
    );
  });
}
