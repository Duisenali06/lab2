import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/load_state.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'movie_results_view.dart';
import 'movie_search_field.dart';
import 'movies_notifier.dart';
import 'results_count.dart';

/// The catalogue: search OMDb, four states (R21).
class MoviesListScreen extends StatelessWidget {
  const MoviesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<MoviesNotifier>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Киноафиша'),
        actions: const [ResultsCount()],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(64),
          child: MovieSearchField(),
        ),
      ),
      body: switch (notifier.state) {
        Loading() => const LoadingView(),
        Failed(:final error) => ErrorView(
          error: error,
          onRetry: () => context.read<MoviesNotifier>().retry(),
        ),
        Loaded(:final data) when data.items.isEmpty => EmptyView(
          icon: Icons.search_off,
          message: 'По запросу «${notifier.query}» фильмов нет',
          actionLabel: 'Показать «${MoviesNotifier.initialQuery}»',
          onAction: () => context.read<MoviesNotifier>().search(
            MoviesNotifier.initialQuery,
          ),
        ),
        Loaded(:final data) => MovieResultsView(page: data),
      },
    );
  }
}
