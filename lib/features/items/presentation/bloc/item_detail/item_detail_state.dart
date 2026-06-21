part of 'item_detail_bloc.dart';

enum ItemDetailStatus { initial, loading, success, failure }

class ItemDetailState extends Equatable {
  const ItemDetailState({
    this.status = ItemDetailStatus.initial,
    this.item,
    this.errorMessage,
  });

  final ItemDetailStatus status;
  final Item? item;
  final String? errorMessage;

  ItemDetailState copyWith({
    ItemDetailStatus? status,
    Item? item,
    String? errorMessage,
  }) {
    return ItemDetailState(
      status: status ?? this.status,
      item: item ?? this.item,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, item, errorMessage];
}
