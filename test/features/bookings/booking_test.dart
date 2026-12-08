import 'package:afisha/core/api/json_field_exception.dart';
import 'package:afisha/features/bookings/booking.dart';
import 'package:afisha/features/bookings/booking_format.dart';
import 'package:afisha/features/bookings/booking_status.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> bookingJson() => {
  'id': '1',
  'movieId': 'tt1375666',
  'movieTitle': 'Inception',
  'sessionDate': '2026-12-20T19:30:00.000',
  'seats': 2,
  'format': 'IMAX',
  'price': 3500,
  'status': 'paid',
  'createdAt': '2026-12-01T00:00:00.000',
  'note': null,
};

void main() {
  group('Booking.fromJson', () {
    test('parses a MockAPI object', () {
      final b = Booking.fromJson(bookingJson());
      expect(b.seats, 2);
      expect(b.price, 3500.0);
      expect(b.format, BookingFormat.imax);
      expect(b.status, BookingStatus.paid);
      expect(b.sessionDate, DateTime(2026, 12, 20, 19, 30));
      expect(b.note, isNull);
    });

    test('a number sent as 2.0 is still read as int seats', () {
      final b = Booking.fromJson(bookingJson()..['seats'] = 2.0);
      expect(b.seats, 2);
    });

    test('a wrong type names the field', () {
      expect(
        () => Booking.fromJson(bookingJson()..['seats'] = 'two'),
        throwsA(
          isA<JsonFieldException>().having((e) => e.field, 'field', 'seats'),
        ),
      );
    });

    test('an unknown status names the field', () {
      expect(
        () => Booking.fromJson(bookingJson()..['status'] = 'lost'),
        throwsA(
          isA<JsonFieldException>().having((e) => e.field, 'field', 'status'),
        ),
      );
    });

    test('toJson → fromJson round-trips', () {
      final b = Booking.fromJson(bookingJson()..['note'] = 'Row 7');
      expect(Booking.fromJson(b.toJson()).toJson(), b.toJson());
    });
  });

  group('Booking derived values', () {
    final b = Booking.fromJson(bookingJson());

    test('total = price × seats', () => expect(b.total, 7000));

    test('daysLeft counts calendar days', () {
      expect(b.daysLeftFrom(DateTime(2026, 12, 18, 23, 59)), 2);
      expect(b.daysLeftFrom(DateTime(2026, 12, 20, 8)), 0);
      expect(b.daysLeftFrom(DateTime(2026, 12, 21)), -1);
    });
  });
}
