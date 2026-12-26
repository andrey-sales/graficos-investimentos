import 'package:flutter/foundation.dart';

import '../data/quote_repository.dart';
import '../models/asset.dart';
import '../models/quote_history.dart';

sealed class QuotesState {
  const QuotesState();
}

class QuotesLoading extends QuotesState {
  const QuotesLoading();
}

class QuotesLoaded extends QuotesState {
  const QuotesLoaded(this.history);

  final QuoteHistory history;
}

class QuotesFailure extends QuotesState {
  const QuotesFailure(this.message);

  final String message;
}

class QuotesController extends ChangeNotifier {
  QuotesController({required this._repository});

  final QuoteRepository _repository;

  Asset _asset = Asset.values.first;
  QuotesState _state = const QuotesLoading();
  int _requestId = 0;
  bool _disposed = false;

  Asset get asset => _asset;
  QuotesState get state => _state;

  Future<void> select(Asset asset) async {
    if (asset == _asset) return;
    _asset = asset;
    await load();
  }

  Future<void> load() async {
    final requestId = ++_requestId;
    _emit(const QuotesLoading());

    QuotesState next;
    try {
      next = QuotesLoaded(await _repository.fetchHistory(_asset.symbol));
    } on QuoteException catch (error) {
      next = QuotesFailure(error.message);
    }

    if (requestId == _requestId) _emit(next);
  }

  void _emit(QuotesState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
