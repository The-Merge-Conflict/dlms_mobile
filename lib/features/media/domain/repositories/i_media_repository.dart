import '../../../../shared/models/paged_result.dart';
import '../entities/media_item.dart';

abstract class IMediaRepository {
  Future<PagedResult<MediaItem>> getMedia({
    int page = 1,
    int pageSize = 20,
    String? itemId,
  });

  /// Uploads a local file as media. [itemId] optionally attaches it to an item.
  Future<MediaItem> uploadMedia({
    required String filePath,
    String? itemId,
    void Function(int sent, int total)? onProgress,
  });

  Future<void> deleteMedia(String id);
}
