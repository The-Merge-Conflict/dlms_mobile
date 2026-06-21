import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../../shared/widgets/paginated_list_view.dart';
import '../../../items/domain/repositories/i_item_repository.dart';
import '../../../items/presentation/bloc/item_list/item_list_bloc.dart';
import '../../../items/presentation/widgets/item_card.dart';

/// Shows the items contained in a given collection by reusing [ItemListBloc]
/// scoped to a specific itemSetId.
class ItemSetDetailPage extends StatelessWidget {
  const ItemSetDetailPage({super.key, required this.itemSetId, this.title});
  final String itemSetId;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ItemListBloc(sl<IItemRepository>(), itemSetId: itemSetId)
        ..add(const ItemListStarted()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            (title != null && title!.isNotEmpty)
                ? title!
                : 'item_sets.detail'.tr(),
          ),
        ),
        body: BlocBuilder<ItemListBloc, ItemListState>(
          builder: (context, state) {
            switch (state.status) {
              case ItemListStatus.initial:
              case ItemListStatus.loading:
                return const LoadingIndicator();
              case ItemListStatus.failure:
                return AppErrorWidget(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => context
                      .read<ItemListBloc>()
                      .add(const ItemListStarted()),
                );
              case ItemListStatus.success:
                if (state.items.isEmpty) {
                  return EmptyState(message: 'items.empty'.tr());
                }
                return PaginatedListView(
                  items: state.items,
                  hasMore: state.hasMore,
                  isLoadingMore: state.isLoadingMore,
                  onLoadMore: () => context
                      .read<ItemListBloc>()
                      .add(const ItemListLoadMore()),
                  itemBuilder: (context, item, _) => ItemCard(
                    item: item,
                    onTap: () => context.pushNamed(
                      AppRoutes.itemDetail,
                      pathParameters: {'id': item.id},
                    ),
                  ),
                );
            }
          },
        ),
      ),
    );
  }
}
