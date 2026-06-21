import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../domain/entities/item.dart';
import '../../domain/repositories/i_item_repository.dart';
import '../bloc/item_detail/item_detail_bloc.dart';
import '../widgets/metadata_table.dart';

class ItemDetailPage extends StatelessWidget {
  const ItemDetailPage({super.key, required this.itemId});
  final String itemId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ItemDetailBloc(sl<IItemRepository>())
        ..add(ItemDetailRequested(itemId)),
      child: Scaffold(
        appBar: AppBar(title: Text('items.detail'.tr())),
        body: BlocBuilder<ItemDetailBloc, ItemDetailState>(
          builder: (context, state) {
            switch (state.status) {
              case ItemDetailStatus.initial:
              case ItemDetailStatus.loading:
                return const LoadingIndicator();
              case ItemDetailStatus.failure:
                return AppErrorWidget(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => context
                      .read<ItemDetailBloc>()
                      .add(ItemDetailRequested(itemId)),
                );
              case ItemDetailStatus.success:
                return _DetailBody(item: state.item!);
            }
          },
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.item});
  final Item item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title =
        item.displayTitle.isEmpty ? 'items.untitled'.tr() : item.displayTitle;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (item.thumbnailUrl != null && item.thumbnailUrl!.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: item.thumbnailUrl!,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        const SizedBox(height: 16),
        Text(title,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold)),
        if (item.resourceTemplateLabel != null) ...[
          const SizedBox(height: 6),
          Chip(label: Text(item.resourceTemplateLabel!)),
        ],
        const SizedBox(height: 20),
        if (item.values.isNotEmpty) ...[
          Text('items.metadata'.tr(),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const Divider(height: 20),
          MetadataTable(values: item.values),
        ],
        if (item.mediaIds.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('items.media'.tr(),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const Divider(height: 20),
          Text('${item.mediaIds.length}',
              style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}
