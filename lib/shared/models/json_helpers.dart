/// Reusable field extractors that tolerate camelCase / PascalCase / snake_case
/// keys, since the exact JSON casing of the ASP.NET backend may vary.
String? readString(Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = json[k];
    if (v != null && v.toString().isNotEmpty) return v.toString();
  }
  return null;
}

int? readInt(Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = json[k];
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) {
      final parsed = int.tryParse(v);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

DateTime? readDate(Map<String, dynamic> json, List<String> keys) {
  final raw = readString(json, keys);
  if (raw == null) return null;
  return DateTime.tryParse(raw);
}

List<String> readStringList(Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = json[k];
    if (v is List) {
      return v.map((e) {
        if (e is Map) {
          return (e['id'] ?? e['Id'] ?? e).toString();
        }
        return e.toString();
      }).toList();
    }
  }
  return const [];
}

List<Map<String, dynamic>> readMapList(
    Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = json[k];
    if (v is List) {
      return v
          .whereType<Map>()
          .map((e) => e.map((k, val) => MapEntry(k.toString(), val)))
          .toList();
    }
  }
  return const [];
}
