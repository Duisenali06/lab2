import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/state/load_state.dart';
import 'booking.dart';
import 'bookings_repository.dart';

/// State of "My bookings" (R17).
///
/// create / update / delete throw ApiException to the caller: the screen
/// decides how to show it (a SnackBar), the notifier never touches the UI.
class BookingsNotifier extends ChangeNotifier {
  BookingsNotifier(this._repository);

  final BookingsRepository _repository;

  LoadState<List<Booking>> _state = const Loading();
  final Set<String> _deleting = {};
  bool _disposed = false;

  LoadState<List<Booking>> get state => _state;

  /// The list as shown: sorted by movie title. A new list is built, the
  /// server order in [state] is never sorted in place.
  List<Booking> get items => switch (_state) {
    Loaded(:final data) => [
      ...data,
    ]..sort((a, b) => a.movieTitle.compareTo(b.movieTitle)),
    Loading() || Failed() => const [],
  };

  /// The delete button of this booking is disabled while it runs (R26).
  bool isDeleting(String id) => _deleting.contains(id);

  Future<void> load() async {
    _state = const Loading();
    _notify();
    await _fetch();
  }

  /// Pull to refresh: the old list stays on screen meanwhile.
  Future<void> refresh() => _fetch();

  /// Returns what the server saved (with its id), not the local draft.
  Future<Booking> create(Booking draft) async {
    final saved = await _repository.create(draft);
    if (_state case Loaded(:final data)) {
      _state = Loaded([...data, saved]);
      _notify();
    }
    return saved;
  }

  Future<Booking> update(Booking booking) async {
    final saved = await _repository.update(booking);
    if (_state case Loaded(:final data)) {
      _state = Loaded([for (final b in data) b.id == saved.id ? saved : b]);
      _notify();
    }
    return saved;
  }

  /// After a delete the list is read again from the server (R23).
  Future<void> delete(String id) async {
    if (!_deleting.add(id)) return; // already deleting: one request
    _notify();
    try {
      await _repository.delete(id);
      await _fetch();
    } finally {
      _deleting.remove(id);
      _notify();
    }
  }

  Future<void> _fetch() async {
    try {
      _state = Loaded(await _repository.getAll());
    } on ApiException catch (e) {
      _state = Failed(e);
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
