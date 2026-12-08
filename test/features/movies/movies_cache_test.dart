import 'dart:convert';
import 'dart:io';

import 'package:afisha/core/api/api_client.dart';
import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/core/storage/memory_json_cache.dart';
import 'package:afisha/features/movies/http_movies_repository.dart';
import 'package:afisha/features/movies/movie_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A server that answers once, then the network goes down.
class FlakyNetwork {
  bool online = true;

  http.Client get client => MockClient((_) async {
    if (!online) throw const SocketException('offline');
    return http.Response(
      jsonEncode({
        'Search': [
          {
            'Title': 'Star Wars',
            'Year': '1977',
            'imdbID': 'tt0076759',
            'Type': 'movie',
            'Poster': 'N/A',
          },
        ],
        'totalResults': '30',
        'Response': 'True',
      }),
      200,
    );
  });
}

void main() {
  late FlakyNetwork network;
  late MemoryJsonCache cache;
  late HttpMoviesRepository repo;

  setUp(() {
    network = FlakyNetwork();
    cache = MemoryJsonCache();
    repo = HttpMoviesRepository(
      ApiClient(network.client, host: 'www.omdbapi.com'),
      cache,
    );
  });

  test(
    'a good answer is saved; offline it comes back marked fromCache',
    () async {
      final live = await repo.search('star');
      expect(live.fromCache, isFalse);

      network.online = false;
      final offline = await repo.search('star');
      expect(offline.fromCache, isTrue);
      expect(offline.items.single.title, 'Star Wars');
      expect(offline.hasMore, isFalse); // nothing to load more from
    },
  );

  test('offline with no cache → NoConnectionException (honest view)', () {
    network.online = false;
    expect(repo.search('star'), throwsA(isA<NoConnectionException>()));
  });

  test('a broken cache is treated as no cache', () async {
    await cache.write('movies_last', {'page': 'garbage'});
    network.online = false;
    expect(repo.search('star'), throwsA(isA<NoConnectionException>()));
  });

  test('MoviePage toJson → fromJson round-trips', () async {
    final page = await repo.search('star');
    final again = MoviePage.fromJson(page.toJson());
    expect(again.toJson(), page.toJson());
  });
}
