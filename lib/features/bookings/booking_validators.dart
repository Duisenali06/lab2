/// The rules of the booking form, kept out of widgets so each has a test.
/// Each returns null when the value is fine, or the text shown under the
/// field.
abstract final class BookingValidators {
  static const maxSeats = 10;
  static const maxNote = 200;

  static String? seats(String? text) {
    final value = int.tryParse(text?.trim() ?? '');
    if (value == null) return 'Введите число';
    if (value < 1) return 'Хотя бы одно место';
    if (value > maxSeats) return 'Не больше $maxSeats мест';
    return null;
  }

  static String? price(String? text) {
    final value = double.tryParse(text?.trim() ?? '');
    if (value == null) return 'Введите цену';
    if (value <= 0) return 'Цена больше нуля';
    return null;
  }

  /// A new booking cannot be in the past; an existing one keeps its date.
  static String? sessionDate(
    DateTime? value, {
    required DateTime now,
    required bool allowPast,
  }) {
    if (value == null) return 'Выберите дату и время';
    if (!allowPast && value.isBefore(now)) return 'Сеанс уже прошёл';
    return null;
  }

  static String? note(String? text) {
    if ((text?.length ?? 0) > maxNote) return 'Не длиннее $maxNote символов';
    return null;
  }
}
