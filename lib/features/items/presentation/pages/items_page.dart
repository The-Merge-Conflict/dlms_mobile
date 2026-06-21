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
import '../../domain/repositories/i_item_repository.dart';
import '../bloc/item_list/item_list_bloc.dart';
import '../widgets/item_card.dart';

class ItemsPage extends StatelessWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ItemListBloc(sl<IItemRepository>())..add(const ItemListStarted()),
      child: const _ItemsView(),
    );
  }
}

class _ItemsView extends StatelessWidget {
  const _ItemsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('items.title'.tr())),
      body: BlocBuilder<ItemListBloc, ItemListState>(
        builder: (context, state) {
          switch (state.status) {
            case ItemListStatus.initial:
            case ItemListStatus.loading:
              return const LoadingIndicator();
            case ItemListStatus.failure:
              return AppErrorWidget(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () =>
                    context.read<ItemListBloc>().add(const ItemListStarted()),
              );
            case ItemListStatus.success:
              if (state.items.isEmpty) {
                return EmptyState(
                    message: 'items.empty'.tr(),
                    icon: Icons.library_books_outlined);
              }
              return PaginatedListView(
                items: state.items,
                hasMore: state.hasMore,
                isLoadingMore: state.isLoadingMore,
                onLoadMore: () =>
                    context.read<ItemListBloc>().add(const ItemListLoadMore()),
                onRefresh: () async {
                  context
                      .read<ItemListBloc>()
                      .add(const ItemListRefreshed());
                },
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
    );
  }
}
