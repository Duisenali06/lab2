import 'package:flutter/material.dart';

import 'movie_poster.dart';
import 'movie_summary.dart';

/// One movie as a list row (narrow screens).
class MovieTile extends StatelessWidget {
  const MovieTile({super.key, required this.movie, required this.onTap});

  final MovieSummary movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: 48,
          height: 72,
          child: MoviePoster(url: movie.posterUrl),
        ),
      ),
      title: Text(movie.title),
      subtitle: Text(movie.year),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
