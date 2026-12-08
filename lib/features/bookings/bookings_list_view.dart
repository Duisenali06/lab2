import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_view.dart';
import 'booking.dart';
import 'booking_form_args.dart';
import 'booking_tile.dart';
import 'bookings_notifier.dart';

/// State 4 of 4 for bookings: the list, with edit and delete.
class BookingsListView extends StatelessWidget {
  const BookingsListView({super.key, required this.items});

  final List<Booking> items;

  Future<void> _edit(BuildContext context, Booking booking) async {
    final saved = await Navigator.pushNamed(
      context,
      Routes.bookingForm,
      arguments: BookingFormArgs.edit(booking),
    );
    // The form returns the saved booking, or null on back (R25).
    if (saved is Booking && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Бронь сохранена')));
    }
  }

  /// Asks first with `showDialog<bool>` (R23).
  Future<void> _delete(BuildContext context, Booking booking) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Удалить бронь?',
      message: '${booking.movieTitle}, ${booking.seats} мест',
      confirmLabel: 'Удалить',
    );
    if (!sure || !context.mounted) return;
    try {
      await context.read<BookingsNotifier>().delete(booking.id);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ErrorView.messageFor(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<BookingsNotifier>();
    return RefreshIndicator(
      onRefresh: () => context.read<BookingsNotifier>().refresh(),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) => BookingTile(
          booking: items[i],
          deleting: notifier.isDeleting(items[i].id),
          onTap: () => _edit(context, items[i]),
          onDelete: () => _delete(context, items[i]),
        ),
      ),
    );
  }
}
