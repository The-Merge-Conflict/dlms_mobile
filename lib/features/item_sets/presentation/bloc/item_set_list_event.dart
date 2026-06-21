part of 'item_set_list_bloc.dart';

abstract class ItemSetListEvent extends Equatable {
  const ItemSetListEvent();
  @override
  List<Object?> get props => [];
}

class ItemSetListStarted extends ItemSetListEvent {
  const ItemSetListStarted();
}

class ItemSetListRefreshed extends ItemSetListEvent {
  const ItemSetListRefreshed();
}

class ItemSetListLoadMore extends ItemSetListEvent {
  const ItemSetListLoadMore();
}
