import 'package:flutter/material.dart';

import '../../core/format/date_label.dart';
import 'booking.dart';
import 'booking_status.dart';

/// One booking in "My bookings": tap to edit, the bin to delete.
class BookingTile extends StatelessWidget {
  const BookingTile({
    super.key,
    required this.booking,
    required this.deleting,
    required this.onTap,
    required this.onDelete,
  });

  final Booking booking;
  final bool deleting;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  static IconData _iconFor(BookingStatus status) => switch (status) {
    BookingStatus.booked => Icons.event_available,
    BookingStatus.paid => Icons.check_circle,
    BookingStatus.cancelled => Icons.cancel_outlined,
  };

  String get _whenLabel {
    final days = booking.daysLeft;
    if (days < 0) return 'сеанс прошёл';
    if (days == 0) return 'сегодня';
    return 'через $days дн.';
  }

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return ListTile(
      onTap: onTap,
      leading: Icon(_iconFor(b.status)),
      title: Text(b.movieTitle),
      subtitle: Text(
        '${DateLabel.of(b.sessionDate)} · $_whenLabel\n'
        '${b.format.code} · ${b.seats} × ${b.price.toStringAsFixed(0)} ₸ = '
        '${b.total.toStringAsFixed(0)} ₸ · ${b.status.label}',
      ),
      isThreeLine: true,
      trailing: deleting
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : IconButton(
              tooltip: 'Удалить',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
    );
  }
}
