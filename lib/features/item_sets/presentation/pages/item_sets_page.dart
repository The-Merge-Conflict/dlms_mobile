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
import '../../domain/repositories/i_item_set_repository.dart';
import '../bloc/item_set_list_bloc.dart';
import '../widgets/item_set_card.dart';

class ItemSetsPage extends StatelessWidget {
  const ItemSetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ItemSetListBloc(sl<IItemSetRepository>())
        ..add(const ItemSetListStarted()),
      child: const _ItemSetsView(),
    );
  }
}

class _ItemSetsView extends StatelessWidget {
  const _ItemSetsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('item_sets.title'.tr())),
      body: BlocBuilder<ItemSetListBloc, ItemSetListState>(
        builder: (context, state) {
          switch (state.status) {
            case ItemSetListStatus.initial:
            case ItemSetListStatus.loading:
              return const LoadingIndicator();
            case ItemSetListStatus.failure:
              return AppErrorWidget(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => context
                    .read<ItemSetListBloc>()
                    .add(const ItemSetListStarted()),
              );
            case ItemSetListStatus.success:
              if (state.items.isEmpty) {
                return EmptyState(
                    message: 'item_sets.empty'.tr(),
                    icon: Icons.collections_bookmark_outlined);
              }
              return PaginatedListView(
                items: state.items,
                hasMore: state.hasMore,
                isLoadingMore: state.isLoadingMore,
                onLoadMore: () => context
                    .read<ItemSetListBloc>()
                    .add(const ItemSetListLoadMore()),
                onRefresh: () async => context
                    .read<ItemSetListBloc>()
                    .add(const ItemSetListRefreshed()),
                itemBuilder: (context, itemSet, _) => ItemSetCard(
                  itemSet: itemSet,
                  onTap: () => context.pushNamed(
                    AppRoutes.itemSetDetail,
                    pathParameters: {'id': itemSet.id},
                    extra: itemSet.displayTitle,
                  ),
                ),
              );
          }
        },
      ),
    );
  }
}
