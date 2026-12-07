import 'dart:async';

import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt;

/// Pure helper around `youtube_explode_dart` for the parts we need **before**
/// the audio handler kicks in.
///
/// We use this service to:
/// - parse arbitrary YouTube URLs into video / channel IDs.
/// - fetch metadata when importing a video for the first time.
/// (Stream-URL resolution itself is done inside the audio handler lazily.)
///
/// IMPORTANT: this layer uses defensive `dynamic` reads against the
/// `Video`/`Channel` types because the upstream package's API surface shifts
/// between minor versions. Falls back gracefully on missing fields.
class YouTubeService {
  YouTubeService();

  final yt.YoutubeExplode _yt = yt.YoutubeExplode();

  /// Parses supported YouTube URL shapes into the canonical 11-char video id.
  static String? extractVideoId(String url) {
    final patterns = <RegExp>[
      RegExp(r'(?:youtube\.com/watch\?v=)([A-Za-z0-9_-]{11})'),
      RegExp(r'(?:youtu\.be/)([A-Za-z0-9_-]{11})'),
      RegExp(r'(?:youtube\.com/embed/)([A-Za-z0-9_-]{11})'),
      RegExp(r'(?:youtube\.com/shorts/)([A-Za-z0-9_-]{11})'),
      RegExp(r'(?:youtube\.com/live/)([A-Za-z0-9_-]{11})'),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(url);
      if (m != null) return m.group(1);
    }
    return null;
  }

  /// Detects whether the URL points at a *channel* rather than a single video.
  static bool isChannelUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('youtube.com/channel/') ||
        lower.contains('youtube.com/c/') ||
        lower.contains('youtube.com/@') ||
        lower.contains('youtube.com/user/');
  }

  /// Extracts a channel id (preferred) or handle from the URL, when applicable.
  /// Handles must begin with `@` in the path; bare-word names that aren't
  /// `youtube.com/channel/...` are returned as the raw segment — the caller
  /// then decides what to do with them.
  static String? extractChannelIdentifier(String url) {
    final m = RegExp(r'youtube\.com/channel/([A-Za-z0-9_-]+)').firstMatch(url);
    if (m != null) return m.group(1);
    final handle = RegExp(r'youtube\.com/@([A-Za-z0-9._-]+)').firstMatch(url);
    if (handle != null) return '@${handle.group(1)}';
    final custom = RegExp(r'youtube\.com/c/([A-Za-z0-9._-]+)').firstMatch(url);
    if (custom != null) return '@${custom.group(1)}';
    final user = RegExp(r'youtube\.com/user/([A-Za-z0-9._-]+)').firstMatch(url);
    if (user != null) return '@${user.group(1)}';
    return null;
  }

  /// Fetches metadata for a single YouTube video. Used during import.
  Future<VideoMetadata> fetchVideoMetadata(String youtubeId) async {
    final id = yt.VideoId(youtubeId);
    // A hung DNS/socket would otherwise keep the import spinner forever.
    final v = await _yt.videos.get(id).timeout(const Duration(seconds: 25));
    return _toMetadata(v);
  }

  /// Latest uploads of a channel, newest first, up to [maxVideos].
  ///
  /// Accepts any channel URL shape: `/channel/UC…`, `/@handle`, `/c/name`
  /// and `/user/name`. Throws [ChannelNotFound] when the channel cannot be
  /// resolved; network errors propagate.
  Future<List<VideoMetadata>> importFromChannel(
    String url, {
    int maxVideos = 25,
  }) async {
    final ref = extractChannelIdentifier(url);
    if (ref == null) throw const ChannelNotFound();

    final yt.ChannelId channelId;
    try {
      channelId = await _resolveChannel(url, ref)
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      rethrow;
    } catch (_) {
      throw const ChannelNotFound();
    }

    final out = <VideoMetadata>[];
    final uploads = _yt.channels.getUploads(channelId);
    await for (final v in uploads.timeout(const Duration(seconds: 25))) {
      final meta = _toMetadata(v);
      out.add(meta.channelId == null ? meta.withChannelId(channelId.value) : meta);
      if (out.length >= maxVideos) break;
    }
    return out;
  }

  Future<yt.ChannelId> _resolveChannel(String url, String ref) async {
    final lower = url.toLowerCase();
    if (!ref.startsWith('@')) return yt.ChannelId(ref);
    if (lower.contains('youtube.com/user/')) {
      return (await _yt.channels.getByUsername(ref.substring(1))).id;
    }
    if (lower.contains('youtube.com/c/')) {
      // Legacy custom URLs: most now redirect to a handle with the same name.
      try {
        return (await _yt.channels.getByUsername(ref.substring(1))).id;
      } catch (_) {/* fall through to the handle */}
    }
    return (await _yt.channels.getByHandle(ref)).id;
  }

  /// Reads the fields defensively: the package's API surface shifts between
  /// minor versions.
  VideoMetadata _toMetadata(yt.Video v) {
    final dyn = v as dynamic;

    String channelName = 'Canale sconosciuto';
    String? channelIdValue;
    try {
      final author = dyn.author ?? dyn.channelTitle;
      if (author is String && author.isNotEmpty) channelName = author;
      final cid = dyn.channelId as yt.ChannelId?;
      if (cid != null && cid.value.isNotEmpty) channelIdValue = cid.value;
    } catch (_) {/* keep defaults */}

    String thumbUrl = '';
    try {
      final thumbs = dyn.thumbnails;
      if (thumbs != null) {
        final hi = thumbs.highResUrl ?? thumbs.maxResUrl ?? thumbs.mediumResUrl;
        if (hi is String) thumbUrl = hi;
      }
    } catch (_) {}

    int durSec = 0;
    try {
      final dur = dyn.duration;
      if (dur is Duration) durSec = dur.inSeconds;
    } catch (_) {}

    return VideoMetadata(
      youtubeId: v.id.value,
      title: v.title,
      channelName: channelName,
      channelId: channelIdValue,
      thumbnailUrl: thumbUrl,
      durationSeconds: durSec,
      description: '',
    );
  }

  void dispose() => _yt.close();
}

/// Lightweight DTO so screens don't have to depend on `youtube_explode_dart`
/// directly.
class VideoMetadata {
  final String youtubeId;
  final String title;
  final String channelName;
  final String? channelId;
  final String thumbnailUrl;
  final int durationSeconds;
  final String description;

  const VideoMetadata({
    required this.youtubeId,
    required this.title,
    required this.channelName,
    required this.thumbnailUrl,
    required this.durationSeconds,
    this.channelId,
    this.description = '',
  });

  VideoMetadata withChannelId(String id) => VideoMetadata(
        youtubeId: youtubeId,
        title: title,
        channelName: channelName,
        channelId: id,
        thumbnailUrl: thumbnailUrl,
        durationSeconds: durationSeconds,
        description: description,
      );

  Map<String, dynamic> toInsertRow() => {
        'youtube_id': youtubeId,
        'title': title,
        'channel_name': channelName,
        // Omit when unknown so a re-import never nulls out an existing value.
        if (channelId != null) 'channel_id': channelId,
        'thumbnail_url': thumbnailUrl,
        'duration': durationSeconds,
        'description': description,
      };
}

/// The channel link does not lead to a channel YouTube can find.
class ChannelNotFound implements Exception {
  const ChannelNotFound();
}
