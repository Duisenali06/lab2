import 'dart:async';
import 'dart:io';

import 'package:afisha/core/api/api_client.dart';
import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/core/storage/memory_secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient clientAnswering(
  int status,
  String body, {
  void Function(http.Request)? onRequest,
  MemorySecureStore? store,
}) {
  return ApiClient(
    MockClient((request) async {
      onRequest?.call(request);
      return http.Response(status == 204 ? '' : body, status);
    }),
    host: 'example.com',
    store: store,
  );
}

void main() {
  group('ApiClient status mapping', () {
    test('200 returns decoded JSON', () async {
      final api = clientAnswering(200, '{"a": 1}');
      expect(await api.get('/x'), {'a': 1});
    });

    test('404 → NotFoundException', () {
      final api = clientAnswering(404, '{}');
      expect(api.get('/x'), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException with the status', () {
      final api = clientAnswering(500, '{}');
      expect(
        api.get('/x'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('401 → UnauthorizedException', () {
      final api = clientAnswering(401, '{}');
      expect(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    });

    test('other 4xx → RequestException', () {
      final api = clientAnswering(422, '{}');
      expect(api.get('/x'), throwsA(isA<RequestException>()));
    });

    test('POST expects 201: a 200 is a BadResponseException', () {
      final api = clientAnswering(200, '{}');
      expect(api.post('/x', {'a': 1}), throwsA(isA<BadResponseException>()));
    });

    test('DELETE accepts 204 with an empty body', () async {
      final api = clientAnswering(204, '');
      expect(await api.delete('/x/1'), isNull);
    });
  });

  group('ApiClient failures', () {
    test('SocketException → NoConnectionException', () {
      final api = ApiClient(
        MockClient((_) => throw const SocketException('no network')),
        host: 'example.com',
      );
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a server that never answers → NoConnectionException', () {
      final api = ApiClient(
        MockClient((_) => Completer<http.Response>().future),
        host: 'example.com',
        timeout: const Duration(milliseconds: 50),
      );
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('not JSON → BadResponseException', () {
      final api = clientAnswering(200, '<html>oops</html>');
      expect(api.get('/x'), throwsA(isA<BadResponseException>()));
    });
  });

  group('ApiClient request', () {
    test('adds the Bearer token from the store', () async {
      http.Request? sent;
      final api = clientAnswering(
        200,
        '{}',
        store: MemorySecureStore('abc'),
        onRequest: (r) => sent = r,
      );
      await api.get('/x');
      expect(sent?.headers['Authorization'], 'Bearer abc');
    });

    test('no token → no Authorization header', () async {
      http.Request? sent;
      final api = clientAnswering(
        200,
        '{}',
        store: MemorySecureStore(),
        onRequest: (r) => sent = r,
      );
      await api.get('/x');
      expect(sent?.headers.containsKey('Authorization'), isFalse);
    });

    test('POST sends JSON with Content-Type', () async {
      http.Request? sent;
      final api = clientAnswering(201, '{}', onRequest: (r) => sent = r);
      await api.post('/x', {'seats': 2});
      expect(sent?.headers['Content-Type'], startsWith('application/json'));
      expect(sent?.body, '{"seats":2}');
    });

    test('builds an https URI with the default query', () {
      final api = ApiClient(
        MockClient((_) async => http.Response('{}', 200)),
        host: 'www.omdbapi.com',
        defaultQuery: const {'apikey': 'k'},
      );
      expect(
        api.uri('/', {'s': 'matrix'}).toString(),
        'https://www.omdbapi.com/?apikey=k&s=matrix',
      );
    });
  });
}
