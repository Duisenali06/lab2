import 'dart:async';

import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/core/state/load_state.dart';
import 'package:afisha/features/movies/fake_movies_repository.dart';
import 'package:afisha/features/movies/movie_details.dart';
import 'package:afisha/features/movies/movie_page.dart';
import 'package:afisha/features/movies/movie_summary.dart';
import 'package:afisha/features/movies/movies_notifier.dart';
import 'package:afisha/features/movies/movies_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers each search only when the test completes its Completer.
class ManualMoviesRepository implements MoviesRepository {
  final pending = <String, Completer<MoviePage>>{};

  @override
  Future<MoviePage> search(String query, {int page = 1}) =>
      (pending[query] = Completer<MoviePage>()).future;

  @override
  Future<MovieDetails> getById(String id) => throw UnimplementedError();
}

MoviePage pageOf(String title) => MoviePage(
  items: [MovieSummary(id: title, title: title, year: '2000', type: 'movie')],
  totalResults: 1,
  page: 1,
);

void main() {
  late FakeMoviesRepository fake;
  late MoviesNotifier notifier;

  setUp(() {
    fake = FakeMoviesRepository(delay: Duration.zero);
    notifier = MoviesNotifier(fake);
  });

  tearDown(() => notifier.dispose());

  test('search → Loaded with the found movies', () async {
    await notifier.search('inter');
    final state = notifier.state;
    expect(state, isA<Loaded<MoviePage>>());
    expect(
      (state as Loaded<MoviePage>).data.items.single.title,
      'Interstellar',
    );
    expect(notifier.totalResults, 1);
  });

  test('no network → Failed(NoConnectionException)', () async {
    fake.failWith = const NoConnectionException();
    await notifier.search('inter');
    final state = notifier.state;
    expect(state, isA<Failed<MoviePage>>());
    expect((state as Failed<MoviePage>).error, isA<NoConnectionException>());
  });

  test('nothing found → Loaded with an empty list (the empty state)', () async {
    await notifier.search('zzzzzz');
    final state = notifier.state as Loaded<MoviePage>;
    expect(state.data.items, isEmpty);
  });

  test('retry after a failure loads the data', () async {
    fake.failWith = const ServerException(503);
    await notifier.search('matrix');
    expect(notifier.state, isA<Failed<MoviePage>>());
    fake.failWith = null;
    await notifier.retry();
    expect(notifier.state, isA<Loaded<MoviePage>>());
  });

  test('a query shorter than 3 letters does not search', () async {
    await notifier.search('in');
    expect(notifier.state, isA<Loading<MoviePage>>());
    expect(notifier.query, isEmpty);
  });

  test('a slow old answer does not overwrite a newer one', () async {
    final manual = ManualMoviesRepository();
    final n = MoviesNotifier(manual);
    final first = n.search('sta');
    final second = n.search('star wars');
    manual.pending['star wars']!.complete(pageOf('Star Wars'));
    await second;
    manual.pending['sta']!.complete(pageOf('Stardust'));
    await first;
    final state = n.state as Loaded<MoviePage>;
    expect(state.data.items.single.title, 'Star Wars');
    n.dispose();
  });

  test('typing is debounced: only the last text is searched', () async {
    final manual = ManualMoviesRepository();
    final n = MoviesNotifier(
      manual,
      debounce: const Duration(milliseconds: 20),
    );
    n.onQueryChanged('mat');
    n.onQueryChanged('matr');
    n.onQueryChanged('matrix');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(manual.pending.keys, ['matrix']);
    n.dispose();
  });
}
