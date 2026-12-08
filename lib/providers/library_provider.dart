import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt;

import '../models/app_user.dart';
import '../models/video.dart';
import '../services/local_store.dart';
import '../services/youtube_service.dart';
import 'auth_provider.dart';
import 'download_provider.dart';
import 'subscription_provider.dart';
import 'supabase_provider.dart';

/// The library and playlists saved on this phone. Overridden in `main.dart`
/// with the store loaded from disk.
final localStoreProvider = Provider<LocalStore>((ref) => LocalStore.memory());

/// The free plan adds up to [freeHourlyLimit] videos an hour (Plus: no
/// limit). Counted on the phone: there is no account to count them on.
const freeHourlyLimit = 10;

/// The user's saved YouTube videos, newest first. Everything is on the
/// phone: no sign-in and no connection needed to see or change it (adding a
/// video still asks YouTube for its title and artwork).
final libraryProvider = AsyncNotifierProvider<LibraryController, List<Video>>(
  LibraryController.new,
);

class LibraryController extends AsyncNotifier<List<Video>> {
  late LocalStore _store;
  late YouTubeService _yt;

  @override
  Future<List<Video>> build() async {
    _store = ref.watch(localStoreProvider);
    _yt = YouTubeService();
    ref.onDispose(_yt.dispose);

    // Accounts from before the library moved to the phone: copy their
    // server library here once, the first time they are signed in.
    ref.listen<AsyncValue<AppUser?>>(currentUserProvider, (_, next) {
      final user = next.valueOrNull;
      if (user != null) importServerLibrary(user.id);
    }, fireImmediately: true);

    return _store.library();
  }

  void _publish() => state = AsyncValue.data(_store.library());

  /// Nothing to fetch: the library is on the phone. Kept for pull-to-refresh.
  Future<void> refresh() async => _publish();

  /// Imports a single video, or a channel's latest uploads when [isChannel]
  /// is set (or the link is a channel link).
  ///
  /// Returns a map with `status`:
  /// - `success`, with `count` (videos added);
  /// - `limit`: the free plan's hourly allowance is used up;
  /// - `not_found`: the link does not lead to a video or channel;
  /// - `network_error`: YouTube could not be reached; nothing was saved.
  Future<Map<String, dynamic>> importUrl(
    String url, {
    bool isChannel = false,
  }) async {
    final videoId = YouTubeService.extractVideoId(url);
    final channel =
        isChannel || (videoId == null && YouTubeService.isChannelUrl(url));

    try {
      if (channel) {
        final metas = await _channelVideos(url, fallbackVideoId: videoId);
        if (metas.isEmpty) return {'status': 'not_found'};
        final fresh =
            metas.where((m) => !_store.videos.containsKey(m.youtubeId)).toList();
        if (!_canAdd(fresh.length)) return {'status': 'limit'};
        for (final m in fresh) {
          _add(_fromMetadata(m));
        }
        await _store.save();
        _publish();
        return {'status': 'success', 'count': fresh.length};
      }
      if (videoId == null) return {'status': 'not_found'};
      if (_store.videos.containsKey(videoId)) {
        // Already saved: keep its progress, just bring it to the top.
        _store.updatedAt[videoId] = DateTime.now();
      } else {
        if (!_canAdd(1)) return {'status': 'limit'};
        final meta = await _yt.fetchVideoMetadata(videoId);
        _add(_fromMetadata(meta));
      }
      await _store.save();
      _publish();
      return {'status': 'success', 'count': 1};
    } on ChannelNotFound {
      return {'status': 'not_found'};
    } on yt.VideoUnavailableException {
      return {'status': 'not_found'};
    } catch (_) {
      return {'status': 'network_error'};
    }
  }

  bool _canAdd(int count) {
    if (count == 0 || ref.read(isPlusProvider)) return true;
    final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
    _store.additions.removeWhere((t) => t.isBefore(hourAgo));
    return _store.additions.length + count <= freeHourlyLimit;
  }

  void _add(Video v) {
    final now = DateTime.now();
    _store.videos[v.id] = v;
    _store.updatedAt[v.id] = now;
    _store.additions.add(now);
  }

