import '../../../../core/error/exceptions.dart';
import '../../../../shared/models/paged_result.dart';
import '../../domain/entities/item_set.dart';
import '../../domain/repositories/i_item_set_repository.dart';
import '../sources/item_set_api.dart';

class ItemSetRepositoryImpl implements IItemSetRepository {
  ItemSetRepositoryImpl(this._api);
  final ItemSetApi _api;

  @override
  Future<PagedResult<ItemSet>> getItemSets({
    int page = 1,
    int pageSize = 20,
    String? search,
  }) async {
    try {
      final result =
          await _api.getItemSets(page: page, pageSize: pageSize, search: search);
      return PagedResult<ItemSet>(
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
  Future<ItemSet> getItemSet(String id) async {
    try {
      return await _api.getItemSet(id);
    } on AppException catch (e) {
      throw e.toFailure();
    }
  }
}
