import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/api/http_client_factory.dart';
import 'core/env.dart';
import 'core/storage/file_json_cache.dart';
import 'core/storage/flutter_secure_store.dart';
import 'core/storage/memory_secure_store.dart';
import 'core/storage/prefs_json_cache.dart';
import 'features/account/auth_notifier.dart';
import 'features/account/auth_repository.dart';
import 'features/account/fake_auth_repository.dart';
import 'features/account/file_photo_store.dart';
import 'features/account/http_auth_repository.dart';
import 'features/account/prefs_photo_store.dart';
import 'features/account/settings_notifier.dart';
import 'features/bookings/bookings_notifier.dart';
import 'features/bookings/bookings_repository.dart';
import 'features/bookings/fake_bookings_repository.dart';
import 'features/bookings/http_bookings_repository.dart';
import 'features/movies/fake_movies_repository.dart';
import 'features/movies/http_movies_repository.dart';
import 'features/movies/movies_notifier.dart';
import 'features/movies/movies_repository.dart';

/// The composition root (R19): the only file that names an Http… class.
/// Everything the first frame needs is read here, before runApp (R20, R28).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final info = await PackageInfo.fromPlatform();

  final MoviesRepository movies;
  final BookingsRepository bookings;
  final AuthRepository auth;

  if (Env.useFakes) {
    final store = MemorySecureStore();
    movies = FakeMoviesRepository();
    bookings = FakeBookingsRepository();
    auth = FakeAuthRepository(store);
  } else {
    final store = FlutterSecureStore();
    final client = HttpClientFactory.create();
    final cache = kIsWeb ? PrefsJsonCache(prefs) : FileJsonCache();
    movies = HttpMoviesRepository(
      ApiClient(
        client,
        host: Env.omdbHost,
        defaultQuery: const {'apikey': Env.omdbKey},
      ),
      cache,
    );
    bookings = HttpBookingsRepository(
      ApiClient(
        client,
        host: Env.bookingsHost,
        basePath: Env.bookingsPath,
        store: store,
      ),
    );
    auth = HttpAuthRepository(ApiClient(client, host: Env.authHost), store);
  }

  final settings = SettingsNotifier(
    prefs,
    kIsWeb ? PrefsPhotoStore(prefs) : FilePhotoStore(prefs),
  );
  await settings.loadPhoto();
  final signedIn = await auth.isSignedIn();

  runApp(
    MultiProvider(
      providers: [
        Provider<PackageInfo>.value(value: info),
        Provider<MoviesRepository>.value(value: movies),
        Provider<BookingsRepository>.value(value: bookings),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(auth, signedIn: signedIn),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = MoviesNotifier(movies);
            unawaited(notifier.search(settings.defaultQuery));
            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = BookingsNotifier(bookings);
            unawaited(notifier.load());
            return notifier;
          },
        ),
      ],
      child: const AfishaApp(),
    ),
  );
}
