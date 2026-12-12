// R38: a planted crash to read from its stack trace.
// Run from the project root:  dart run tool/planted_crash.dart
//
// MockAPI sends "price": 3500 — an int. A fromJson written with
// `as double` crashes on it; the real Booking.fromJson reads the field
// with JsonField.number(...).toDouble() and does not.

void main() {
  final json = <String, Object?>{'id': '1', 'movieTitle': 'Inception'};
  json['price'] = 3500;
  parseBooking(json);
}

void parseBooking(Map<String, Object?> json) {
  final price = badPrice(json);
  assert(price > 0);
}

/// The planted bug: a cast instead of a typed reader.
double badPrice(Map<String, Object?> json) {
  return json['price'] as double;
}
