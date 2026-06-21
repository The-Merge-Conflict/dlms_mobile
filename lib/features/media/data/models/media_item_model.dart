import '../../../../shared/models/json_helpers.dart';
import '../../domain/entities/media_item.dart';

class MediaItemModel extends MediaItem {
  const MediaItemModel({
    required super.id,
    super.fileName,
    super.mediaType,
    super.url,
    super.thumbnailUrl,
    super.itemId,
    super.size,
    super.createdAt,
  });

  factory MediaItemModel.fromJson(Map<String, dynamic> json) {
    return MediaItemModel(
      id: readString(json, ['id', 'Id', 'mediaId']) ?? '',
      fileName: readString(
          json, ['fileName', 'filename', 'name', 'originalName', 'FileName']),
      mediaType: readString(
          json, ['mediaType', 'mimeType', 'contentType', 'type', 'MediaType']),
      url: readString(json,
          ['url', 'fileUrl', 'storageUrl', 'originalUrl', 'path', 'Url']),
      thumbnailUrl: readString(
          json, ['thumbnailUrl', 'thumbnail', 'thumbUrl', 'ThumbnailUrl']),
      itemId: readString(json, ['itemId', 'ItemId', 'resourceId']),
      size: readInt(json, ['size', 'fileSize', 'bytes', 'Size']),
      createdAt: readDate(json, ['createdAt', 'created', 'CreatedAt']),
    );
  }
}
