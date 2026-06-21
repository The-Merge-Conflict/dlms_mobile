import '../../../../shared/models/json_helpers.dart';
import '../../../../shared/models/metadata_value.dart';
import '../../domain/entities/item_set.dart';

class ItemSetModel extends ItemSet {
  const ItemSetModel({
    required super.id,
    super.title,
    super.description,
    super.ownerId,
    super.itemCount,
    super.createdAt,
    super.values,
  });

  factory ItemSetModel.fromJson(Map<String, dynamic> json) {
    final values = readMapList(
      json,
      ['values', 'metadata', 'Values'],
    ).map(MetadataValue.fromJson).toList();

    String? title = readString(json, ['title', 'Title', 'name', 'label']);
    title ??= _fromValues(values, ['title']);
    final description =
        readString(json, ['description', 'Description', 'comment']) ??
            _fromValues(values, ['description', 'abstract']);

    return ItemSetModel(
      id: readString(json, ['id', 'Id', 'resourceId']) ?? '',
      title: title,
      description: description,
      ownerId: readString(json, ['ownerId', 'OwnerId', 'owner']),
      itemCount: readInt(
          json, ['itemCount', 'count', 'itemsCount', 'memberCount']),
      createdAt: readDate(json, ['createdAt', 'created', 'CreatedAt']),
      values: values,
    );
  }

  static String? _fromValues(List<MetadataValue> values, List<String> needles) {
    for (final v in values) {
      final term = v.propertyTerm?.toLowerCase() ?? '';
      final label = v.propertyLabel?.toLowerCase() ?? '';
      if (needles.any((n) => term.contains(n) || label.contains(n))) {
        final value = v.displayValue;
        if (value != '—') return value;
      }
    }
    return null;
  }
}
