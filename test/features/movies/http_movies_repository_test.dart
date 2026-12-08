import 'dart:convert';

import 'package:afisha/core/api/api_client.dart';
import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/features/movies/http_movies_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

HttpMoviesRepository repositoryAnswering(Object body, {int status = 200}) {
  return HttpMoviesRepository(
    ApiClient(
      MockClient((_) async => http.Response(jsonEncode(body), status)),
      host: 'www.omdbapi.com',
      defaultQuery: const {'apikey': 'test-key'},
    ),
  );
}

void main() {
  test('search parses results and paging', () async {
    final repo = repositoryAnswering({
      'Search': [
        {
          'Title': 'Matrix',
          'Year': '1999',
          'imdbID': 'tt1',
          'Type': 'movie',
          'Poster': 'N/A',
        },
      ],
      'totalResults': '25',
      'Response': 'True',
    });
    final page = await repo.search('matrix');
    expect(page.items.single.title, 'Matrix');
    expect(page.totalResults, 25);
    expect(page.hasMore, isTrue);
  });

  test('"Movie not found!" with status 200 → an empty page', () async {
    final repo = repositoryAnswering({
      'Response': 'False',
      'Error': 'Movie not found!',
    });
    final page = await repo.search('qwertyuiop');
    expect(page.items, isEmpty);
  });

  test('details with an error → NotFoundException', () {
    final repo = repositoryAnswering({
      'Response': 'False',
      'Error': 'Incorrect IMDb ID.',
    });
    expect(repo.getById('tt0'), throwsA(isA<NotFoundException>()));
  });

  test('a wrong type → BadResponseException naming resource and field', () {
    final repo = repositoryAnswering({
      'Search': [
        {'Title': 7, 'Year': '1999', 'imdbID': 'tt1', 'Type': 'movie'},
      ],
      'totalResults': '1',
      'Response': 'True',
    });
    expect(
      repo.search('x'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('movies'), contains('Title')),
        ),
      ),
    );
  });

  test('a bad OMDb key (401) → UnauthorizedException', () {
    final repo = repositoryAnswering({
      'Response': 'False',
      'Error': 'Invalid API key!',
    }, status: 401);
    expect(repo.search('x'), throwsA(isA<UnauthorizedException>()));
  });
}
