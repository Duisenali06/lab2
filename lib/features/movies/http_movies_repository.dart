import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field.dart';
import '../../core/api/json_field_exception.dart';
import '../../core/storage/json_cache.dart';
import 'movie_details.dart';
import 'movie_page.dart';
import 'movie_summary.dart';
import 'movies_repository.dart';

/// The catalogue from www.omdbapi.com.
///
/// OMDb quirk: "not found" comes as status 200 with
/// {"Response": "False", "Error": "Movie not found!"} — handled here, so the
/// rest of the app sees normal results and normal ApiExceptions.
///
/// Offline (R30): the first page of the last good search is saved in
/// [_cache]; on NoConnectionException that page comes back with
/// fromCache = true. With no cache the NoConnectionException goes on to the
/// screen, which shows the honest offline view.
class HttpMoviesRepository implements MoviesRepository {
  HttpMoviesRepository(this._api, [this._cache]);

  static const _cacheKey = 'movies_last';

  final ApiClient _api;
  final JsonCache? _cache;

  @override
  Future<MoviePage> search(String query, {int page = 1}) async {
    final Object? raw;
    try {
      raw = await _api.get(
        '/',
        query: {'s': query, 'type': 'movie', 'page': '$page'},
      );
    } on NoConnectionException {
      final cached = page == 1 ? await _readCache() : null;
      if (cached != null) return cached;
      rethrow;
    }
    final result = _parsePage(_object(raw), page);
    if (page == 1 && result.items.isNotEmpty) {
      await _cache?.write(_cacheKey, {
        'savedAt': DateTime.now().toIso8601String(),
        'query': query,
        'page': result.toJson(),
      });
    }
    return result;
  }

  MoviePage _parsePage(Map<String, Object?> json, int page) {
    if (_isError(json)) {
      final error = _errorText(json);
      if (error == 'Movie not found!') {
        return MoviePage(items: const [], totalResults: 0, page: page);
      }
      if (error == 'Too many results.') {
        throw const RequestException(400, 'Too many results: type more');
      }
      throw BadResponseException('movies: $error');
    }
    try {
      return MoviePage(
        items: [
          for (final item in JsonField.objectList(json, 'Search'))
            MovieSummary.fromJson(item),
        ],
        totalResults: int.tryParse(JsonField.string(json, 'totalResults')) ?? 0,
        page: page,
      );
    } on JsonFieldException catch (e) {
      throw BadResponseException('movies: $e');
    }
  }

  /// A broken cache is treated as no cache.
  Future<MoviePage?> _readCache() async {
    final saved = await _cache?.read(_cacheKey);
    if (saved == null) return null;
    try {
      final page = MoviePage.fromJson(JsonField.object(saved, 'page'));
      return page.copyWith(fromCache: true);
    } on JsonFieldException {
      return null;
    }
  }

  @override
  Future<MovieDetails> getById(String id) async {
    final json = _object(await _api.get('/', query: {'i': id, 'plot': 'full'}));
    if (_isError(json)) {
      throw NotFoundException('movie $id: ${_errorText(json)}');
    }
    try {
      return MovieDetails.fromJson(json);
    } on JsonFieldException catch (e) {
      throw BadResponseException('movie $id: $e');
    }
  }

  Map<String, Object?> _object(Object? json) {
    if (json is Map<String, Object?>) return json;
    throw BadResponseException('movies: expected an object, got $json');
  }

  bool _isError(Map<String, Object?> json) => json['Response'] == 'False';

  String _errorText(Map<String, Object?> json) {
    final error = json['Error'];
    return error is String ? error : 'unknown error';
  }
}
