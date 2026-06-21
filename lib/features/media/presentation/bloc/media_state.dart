part of 'media_bloc.dart';

enum MediaStatus { initial, loading, success, failure }

enum UploadStatus { idle, uploading, success, failure }

class MediaState extends Equatable {
  const MediaState({
    this.status = MediaStatus.initial,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.uploadStatus = UploadStatus.idle,
    this.uploadProgress = 0,
    this.errorMessage,
  });

  final MediaStatus status;
  final List<MediaItem> items;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final UploadStatus uploadStatus;
  final double uploadProgress;
  final String? errorMessage;

  MediaState copyWith({
    MediaStatus? status,
    List<MediaItem>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    UploadStatus? uploadStatus,
    double? uploadProgress,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MediaState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        page,
        hasMore,
        isLoadingMore,
        uploadStatus,
        uploadProgress,
        errorMessage,
      ];
}
