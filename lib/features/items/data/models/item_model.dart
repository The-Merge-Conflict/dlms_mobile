import '../../../../shared/models/json_helpers.dart';
import '../../../../shared/models/metadata_value.dart';
import '../../domain/entities/item.dart';

/// Maps the backend Item resource (with EAV values) to the [Item] entity.
class ItemModel extends Item {
  const ItemModel({
    required super.id,
    super.title,
    super.resourceTemplateId,
    super.resourceTemplateLabel,
    super.ownerId,
    super.thumbnailUrl,
    super.createdAt,
    super.modifiedAt,
    super.values,
    super.mediaIds,
    super.itemSetIds,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    final values = readMapList(
      json,
      ['values', 'metadata', 'Values', 'metadataValues'],
    ).map(MetadataValue.fromJson).toList();

    // Derive a title: explicit field, else dcterms:title metadata value.
    String? title = readString(json, ['title', 'Title', 'displayTitle', 'name']);
    title ??= _titleFromValues(values);

    return ItemModel(
      id: readString(json, ['id', 'Id', 'resourceId']) ?? '',
      title: title,
      resourceTemplateId:
          readString(json, ['resourceTemplateId', 'ResourceTemplateId', 'templateId']),
      resourceTemplateLabel: readString(
          json, ['resourceTemplateLabel', 'templateLabel', 'resourceClass']),
      ownerId: readString(json, ['ownerId', 'OwnerId', 'owner']),
      thumbnailUrl: readString(json,
          ['thumbnailUrl', 'thumbnail', 'primaryMediaUrl', 'imageUrl', 'ThumbnailUrl']),
      createdAt: readDate(json, ['createdAt', 'created', 'CreatedAt']),
      modifiedAt: readDate(json, ['modifiedAt', 'modified', 'ModifiedAt', 'updatedAt']),
      values: values,
      mediaIds: readStringList(json, ['mediaIds', 'media', 'Media', 'mediaItems']),
      itemSetIds:
          readStringList(json, ['itemSetIds', 'itemSets', 'ItemSets', 'collections']),
    );
  }

  static String? _titleFromValues(List<MetadataValue> values) {
    for (final v in values) {
      final term = v.propertyTerm?.toLowerCase() ?? '';
      final label = v.propertyLabel?.toLowerCase() ?? '';
      if (term.contains('title') || label == 'title') {
        final value = v.displayValue;
        if (value != '—') return value;
      }
    }
    return null;
  }
}
