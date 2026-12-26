import 'package:material_ui/material_ui.dart';

import '../state/quotes_controller.dart';
import 'charts_page.dart';
import 'table_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final QuotesController controller;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Gráficos de Investimentos',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Acompanhe a variação de abertura dos últimos 30 pregões.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _Destination(
                    icon: Icons.show_chart,
                    title: 'Gráficos',
                    subtitle: 'Variação diária e acumulada',
                    onTap: () =>
                        _open(context, ChartsPage(controller: controller)),
                  ),
                  const SizedBox(height: 12),
                  _Destination(
                    icon: Icons.table_rows_outlined,
                    title: 'Tabela',
                    subtitle: 'Preço e variação de cada pregão',
                    onTap: () =>
                        _open(context, TablePage(controller: controller)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
