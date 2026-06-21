import 'package:equatable/equatable.dart';

/// A single EAV metadata value attached to a resource.
///
/// Mirrors the backend VALUE table: a row links a Resource to a Property
/// and stores the content in one of ValueText / ValueUri / ValueResourceId.
class MetadataValue extends Equatable {
  const MetadataValue({
    this.propertyId,
    this.propertyTerm,
    this.propertyLabel,
    this.type,
    this.text,
    this.uri,
    this.valueResourceId,
  });

  final String? propertyId;
  final String? propertyTerm; // e.g. "dcterms:title"
  final String? propertyLabel; // human label e.g. "Title"
  final String? type; // literal | uri | resource
  final String? text;
  final String? uri;
  final String? valueResourceId;

  /// Best-effort label for display (falls back to term, then property id).
  String get displayLabel =>
      propertyLabel?.trim().isNotEmpty == true
          ? propertyLabel!
          : (propertyTerm ?? propertyId ?? 'Field');

  /// Best-effort display value across the three EAV storage columns.
  String get displayValue {
    if (text != null && text!.trim().isNotEmpty) return text!;
    if (uri != null && uri!.trim().isNotEmpty) return uri!;
    if (valueResourceId != null && valueResourceId!.trim().isNotEmpty) {
      return '#$valueResourceId';
    }
    return '—';
  }

  bool get isLink => (uri != null && uri!.trim().isNotEmpty);

  factory MetadataValue.fromJson(Map<String, dynamic> json) {
    String? str(List<String> keys) {
      for (final k in keys) {
        final v = json[k];
        if (v != null) return v.toString();
      }
      return null;
    }

    return MetadataValue(
      propertyId: str(['propertyId', 'property_id', 'PropertyId']),
      propertyTerm: str(['propertyTerm', 'term', 'property', 'PropertyTerm']),
      propertyLabel:
          str(['propertyLabel', 'label', 'alternateLabel', 'PropertyLabel']),
      type: str(['type', 'valueType', 'Type']),
      text: str(['valueText', 'text', 'value', '@value', 'ValueText']),
      uri: str(['valueUri', 'uri', '@id', 'ValueUri']),
      valueResourceId: str(
          ['valueResourceId', 'resourceId', 'value_resource_id', 'ValueResourceId']),
    );
  }

  @override
  List<Object?> get props =>
      [propertyId, propertyTerm, propertyLabel, type, text, uri, valueResourceId];
}
