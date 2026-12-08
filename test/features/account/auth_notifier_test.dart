import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/core/storage/memory_secure_store.dart';
import 'package:afisha/features/account/auth_notifier.dart';
import 'package:afisha/features/account/fake_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemorySecureStore store;
  late FakeAuthRepository repo;
  late AuthNotifier notifier;

  setUp(() {
    store = MemorySecureStore();
    repo = FakeAuthRepository(store, delay: Duration.zero);
    notifier = AuthNotifier(repo, signedIn: false);
  });

  tearDown(() => notifier.dispose());

  test('right password → signed in, token in secure storage', () async {
    expect(await notifier.signIn('demo', 'demo123'), isTrue);
    expect(notifier.signedIn, isTrue);
    expect(await store.readToken(), isNotNull);
  });

  test('wrong password → error, still signed out, no token', () async {
    expect(await notifier.signIn('demo', 'nope'), isFalse);
    expect(notifier.signedIn, isFalse);
    expect(notifier.error, isA<RequestException>());
    expect(await store.readToken(), isNull);
  });

  test('no network → NoConnectionException shown on the form', () async {
    repo.failWith = const NoConnectionException();
    await notifier.signIn('demo', 'demo123');
    expect(notifier.error, isA<NoConnectionException>());
  });

  test('a second tap while signing in sends nothing', () async {
    final first = notifier.signIn('demo', 'demo123');
    expect(notifier.inFlight, isTrue);
    expect(await notifier.signIn('demo', 'demo123'), isFalse);
    expect(await first, isTrue);
  });

  test('sign out deletes the token', () async {
    await notifier.signIn('demo', 'demo123');
    await notifier.signOut();
    expect(notifier.signedIn, isFalse);
    expect(await store.readToken(), isNull);
  });
}
