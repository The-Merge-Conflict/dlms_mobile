import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/item_set.dart';

class ItemSetCard extends StatelessWidget {
  const ItemSetCard({super.key, required this.itemSet, required this.onTap});
  final ItemSet itemSet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = itemSet.displayTitle.isEmpty
        ? 'item_sets.untitled'.tr()
        : itemSet.displayTitle;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor:
                    theme.colorScheme.secondary.withValues(alpha: 0.15),
                child: Icon(Icons.collections_bookmark_outlined,
                    color: theme.colorScheme.secondary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    if (itemSet.description != null &&
                        itemSet.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(itemSet.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ],
                    if (itemSet.itemCount != null) ...[
                      const SizedBox(height: 6),
                      Text('${itemSet.itemCount} · ${'nav.items'.tr()}',
                          style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary)),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
