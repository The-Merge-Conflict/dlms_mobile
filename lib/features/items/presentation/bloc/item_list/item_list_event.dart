part of 'item_list_bloc.dart';

abstract class ItemListEvent extends Equatable {
  const ItemListEvent();
  @override
  List<Object?> get props => [];
}

class ItemListStarted extends ItemListEvent {
  const ItemListStarted();
}

class ItemListRefreshed extends ItemListEvent {
  const ItemListRefreshed();
}

class ItemListLoadMore extends ItemListEvent {
  const ItemListLoadMore();
}

class ItemListSearchChanged extends ItemListEvent {
  const ItemListSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}
