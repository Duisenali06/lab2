import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/load_state.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'bookings_list_view.dart';
import 'bookings_notifier.dart';

/// "My bookings": the same four states as the catalogue (R21).
class BookingsListScreen extends StatelessWidget {
  const BookingsListScreen({super.key, required this.onFindMovie});

  /// The empty state's action: switch to the catalogue tab.
  final VoidCallback onFindMovie;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<BookingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Мои брони')),
      body: switch (notifier.state) {
        Loading() => const LoadingView(),
        Failed(:final error) => ErrorView(
          error: error,
          onRetry: () => context.read<BookingsNotifier>().load(),
        ),
        Loaded(:final data) when data.isEmpty => EmptyView(
          icon: Icons.event_seat_outlined,
          message: 'Броней пока нет. Выберите фильм и забронируйте сеанс.',
          actionLabel: 'К афише',
          onAction: onFindMovie,
        ),
        Loaded() => BookingsListView(items: notifier.items),
      },
    );
  }
}
