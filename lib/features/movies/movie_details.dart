import '../../core/api/json_field.dart';
import 'omdb_value.dart';
import 'rating.dart';

/// Everything about one movie (?i=tt...&plot=full).
class MovieDetails {
  const MovieDetails({
    required this.id,
    required this.title,
    required this.year,
    this.rated,
    this.released,
    this.runtimeMinutes,
    this.genres = const [],
    this.director,
    this.actors = const [],
    this.plot,
    this.country,
    this.posterUrl,
    this.imdbRating,
    this.imdbVotes,
    this.ratings = const [],
  });

  factory MovieDetails.fromJson(Map<String, Object?> json) => MovieDetails(
    id: JsonField.string(json, 'imdbID'),
    title: JsonField.string(json, 'Title'),
    year: JsonField.string(json, 'Year'),
    rated: OmdbValue.text(json, 'Rated'),
    released: OmdbValue.date(json, 'Released'),
    runtimeMinutes: OmdbValue.integer(json, 'Runtime'),
    genres: OmdbValue.list(json, 'Genre'),
    director: OmdbValue.text(json, 'Director'),
    actors: OmdbValue.list(json, 'Actors'),
    plot: OmdbValue.text(json, 'Plot'),
    country: OmdbValue.text(json, 'Country'),
    posterUrl: OmdbValue.text(json, 'Poster'),
    imdbRating: OmdbValue.decimal(json, 'imdbRating'),
    imdbVotes: OmdbValue.integer(json, 'imdbVotes'),
    // The nested objects are parsed by their own fromJson (R13).
    ratings: [
      for (final item in JsonField.objectList(json, 'Ratings'))
        Rating.fromJson(item),
    ],
  );

  final String id;
  final String title;
  final String year;
  final String? rated;
  final DateTime? released;
  final int? runtimeMinutes;
  final List<String> genres;
  final String? director;
  final List<String> actors;
  final String? plot;
  final String? country;
  final String? posterUrl;
  final double? imdbRating;
  final int? imdbVotes;
  final List<Rating> ratings;

  /// For url_launcher on the detail screen (R27).
  Uri get imdbUrl => Uri.https('www.imdb.com', '/title/$id/');

  /// "2 h 28 min" — computed here, not in build (R16).
  String? get runtimeLabel {
    final minutes = runtimeMinutes;
    if (minutes == null) return null;
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return hours == 0 ? '$rest min' : '$hours h $rest min';
  }

  Map<String, Object?> toJson() {
    String orMissing(Object? value) => value?.toString() ?? OmdbValue.missing;
    final releasedDate = released;
    final minutes = runtimeMinutes;
    return {
      'imdbID': id,
      'Title': title,
      'Year': year,
      'Rated': orMissing(rated),
      'Released': releasedDate == null
          ? OmdbValue.missing
          : OmdbValue.formatDate(releasedDate),
      'Runtime': minutes == null ? OmdbValue.missing : '$minutes min',
      'Genre': genres.isEmpty ? OmdbValue.missing : genres.join(', '),
      'Director': orMissing(director),
      'Actors': actors.isEmpty ? OmdbValue.missing : actors.join(', '),
      'Plot': orMissing(plot),
      'Country': orMissing(country),
      'Poster': orMissing(posterUrl),
      'imdbRating': orMissing(imdbRating),
      'imdbVotes': orMissing(imdbVotes),
      'Ratings': [for (final r in ratings) r.toJson()],
    };
  }

  MovieDetails copyWith({
    String? id,
    String? title,
    String? year,
    String? rated,
    DateTime? released,
    int? runtimeMinutes,
    List<String>? genres,
    String? director,
    List<String>? actors,
    String? plot,
    String? country,
    String? posterUrl,
    double? imdbRating,
    int? imdbVotes,
    List<Rating>? ratings,
  }) => MovieDetails(
    id: id ?? this.id,
    title: title ?? this.title,
    year: year ?? this.year,
    rated: rated ?? this.rated,
    released: released ?? this.released,
    runtimeMinutes: runtimeMinutes ?? this.runtimeMinutes,
    genres: genres ?? this.genres,
    director: director ?? this.director,
    actors: actors ?? this.actors,
    plot: plot ?? this.plot,
    country: country ?? this.country,
    posterUrl: posterUrl ?? this.posterUrl,
    imdbRating: imdbRating ?? this.imdbRating,
    imdbVotes: imdbVotes ?? this.imdbVotes,
    ratings: ratings ?? this.ratings,
  );
}
