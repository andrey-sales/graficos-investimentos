import 'package:material_ui/material_ui.dart';

import '../state/quotes_controller.dart';
import '../widgets/accumulated_change_chart.dart';
import '../widgets/chart_card.dart';
import '../widgets/daily_change_chart.dart';
import '../widgets/quotes_scaffold.dart';

class ChartsPage extends StatelessWidget {
  const ChartsPage({super.key, required this.controller});

  final QuotesController controller;

  @override
  Widget build(BuildContext context) {
    return QuotesScaffold(
      title: 'Gráficos',
      controller: controller,
      builder: (context, history) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChartCard(
            title: 'Variação desde o primeiro pregão',
            child: AccumulatedChangeChart(sessions: history.sessions),
          ),
          const SizedBox(height: 16),
          ChartCard(
            title: 'Variação em relação a D-1',
            child: DailyChangeChart(sessions: history.sessions),
          ),
        ],
      ),
    );
  }
}
