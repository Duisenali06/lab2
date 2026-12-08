import 'booking.dart';

/// What the form opens with: a movie to book, or a booking to edit.
class BookingFormArgs {
  const BookingFormArgs.create({
    required this.movieId,
    required this.movieTitle,
  }) : existing = null;

  BookingFormArgs.edit(Booking booking)
    : existing = booking,
      movieId = booking.movieId,
      movieTitle = booking.movieTitle;

  final Booking? existing;
  final String movieId;
  final String movieTitle;

  bool get isEdit => existing != null;
}
