import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/state/load_state.dart';
import 'movie_page.dart';
import 'movies_repository.dart';

/// State of the catalogue list (R17).
///
/// Knows nothing about Flutter widgets: no BuildContext, no SnackBar,
/// no Navigator. The repository comes through the constructor, so tests
/// pass a fake.
class MoviesNotifier extends ChangeNotifier {
  MoviesNotifier(
    this._repository, {
    this.debounce = const Duration(milliseconds: 500),
  });

  /// OMDb answers "Too many results." to one or two letters.
  static const minQueryLength = 3;
  static const initialQuery = 'star';

  final MoviesRepository _repository;
  final Duration debounce;

  LoadState<MoviePage> _state = const Loading();
  String _query = '';
  bool _loadingMore = false;
  ApiException? _loadMoreError;
  Timer? _debounceTimer;
  bool _disposed = false;

  /// Each search gets a number; an answer to an older search is ignored,
  /// so a slow "sta" can never overwrite a fast "star wars".
  int _requestId = 0;

  LoadState<MoviePage> get state => _state;
  String get query => _query;
  bool get loadingMore => _loadingMore;
  ApiException? get loadMoreError => _loadMoreError;

  int? get totalResults => switch (_state) {
    Loaded(:final data) => data.totalResults,
    Loading() || Failed() => null,
  };

  /// Called on every keystroke; searches when typing stops (R22).
  void onQueryChanged(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => search(text));
  }

  /// Called on "Done" or after the debounce.
  Future<void> search(String text) async {
    _debounceTimer?.cancel();
    final query = text.trim();
    if (query.length < minQueryLength || query == _query && _state is Loaded) {
      return;
    }
    _query = query;
    await _load(showSpinner: true);
  }

  /// Pull to refresh: keeps the old list on screen until the answer comes.
  Future<void> refresh() => _load(showSpinner: false);

  Future<void> retry() => _load(showSpinner: true);

  Future<void> loadMore() async {
    final current = _state;
    if (current is! Loaded<MoviePage> || !current.data.hasMore) return;
    if (_loadingMore) return; // a double tap sends one request (R26)
    final id = _requestId;
    _loadingMore = true;
    _loadMoreError = null;
    _notify();
    try {
      final next = await _repository.search(
        _query,
        page: current.data.page + 1,
      );
      if (id == _requestId) {
        _state = Loaded(
          next.copyWith(items: [...current.data.items, ...next.items]),
        );
      }
    } on ApiException catch (e) {
      if (id == _requestId) _loadMoreError = e;
    } finally {
      _loadingMore = false;
      _notify();
    }
  }

  Future<void> _load({required bool showSpinner}) async {
    final id = ++_requestId;
    _loadMoreError = null;
    if (showSpinner) {
      _state = const Loading();
      _notify();
    }
    try {
      final page = await _repository.search(_query);
      if (id == _requestId) _state = Loaded(page);
    } on ApiException catch (e) {
      if (id == _requestId) _state = Failed(e);
    }
    _notify();
  }

  /// The screen may be gone when an answer arrives (R12).
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}
