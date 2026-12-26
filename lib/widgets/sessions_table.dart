import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/quote_history.dart';

class SessionsTable extends StatelessWidget {
  const SessionsTable({super.key, required this.history});

  final QuoteHistory history;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = ChartColors.of(context);
    final header = textTheme.labelMedium?.copyWith(color: colors.label);
    final body = textTheme.bodySmall?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: const {
            0: FlexColumnWidth(1.2),
            1: FlexColumnWidth(1.3),
          },
          border: TableBorder(horizontalInside: BorderSide(color: colors.grid)),
          children: [
            _row(['Data', 'Abertura', 'D-1', 'Acumulado'], header),
            for (final session in history.sessions)
              _row([
                Formatters.date(session.date),
                Formatters.price(session.open, history.currency),
                switch (session.dailyChange) {
                  final change? => Formatters.percent(change),
                  null => '–',
                },
                Formatters.percent(session.accumulatedChange),
              ], body),
          ],
        ),
      ),
    );
  }

  TableRow _row(List<String> cells, TextStyle? style) {
    return TableRow(
      children: [
        for (final (index, cell) in cells.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            child: Text(
              cell,
              style: style,
              textAlign: index == 0 ? TextAlign.start : TextAlign.end,
            ),
          ),
      ],
    );
  }
}
