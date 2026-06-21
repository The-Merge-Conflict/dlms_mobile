import '../../core/network/json_parser.dart';

/// Generic pagination envelope normalized from the backend response.
class PagedResult<T> {
  const PagedResult({
    required this.items,
    this.totalCount,
    this.page = 1,
    this.pageSize = 20,
  });

  final List<T> items;
  final int? totalCount;
  final int page;
  final int pageSize;

  bool get hasMore {
    if (totalCount == null) return items.length >= pageSize;
    return page * pageSize < totalCount!;
  }

  factory PagedResult.fromBody(
    dynamic body,
    T Function(Map<String, dynamic>) fromJson, {
    int page = 1,
    int pageSize = 20,
  }) {
    final list = JsonParser.asList(body).map(fromJson).toList();
    return PagedResult<T>(
      items: list,
      totalCount: JsonParser.totalCount(body),
      page: page,
      pageSize: pageSize,
    );
  }
}
