import 'package:flutter_test/flutter_test.dart';

import 'helpers/fixtures.dart';

void main() {
  test('calcula a variação em relação ao pregão anterior', () {
    final sessions = historyOf([1, 1.1, 1.05, 1.9]).sessions;

    expect(sessions.first.dailyChange, isNull);
    expect(sessions[1].dailyChange, closeTo(10, 0.01));
    expect(sessions[2].dailyChange, closeTo(-4.55, 0.01));
    expect(sessions[3].dailyChange, closeTo(80.95, 0.01));
  });

  test('calcula a variação desde o primeiro pregão', () {
    final history = historyOf([1, 1.1, 1.05, 1.9]);

    expect(history.sessions.first.accumulatedChange, 0);
    expect(history.sessions[1].accumulatedChange, closeTo(10, 0.01));
    expect(history.sessions[2].accumulatedChange, closeTo(5, 0.01));
    expect(history.totalChange, closeTo(90, 0.01));
  });

  test('mantém os 30 pregões mais recentes mesmo com dias repetidos', () {
    final history = historyOf([for (var i = 1; i <= 45; i++) i.toDouble()]);

    expect(history.sessions, hasLength(30));
    expect(history.sessions.first.open, 16);
    expect(history.sessions.last.open, 45);
    expect(history.totalChange, closeTo(181.25, 0.01));
  });
}
