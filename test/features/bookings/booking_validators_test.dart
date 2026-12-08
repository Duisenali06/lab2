import 'package:afisha/features/bookings/booking_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('seats', () {
    test('1..10 is fine', () {
      expect(BookingValidators.seats('1'), isNull);
      expect(BookingValidators.seats('10'), isNull);
    });

    test('empty, 0 and 11 are rejected', () {
      expect(BookingValidators.seats(''), isNotNull);
      expect(BookingValidators.seats('0'), isNotNull);
      expect(BookingValidators.seats('11'), isNotNull);
    });
  });

  test('price must be above zero', () {
    expect(BookingValidators.price('2500'), isNull);
    expect(BookingValidators.price('0'), isNotNull);
    expect(BookingValidators.price('abc'), isNotNull);
  });

  group('sessionDate', () {
    final now = DateTime(2026, 12, 9, 12);

    test('is required', () {
      expect(
        BookingValidators.sessionDate(null, now: now, allowPast: false),
        isNotNull,
      );
    });

    test('a new booking cannot be in the past', () {
      expect(
        BookingValidators.sessionDate(
          DateTime(2026, 12, 8),
          now: now,
          allowPast: false,
        ),
        'Сеанс уже прошёл',
      );
      expect(
        BookingValidators.sessionDate(
          DateTime(2026, 12, 10),
          now: now,
          allowPast: false,
        ),
        isNull,
      );
    });

    test('an edited booking may keep a past date', () {
      expect(
        BookingValidators.sessionDate(
          DateTime(2026, 12, 8),
          now: now,
          allowPast: true,
        ),
        isNull,
      );
    });
  });

  test('note is limited to 200 characters', () {
    expect(BookingValidators.note(null), isNull);
    expect(BookingValidators.note('a' * 200), isNull);
    expect(BookingValidators.note('a' * 201), isNotNull);
  });
}
