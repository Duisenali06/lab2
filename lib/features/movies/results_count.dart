import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'movies_notifier.dart';

/// "128 найдено" in the app bar.
class ResultsCount extends StatelessWidget {
  const ResultsCount({super.key});

  @override
  Widget build(BuildContext context) {
    // select, not watch (R18): this small widget rebuilds only when the
    // number changes, not on every loading flag or new page of the list.
    final total = context.select<MoviesNotifier, int?>((n) => n.totalResults);
    if (total == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Center(child: Text('$total найдено')),
    );
  }
}
