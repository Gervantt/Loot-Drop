/// Safe JSON readers. CheapShark sends most numbers as STRINGS ("9.99"),
/// some as real numbers (releaseDate: 1706832000) and some fields as null or
/// missing. None of these helpers ever throws: bad input becomes a default.
library;

/// "9.99" → 9.99, 9 → 9.0, 9.5 → 9.5, null / "abc" / [] → 0.
double toDoubleSafe(dynamic v) {
  if (v is num) return v.toDouble(); // int or double from server
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

/// "86" → 86, 86 → 86, 86.7 → 86, "86.7" → 86, null / "abc" → 0.
int toIntSafe(dynamic v) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt() ?? 0;
  return 0;
}

/// Any value → trimmed text, or null when missing or blank.
String? toStringOrNull(dynamic v) {
  if (v == null) return null;
  final text = v.toString().trim();
  return text.isEmpty ? null : text;
}

/// Like [toStringOrNull] but never null.
String toStringSafe(dynamic v, [String fallback = '']) => toStringOrNull(v) ?? fallback;

/// A nested JSON object, or an empty map when it is missing / not an object.
Map<String, dynamic> toMapSafe(dynamic v) => v is Map<String, dynamic> ? v : const {};

/// A JSON array of objects. Non-object entries are skipped.
List<Map<String, dynamic>> toObjectListSafe(dynamic v) =>
    v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];
