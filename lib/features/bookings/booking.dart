import '../../core/api/json_field.dart';
import '../../core/api/json_field_exception.dart';
import 'booking_format.dart';
import 'booking_status.dart';

/// A cinema booking stored on MockAPI (the collection, R8).
class Booking {
  const Booking({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    required this.sessionDate,
    required this.seats,
    required this.format,
    required this.price,
    required this.status,
    required this.createdAt,
    this.note,
  });

  factory Booking.fromJson(Map<String, Object?> json) {
    final formatCode = JsonField.string(json, 'format');
    final statusName = JsonField.string(json, 'status');
    return Booking(
      id: JsonField.string(json, 'id'),
      movieId: JsonField.string(json, 'movieId'),
      movieTitle: JsonField.string(json, 'movieTitle'),
      sessionDate: JsonField.date(json, 'sessionDate'),
      // num → int / double: the server may send 2 or 2.0 (R14).
      seats: JsonField.number(json, 'seats').toInt(),
      format:
          BookingFormat.fromCode(formatCode) ??
          (throw JsonFieldException('format', '2D / 3D / IMAX', formatCode)),
      price: JsonField.number(json, 'price').toDouble(),
      status:
          BookingStatus.fromName(statusName) ??
          (throw JsonFieldException(
            'status',
            'booked / paid / cancelled',
            statusName,
          )),
      createdAt: JsonField.date(json, 'createdAt'),
      note: JsonField.stringOrNull(json, 'note'),
    );
  }

  /// MockAPI ids are strings: "1", "2", ...
  final String id;
  final String movieId;
  final String movieTitle;
  final DateTime sessionDate;
  final int seats;
  final BookingFormat format;

  /// Price of one seat.
  final double price;
  final BookingStatus status;
  final DateTime createdAt;
  final String? note;

  /// Derived values live in the model, never in build (R16).
  double get total => price * seats;

  int get daysLeft => daysLeftFrom(DateTime.now());

  /// Testable version of [daysLeft]: 0 = today, negative = already passed.
  int daysLeftFrom(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(sessionDate.year, sessionDate.month, sessionDate.day);
    return day.difference(today).inDays;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'movieId': movieId,
    'movieTitle': movieTitle,
    'sessionDate': sessionDate.toIso8601String(),
    'seats': seats,
    'format': format.code,
    'price': price,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'note': note,
  };

  Booking copyWith({
    String? id,
    String? movieId,
    String? movieTitle,
    DateTime? sessionDate,
    int? seats,
    BookingFormat? format,
    double? price,
    BookingStatus? status,
    DateTime? createdAt,
    String? note,
  }) => Booking(
    id: id ?? this.id,
    movieId: movieId ?? this.movieId,
    movieTitle: movieTitle ?? this.movieTitle,
    sessionDate: sessionDate ?? this.sessionDate,
    seats: seats ?? this.seats,
    format: format ?? this.format,
    price: price ?? this.price,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    note: note ?? this.note,
  );
}
