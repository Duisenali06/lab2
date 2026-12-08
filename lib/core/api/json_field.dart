import 'json_field_exception.dart';

/// Typed reads from a decoded JSON object, used by every fromJson (R14).
///
/// Never uses `!` and never `as` on a value it has not checked: a wrong type
/// becomes a [JsonFieldException] that names the field.
abstract final class JsonField {
  static String string(Map<String, Object?> json, String field) {
    final value = json[field];
    if (value is String) return value;
    throw JsonFieldException(field, 'String', value);
  }

  static String? stringOrNull(Map<String, Object?> json, String field) {
    final value = json[field];
    if (value is String?) return value;
    throw JsonFieldException(field, 'String?', value);
  }

  /// JSON numbers arrive as int or double: read as num, convert after.
  static num number(Map<String, Object?> json, String field) {
    final value = json[field];
    if (value is num) return value;
    throw JsonFieldException(field, 'num', value);
  }

  static DateTime date(Map<String, Object?> json, String field) {
    final value = string(json, field);
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
    throw JsonFieldException(field, 'ISO-8601 date', value);
  }

  static Map<String, Object?> object(Map<String, Object?> json, String field) {
    final value = json[field];
    if (value is Map<String, Object?>) return value;
    throw JsonFieldException(field, 'object', value);
  }

  /// A list of objects; a missing list is read as empty.
  static List<Map<String, Object?>> objectList(
    Map<String, Object?> json,
    String field,
  ) {
    final value = json[field];
    if (value == null) return const [];
    if (value is! List<Object?>) {
      throw JsonFieldException(field, 'list', value);
    }
    return [
      for (final item in value)
        if (item is Map<String, Object?>)
          item
        else
          throw JsonFieldException('$field[]', 'object', item),
    ];
  }
}
