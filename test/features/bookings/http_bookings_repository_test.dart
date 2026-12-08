import 'dart:convert';

import 'package:afisha/core/api/api_client.dart';
import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/features/bookings/booking.dart';
import 'package:afisha/features/bookings/http_bookings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'booking_test.dart' show bookingJson;

void main() {
  late List<http.Request> sent;

  HttpBookingsRepository repo(int status, Object? body) {
    sent = [];
    return HttpBookingsRepository(
      ApiClient(
        MockClient((request) async {
          sent.add(request);
          return http.Response(body == null ? '' : jsonEncode(body), status);
        }),
        host: 'abc.mockapi.io',
        basePath: '/api/v1',
      ),
    );
  }

  test('getAll → GET /api/v1/bookings', () async {
    final list = await repo(200, [bookingJson()]).getAll();
    expect(list.single.movieTitle, 'Inception');
    expect(sent.single.method, 'GET');
    expect(sent.single.url.path, '/api/v1/bookings');
  });

  test(
    'create → POST without id, expects 201, returns the server item',
    () async {
      final draft = Booking.fromJson(bookingJson()).copyWith(id: 'local');
      final saved = await repo(201, bookingJson()..['id'] = '42').create(draft);
      expect(saved.id, '42');
      expect(sent.single.method, 'POST');
      final body = jsonDecode(sent.single.body) as Map<String, Object?>;
      expect(body.containsKey('id'), isFalse);
    },
  );

  test('update → PUT /bookings/:id', () async {
    final b = Booking.fromJson(bookingJson());
    await repo(200, bookingJson()).update(b);
    expect(sent.single.method, 'PUT');
    expect(sent.single.url.path, '/api/v1/bookings/1');
  });

  test('delete → DELETE /bookings/:id', () async {
    await repo(200, bookingJson()).delete('1');
    expect(sent.single.method, 'DELETE');
    expect(sent.single.url.path, '/api/v1/bookings/1');
  });

  test('getById of a missing id → NotFoundException', () {
    expect(
      repo(404, 'Not found').getById('999'),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('a list item with a wrong field → BadResponseException', () {
    expect(
      repo(200, [bookingJson()..['price'] = 'free']).getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('booking'), contains('price')),
        ),
      ),
    );
  });
}
