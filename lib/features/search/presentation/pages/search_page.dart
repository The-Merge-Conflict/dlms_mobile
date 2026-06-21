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
import '../../../items/presentation/widgets/item_card.dart';
import '../bloc/search_bloc.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(sl<IItemRepository>()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'search.hint'.tr(),
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                context.read<SearchBloc>().add(const SearchQueryChanged(''));
              },
            ),
          ),
          onChanged: (value) =>
              context.read<SearchBloc>().add(SearchQueryChanged(value)),
        ),
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          switch (state.status) {
            case SearchStatus.idle:
              return EmptyState(
                  message: 'search.start'.tr(), icon: Icons.search);
            case SearchStatus.loading:
              return const LoadingIndicator();
            case SearchStatus.failure:
              return AppErrorWidget(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => context
                    .read<SearchBloc>()
                    .add(SearchQueryChanged(state.query)),
              );
            case SearchStatus.success:
              if (state.items.isEmpty) {
                return EmptyState(message: 'search.empty'.tr());
              }
              return PaginatedListView(
                items: state.items,
                hasMore: state.hasMore,
                isLoadingMore: state.isLoadingMore,
                onLoadMore: () =>
                    context.read<SearchBloc>().add(const SearchLoadMore()),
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
