import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/error/failures.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/repositories/i_item_repository.dart';

part 'item_list_event.dart';
part 'item_list_state.dart';

class ItemListBloc extends Bloc<ItemListEvent, ItemListState> {
  ItemListBloc(this._repository, {this.itemSetId})
      : super(const ItemListState()) {
    on<ItemListStarted>(_onStarted);
    on<ItemListRefreshed>(_onRefreshed);
    on<ItemListLoadMore>(_onLoadMore);
    on<ItemListSearchChanged>(_onSearchChanged);
  }

  final IItemRepository _repository;
  final String? itemSetId;

  Future<void> _load(Emitter<ItemListState> emit,
      {required int page, required bool append}) async {
    try {
      final result = await _repository.getItems(
        page: page,
        pageSize: AppConstants.defaultPageSize,
        search: state.search,
        itemSetId: itemSetId,
      );
      final items =
          append ? [...state.items, ...result.items] : result.items;
      emit(state.copyWith(
        status: ItemListStatus.success,
        items: items,
        page: result.page,
        hasMore: result.hasMore,
        isLoadingMore: false,
        clearError: true,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: append ? ItemListStatus.success : ItemListStatus.failure,
        isLoadingMore: false,
        errorMessage: f.message,
      ));
    }
  }

  Future<void> _onStarted(
      ItemListStarted event, Emitter<ItemListState> emit) async {
    emit(state.copyWith(status: ItemListStatus.loading));
    await _load(emit, page: 1, append: false);
  }

  Future<void> _onRefreshed(
      ItemListRefreshed event, Emitter<ItemListState> emit) async {
    await _load(emit, page: 1, append: false);
  }

  Future<void> _onLoadMore(
      ItemListLoadMore event, Emitter<ItemListState> emit) async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _load(emit, page: state.page + 1, append: true);
  }

  Future<void> _onSearchChanged(
      ItemListSearchChanged event, Emitter<ItemListState> emit) async {
    emit(state.copyWith(
        search: event.query, status: ItemListStatus.loading, items: []));
    await _load(emit, page: 1, append: false);
  }
}
