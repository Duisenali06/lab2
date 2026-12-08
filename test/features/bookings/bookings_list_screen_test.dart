import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/features/bookings/bookings_list_screen.dart';
import 'package:afisha/features/bookings/bookings_notifier.dart';
import 'package:afisha/features/bookings/fake_bookings_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  late FakeBookingsRepository fake;
  late BookingsNotifier notifier;

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: MaterialApp(home: BookingsListScreen(onFindMovie: () {})),
      ),
    );
    await tester.runAsync(() => notifier.load());
    await tester.pumpAndSettle();
  }

  setUp(() {
    fake = FakeBookingsRepository(delay: Duration.zero);
    notifier = BookingsNotifier(fake);
  });

  testWidgets('error state shows the message and Retry reloads', (
    tester,
  ) async {
    fake.failWith = const NoConnectionException();
    await pumpScreen(tester);
    expect(find.text('Нет подключения к интернету'), findsOneWidget);

    fake.failWith = null;
    await tester.tap(find.text('Повторить'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Inception'), findsOneWidget);
    expect(find.text('Interstellar'), findsOneWidget);
  });

  testWidgets('no bookings shows the empty state', (tester) async {
    fake = FakeBookingsRepository(delay: Duration.zero, initial: const []);
    notifier = BookingsNotifier(fake);
    await pumpScreen(tester);
    expect(find.text('К афише'), findsOneWidget);
  });

  testWidgets('delete asks first; Cancel keeps the booking', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.byTooltip('Удалить').first);
    await tester.pumpAndSettle();
    expect(find.text('Удалить бронь?'), findsOneWidget);

    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.text('Inception'), findsOneWidget);
  });
}
