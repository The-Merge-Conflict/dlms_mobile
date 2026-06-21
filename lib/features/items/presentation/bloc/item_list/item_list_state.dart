part of 'item_list_bloc.dart';

enum ItemListStatus { initial, loading, success, failure }

class ItemListState extends Equatable {
  const ItemListState({
    this.status = ItemListStatus.initial,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.search,
    this.errorMessage,
  });

  final ItemListStatus status;
  final List<Item> items;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final String? search;
  final String? errorMessage;

  ItemListState copyWith({
    ItemListStatus? status,
    List<Item>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    String? search,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ItemListState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      search: search ?? this.search,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props =>
      [status, items, page, hasMore, isLoadingMore, search, errorMessage];
}
