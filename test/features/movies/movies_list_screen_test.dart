import 'package:afisha/core/api/api_exception.dart';
import 'package:afisha/features/movies/fake_movies_repository.dart';
import 'package:afisha/features/movies/movie_card.dart';
import 'package:afisha/features/movies/movie_tile.dart';
import 'package:afisha/features/movies/movies_list_screen.dart';
import 'package:afisha/features/movies/movies_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  late FakeMoviesRepository fake;
  late MoviesNotifier notifier;

  Future<void> pumpScreen(WidgetTester tester, String query) async {
    fake = FakeMoviesRepository(delay: Duration.zero);
    notifier = MoviesNotifier(fake);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: MoviesListScreen()),
      ),
    );
    await tester.runAsync(() => notifier.search(query));
    await tester.pumpAndSettle();
  }

  testWidgets('error state shows the message and Retry reloads', (
    tester,
  ) async {
    await pumpScreen(tester, 'zzz'); // starts empty
    fake.failWith = const NoConnectionException();
    await tester.runAsync(() => notifier.search('matrix'));
    await tester.pumpAndSettle();

    expect(find.text('Нет подключения к интернету'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);

    fake.failWith = null;
    await tester.tap(find.text('Повторить'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('The Matrix'), findsOneWidget);
    expect(find.text('Повторить'), findsNothing);
  });

  testWidgets('server error shows the status code', (tester) async {
    await pumpScreen(tester, 'zzz');
    fake.failWith = const ServerException(503);
    await tester.runAsync(() => notifier.search('matrix'));
    await tester.pumpAndSettle();
    expect(find.text('Ошибка сервера (503)'), findsOneWidget);
  });

  testWidgets('nothing found shows the empty state with an action', (
    tester,
  ) async {
    await pumpScreen(tester, 'qwerty');
    expect(find.text('По запросу «qwerty» фильмов нет'), findsOneWidget);
    expect(find.text('Показать «star»'), findsOneWidget);
  });

  testWidgets('a list on a phone, a grid from 600 px', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpScreen(tester, 'inception');
    expect(find.byType(MovieTile), findsOneWidget);

    tester.view.physicalSize = const Size(900, 800);
    await tester.pumpAndSettle();
    expect(find.byType(MovieCard), findsOneWidget);
  });
}
