import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/axis_scale.dart';
import '../core/formatters.dart';
import '../models/quote_history.dart';

abstract final class ChartAxes {
  static const _labelEvery = 7;

  static TextStyle tooltipStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!
          .copyWith(color: _tooltipInk(context));

  static Color tooltipColor(BuildContext context) =>
      Theme.of(context).colorScheme.inverseSurface;

  static Color _tooltipInk(BuildContext context) =>
      Theme.of(context).colorScheme.onInverseSurface;

  static String tooltipText(TradingSession session, double change) =>
      '${Formatters.date(session.date)}\n${Formatters.percent(change)}';

  static FlGridData grid(BuildContext context, AxisScale scale) {
    final colors = ChartColors.of(context);
    return FlGridData(
      drawVerticalLine: false,
      horizontalInterval: scale.interval,
      getDrawingHorizontalLine: (value) => FlLine(
        color: value.abs() < scale.interval / 2 ? colors.baseline : colors.grid,
        strokeWidth: 1,
      ),
    );
  }

  static FlTitlesData titles(
    BuildContext context,
    AxisScale scale,
    List<TradingSession> sessions,
  ) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: ChartColors.of(context).label,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return FlTitlesData(
      topTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 48,
          interval: scale.interval,
          getTitlesWidget: (value, meta) => SideTitleWidget(
            meta: meta,
            child: Text(Formatters.axisPercent(value), style: style),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 28,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final index = value.round();
            if (index < 0 ||
                index >= sessions.length ||
                index % _labelEvery != 0) {
              return const SizedBox.shrink();
            }
            return SideTitleWidget(
              meta: meta,
              child: Text(
                Formatters.shortDate(sessions[index].date),
                style: style,
              ),
            );
          },
        ),
      ),
    );
  }
}
