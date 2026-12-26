import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'data/quote_repository.dart';
import 'pages/home_page.dart';
import 'state/quotes_controller.dart';

class App extends StatefulWidget {
  const App({super.key, required this.repository});

  final QuoteRepository repository;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final _controller = QuotesController(repository: widget.repository);

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gráficos de Investimentos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomePage(controller: _controller),
    );
  }
}
