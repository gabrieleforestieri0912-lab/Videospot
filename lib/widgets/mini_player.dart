import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/audio_providers.dart';
import '../providers/player_provider.dart';
import '../services/youtube_audio_handler.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import 'artwork.dart';
import 'motion.dart';

/// Persistent player above the tab bar. Tap the body to open the full
/// player; the button toggles playback. A 2 px line along the bottom shows
/// progress, which is the only violet in the chrome.
///
/// It slides up the first time something plays (and the tab bar makes room
/// smoothly), then stays put: changing track does not animate it again.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key, required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasItem = ref.watch(
      currentMediaItemProvider.select((a) => a.value != null),
    );
    final duration = AppMotion.of(context, AppMotion.standard);
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.enter,
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exit,
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.5), end: Offset.zero)
                .animate(a),
            child: child,
          ),
        ),
        child: hasItem
            ? _MiniPlayerBar(onOpen: onOpen)
            : const SizedBox(width: double.infinity),
      ),
    );
  }
}

class _MiniPlayerBar extends ConsumerWidget {
  const _MiniPlayerBar({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(currentMediaItemProvider).value;
    if (item == null) return const SizedBox.shrink();
    final videoId = item is YtMediaItem ? item.video.id : item.id;

    final playing = ref.watch(playbackStateProvider).value?.playing ?? false;
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final total = item.duration ?? Duration.zero;
    final progress = total.inMilliseconds > 0
        ? (position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final controller = ref.read(playerControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: Pressable(
        pressedScale: 0.98,
        child: Material(
          color: AppColors.slate,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen,
            child: Semantics(
              label: 'Apri il player',
              child: Stack(
                children: [
                  SizedBox(
                    height: 60,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: SizedBox(
                            width: 44 * 16 / 9,
                            height: 44,
                            child: Hero(
                              tag: artworkHeroTag(videoId),
                              createRectTween: arcRectTween,
                              child: Artwork(
                                url: item.artUri?.toString(),
                                radius: 6,
                                iconSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.label.copyWith(fontSize: 14),
                              ),
                              if ((item.artist ?? '').isNotEmpty)
                                Text(
                                  item.artist!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppType.secondary.copyWith(fontSize: 12.5),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: playing ? 'Pausa' : 'Riproduci',
                          onPressed: controller.togglePlayPause,
                          icon: AnimatedSwitcher(
                            duration: AppMotion.of(context, AppMotion.quick),
                            switchInCurve: AppMotion.settle,
                            transitionBuilder: (c, a) =>
                                ScaleTransition(scale: a, child: c),
                            child: Icon(
                              playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              key: ValueKey(playing),
                              size: 30,
                              color: AppColors.paper,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Successivo',
                          onPressed: controller.skipToNext,
                          icon: const Icon(
                            Icons.skip_next_rounded,
                            color: AppColors.ash,
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 2,
                      color: AppColors.violet,
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
