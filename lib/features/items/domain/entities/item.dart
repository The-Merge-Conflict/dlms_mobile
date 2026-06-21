import 'package:equatable/equatable.dart';

import '../../../../shared/models/metadata_value.dart';

/// A library Item (a kind of Resource in the EAV model).
class Item extends Equatable {
  const Item({
    required this.id,
    this.title,
    this.resourceTemplateId,
    this.resourceTemplateLabel,
    this.ownerId,
    this.thumbnailUrl,
    this.createdAt,
    this.modifiedAt,
    this.values = const [],
    this.mediaIds = const [],
    this.itemSetIds = const [],
  });

  final String id;
  final String? title;
  final String? resourceTemplateId;
  final String? resourceTemplateLabel;
  final String? ownerId;
  final String? thumbnailUrl;
  final DateTime? createdAt;
  final DateTime? modifiedAt;
  final List<MetadataValue> values;
  final List<String> mediaIds;
  final List<String> itemSetIds;

  String get displayTitle =>
      (title != null && title!.trim().isNotEmpty) ? title!.trim() : '';

  bool get hasMedia => mediaIds.isNotEmpty || thumbnailUrl != null;

  @override
  List<Object?> get props => [id, title, resourceTemplateId, values, mediaIds];
}
