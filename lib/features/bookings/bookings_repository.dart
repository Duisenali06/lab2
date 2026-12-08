import 'booking.dart';

/// The collection with full CRUD (R7, R8).
abstract interface class BookingsRepository {
  Future<List<Booking>> getAll();

  Future<Booking> getById(String id);

  /// The id of [booking] is ignored: the server assigns it.
  Future<Booking> create(Booking booking);

  Future<Booking> update(Booking booking);

  Future<void> delete(String id);
}
