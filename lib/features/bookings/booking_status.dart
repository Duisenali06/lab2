/// Lifecycle of a booking; also the filter on the list (defence task 4).
enum BookingStatus {
  booked('Забронировано'),
  paid('Оплачено'),
  cancelled('Отменено');

  const BookingStatus(this.label);

  /// What the user sees; [name] is what the server stores.
  final String label;

  static BookingStatus? fromName(String name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    return null;
  }
}
