import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../shared/models/paged_result.dart';
import '../models/item_model.dart';

class ItemApi {
  ItemApi(this._client);
  final ApiClient _client;

  Future<PagedResult<ItemModel>> getItems({
    int page = 1,
    int pageSize = AppConstants.defaultPageSize,
    String? search,
    String? itemSetId,
  }) async {
    final res = await _client.get<dynamic>(
      ApiEndpoints.items,
      query: {
        'page': page,
        'pageSize': pageSize,
        if (search != null && search.isNotEmpty) 'search': search,
        if (itemSetId != null) 'itemSetId': itemSetId,
      },
    );
    return PagedResult.fromBody(
      res.data,
      ItemModel.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<ItemModel> getItem(String id) async {
    final res = await _client.get<dynamic>(ApiEndpoints.item(id));
    final body = res.data;
    final map = body is Map
        ? body.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};
    final inner = map['data'] is Map
        ? (map['data'] as Map).map((k, v) => MapEntry(k.toString(), v))
        : map;
    return ItemModel.fromJson(inner);
  }
}
