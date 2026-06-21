/// Helpers for tolerant JSON parsing across slightly different backend shapes.
///
/// The DLMS API may return either a bare list or a paginated envelope
/// (`items`/`data`/`results`). These helpers normalize both.
class JsonParser {
  JsonParser._();

  /// Extracts a list of maps from a dynamic response body.
  static List<Map<String, dynamic>> asList(dynamic body) {
    if (body is List) {
      return body.whereType<Map>().map(_cast).toList();
    }
    if (body is Map<String, dynamic>) {
      for (final key in ['items', 'data', 'results', 'value']) {
        final inner = body[key];
        if (inner is List) {
          return inner.whereType<Map>().map(_cast).toList();
        }
      }
    }
    return const [];
  }

  /// Extracts the total count from a paginated envelope, when present.
  static int? totalCount(dynamic body) {
    if (body is Map<String, dynamic>) {
      for (final key in ['totalCount', 'total', 'count', 'totalItems']) {
        final v = body[key];
        if (v is int) return v;
        if (v is num) return v.toInt();
      }
    }
    return null;
  }

  static Map<String, dynamic> asMap(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body['data'] is Map<String, dynamic>) {
        return body['data'] as Map<String, dynamic>;
      }
      return body;
    }
    return const {};
  }

  static Map<String, dynamic> _cast(dynamic e) =>
      (e as Map).map((k, v) => MapEntry(k.toString(), v));
}
