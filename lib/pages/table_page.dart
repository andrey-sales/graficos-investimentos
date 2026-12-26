import 'package:material_ui/material_ui.dart';

import '../state/quotes_controller.dart';
import '../widgets/quotes_scaffold.dart';
import '../widgets/sessions_table.dart';

class TablePage extends StatelessWidget {
  const TablePage({super.key, required this.controller});

  final QuotesController controller;

  @override
  Widget build(BuildContext context) {
    return QuotesScaffold(
      title: 'Tabela',
      controller: controller,
      builder: (context, history) => SessionsTable(history: history),
    );
  }
}
