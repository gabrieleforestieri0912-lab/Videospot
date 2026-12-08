import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/video.dart';
import '../providers/audio_providers.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../services/youtube_audio_handler.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/artwork.dart';
import '../widgets/buttons.dart';
import '../widgets/motion.dart';
import '../widgets/video_sheet.dart';

const _speedOptions = [0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
const _sleepOptions = <int>[15, 30, 45, 60, 90];

/// Full-screen player. The background is the video's own artwork, blurred
/// and darkened, so every track brings its own colour and the chrome around
/// it can stay black and white.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : context.go('/gallery');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(currentMediaItemProvider).value;
    final queueLength = ref.watch(queueLengthProvider).value ?? 0;

    if (item is! YtMediaItem || item.video.id.isEmpty) {
      // The library pushes this screen right after a tap, before the stream
      // URL is resolved: show progress, not "nothing playing".
      return _PlaceholderPlayer(
        loading: queueLength > 0,
        onClose: () => _close(context),
      );
    }

    // Read the latest copy from the library so the heart reflects changes
    // made from this screen.
    final library = ref.watch(libraryProvider).valueOrNull ?? const [];
    final video = library.firstWhere(
      (v) => v.id == item.video.id,
      orElse: () => item.video,
    );
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final duration = item.duration ?? Duration.zero;
    final playing = ref.watch(playbackStateProvider).value?.playing ?? false;
    final ctrl = ref.read(playerControllerProvider.notifier);
    final st = ref.watch(playerControllerProvider);

    return DragToClose(
      onClose: () => _close(context),
      child: Scaffold(
        backgroundColor: AppColors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _ArtworkBackdrop(url: video.thumbnailUrl),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DragToCloseHandle(
                            child: _TopBar(
                              onClose: () => _close(context),
                              onMore: () => showVideoActions(
                                context,
                                ref,
                                video,
                                onRemoved: () {
                                  ctrl.skipToNext();
                                  _close(context);
                                },
                              ),
                            ),
                          ),
                          Expanded(
                            child: DragToCloseHandle(
                              child: Center(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 20),
                                  child: _PlayerArtwork(
                                    video: video,
                                    playing: playing,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _TitleRow(
                            video: video,
                            onFavorite: () => ref
                                .read(libraryProvider.notifier)
                                .toggleFavorite(video.id)
                                .catchError((Object _) {
                              if (context.mounted) {
                                showErrorToast(context,
                                    'Preferito non salvato. Controlla la connessione e riprova.');
                              }
                            }),
                          ),
                          const SizedBox(height: 20),
                          _ProgressSlider(
                            position: position,
                            duration: duration,
                            onSeek: ctrl.seek,
                          ),
                          const SizedBox(height: 8),
                          _Controls(
                            playing: playing,
                            repeat: st.repeat,
                            shuffle: st.shuffle,
                            onPlayPause: ctrl.togglePlayPause,
                            onNext: ctrl.skipToNext,
                            onPrevious: ctrl.skipToPrevious,
                            onRepeat: ctrl.cycleRepeat,
                            onShuffle: ctrl.toggleShuffle,
                          ),
                          const SizedBox(height: 20),
                          _BottomActions(
                            speed: st.speed,
                            sleepingIn: st.sleepingIn,
                            onSpeed: () => _openSpeed(context, ref),
                            onSleep: () => _openSleepTimer(context, ref),
                            onPlaylist: () =>
                                showPlaylistPicker(context, ref, video),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSpeed(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(playerControllerProvider.notifier);
    final current = ref.read(playerControllerProvider).speed;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetTitle('Velocità di riproduzione'),
            for (final s in _speedOptions)
              ListTile(
                title: Text(_speedLabel(s)),
                trailing: s == current
                    ? const Icon(Icons.check_rounded, color: AppColors.lilac)
                    : null,
                onTap: () {
                  Navigator.of(ctx).pop();
                  ctrl.setSpeed(s);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _openSleepTimer(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(playerControllerProvider.notifier);
    final active = ref.read(playerControllerProvider).sleepingIn != null;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetTitle(
              'Timer di spegnimento',
              subtitle: 'La riproduzione si ferma da sola, anche a schermo spento.',
            ),
            for (final m in _sleepOptions)
              ListTile(
                title: Text(m < 60 ? '$m minuti' : '${m ~/ 60} h${m % 60 == 0 ? '' : ' ${m % 60} min'}'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  ctrl.setSleepTimer(m);
                  showToast(context, 'Si ferma tra $m minuti',
                      icon: Icons.bedtime_rounded);
                },
              ),
            if (active)
              ListTile(
                title: Text('Disattiva il timer',
                    style: AppType.body.copyWith(color: AppColors.danger)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  ctrl.cancelSleepTimer();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

String _speedLabel(double s) {
  final txt = s == s.roundToDouble()
      ? s.toStringAsFixed(0)
      : s.toString().replaceAll('.', ',');
  return '$txt×';
}

String _fmt(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// The artwork in the middle of the player.
///
/// - Origin awareness: a [Hero] shared with the mini player, so opening the
///   player grows the thumbnail you tapped, along an arc.
/// - Secondary action: the artwork leans forward while audio plays and
///   steps back on pause, so the play button's effect is visible at a glance.
/// - Solid drawing: its shadow grows and softens with it, like an object
///   coming closer to the light.
class _PlayerArtwork extends StatelessWidget {
  const _PlayerArtwork({required this.video, required this.playing});
  final Video video;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    const radius = AppTheme.radiusLg - 6;
    final duration = AppMotion.of(context, AppMotion.standard);
    return AnimatedScale(
      scale: playing ? 1 : 0.88,
      duration: duration,
      curve: playing ? AppMotion.settle : AppMotion.move,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.move,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: playing ? 0.55 : 0.3),
                blurRadius: playing ? 40 : 14,
                offset: Offset(0, playing ? 18 : 6),
              ),
            ],
          ),
          child: Hero(
            tag: artworkHeroTag(video.id),
            createRectTween: arcRectTween,
            child: AnimatedSwitcher(
              duration: duration,
              switchInCurve: AppMotion.enter,
              switchOutCurve: AppMotion.exit,
              child: KeyedSubtree(
                key: ValueKey(video.id),
                child: Artwork(
                  url: video.thumbnailUrl,
                  radius: radius,
                  iconSize: 56,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The artwork, blown up and blurred, under a dark scrim.
class _ArtworkBackdrop extends StatelessWidget {
  const _ArtworkBackdrop({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.expressive),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      child: Stack(
        key: ValueKey(url),
        fit: StackFit.expand,
        children: [
          if (url.isNotEmpty)
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Transform.scale(
                scale: 1.6,
                child: Image(
                  image: artworkProvider(url),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.black.withValues(alpha: 0.35),
                  AppColors.black.withValues(alpha: 0.55),
                  AppColors.black.withValues(alpha: 0.92),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose, required this.onMore});
  final VoidCallback onClose;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Chiudi il player',
            onPressed: onClose,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Altre azioni',
            onPressed: onMore,
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ],
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.video, required this.onFavorite});
  final Video video;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 12, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.heading,
                ),
                const SizedBox(height: 6),
                Text(
                  video.channelName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body.copyWith(
                    color: AppColors.paper.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          FavoriteButton(
            isFavorite: video.isFavorite,
            onPressed: onFavorite,
          ),
        ],
      ),
    );
  }
}

/// Seeks once, when the drag ends. Seeking on every pixel of movement floods
/// the audio handler and makes playback stutter.
class _ProgressSlider extends StatefulWidget {
  const _ProgressSlider({
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  final Duration position;
  final Duration duration;
  final ValueChanged<Duration> onSeek;

  @override
  State<_ProgressSlider> createState() => _ProgressSliderState();
}

class _ProgressSliderState extends State<_ProgressSlider> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final maxMs = widget.duration.inMilliseconds.toDouble();
    final max = maxMs > 0 ? maxMs : 1.0;
    final value =
        (_drag ?? widget.position.inMilliseconds.toDouble()).clamp(0.0, max);
    final shown = Duration(milliseconds: value.toInt());

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Slider(
            min: 0,
            max: max,
            value: value,
            semanticFormatterCallback: (v) =>
                '${_fmt(Duration(milliseconds: v.toInt()))} di ${_fmt(widget.duration)}',
            onChanged: (v) => setState(() => _drag = v),
            onChangeEnd: (v) {
              setState(() => _drag = null);
              widget.onSeek(Duration(milliseconds: v.toInt()));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_fmt(shown), style: AppType.time),
              Text(
                '-${_fmt(widget.duration - shown)}',
                style: AppType.time,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.playing,
    required this.repeat,
    required this.shuffle,
    required this.onPlayPause,
    required this.onNext,
    required this.onPrevious,
    required this.onRepeat,
    required this.onShuffle,
  });

  final bool playing;
  final PlayerRepeatMode repeat;
  final bool shuffle;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onRepeat;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    Widget toggle({
      required IconData icon,
      required bool on,
      required String tooltip,
      required VoidCallback onTap,
    }) =>
        IconButton(
          tooltip: tooltip,
          isSelected: on,
          onPressed: onTap,
          icon: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 22,
                  color: on ? AppColors.paper : AppColors.paper.withValues(alpha: 0.45)),
              const SizedBox(height: 3),
              AnimatedOpacity(
                duration: AppMotion.of(context, AppMotion.instant),
                opacity: on ? 1 : 0,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.lilac,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          toggle(
            icon: Icons.shuffle_rounded,
            on: shuffle,
            tooltip: shuffle ? 'Riproduzione casuale attiva' : 'Riproduzione casuale',
            onTap: onShuffle,
          ),
          Pressable(
            pressedScale: 0.86,
            child: IconButton(
              tooltip: 'Precedente',
              onPressed: onPrevious,
              iconSize: 38,
              icon: const Icon(Icons.skip_previous_rounded),
            ),
          ),
          Semantics(
            button: true,
            label: playing ? 'Pausa' : 'Riproduci',
            excludeSemantics: true,
            child: Pressable(
              pressedScale: 0.9,
              haptic: true,
              child: Material(
                color: AppColors.paper,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPlayPause,
                  child: SizedBox.square(
                    dimension: 76,
                    child: AnimatedSwitcher(
                      duration: AppMotion.of(context, AppMotion.quick),
                      switchInCurve: AppMotion.settle,
                      switchOutCurve: AppMotion.exit,
                      transitionBuilder: (c, a) => ScaleTransition(
                        scale: a,
                        child: FadeTransition(opacity: a, child: c),
                      ),
                      child: Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        key: ValueKey(playing),
                        color: AppColors.black,
                        size: 42,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Pressable(
            pressedScale: 0.86,
            child: IconButton(
              tooltip: 'Successivo',
              onPressed: onNext,
              iconSize: 38,
              icon: const Icon(Icons.skip_next_rounded),
            ),
          ),
          toggle(
            icon: repeat == PlayerRepeatMode.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            on: repeat != PlayerRepeatMode.off,
            tooltip: switch (repeat) {
              PlayerRepeatMode.off => 'Ripeti',
              PlayerRepeatMode.one => 'Ripeti questo brano',
              _ => 'Ripeti la coda',
            },
            onTap: onRepeat,
          ),
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.speed,
    required this.sleepingIn,
    required this.onSpeed,
    required this.onSleep,
    required this.onPlaylist,
  });

  final double speed;
  final Duration? sleepingIn;
  final VoidCallback onSpeed;
  final VoidCallback onSleep;
  final VoidCallback onPlaylist;

  @override
  Widget build(BuildContext context) {
    Widget pill({
      required Widget child,
      required String tooltip,
      required VoidCallback onTap,
      bool active = false,
    }) =>
        Tooltip(
          message: tooltip,
          child: Pressable(
            child: Material(
              color: active
                  ? AppColors.paper.withValues(alpha: 0.16)
                  : AppColors.paper.withValues(alpha: 0.07),
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                // Fitts's law: at least 48 x 64, easy to hit with a thumb
                // without looking.
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(minHeight: 48, minWidth: 64),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Center(
                      widthFactor: 1,
                      child: DefaultTextStyle(
                        style: AppType.label.copyWith(fontSize: 13.5),
                        child: IconTheme(
                          data: const IconThemeData(
                              size: 18, color: AppColors.paper),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

    final sleep = sleepingIn;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          pill(
            tooltip: 'Velocità',
            onTap: onSpeed,
            active: speed != 1.0,
            child: Text(_speedLabel(speed)),
          ),
          pill(
            tooltip: 'Timer di spegnimento',
            onTap: onSleep,
            active: sleep != null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bedtime_outlined),
                if (sleep != null) ...[
                  const SizedBox(width: 6),
                  Text('${sleep.inMinutes} min'),
                ],
              ],
            ),
          ),
          pill(
            tooltip: 'Aggiungi a una playlist',
            onTap: onPlaylist,
            child: const Icon(Icons.playlist_add_rounded),
          ),
        ],
      ),
    );
  }
}

/// Shown while the stream URL is still resolving, or when nothing is queued.
class _PlaceholderPlayer extends StatelessWidget {
  const _PlaceholderPlayer({required this.loading, required this.onClose});
  final bool loading;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Chiudi il player',
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          onPressed: onClose,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (loading)
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            else
              const Icon(Icons.graphic_eq_rounded,
                  size: 32, color: AppColors.ash),
            const SizedBox(height: 20),
            Text(
              loading ? 'Preparo l’audio' : 'Niente in riproduzione',
              style: AppType.heading,
            ),
            const SizedBox(height: 8),
            Text(
              loading
                  ? 'Ci vuole qualche secondo la prima volta che ascolti un video.'
                  : 'Scegli un video dalla libreria per iniziare.',
              style: AppType.secondary.copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
