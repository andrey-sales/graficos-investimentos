import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'data/quote_repository.dart';

void main() {
  runApp(App(repository: YahooQuoteRepository(client: http.Client())));
}
