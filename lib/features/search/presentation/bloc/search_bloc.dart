import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../items/domain/entities/item.dart';
import '../../../items/domain/repositories/i_item_repository.dart';

part 'search_event.dart';
part 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository) : super(const SearchState()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchLoadMore>(_onLoadMore);
  }

  final IItemRepository _repository;
  Timer? _debounce;

  Future<void> _onQueryChanged(
      SearchQueryChanged event, Emitter<SearchState> emit) async {
    final query = event.query.trim();
    // Manual debounce so we don't add extra package dependencies.
    _debounce?.cancel();
    final completer = Completer<void>();
    _debounce = Timer(const Duration(milliseconds: 350), completer.complete);
    await completer.future;

    if (query.isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(state.copyWith(
        status: SearchStatus.loading, query: query, clearError: true));
    try {
      final result = await _repository.getItems(
        page: 1,
        pageSize: AppConstants.defaultPageSize,
        search: query,
      );
      emit(state.copyWith(
        status: SearchStatus.success,
        items: result.items,
        page: 1,
        hasMore: result.hasMore,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
          status: SearchStatus.failure, errorMessage: f.message));
    }
  }

  Future<void> _onLoadMore(
      SearchLoadMore event, Emitter<SearchState> emit) async {
    if (!state.hasMore || state.isLoadingMore || state.query.isEmpty) return;
    emit(state.copyWith(isLoadingMore: true));
    final nextPage = state.page + 1;
    try {
      final result = await _repository.getItems(
        page: nextPage,
        pageSize: AppConstants.defaultPageSize,
        search: state.query,
      );
      emit(state.copyWith(
        items: [...state.items, ...result.items],
        page: nextPage,
        hasMore: result.hasMore,
        isLoadingMore: false,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(isLoadingMore: false, errorMessage: f.message));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
