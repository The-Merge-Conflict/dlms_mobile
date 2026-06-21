part of 'item_detail_bloc.dart';

abstract class ItemDetailEvent extends Equatable {
  const ItemDetailEvent();
  @override
  List<Object?> get props => [];
}

class ItemDetailRequested extends ItemDetailEvent {
  const ItemDetailRequested(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}
