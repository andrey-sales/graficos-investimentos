import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/quote_history.dart';

abstract interface class QuoteRepository {
  Future<QuoteHistory> fetchHistory(String symbol);
}

class QuoteException implements Exception {
  const QuoteException(this.message);

  final String message;

  @override
  String toString() => message;
}

class YahooQuoteRepository implements QuoteRepository {
  YahooQuoteRepository({
    required this._client,
    this._baseUrl = _defaultBaseUrl,
    this._timeout = const Duration(seconds: 15),
  });

  static const _defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://query2.finance.yahoo.com',
  );

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  @override
  Future<QuoteHistory> fetchHistory(String symbol) async {
    final url = Uri.parse(
      '$_baseUrl/v8/finance/chart/${Uri.encodeComponent(symbol)}',
    ).replace(queryParameters: {'range': '3mo', 'interval': '1d'});

    final http.Response response;
    try {
      response = await _client.get(url).timeout(_timeout);
    } on TimeoutException {
      throw const QuoteException('A consulta demorou demais para responder.');
    } on Exception {
      throw const QuoteException('Não foi possível conectar ao servidor.');
    }

    if (response.statusCode != 200) {
      throw QuoteException(
        'O servidor respondeu com o erro ${response.statusCode}.',
      );
    }

    final QuoteHistory history;
    try {
      history = _parse(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const QuoteException('O servidor enviou uma resposta inválida.');
    } on TypeError {
      throw const QuoteException('O servidor enviou uma resposta inválida.');
    }

    if (history.sessions.length < 2) {
      throw const QuoteException('Não há pregões suficientes para este ativo.');
    }
    return history;
  }

  QuoteHistory _parse(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final chart = json['chart'] as Map<String, dynamic>;
    final results = chart['result'] as List<dynamic>;
    if (results.isEmpty) throw const FormatException();

    final result = results.first as Map<String, dynamic>;
    final meta = result['meta'] as Map<String, dynamic>;
    final offset = meta['gmtoffset'] as int? ?? 0;
    final timestamps = result['timestamp'] as List<dynamic>? ?? const [];
    final indicators = result['indicators'] as Map<String, dynamic>;
    final quotes = indicators['quote'] as List<dynamic>;
    if (quotes.isEmpty) throw const FormatException();
    final opens =
        (quotes.first as Map<String, dynamic>)['open'] as List<dynamic>? ??
        const [];

    return QuoteHistory.fromQuotes(
      currency: meta['currency'] as String? ?? '',
      quotes: [
        for (final (index, timestamp) in timestamps.indexed)
          if (index < opens.length)
            if (opens[index] case final num open when open > 0)
              OpeningQuote(
                date: DateTime.fromMillisecondsSinceEpoch(
                  ((timestamp as int) + offset) * 1000,
                  isUtc: true,
                ),
                open: open.toDouble(),
              ),
      ],
    );
  }
}
