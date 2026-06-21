import 'package:equatable/equatable.dart';

/// A Media resource (file attached to / describing an item).
class MediaItem extends Equatable {
  const MediaItem({
    required this.id,
    this.fileName,
    this.mediaType,
    this.url,
    this.thumbnailUrl,
    this.itemId,
    this.size,
    this.createdAt,
  });

  final String id;
  final String? fileName;
  final String? mediaType; // MIME type
  final String? url;
  final String? thumbnailUrl;
  final String? itemId;
  final int? size;
  final DateTime? createdAt;

  bool get isImage =>
      (mediaType?.startsWith('image/') ?? false) ||
      _hasImageExtension(fileName) ||
      _hasImageExtension(url);

  String get displayName =>
      (fileName != null && fileName!.isNotEmpty) ? fileName! : id;

  String? get previewUrl =>
      (thumbnailUrl != null && thumbnailUrl!.isNotEmpty) ? thumbnailUrl : url;

  static bool _hasImageExtension(String? value) {
    if (value == null) return false;
    final lower = value.toLowerCase();
    return ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp']
        .any(lower.endsWith);
  }

  @override
  List<Object?> get props =>
      [id, fileName, mediaType, url, thumbnailUrl, itemId, size];
}