  Future<List<VideoMetadata>> _channelVideos(
    String url, {
    String? fallbackVideoId,
  }) async {
    if (YouTubeService.isChannelUrl(url)) return _yt.importFromChannel(url);
    if (fallbackVideoId == null) throw const ChannelNotFound();
    // A video link with "whole channel" on: import that video's channel.
    final video = await _yt.fetchVideoMetadata(fallbackVideoId);
    final cid = video.channelId;
    if (cid == null) throw const ChannelNotFound();
    return _yt.importFromChannel('https://www.youtube.com/channel/$cid');
  }

  static Video _fromMetadata(VideoMetadata m) => Video(
        id: m.youtubeId,
        youtubeId: m.youtubeId,
        title: m.title,
        channelName: m.channelName,
        channelId: m.channelId,
        thumbnailUrl: m.thumbnailUrl,
        durationSeconds: m.durationSeconds,
        description: m.description,
      );

  /// Flips the heart. Saved on the phone, so it cannot fail for lack of
  /// network.
  Future<void> toggleFavorite(String videoId) async {
    final v = _store.videos[videoId];
    if (v == null) return;
    _store.videos[videoId] = v.copyWith(isFavorite: !v.isFavorite);
    _publish();
    await _store.save();
  }

  /// Removes the video, its download and its place in every playlist.
  Future<void> deleteVideo(String videoId) async {
    _store.videos.remove(videoId);
    _store.updatedAt.remove(videoId);
    for (final p in _store.playlists) {
      p.videoIds.remove(videoId);
    }
    _publish();
    await _store.save();
    await ref.read(downloadsProvider.notifier).remove(videoId);
  }

  Future<void> updateProgress({
    required String videoId,
    required double position,
    required double duration,
    required bool touchLastPlayed,
  }) async {
    final v = _store.videos[videoId];
    if (v == null) return;
    final now = DateTime.now();
    _store.videos[videoId] = v.copyWith(
      progressPosition: position,
      progressDuration: duration,
      completed: duration > 0 && position >= duration - 5,
      lastPlayed: touchLastPlayed ? now : null,
      playCount: touchLastPlayed ? v.playCount + 1 : null,
    );
    if (touchLastPlayed) _store.updatedAt[videoId] = now;
    _publish();
    await _store.save();
  }

  /// Copies the library and playlists an account kept on the server (before
  /// the library moved to the phone) into this phone's library, once per
  /// account. Videos already here keep their local progress. Best effort:
  /// on failure it tries again the next time the app starts.
  Future<void> importServerLibrary(String userId) async {
    if (_store.importedAccounts.contains(userId)) return;
    try {
      final supabase = ref.read(supabaseServiceProvider);
      final remote = await supabase.fetchLibrary(limit: 1000);
      final playlists = await supabase.fetchPlaylists();

      // The server list is newest first: keep that order below anything
      // already added on this phone.
      final oldest = _store.updatedAt.values.fold<DateTime>(
          DateTime.now(), (a, b) => b.isBefore(a) ? b : a);
      for (var i = 0; i < remote.length; i++) {
        final r = remote[i];
        if (_store.videos.containsKey(r.youtubeId)) continue;
        _store.videos[r.youtubeId] =
            Video.fromJson({...r.toJson(), 'id': r.youtubeId});
        _store.updatedAt[r.youtubeId] =
            oldest.subtract(Duration(seconds: i + 1));
      }
      final names = {for (final p in _store.playlists) p.name};
      for (final p in playlists) {
        if (names.contains(p.name)) continue;
        _store.playlists.add(StoredPlaylist(
          id: const Uuid().v4(),
          name: p.name,
          description: p.description,
          videoIds: [
            for (final v in p.videos)
              if (_store.videos.containsKey(v.youtubeId)) v.youtubeId,
          ],
          createdAt: p.createdAt,
          updatedAt: p.updatedAt,
        ));
      }
      _store.importedAccounts.add(userId);
      await _store.save();
      // Playlists watch the library, so this refreshes them too.
      _publish();
    } catch (_) {
      // Offline or server unavailable: try again next time.
    }
  }
}
