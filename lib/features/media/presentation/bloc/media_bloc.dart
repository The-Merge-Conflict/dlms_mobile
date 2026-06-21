import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/repositories/i_media_repository.dart';

part 'media_event.dart';
part 'media_state.dart';

class MediaBloc extends Bloc<MediaEvent, MediaState> {
  MediaBloc(this._repository) : super(const MediaState()) {
    on<MediaStarted>(_onStarted);
    on<MediaRefreshed>(_onRefreshed);
    on<MediaLoadMore>(_onLoadMore);
    on<MediaUploadRequested>(_onUpload);
    on<MediaDeleteRequested>(_onDelete);
  }

  final IMediaRepository _repository;

  Future<void> _load(Emitter<MediaState> emit,
      {required int page, required bool append}) async {
    try {
      final result =
          await _repository.getMedia(page: page, pageSize: AppConstants.defaultPageSize);
      final items =
          append ? [...state.items, ...result.items] : result.items;
      emit(state.copyWith(
        status: MediaStatus.success,
        items: items,
        page: result.page,
        hasMore: result.hasMore,
        isLoadingMore: false,
        clearError: true,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: append ? MediaStatus.success : MediaStatus.failure,
        isLoadingMore: false,
        errorMessage: f.message,
      ));
    }
  }

  Future<void> _onStarted(MediaStarted event, Emitter<MediaState> emit) async {
    emit(state.copyWith(status: MediaStatus.loading));
    await _load(emit, page: 1, append: false);
  }

  Future<void> _onRefreshed(MediaRefreshed event, Emitter<MediaState> emit) =>
      _load(emit, page: 1, append: false);

  Future<void> _onLoadMore(MediaLoadMore event, Emitter<MediaState> emit) async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _load(emit, page: state.page + 1, append: true);
  }

  Future<void> _onUpload(
      MediaUploadRequested event, Emitter<MediaState> emit) async {
    emit(state.copyWith(uploadStatus: UploadStatus.uploading, uploadProgress: 0));
    try {
      final media = await _repository.uploadMedia(
        filePath: event.filePath,
        itemId: event.itemId,
      );
      emit(state.copyWith(
        uploadStatus: UploadStatus.success,
        items: [media, ...state.items],
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
          uploadStatus: UploadStatus.failure, errorMessage: f.message));
    }
  }

  Future<void> _onDelete(
      MediaDeleteRequested event, Emitter<MediaState> emit) async {
    try {
      await _repository.deleteMedia(event.id);
      emit(state.copyWith(
          items: state.items.where((m) => m.id != event.id).toList()));
    } on Failure catch (f) {
      emit(state.copyWith(errorMessage: f.message));
    }
  }
}
