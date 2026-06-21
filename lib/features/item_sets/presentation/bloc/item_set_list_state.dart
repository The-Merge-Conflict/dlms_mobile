part of 'item_set_list_bloc.dart';

enum ItemSetListStatus { initial, loading, success, failure }

class ItemSetListState extends Equatable {
  const ItemSetListState({
    this.status = ItemSetListStatus.initial,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final ItemSetListStatus status;
  final List<ItemSet> items;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final String? errorMessage;

  ItemSetListState copyWith({
    ItemSetListStatus? status,
    List<ItemSet>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ItemSetListState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props =>
      [status, items, page, hasMore, isLoadingMore, errorMessage];
}
