import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../shared/models/paged_result.dart';
import '../models/media_item_model.dart';

class MediaApi {
  MediaApi(this._client);
  final ApiClient _client;

  Future<PagedResult<MediaItemModel>> getMedia({
    int page = 1,
    int pageSize = AppConstants.defaultPageSize,
    String? itemId,
  }) async {
    final res = await _client.get<dynamic>(
      ApiEndpoints.media,
      query: {
        'page': page,
        'pageSize': pageSize,
        if (itemId != null) 'itemId': itemId,
      },
    );
    return PagedResult.fromBody(
      res.data,
      MediaItemModel.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<MediaItemModel> uploadMedia({
    required String filePath,
    String? itemId,
    void Function(int sent, int total)? onProgress,
  }) async {
    final fileName = p.basename(filePath);
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      if (itemId != null) 'itemId': itemId,
    });
    final res = await _client.raw.post<dynamic>(
      ApiEndpoints.media,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
      onSendProgress: onProgress,
    );
    final body = res.data;
    final map = body is Map
        ? body.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};
    final inner = map['data'] is Map
        ? (map['data'] as Map).map((k, v) => MapEntry(k.toString(), v))
        : map;
    return MediaItemModel.fromJson(inner);
  }

  Future<void> deleteMedia(String id) async {
    await _client.delete<dynamic>(ApiEndpoints.mediaById(id));
  }
}
