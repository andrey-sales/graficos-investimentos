class OpeningQuote {
  const OpeningQuote({required this.date, required this.open});

  final DateTime date;
  final double open;
}

class TradingSession {
  const TradingSession({
    required this.date,
    required this.open,
    required this.dailyChange,
    required this.accumulatedChange,
  });

  final DateTime date;
  final double open;
  final double? dailyChange;
  final double accumulatedChange;
}

class QuoteHistory {
  const QuoteHistory._({required this.currency, required this.sessions});

  factory QuoteHistory.fromQuotes({
    required String currency,
    required List<OpeningQuote> quotes,
    int limit = 30,
  }) {
    final recent = quotes.length > limit
        ? quotes.sublist(quotes.length - limit)
        : quotes;

    return QuoteHistory._(
      currency: currency,
      sessions: List.unmodifiable([
        for (final (index, quote) in recent.indexed)
          TradingSession(
            date: quote.date,
            open: quote.open,
            dailyChange: index == 0
                ? null
                : percentChange(recent[index - 1].open, quote.open),
            accumulatedChange: percentChange(recent.first.open, quote.open),
          ),
      ]),
    );
  }

  final String currency;
  final List<TradingSession> sessions;

  double get totalChange => sessions.last.accumulatedChange;

  static double percentChange(double from, double to) =>
      (to - from) / from * 100;
}
