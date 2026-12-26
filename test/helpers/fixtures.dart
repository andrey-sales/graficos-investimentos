import 'dart:convert';

import 'package:graficos_investimentos/data/quote_repository.dart';
import 'package:graficos_investimentos/models/quote_history.dart';

QuoteHistory historyOf(List<double> opens, {String currency = 'BRL'}) {
  return QuoteHistory.fromQuotes(
    currency: currency,
    quotes: [
      for (final (index, open) in opens.indexed)
        OpeningQuote(date: DateTime.utc(2026, 11, 1 + index), open: open),
    ],
  );
}

String yahooBody({
  required List<int> timestamps,
  required List<double?> opens,
  int offset = -10800,
}) {
  return jsonEncode({
    'chart': {
      'result': [
        {
          'meta': {'currency': 'BRL', 'gmtoffset': offset},
          'timestamp': timestamps,
          'indicators': {
            'quote': [
              {'open': opens},
            ],
          },
        },
      ],
      'error': null,
    },
  });
}

class FakeRepository implements QuoteRepository {
  FakeRepository(this.onFetch);

  Future<QuoteHistory> Function(String symbol) onFetch;

  @override
  Future<QuoteHistory> fetchHistory(String symbol) => onFetch(symbol);
}
