import '../../core/api/api_exception.dart';
import 'movie_details.dart';
import 'movie_page.dart';
import 'movie_summary.dart';
import 'movies_repository.dart';
import 'rating.dart';

/// Works with no network (USE_FAKES=true, tests, the defence).
///
/// Deterministic: the same query always gives the same answer.
/// Set [failWith] to make the next calls throw (R7).
class FakeMoviesRepository implements MoviesRepository {
  FakeMoviesRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  /// e.g. `fake.failWith = const NoConnectionException();`
  ApiException? failWith;

  static const movies = [
    MovieDetails(
      id: 'tt1375666',
      title: 'Inception',
      year: '2010',
      rated: 'PG-13',
      runtimeMinutes: 148,
      genres: ['Action', 'Adventure', 'Sci-Fi'],
      director: 'Christopher Nolan',
      actors: ['Leonardo DiCaprio', 'Joseph Gordon-Levitt', 'Elliot Page'],
      plot:
          'A thief who steals corporate secrets through dream-sharing '
          'technology is given the task of planting an idea.',
      country: 'United States, United Kingdom',
      imdbRating: 8.8,
      imdbVotes: 2600000,
      ratings: [
        Rating(source: 'Internet Movie Database', value: '8.8/10'),
        Rating(source: 'Rotten Tomatoes', value: '87%'),
      ],
    ),
    MovieDetails(
      id: 'tt0816692',
      title: 'Interstellar',
      year: '2014',
      rated: 'PG-13',
      runtimeMinutes: 169,
      genres: ['Adventure', 'Drama', 'Sci-Fi'],
      director: 'Christopher Nolan',
      actors: ['Matthew McConaughey', 'Anne Hathaway', 'Jessica Chastain'],
      plot: 'A team of explorers travel through a wormhole in space.',
      country: 'United States, United Kingdom, Canada',
      imdbRating: 8.7,
      imdbVotes: 2300000,
      ratings: [Rating(source: 'Internet Movie Database', value: '8.7/10')],
    ),
    MovieDetails(
      id: 'tt0133093',
      title: 'The Matrix',
      year: '1999',
      rated: 'R',
      runtimeMinutes: 136,
      genres: ['Action', 'Sci-Fi'],
      director: 'Lana Wachowski, Lilly Wachowski',
      actors: ['Keanu Reeves', 'Laurence Fishburne', 'Carrie-Anne Moss'],
      plot: 'A computer hacker learns the true nature of his reality.',
      imdbRating: 8.7,
      ratings: [Rating(source: 'Metacritic', value: '73/100')],
    ),
  ];

  @override
  Future<MoviePage> search(String query, {int page = 1}) async {
    await _wait();
    final q = query.trim().toLowerCase();
    final found = [
      for (final m in movies)
        if (m.title.toLowerCase().contains(q))
          MovieSummary(id: m.id, title: m.title, year: m.year, type: 'movie'),
    ];
    return MoviePage(
      items: page == 1 ? found : const [],
      totalResults: found.length,
      page: page,
    );
  }

  @override
  Future<MovieDetails> getById(String id) async {
    await _wait();
    for (final m in movies) {
      if (m.id == id) return m;
    }
    throw NotFoundException('movie $id');
  }

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;
  }
}
