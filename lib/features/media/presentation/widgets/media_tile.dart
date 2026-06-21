import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/media_item.dart';

class MediaTile extends StatelessWidget {
  const MediaTile({super.key, required this.media, this.onTap, this.onLongPress});
  final MediaItem media;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      onLongPress: onLongPress,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (media.isImage && media.previewUrl != null)
              CachedNetworkImage(
                imageUrl: media.previewUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                    color: theme.colorScheme.surfaceContainerHighest),
                errorWidget: (_, __, ___) => _FileTile(media: media),
              )
            else
              _FileTile(media: media),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: Colors.black.withValues(alpha: 0.45),
                child: Text(
                  media.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({required this.media});
  final MediaItem media;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    IconData icon = Icons.insert_drive_file_outlined;
    final type = media.mediaType ?? '';
    if (type.contains('pdf')) icon = Icons.picture_as_pdf_outlined;
    if (type.startsWith('audio/')) icon = Icons.audiotrack_outlined;
    if (type.startsWith('video/')) icon = Icons.movie_outlined;
    return Container(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      child: Center(
        child: Icon(icon, size: 40, color: theme.colorScheme.primary),
      ),
    );
  }
}
