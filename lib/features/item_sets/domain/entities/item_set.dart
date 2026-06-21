import 'package:equatable/equatable.dart';

import '../../../../shared/models/metadata_value.dart';

/// An ItemSet (collection) resource in the EAV model.
class ItemSet extends Equatable {
  const ItemSet({
    required this.id,
    this.title,
    this.description,
    this.ownerId,
    this.itemCount,
    this.createdAt,
    this.values = const [],
  });

  final String id;
  final String? title;
  final String? description;
  final String? ownerId;
  final int? itemCount;
  final DateTime? createdAt;
  final List<MetadataValue> values;

  String get displayTitle =>
      (title != null && title!.trim().isNotEmpty) ? title!.trim() : '';

  @override
  List<Object?> get props => [id, title, description, itemCount, values];
}
