import '../../core/api/json_field.dart';
import '../../core/api/json_field_exception.dart';

/// OMDb sends everything as strings and "N/A" for a missing value:
/// "imdbRating": "8.8", "Runtime": "148 min", "imdbVotes": "2,345,678".
/// These readers turn that into proper Dart types, or null.
abstract final class OmdbValue {
  static const missing = 'N/A';

  static String? text(Map<String, Object?> json, String field) {
    final value = JsonField.stringOrNull(json, field);
    if (value == null || value == missing || value.isEmpty) return null;
    return value;
  }

  /// "148 min" → 148, "2,345,678" → 2345678.
  static int? integer(Map<String, Object?> json, String field) {
    final value = text(json, field);
    if (value == null) return null;
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(digits);
    if (parsed != null) return parsed;
    throw JsonFieldException(field, 'number as text', value);
  }

  /// "8.8" → 8.8, "7.5/10" → 7.5.
  static double? decimal(Map<String, Object?> json, String field) {
    final value = text(json, field);
    if (value == null) return null;
    final match = RegExp(r'\d+(\.\d+)?').firstMatch(value);
    final parsed = match == null ? null : double.tryParse(match.group(0) ?? '');
    if (parsed != null) return parsed;
    throw JsonFieldException(field, 'decimal as text', value);
  }

  /// "Drama, Sci-Fi" → ["Drama", "Sci-Fi"].
  static List<String> list(Map<String, Object?> json, String field) {
    final value = text(json, field);
    if (value == null) return const [];
    return [
      for (final part in value.split(','))
        if (part.trim().isNotEmpty) part.trim(),
    ];
  }

  static const _months = {
    'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6, //
    'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12,
  };

  /// "16 Jul 2010" → DateTime(2010, 7, 16).
  static DateTime? date(Map<String, Object?> json, String field) {
    final value = text(json, field);
    if (value == null) return null;
    final parts = value.split(' ');
    final day = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
    final month = parts.length > 1 ? _months[parts[1]] : null;
    final year = parts.length > 2 ? int.tryParse(parts[2]) : null;
    if (day == null || month == null || year == null) {
      throw JsonFieldException(field, 'date like "16 Jul 2010"', value);
    }
    return DateTime(year, month, day);
  }

  /// The reverse of [date], for toJson.
  static String formatDate(DateTime date) {
    final month = _months.keys.elementAt(date.month - 1);
    final day = date.day.toString().padLeft(2, '0');
    return '$day $month ${date.year}';
  }
}
