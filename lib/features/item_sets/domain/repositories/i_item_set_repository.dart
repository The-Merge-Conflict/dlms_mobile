import '../../../../shared/models/paged_result.dart';
import '../entities/item_set.dart';

abstract class IItemSetRepository {
  Future<PagedResult<ItemSet>> getItemSets({
    int page = 1,
    int pageSize = 20,
    String? search,
  });

  Future<ItemSet> getItemSet(String id);
}
