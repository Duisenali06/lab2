import '../../core/api/json_field.dart';
import 'movie_summary.dart';

/// One page of search results: OMDb returns 10 per page.
class MoviePage {
  const MoviePage({
    required this.items,
    required this.totalResults,
    required this.page,
    this.fromCache = false,
  });

  /// Reads a page back from the offline cache.
  factory MoviePage.fromJson(Map<String, Object?> json) => MoviePage(
    items: [
      for (final item in JsonField.objectList(json, 'items'))
        MovieSummary.fromJson(item),
    ],
    totalResults: JsonField.number(json, 'totalResults').toInt(),
    page: JsonField.number(json, 'page').toInt(),
  );

  static const pageSize = 10;

  final List<MovieSummary> items;
  final int totalResults;
  final int page;

  /// true when the network failed and this is the last saved list (R30).
  final bool fromCache;

  /// A cached page has no "more": there is no network to load it from.
  bool get hasMore => !fromCache && page * pageSize < totalResults;

  Map<String, Object?> toJson() => {
    'items': [for (final m in items) m.toJson()],
    'totalResults': totalResults,
    'page': page,
  };

  MoviePage copyWith({
    List<MovieSummary>? items,
    int? totalResults,
    int? page,
    bool? fromCache,
  }) => MoviePage(
    items: items ?? this.items,
    totalResults: totalResults ?? this.totalResults,
    page: page ?? this.page,
    fromCache: fromCache ?? this.fromCache,
  );
}
