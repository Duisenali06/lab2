import 'movie_details.dart';
import 'movie_page.dart';

/// The catalogue (R7). Screens and notifiers know only this interface;
/// main.dart decides whether it is the Http… or the Fake… one.
abstract interface class MoviesRepository {
  /// Search through OMDb's own query (R22), [page] starts at 1.
  Future<MoviePage> search(String query, {int page = 1});

  Future<MovieDetails> getById(String id);
}
