import '../../../../core/error/exceptions.dart';
import '../../../../shared/models/paged_result.dart';
import '../../domain/entities/item.dart';
import '../../domain/repositories/i_item_repository.dart';
import '../sources/item_api.dart';

class ItemRepositoryImpl implements IItemRepository {
  ItemRepositoryImpl(this._api);
  final ItemApi _api;

  @override
  Future<PagedResult<Item>> getItems({
    int page = 1,
    int pageSize = 20,
    String? search,
    String? itemSetId,
  }) async {
    try {
      final result = await _api.getItems(
        page: page,
        pageSize: pageSize,
        search: search,
        itemSetId: itemSetId,
      );
      return PagedResult<Item>(
        items: result.items,
        totalCount: result.totalCount,
        page: result.page,
        pageSize: result.pageSize,
      );
    } on AppException catch (e) {
      throw e.toFailure();
    }
  }

  @override
  Future<Item> getItem(String id) async {
    try {
      return await _api.getItem(id);
    } on AppException catch (e) {
      throw e.toFailure();
    }
  }
}
