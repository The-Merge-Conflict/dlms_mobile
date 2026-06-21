import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/item_set.dart';
import '../../domain/repositories/i_item_set_repository.dart';

part 'item_set_list_event.dart';
part 'item_set_list_state.dart';

class ItemSetListBloc extends Bloc<ItemSetListEvent, ItemSetListState> {
  ItemSetListBloc(this._repository) : super(const ItemSetListState()) {
    on<ItemSetListStarted>(_onStarted);
    on<ItemSetListRefreshed>(_onRefreshed);
    on<ItemSetListLoadMore>(_onLoadMore);
  }

  final IItemSetRepository _repository;

  Future<void> _load(Emitter<ItemSetListState> emit,
      {required int page, required bool append}) async {
    try {
      final result = await _repository.getItemSets(
        page: page,
        pageSize: AppConstants.defaultPageSize,
      );
      final items =
          append ? [...state.items, ...result.items] : result.items;
      emit(state.copyWith(
        status: ItemSetListStatus.success,
        items: items,
        page: result.page,
        hasMore: result.hasMore,
        isLoadingMore: false,
        clearError: true,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: append
            ? ItemSetListStatus.success
            : ItemSetListStatus.failure,
        isLoadingMore: false,
        errorMessage: f.message,
      ));
    }
  }

  Future<void> _onStarted(
      ItemSetListStarted event, Emitter<ItemSetListState> emit) async {
    emit(state.copyWith(status: ItemSetListStatus.loading));
    await _load(emit, page: 1, append: false);
  }

  Future<void> _onRefreshed(
          ItemSetListRefreshed event, Emitter<ItemSetListState> emit) =>
      _load(emit, page: 1, append: false);

  Future<void> _onLoadMore(
      ItemSetListLoadMore event, Emitter<ItemSetListState> emit) async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _load(emit, page: state.page + 1, append: true);
  }
}
