import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/asset.dart';
import '../models/quote_history.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.asset, required this.history});

  final Asset asset;
  final QuoteHistory history;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final first = history.sessions.first;
    final last = history.sessions.last;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${asset.label} · ${asset.symbol}', style: muted),
            const SizedBox(height: 8),
            Wrap(
              spacing: 32,
              runSpacing: 12,
              children: [
                _Figure(
                  label: 'Rentabilidade no período',
                  value: Formatters.percent(history.totalChange),
                ),
                _Figure(
                  label: 'Última abertura',
                  value: Formatters.price(last.open, history.currency),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${history.sessions.length} pregões, de '
              '${Formatters.date(first.date)} a ${Formatters.date(last.date)}',
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelLarge),
        Text(
          value,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
