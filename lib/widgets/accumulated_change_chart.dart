import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/axis_scale.dart';
import '../models/quote_history.dart';
import 'chart_axes.dart';

class AccumulatedChangeChart extends StatelessWidget {
  const AccumulatedChangeChart({super.key, required this.sessions});

  final List<TradingSession> sessions;

  @override
  Widget build(BuildContext context) {
    final color = ChartColors.of(context).positive;
    final surface = Theme.of(context).cardTheme.color!;
    final scale = AxisScale.including(
      sessions.map((session) => session.accumulatedChange),
    );

    FlDotPainter dot() => FlDotCirclePainter(
      radius: 4,
      color: color,
      strokeWidth: 2,
      strokeColor: surface,
    );

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: sessions.length - 1,
        minY: scale.min,
        maxY: scale.max,
        gridData: ChartAxes.grid(context, scale),
        titlesData: ChartAxes.titles(context, scale, sessions),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchSpotThreshold: double.infinity,
          getTouchedSpotIndicator: (bar, indexes) => [
            for (final _ in indexes)
              TouchedSpotIndicatorData(
                FlLine(color: ChartColors.of(context).baseline, strokeWidth: 1),
                FlDotData(getDotPainter: (_, _, _, _) => dot()),
              ),
          ],
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipColor: (_) => ChartAxes.tooltipColor(context),
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  ChartAxes.tooltipText(sessions[spot.spotIndex], spot.y),
                  ChartAxes.tooltipStyle(context),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final (index, session) in sessions.indexed)
                FlSpot(index.toDouble(), session.accumulatedChange),
            ],
            color: color,
            barWidth: 2,
            isStrokeCapRound: true,
            isStrokeJoinRound: true,
            dotData: FlDotData(
              checkToShowDot: (spot, _) => spot.x == sessions.length - 1,
              getDotPainter: (_, _, _, _) => dot(),
            ),
          ),
        ],
      ),
    );
  }
}
