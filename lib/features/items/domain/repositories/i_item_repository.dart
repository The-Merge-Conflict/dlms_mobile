import '../../../../shared/models/paged_result.dart';
import '../entities/item.dart';

abstract class IItemRepository {
  Future<PagedResult<Item>> getItems({
    int page = 1,
    int pageSize = 20,
    String? search,
    String? itemSetId,
  });

  Future<Item> getItem(String id);
}
