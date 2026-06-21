part of 'media_bloc.dart';

abstract class MediaEvent extends Equatable {
  const MediaEvent();
  @override
  List<Object?> get props => [];
}

class MediaStarted extends MediaEvent {
  const MediaStarted();
}

class MediaRefreshed extends MediaEvent {
  const MediaRefreshed();
}

class MediaLoadMore extends MediaEvent {
  const MediaLoadMore();
}

class MediaUploadRequested extends MediaEvent {
  const MediaUploadRequested({required this.filePath, this.itemId});
  final String filePath;
  final String? itemId;
  @override
  List<Object?> get props => [filePath, itemId];
}

class MediaDeleteRequested extends MediaEvent {
  const MediaDeleteRequested(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}
