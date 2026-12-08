import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/core/state/load_state.dart';
import 'package:afisha/features/bookings/booking.dart';
import 'package:afisha/features/bookings/bookings_notifier.dart';
import 'package:afisha/features/bookings/fake_bookings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeBookingsRepository fake;
  late BookingsNotifier notifier;

  setUp(() {
    fake = FakeBookingsRepository(delay: Duration.zero);
    notifier = BookingsNotifier(fake);
  });

  tearDown(() => notifier.dispose());

  test('load → Loaded with the server list', () async {
    await notifier.load();
    expect(notifier.state, isA<Loaded<List<Booking>>>());
    expect(notifier.items, hasLength(2));
  });

  test('no network → Failed(NoConnectionException)', () async {
    fake.failWith = const NoConnectionException();
    await notifier.load();
    final state = notifier.state;
    expect(state, isA<Failed<List<Booking>>>());
    expect(
      (state as Failed<List<Booking>>).error,
      isA<NoConnectionException>(),
    );
  });

  test('items are sorted by title without sorting the server list', () async {
    await notifier.load();
    final server = (notifier.state as Loaded<List<Booking>>).data;
    final serverOrder = [for (final b in server) b.movieTitle];
    final reversed = FakeBookingsRepository(
      delay: Duration.zero,
      initial: FakeBookingsRepository.seed.reversed.toList(),
    );
    final n = BookingsNotifier(reversed);
    await n.load();
    expect(
      [for (final b in n.items) b.movieTitle],
      ['Inception', 'Interstellar'],
    );
    expect(
      [for (final b in (n.state as Loaded<List<Booking>>).data) b.movieTitle],
      ['Interstellar', 'Inception'],
    );
    expect(serverOrder, ['Inception', 'Interstellar']);
    n.dispose();
  });

  test('create adds the item the server returned, with its id', () async {
    await notifier.load();
    final draft = FakeBookingsRepository.seed.first.copyWith(id: '');
    final saved = await notifier.create(draft);
    expect(saved.id, isNotEmpty);
    expect(notifier.items.where((b) => b.id == saved.id), hasLength(1));
  });

  test('delete removes the item after reading the server again', () async {
    await notifier.load();
    await notifier.delete('1');
    expect(notifier.items.map((b) => b.id), ['2']);
    expect(notifier.isDeleting('1'), isFalse);
  });

  test('a failed delete keeps the item and throws to the screen', () async {
    await notifier.load();
    fake.failWith = const ServerException(500);
    await expectLater(notifier.delete('1'), throwsA(isA<ServerException>()));
    expect(notifier.items, hasLength(2));
    expect(notifier.isDeleting('1'), isFalse);
  });
}
