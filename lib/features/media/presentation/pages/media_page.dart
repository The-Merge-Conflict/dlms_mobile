import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../domain/repositories/i_media_repository.dart';
import '../bloc/media_bloc.dart';
import '../widgets/media_tile.dart';

class MediaPage extends StatelessWidget {
  const MediaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          MediaBloc(sl<IMediaRepository>())..add(const MediaStarted()),
      child: const _MediaView(),
    );
  }
}

class _MediaView extends StatelessWidget {
  const _MediaView();

  Future<void> _pickImage(BuildContext context) async {
    final bloc = context.read<MediaBloc>();
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      bloc.add(
        MediaUploadRequested(filePath: picked.path),
      );
    }
  }

  Future<void> _pickFile(BuildContext context) async {
    final bloc = context.read<MediaBloc>();
    final result = await FilePicker.platform.pickFiles();
    final file = result?.files.single;
    if (file?.path != null) {
      bloc.add(
        MediaUploadRequested(filePath: file!.path!),
      );
    }
  }

  void _showUploadSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: Text('media.pick_image'.tr()),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _pickImage(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_file_outlined),
              title: Text('media.pick_file'.tr()),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _pickFile(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MediaBloc, MediaState>(
      listenWhen: (p, c) => p.uploadStatus != c.uploadStatus,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.uploadStatus == MediaStatus.success) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
                SnackBar(content: Text('media.upload_success'.tr())));
        } else if (state.uploadStatus == MediaStatus.failure) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
                content:
                    Text(state.errorMessage ?? 'media.upload_failed'.tr())));
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: state.uploadStatus == MediaStatus.loading
                ? null
                : () => _showUploadSheet(context),
            icon: state.uploadStatus == MediaStatus.loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: Colors.white),
                  )
                : const Icon(Icons.upload_outlined),
            label: Text(state.uploadStatus == MediaStatus.loading
                ? 'media.uploading'.tr()
                : 'media.upload'.tr()),
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MediaState state) {
    switch (state.status) {
      case MediaStatus.initial:
      case MediaStatus.loading:
        return const LoadingIndicator();
      case MediaStatus.failure:
        return AppErrorWidget(
          message: state.errorMessage ?? 'common.error'.tr(),
          onRetry: () => context.read<MediaBloc>().add(const MediaStarted()),
        );
      case MediaStatus.success:
        if (state.items.isEmpty) {
          return EmptyState(
              message: 'media.empty'.tr(), icon: Icons.photo_library_outlined);
        }
        return RefreshIndicator(
          onRefresh: () async =>
              context.read<MediaBloc>().add(const MediaRefreshed()),
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: state.items.length,
            itemBuilder: (context, index) =>
                MediaTile(media: state.items[index]),
          ),
        );
    }
  }
}
