import 'package:flutter/material.dart';

import 'movie_details.dart';
import 'movie_poster.dart';

/// Poster + title + the short facts at the top of the detail screen.
class MovieHeader extends StatelessWidget {
  const MovieHeader({super.key, required this.movie});

  final MovieDetails movie;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final facts = [movie.year, movie.runtimeLabel, movie.rated].nonNulls;
    final rating = movie.imdbRating;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 120,
            height: 180,
            child: MoviePoster(url: movie.posterUrl),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(movie.title, style: text.headlineSmall),
              const SizedBox(height: 4),
              Text(facts.join(' · ')),
              if (rating != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text('$rating / 10', style: text.titleMedium),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
