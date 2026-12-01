import 'package:decimal/decimal.dart';

/// Leitura defensiva de JSON: tipo inesperado vira [FormatException].
class JsonReader {
  JsonReader._(this._map);

  factory JsonReader.of(Object? json) {
    if (json is! Map<String, Object?>) throw const FormatException('objeto');
    return JsonReader._(json);
  }

  static final _hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

  final Map<String, Object?> _map;

  Object? value(String key) => _map[key];

  String string(String key, {int maxLength = 200}) {
    final value = optionalString(key, maxLength: maxLength);
    if (value == null) throw FormatException(key);
    return value;
  }

  String? optionalString(String key, {int maxLength = 200}) {
    final value = _map[key];
    if (value == null) return null;
    if (value is! String || value.trim().isEmpty || value.length > maxLength) {
      throw FormatException(key);
    }
    return value.trim();
  }

  int nonNegativeInt(String key) {
    final value = integer(key);
    if (value < 0) throw FormatException(key);
    return value;
  }

  int integer(String key) {
    final value = _map[key];
    if (value is! int) throw FormatException(key);
    return value;
  }

  DateTime utc(String key) {
    final raw = string(key, maxLength: 40);
    if (!_hasZone.hasMatch(raw)) throw FormatException(key);
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) throw FormatException(key);
    return parsed.toUtc();
  }

  List<Object?> list(String key) {
    final value = _map[key];
    if (value is! List<Object?>) throw FormatException(key);
    return value;
  }

  Decimal positiveDecimal(String key) => decimalOf(_map[key], positive: true);

  Decimal? optionalDecimal(String key) {
    final value = _map[key];
    return value == null ? null : decimalOf(value);
  }

  /// Aceita número ou texto; o `double` do JSON não sai daqui.
  static Decimal decimalOf(Object? value, {bool positive = false}) {
    final parsed = switch (value) {
      final num number when number.isFinite => Decimal.tryParse('$number'),
      final String text when text.length <= 60 => Decimal.tryParse(text),
      _ => null,
    };
    if (parsed == null || (positive && parsed <= Decimal.zero)) {
      throw const FormatException('decimal');
    }
    return parsed;
  }
}
