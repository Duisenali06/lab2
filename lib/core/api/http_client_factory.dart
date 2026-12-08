import 'package:http/http.dart' as http;

/// main.dart builds the app's one http.Client through here, so that
/// `package:http` stays inside core/api and *_repository.dart (R10).
abstract final class HttpClientFactory {
  static http.Client create() => http.Client();
}
