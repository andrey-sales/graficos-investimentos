import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/axis_scale.dart';
import '../models/quote_history.dart';
import 'chart_axes.dart';

class DailyChangeChart extends StatelessWidget {
  const DailyChangeChart({super.key, required this.sessions});

  final List<TradingSession> sessions;

  @override
  Widget build(BuildContext context) {
    final colors = ChartColors.of(context);
    final scale = AxisScale.including(
      sessions.map((session) => session.dailyChange ?? 0),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final slot = (constraints.maxWidth - 48) / sessions.length;
        final width = (slot - 2).clamp(2.0, 24.0);

        return BarChart(
          BarChartData(
            minY: scale.min,
            maxY: scale.max,
            alignment: BarChartAlignment.spaceAround,
            gridData: ChartAxes.grid(context, scale),
            titlesData: ChartAxes.titles(context, scale, sessions),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipColor: (_) => ChartAxes.tooltipColor(context),
                getTooltipItem: (group, _, rod, _) {
                  final session = sessions[group.x];
                  final change = session.dailyChange;
                  if (change == null) return null;
                  return BarTooltipItem(
                    ChartAxes.tooltipText(session, change),
                    ChartAxes.tooltipStyle(context),
                  );
                },
              ),
            ),
            barGroups: [
              for (final (index, session) in sessions.indexed)
                _group(index, session.dailyChange ?? 0, width, colors),
            ],
          ),
        );
      },
    );
  }

  BarChartGroupData _group(
    int index,
    double change,
    double width,
    ChartColors colors,
  ) {
    const radius = Radius.circular(4);
    final rising = change >= 0;

    return BarChartGroupData(
      x: index,
      barRods: [
        BarChartRodData(
          toY: change,
          width: width,
          color: rising ? colors.positive : colors.negative,
          borderRadius: rising
              ? const BorderRadius.vertical(top: radius)
              : const BorderRadius.vertical(bottom: radius),
        ),
      ],
    );
  }
}
