import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/stale_banner.dart';
import 'load_more_button.dart';
import 'movie_card.dart';
import 'movie_page.dart';
import 'movie_tile.dart';
import 'movies_notifier.dart';

/// State 4 of 4: the data. A list on a phone, a grid from 600 px (R27);
/// pull down to reload (R22).
class MovieResultsView extends StatelessWidget {
  const MovieResultsView({super.key, required this.page});

  static const gridBreakpoint = 600.0;

  final MoviePage page;

  void _open(BuildContext context, String id) =>
      Navigator.pushNamed(context, Routes.movieDetail, arguments: id);

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<MoviesNotifier>().refresh(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final items = page.items;
          final results = constraints.maxWidth >= gridBreakpoint
              ? SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 0.55,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) => MovieCard(
                    movie: items[i],
                    onTap: () => _open(context, items[i].id),
                  ),
                )
              : SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) => MovieTile(
                    movie: items[i],
                    onTap: () => _open(context, items[i].id),
                  ),
                );
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (page.fromCache)
                const SliverToBoxAdapter(child: StaleBanner()),
              SliverPadding(padding: const EdgeInsets.all(8), sliver: results),
              if (page.hasMore)
                const SliverToBoxAdapter(child: LoadMoreButton()),
            ],
          );
        },
      ),
    );
  }
}
