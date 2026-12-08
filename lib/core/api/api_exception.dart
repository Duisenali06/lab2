/// Every error the data layer can raise (R6).
///
/// The class is sealed: a `switch` over it without `default` stops compiling
/// as soon as a new subclass is added (defence task 2).
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No network, DNS failure or the 10-second timeout.
final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection']);
}

/// 401: the token is missing, expired or wrong (or a bad OMDb key).
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

/// 404: the resource does not exist.
final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

/// Any other 4xx: the request itself is wrong.
final class RequestException extends ApiException {
  const RequestException(this.statusCode, [super.message = 'Bad request']);

  final int statusCode;
}

/// 5xx: the server failed.
final class ServerException extends ApiException {
  const ServerException(this.statusCode, [super.message = 'Server error']);

  final int statusCode;
}

/// The answer arrived but is not what we expected:
/// not JSON, a wrong type in a field, or an unexpected status code.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
