import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/state/load_state.dart';
import 'movie_details.dart';
import 'movies_repository.dart';

/// State of one detail screen; created when the screen opens and disposed
/// when it closes.
class MovieDetailNotifier extends ChangeNotifier {
  MovieDetailNotifier(this._repository, this.movieId);

  final MoviesRepository _repository;
  final String movieId;

  LoadState<MovieDetails> _state = const Loading();
  bool _disposed = false;

  LoadState<MovieDetails> get state => _state;

  Future<void> load() async {
    _state = const Loading();
    _notify();
    try {
      _state = Loaded(await _repository.getById(movieId));
    } on ApiException catch (e) {
      _state = Failed(e);
    }
    _notify();
  }

  /// Popping the screen during a load leaves the console clean (R12):
  /// the answer still arrives, but nobody is notified.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
