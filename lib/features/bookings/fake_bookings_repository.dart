import '../../core/api/api_exception.dart';
import 'booking.dart';
import 'booking_format.dart';
import 'booking_status.dart';
import 'bookings_repository.dart';

/// In-memory bookings: no network, deterministic, can fail on demand (R7).
class FakeBookingsRepository implements BookingsRepository {
  FakeBookingsRepository({
    this.delay = const Duration(milliseconds: 400),
    List<Booking>? initial,
  }) : _items = [...(initial ?? seed)];

  final Duration delay;
  final List<Booking> _items;
  int _nextId = 100;

  /// e.g. `fake.failWith = const ServerException(500);`
  ApiException? failWith;

  static final seed = [
    Booking(
      id: '1',
      movieId: 'tt1375666',
      movieTitle: 'Inception',
      sessionDate: DateTime(2026, 12, 20, 19, 30),
      seats: 2,
      format: BookingFormat.imax,
      price: 3500,
      status: BookingStatus.paid,
      createdAt: DateTime(2026, 12, 1),
      note: 'Row 7, middle',
    ),
    Booking(
      id: '2',
      movieId: 'tt0816692',
      movieTitle: 'Interstellar',
      sessionDate: DateTime(2026, 12, 27, 21),
      seats: 1,
      format: BookingFormat.standard,
      price: 2000,
      status: BookingStatus.booked,
      createdAt: DateTime(2026, 12, 3),
    ),
  ];

  @override
  Future<List<Booking>> getAll() async {
    await _wait();
    return List.unmodifiable(_items);
  }

  @override
  Future<Booking> getById(String id) async {
    await _wait();
    return _items[_indexOf(id)];
  }

  @override
  Future<Booking> create(Booking booking) async {
    await _wait();
    final saved = booking.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<Booking> update(Booking booking) async {
    await _wait();
    _items[_indexOf(booking.id)] = booking;
    return booking;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _items.removeAt(_indexOf(id));
  }

  int _indexOf(String id) {
    final index = _items.indexWhere((b) => b.id == id);
    if (index == -1) throw NotFoundException('booking $id');
    return index;
  }

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;
  }
}
