import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/load_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'movie_detail_notifier.dart';
import 'movie_detail_view.dart';
import 'movies_repository.dart';

/// Everything about one movie. Its notifier lives exactly as long as the
/// screen: popping mid-load disposes it, and the late answer is ignored.
class MovieDetailScreen extends StatelessWidget {
  const MovieDetailScreen({super.key, required this.movieId});

  final String movieId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // create runs once, not on every build: the Future starts here safely.
      create: (context) {
        final notifier = MovieDetailNotifier(
          context.read<MoviesRepository>(),
          movieId,
        );
        unawaited(notifier.load());
        return notifier;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('О фильме')),
        body: Consumer<MovieDetailNotifier>(
          builder: (context, notifier, _) => switch (notifier.state) {
            Loading() => const LoadingView(),
            Failed(:final error) => ErrorView(
              error: error,
              onRetry: () => context.read<MovieDetailNotifier>().load(),
            ),
            Loaded(:final data) => MovieDetailView(movie: data),
          },
        ),
      ),
    );
  }
}
