import 'package:flutter/material.dart';

import '../../../../shared/models/metadata_value.dart';

/// Renders the EAV metadata values of a resource as a clean label/value list.
class MetadataTable extends StatelessWidget {
  const MetadataTable({super.key, required this.values});
  final List<MetadataValue> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final value in values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    value.displayLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value.displayValue,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: value.isLink ? theme.colorScheme.primary : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
