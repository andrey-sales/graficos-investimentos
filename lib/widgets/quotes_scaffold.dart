import 'package:material_ui/material_ui.dart';

import '../models/asset.dart';
import '../models/quote_history.dart';
import '../state/quotes_controller.dart';
import 'summary_card.dart';

class QuotesScaffold extends StatelessWidget {
  const QuotesScaffold({
    super.key,
    required this.title,
    required this.controller,
    required this.builder,
  });

  final String title;
  final QuotesController controller;
  final Widget Function(BuildContext context, QuoteHistory history) builder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AssetSelector(controller: controller),
                    const SizedBox(height: 16),
                    switch (controller.state) {
                      QuotesLoading() => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 96),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      QuotesFailure(:final message) => _Failure(
                        message: message,
                        onRetry: controller.load,
                      ),
                      QuotesLoaded(:final history) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SummaryCard(
                            asset: controller.asset,
                            history: history,
                          ),
                          const SizedBox(height: 16),
                          builder(context, history),
                        ],
                      ),
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AssetSelector extends StatelessWidget {
  const _AssetSelector({required this.controller});

  final QuotesController controller;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final asset in Asset.values)
          ChoiceChip(
            label: Text(asset.label),
            tooltip: asset.symbol,
            selected: asset == controller.asset,
            onSelected: (_) => controller.select(asset),
          ),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 72),
      child: Column(
        children: [
          Icon(
            Icons.cloud_off,
            size: 40,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onRetry,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
