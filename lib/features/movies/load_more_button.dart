import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/error_view.dart';
import 'movies_notifier.dart';

/// "Show more" under the results. Disabled with a small spinner while the
/// next page is loading, so a double tap sends one request (R26).
class LoadMoreButton extends StatelessWidget {
  const LoadMoreButton({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<MoviesNotifier>();
    final error = notifier.loadMoreError;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (error != null) Text(ErrorView.messageFor(error)),
          OutlinedButton.icon(
            onPressed: notifier.loadingMore
                ? null
                : () => context.read<MoviesNotifier>().loadMore(),
            icon: notifier.loadingMore
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.expand_more),
            label: Text(error == null ? 'Показать ещё' : 'Повторить'),
          ),
        ],
      ),
    );
  }
}
