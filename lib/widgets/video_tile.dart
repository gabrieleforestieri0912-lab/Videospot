import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../models/video.dart';
import '../providers/audio_providers.dart';
import '../providers/download_provider.dart';
import '../services/youtube_audio_handler.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import 'artwork.dart';
import 'now_playing_bars.dart';

/// `true` while [video] is the item loaded in the audio handler, and whether
/// it is currently playing.
(bool current, bool playing) _nowPlaying(WidgetRef ref, Video video) {
  final item = ref.watch(currentMediaItemProvider).value;
  final current = item is YtMediaItem && item.video.id == video.id;
  final playing =
      current && (ref.watch(playbackStateProvider).value?.playing ?? false);
  return (current, playing);
}

/// One row of the library / playlist lists. No card around it: the artwork
/// carries the row, the text sits on the black.
class VideoTile extends ConsumerWidget {
  const VideoTile({
    super.key,
    required this.video,
    required this.onTap,
    this.onMore,
    this.onLongPress,
  });

  final Video video;
  final VoidCallback onTap;
  final VoidCallback? onMore;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (current, playing) = _nowPlaying(ref, video);
    final download = ref.watch(
        downloadsProvider.select((d) => d[video.youtubeId]));
    final progress = video.completed
        ? 1.0
        : (video.progressDuration > 0
            ? (video.progressPosition / video.progressDuration).clamp(0.0, 1.0)
            : 0.0);

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
        child: Row(
          children: [
            SizedBox(
              width: 128,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Artwork(url: video.thumbnailUrl),
                    if (progress > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(8),
                          ),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 3,
                            color: AppColors.paper,
                            backgroundColor:
                                AppColors.black.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label.copyWith(
                      color: current ? AppColors.lilac : AppColors.paper,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (current) ...[
                        NowPlayingBars(playing: playing, size: 12),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          video.channelName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.secondary,
                        ),
                      ),
                    ],
                  ),
                  if (video.durationSeconds > 0 || download != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (download != null) ...[
                          Icon(
                            download.done
                                ? Icons.download_done_rounded
                                : Icons.downloading_rounded,
                            size: 14,
                            color: AppColors.ash,
                            semanticLabel: download.done
                                ? 'Scaricato'
                                : 'Download in corso',
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            download != null && !download.done
                                ? '${((download.progress ?? 0) * 100).round()}%'
                                : video.completed
                                    ? '${video.formattedDuration}, ascoltato'
                                    : video.formattedDuration,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.caption,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (onMore != null)
              IconButton(
                tooltip: 'Altre azioni',
                onPressed: onMore,
                icon: const Icon(Icons.more_vert, color: AppColors.smoke),
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

}

/// Skeleton for the list while it loads. Same geometry as [VideoTile] so
/// nothing jumps when the data arrives.
class LoadingShimmerList extends StatelessWidget {
  const LoadingShimmerList({super.key, this.itemCount = 7});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: AppColors.graphite,
            borderRadius: BorderRadius.circular(4),
          ),
        );
    return Shimmer.fromColors(
      baseColor: AppColors.graphite,
      highlightColor: AppColors.slate,
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 120),
        itemCount: itemCount,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(
            children: [
              Container(
                width: 128,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.graphite,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(double.infinity, 14),
                    const SizedBox(height: 8),
                    bar(140, 14),
                    const SizedBox(height: 10),
                    bar(90, 11),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
