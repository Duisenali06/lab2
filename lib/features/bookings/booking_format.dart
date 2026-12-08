/// The dropdown on the booking form (R24).
enum BookingFormat {
  standard('2D'),
  threeD('3D'),
  imax('IMAX');

  const BookingFormat(this.code);

  /// What is stored on the server.
  final String code;

  static BookingFormat? fromCode(String code) {
    for (final f in values) {
      if (f.code == code) return f;
    }
    return null;
  }
}
