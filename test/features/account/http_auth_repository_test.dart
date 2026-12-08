import 'dart:convert';

import 'package:afisha/core/api/api_client.dart';
import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/core/storage/memory_secure_store.dart';
import 'package:afisha/features/account/http_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late MemorySecureStore store;
  late List<http.Request> sent;

  HttpAuthRepository repo(int status, Object body) {
    sent = [];
    return HttpAuthRepository(
      ApiClient(
        MockClient((request) async {
          sent.add(request);
          return http.Response(jsonEncode(body), status);
        }),
        host: 'dummyjson.com',
      ),
      store,
    );
  }

  setUp(() => store = MemorySecureStore());

  test('200 → the token goes straight into secure storage', () async {
    final r = repo(200, {'accessToken': 'jwt-123', 'username': 'emilys'});
    await r.signIn(username: 'emilys', password: 'pw');
    expect(await store.readToken(), 'jwt-123');
    expect(await r.isSignedIn(), isTrue);
    expect(sent.single.url.path, '/auth/login');
    final body = jsonDecode(sent.single.body) as Map<String, Object?>;
    expect(body['username'], 'emilys');
  });

  test('400 → "wrong login or password", nothing stored', () async {
    final r = repo(400, {'message': 'Invalid credentials'});
    await expectLater(
      r.signIn(username: 'x', password: 'y'),
      throwsA(
        isA<RequestException>().having(
          (e) => e.message,
          'message',
          'Неверный логин или пароль',
        ),
      ),
    );
    expect(await store.readToken(), isNull);
  });

  test('no accessToken in the answer → BadResponseException', () async {
    final r = repo(200, {'username': 'emilys'});
    await expectLater(
      r.signIn(username: 'emilys', password: 'pw'),
      throwsA(isA<BadResponseException>()),
    );
  });
}
