import '../../core/api/json_field.dart';
import 'omdb_value.dart';

/// One row of an OMDb search (?s=...): only the short fields.
class MovieSummary {
  const MovieSummary({
    required this.id,
    required this.title,
    required this.year,
    required this.type,
    this.posterUrl,
  });

  factory MovieSummary.fromJson(Map<String, Object?> json) => MovieSummary(
    id: JsonField.string(json, 'imdbID'),
    title: JsonField.string(json, 'Title'),
    year: JsonField.string(json, 'Year'),
    type: JsonField.string(json, 'Type'),
    posterUrl: OmdbValue.text(json, 'Poster'),
  );

  /// IMDb id, e.g. tt1375666.
  final String id;
  final String title;

  /// Text, not int: series have "2008–2013".
  final String year;

  /// movie / series / episode.
  final String type;
  final String? posterUrl;

  Map<String, Object?> toJson() => {
    'imdbID': id,
    'Title': title,
    'Year': year,
    'Type': type,
    'Poster': posterUrl ?? OmdbValue.missing,
  };

  MovieSummary copyWith({
    String? id,
    String? title,
    String? year,
    String? type,
    String? posterUrl,
  }) => MovieSummary(
    id: id ?? this.id,
    title: title ?? this.title,
    year: year ?? this.year,
    type: type ?? this.type,
    posterUrl: posterUrl ?? this.posterUrl,
  );
}
