import '../../core/api/json_field.dart';

/// One entry of OMDb's nested "Ratings" array (R13):
/// {"Source": "Rotten Tomatoes", "Value": "87%"}.
class Rating {
  const Rating({required this.source, required this.value});

  factory Rating.fromJson(Map<String, Object?> json) => Rating(
    source: JsonField.string(json, 'Source'),
    value: JsonField.string(json, 'Value'),
  );

  final String source;
  final String value;

  Map<String, Object?> toJson() => {'Source': source, 'Value': value};

  Rating copyWith({String? source, String? value}) =>
      Rating(source: source ?? this.source, value: value ?? this.value);
}
