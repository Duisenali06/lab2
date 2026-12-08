/// Thrown by [JsonField] when a field is missing or has the wrong type.
///
/// Repositories turn it into a BadResponseException that names the resource
/// and the field (R15).
class JsonFieldException implements Exception {
  const JsonFieldException(this.field, this.expected, this.actual);

  final String field;
  final String expected;
  final Object? actual;

  @override
  String toString() =>
      'field "$field": expected $expected, got ${actual.runtimeType} ($actual)';
}
