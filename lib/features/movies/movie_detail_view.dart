import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../bookings/booking.dart';
import '../bookings/booking_form_args.dart';
import 'movie_details.dart';
import 'movie_header.dart';

/// The loaded detail screen: every field, the nested ratings, links.
class MovieDetailView extends StatelessWidget {
  const MovieDetailView({super.key, required this.movie});

  final MovieDetails movie;

  /// launchUrl answers false when nothing can open the link (R27).
  Future<void> _openImdb(BuildContext context) async {
    final opened = await launchUrl(movie.imdbUrl);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Не удалось открыть IMDb')));
    }
  }

  /// "Add to my collection": the form returns the saved booking or null.
  Future<void> _book(BuildContext context) async {
    final saved = await Navigator.pushNamed(
      context,
      Routes.bookingForm,
      arguments: BookingFormArgs.create(
        movieId: movie.id,
        movieTitle: movie.title,
      ),
    );
    if (saved is Booking && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Забронировано: ${saved.seats} мест')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        MovieHeader(movie: movie),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [for (final g in movie.genres) Chip(label: Text(g))],
        ),
        if (movie.plot case final plot?) ...[
          const SizedBox(height: 12),
          Text(plot, style: text.bodyLarge),
        ],
        if (movie.director case final director?)
          ListTile(title: const Text('Режиссёр'), subtitle: Text(director)),
        if (movie.actors.isNotEmpty)
          ListTile(
            title: const Text('В ролях'),
            subtitle: Text(movie.actors.join(', ')),
          ),
        if (movie.ratings.isNotEmpty) Text('Рейтинги', style: text.titleMedium),
        for (final r in movie.ratings)
          ListTile(dense: true, title: Text(r.source), trailing: Text(r.value)),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _book(context),
          icon: const Icon(Icons.event_seat),
          label: const Text('Забронировать сеанс'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _openImdb(context),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Открыть на IMDb'),
        ),
      ],
    );
  }
}
