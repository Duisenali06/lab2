/// The only file that reads `--dart-define` values (R41).
///
/// Run with: flutter run --dart-define-from-file=env/dev.json
abstract final class Env {
  /// dev / prod — shown on the About screen.
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// true → the whole app runs on Fake… repositories, no network (R19).
  static const useFakes = bool.fromEnvironment('USE_FAKES');

  /// OMDb key from omdbapi.com. Never commit it: env/dev.json is gitignored.
  static const omdbKey = String.fromEnvironment('OMDB_KEY');

  /// The public catalogue API.
  static const omdbHost = 'www.omdbapi.com';

  /// MockAPI project host, e.g. 6789abcd.mockapi.io (no https://).
  static const bookingsHost = String.fromEnvironment('BOOKINGS_HOST');

  /// MockAPI path prefix, usually /api/v1.
  static const bookingsPath = String.fromEnvironment(
    'BOOKINGS_PATH',
    defaultValue: '/api/v1',
  );

  /// dummyjson gives a real JWT on /auth/login.
  static const authHost = 'dummyjson.com';
}
