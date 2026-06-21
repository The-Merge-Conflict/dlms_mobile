import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../shared/models/paged_result.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/repositories/i_media_repository.dart';
import '../sources/media_api.dart';

class MediaRepositoryImpl implements IMediaRepository {
  MediaRepositoryImpl(this._api);
  final MediaApi _api;

  @override
  Future<PagedResult<MediaItem>> getMedia({
    int page = 1,
    int pageSize = 20,
    String? itemId,
  }) async {
    try {
      final result =
          await _api.getMedia(page: page, pageSize: pageSize, itemId: itemId);
      return PagedResult<MediaItem>(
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
  Future<MediaItem> uploadMedia({
    required String filePath,
    String? itemId,
    void Function(int sent, int total)? onProgress,
  }) async {
    try {
      return await _api.uploadMedia(
        filePath: filePath,
        itemId: itemId,
        onProgress: onProgress,
      );
    } on AppException catch (e) {
      throw e.toFailure();
    } on DioException catch (e) {
      throw ServerFailure(e.message ?? 'Upload failed');
    }
  }

  @override
  Future<void> deleteMedia(String id) async {
    try {
      await _api.deleteMedia(id);
    } on AppException catch (e) {
      throw e.toFailure();
    }
  }
}
