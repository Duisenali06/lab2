import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field_exception.dart';
import 'booking.dart';
import 'bookings_repository.dart';

/// Bookings on MockAPI: `https://PROJECT.mockapi.io/api/v1/bookings`
///
/// GET /bookings → 200, GET /bookings/:id → 200 or 404,
/// POST → 201, PUT /bookings/:id → 200, DELETE /bookings/:id → 200.
class HttpBookingsRepository implements BookingsRepository {
  HttpBookingsRepository(this._api);

  static const _path = '/bookings';

  final ApiClient _api;

  @override
  Future<List<Booking>> getAll() async {
    final json = await _api.get(_path);
    if (json is! List<Object?>) {
      throw BadResponseException('bookings: expected a list, got $json');
    }
    return [for (final item in json) _parse(item)];
  }

  @override
  Future<Booking> getById(String id) async =>
      _parse(await _api.get('$_path/$id'));

  @override
  Future<Booking> create(Booking booking) async {
    final body = booking.toJson()..remove('id');
    return _parse(await _api.post(_path, body));
  }

  @override
  Future<Booking> update(Booking booking) async =>
      _parse(await _api.put('$_path/${booking.id}', booking.toJson()));

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  /// The list shows what the server answered, not a local guess (R23).
  Booking _parse(Object? json) {
    if (json is! Map<String, Object?>) {
      throw BadResponseException('booking: expected an object, got $json');
    }
    try {
      return Booking.fromJson(json);
    } on JsonFieldException catch (e) {
      throw BadResponseException('booking: $e');
    }
  }
}
