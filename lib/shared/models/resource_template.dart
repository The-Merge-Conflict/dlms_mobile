import 'package:equatable/equatable.dart';

import 'json_helpers.dart';

/// A property slot inside a Resource Template (the TemplateProperty join).
class TemplateProperty extends Equatable {
  const TemplateProperty({
    this.propertyId,
    this.propertyTerm,
    this.label,
    this.dataType,
    this.isRequired = false,
    this.position = 0,
  });

  final String? propertyId;
  final String? propertyTerm;
  final String? label;
  final String? dataType;
  final bool isRequired;
  final int position;

  factory TemplateProperty.fromJson(Map<String, dynamic> json) {
    return TemplateProperty(
      propertyId: readString(json, ['propertyId', 'PropertyId', 'id']),
      propertyTerm: readString(json, ['propertyTerm', 'term', 'PropertyTerm']),
      label: readString(
          json, ['alternateLabel', 'label', 'propertyLabel', 'Label']),
      dataType: readString(json, ['dataType', 'type', 'DataType']),
      isRequired: json['isRequired'] == true || json['IsRequired'] == true,
      position: readInt(json, ['position', 'order', 'Position']) ?? 0,
    );
  }

  @override
  List<Object?> get props =>
      [propertyId, propertyTerm, label, dataType, isRequired, position];
}

/// A Resource Template defining which properties make up a kind of resource.
class ResourceTemplate extends Equatable {
  const ResourceTemplate({
    required this.id,
    this.label,
    this.properties = const [],
  });

  final String id;
  final String? label;
  final List<TemplateProperty> properties;

  factory ResourceTemplate.fromJson(Map<String, dynamic> json) {
    final props = readMapList(
      json,
      ['properties', 'templateProperties', 'Properties'],
    ).map(TemplateProperty.fromJson).toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    return ResourceTemplate(
      id: readString(json, ['id', 'Id', 'resourceTemplateId']) ?? '',
      label: readString(json, ['label', 'Label', 'name', 'title']),
      properties: props,
    );
  }

  @override
  List<Object?> get props => [id, label, properties];
}
