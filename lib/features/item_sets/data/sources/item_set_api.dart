import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../shared/models/paged_result.dart';
import '../models/item_set_model.dart';

class ItemSetApi {
  ItemSetApi(this._client);
  final ApiClient _client;

  Future<PagedResult<ItemSetModel>> getItemSets({
    int page = 1,
    int pageSize = AppConstants.defaultPageSize,
    String? search,
  }) async {
    final res = await _client.get<dynamic>(
      ApiEndpoints.itemSets,
      query: {
        'page': page,
        'pageSize': pageSize,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return PagedResult.fromBody(
      res.data,
      ItemSetModel.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<ItemSetModel> getItemSet(String id) async {
    final res = await _client.get<dynamic>(ApiEndpoints.itemSet(id));
    final body = res.data;
    final map = body is Map
        ? body.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};
    final inner = map['data'] is Map
        ? (map['data'] as Map).map((k, v) => MapEntry(k.toString(), v))
        : map;
    return ItemSetModel.fromJson(inner);
  }
}
