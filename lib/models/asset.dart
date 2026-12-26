enum Asset {
  apple('AAPL', 'Apple'),
  petrobras('PETR4.SA', 'Petrobras'),
  netflix('NFLX', 'Netflix'),
  google('GOOG', 'Google');

  const Asset(this.symbol, this.label);

  final String symbol;
  final String label;
}
