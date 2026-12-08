import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/video.dart';
import '../services/supabase_service.dart';
import '../services/youtube_service.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt;
import 'auth_provider.dart';
import 'supabase_provider.dart';

// Local caching key for offline video IDs
const _localCacheKey = 'videospot_local_cache';

// Throttling: save cache no more than once every 30 seconds
const _cacheThrottleInterval = Duration(seconds: 30);
DateTime? _lastCacheSave;

// Holds the current user's saved YouTube videos.
final libraryProvider = AsyncNotifierProvider<LibraryController, List<Video>>(
  LibraryController.new,
);

class LibraryController extends AsyncNotifier<List<Video>> {
  late SupabaseService _supabase;
  late YouTubeService _yt;

  @override
  Future<List<Video>> build() async {
    _supabase = ref.watch(supabaseServiceProvider);
    _yt = YouTubeService();
    ref.onDispose(_yt.dispose);
    final user = await ref.watch(currentUserProvider.future);
    if (user == null) return const [];

    // Load only from Supabase - cache is for previously imported videos
    return _supabase.fetchLibrary();
  }

  Future<void> _loadCacheFromSupabase() async {
    // Ensure Supabase videos are also cached locally
    final videos = await _supabase.fetchLibrary();
    final ids = videos.map((v) => v.id).toList();
    await _saveCacheIds(ids);
  }

  Future<void> _saveCacheIds(List<String> ids) async {
    if (_lastCacheSave != null &&
        DateTime.now().difference(_lastCacheSave!) < _cacheThrottleInterval) {
      return; // Throttle: don't save too frequently
    }
    _lastCacheSave = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_localCacheKey, ids);
  }

  Future<List<String>> _loadCacheIds() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList(_localCacheKey);
    return saved ?? [];
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final next = await _supabase.fetchLibrary();
      state = AsyncValue.data(next);
      // Sync cache with Supabase on refresh
      await _loadCacheFromSupabase();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Imports a single video, or a channel's latest uploads when [isChannel]
  /// is set (or the link is a channel link).
  ///
  /// Returns a map with `status`:
  /// - `success`, with `count` (videos added);
  /// - `limit`: the free plan's hourly allowance is used up (server check);
  /// - `not_found`: the link does not lead to a video or channel;
  /// - `network_error`: the request failed (usually no connection);
  ///   nothing was saved and nothing will be retried.
  Future<Map<String, dynamic>> importUrl(
    String url, {
    bool isChannel = false,
  }) async {
    final videoId = YouTubeService.extractVideoId(url);
    final channel = isChannel || (videoId == null && YouTubeService.isChannelUrl(url));

    try {
      final int count;
      if (channel) {
        count = await _importChannel(url, fallbackVideoId: videoId);
      } else if (videoId != null) {
        final meta = await _yt.fetchVideoMetadata(videoId);
        final video = await _supabase.upsertVideo(meta.toInsertRow());
        await _supabase.addToLibrary(video.id);
        await _rememberIds([video.id]);
        count = 1;
      } else {
        return {'status': 'not_found'};
      }
      if (count < 0) return {'status': 'not_found'};
      await refresh();
      return {'status': 'success', 'count': count};
    } on FreeVideoLimit {
      return {'status': 'limit'};
    } on ChannelNotFound {
      return {'status': 'not_found'};
    } on yt.VideoUnavailableException {
      return {'status': 'not_found'};
    } catch (_) {
      return {'status': 'network_error'};
    }
  }

  /// Returns the number of videos added, or -1 when the channel has none.
  Future<int> _importChannel(String url, {String? fallbackVideoId}) async {
    final List<VideoMetadata> metas;
    if (YouTubeService.isChannelUrl(url)) {
      metas = await _yt.importFromChannel(url);
    } else if (fallbackVideoId != null) {
      // A video link with "whole channel" on: import that video's channel.
      final video = await _yt.fetchVideoMetadata(fallbackVideoId);
      final cid = video.channelId;
      if (cid == null) throw const ChannelNotFound();
      metas = await _yt.importFromChannel('https://www.youtube.com/channel/$cid');
    } else {
      throw const ChannelNotFound();
    }
    if (metas.isEmpty) return -1;
    final added = await _supabase.importVideos([
      for (final m in metas) m.toInsertRow(),
    ]);
    return added;
  }

  Future<void> _rememberIds(List<String> ids) async {
    final cachedIds = await _loadCacheIds();
    final next = {...cachedIds, ...ids}.toList();
    if (next.length != cachedIds.length) await _saveCacheIds(next);
  }

  /// Flips the heart at once and saves in the background, so the tap
  /// answers in a frame instead of waiting for the network (Doherty
  /// threshold). If saving fails the heart goes back and the error is
  /// rethrown for the caller to report.
  Future<void> toggleFavorite(String videoId) async {
    final video = (state.value ?? const <Video>[])
        .where((v) => v.id == videoId)
        .firstOrNull;
    final wanted = !(video?.isFavorite ?? false);
    if (video != null) _setFavorite(videoId, wanted);
    try {
      final next = await _supabase.toggleFavorite(videoId);
      if (video == null || next != wanted) _setFavorite(videoId, next);
    } catch (_) {
      if (video != null) _setFavorite(videoId, !wanted);
      rethrow;
    }
  }

  void _setFavorite(String videoId, bool value) {
    final current = state.value ?? const <Video>[];
    state = AsyncValue.data([
      for (final v in current)
        if (v.id == videoId) v.copyWith(isFavorite: value) else v,
    ]);
  }

  Future<void> deleteVideo(String videoId) async {
    await _supabase.removeFromLibrary(videoId);
    // Remove from local cache
    final cachedIds = await _loadCacheIds();
    cachedIds.removeWhere((id) => id == videoId);
    await _saveCacheIds(cachedIds);
    refresh();
  }

  // Missing methods added to fix compilation in other files
  Future<void> updateProgress({
    required String videoId,
    required double position,
    required double duration,
    required bool touchLastPlayed,
  }) async {
    // Minimal implementation - progress persistence to Supabase
    await _supabase.updateProgress(
      videoId: videoId,
      position: position,
      duration: duration,
      touchLastPlayed: touchLastPlayed,
    );
  }
}