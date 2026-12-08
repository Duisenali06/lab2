import 'package:flutter/material.dart';

import 'movie_poster.dart';
import 'movie_summary.dart';

/// One movie as a grid card (screens 600 px and wider).
class MovieCard extends StatelessWidget {
  const MovieCard({super.key, required this.movie, required this.onTap});

  final MovieSummary movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: MoviePoster(url: movie.posterUrl)),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                '${movie.title}\n${movie.year}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
