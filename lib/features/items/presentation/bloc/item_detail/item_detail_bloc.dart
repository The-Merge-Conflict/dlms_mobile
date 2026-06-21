import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/repositories/i_item_repository.dart';

part 'item_detail_event.dart';
part 'item_detail_state.dart';

class ItemDetailBloc extends Bloc<ItemDetailEvent, ItemDetailState> {
  ItemDetailBloc(this._repository) : super(const ItemDetailState()) {
    on<ItemDetailRequested>(_onRequested);
  }

  final IItemRepository _repository;

  Future<void> _onRequested(
      ItemDetailRequested event, Emitter<ItemDetailState> emit) async {
    emit(state.copyWith(status: ItemDetailStatus.loading));
    try {
      final item = await _repository.getItem(event.id);
      emit(state.copyWith(status: ItemDetailStatus.success, item: item));
    } on Failure catch (f) {
      emit(state.copyWith(
          status: ItemDetailStatus.failure, errorMessage: f.message));
    }
  }
}
