import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt;

import '../services/download_paths.dart';

/// One video's download: [progress] goes from 0 to 1 while it runs and is
/// null once the file is complete.
class DownloadStatus {
  const DownloadStatus.running(double this.progress);
  const DownloadStatus.done() : progress = null;

  final double? progress;
  bool get done => progress == null;
}

/// Audio saved on the phone for listening without a connection, keyed by
/// YouTube id. The player picks the file up on its own (see
/// `VideoSpotAudioHandler`).
final downloadsProvider =
    NotifierProvider<DownloadsController, Map<String, DownloadStatus>>(
        DownloadsController.new);

class DownloadsController extends Notifier<Map<String, DownloadStatus>> {
  final Map<String, ({StreamSubscription<List<int>> sub, Completer<void> done})>
      _running = {};
  yt.YoutubeExplode? _yt;

  @override
  Map<String, DownloadStatus> build() {
    ref.onDispose(() {
      for (final r in _running.values) {
        r.sub.cancel();
      }
      _yt?.close();
    });
    return {for (final id in DownloadPaths.all()) id: const DownloadStatus.done()};
  }

  bool isDownloaded(String youtubeId) => state[youtubeId]?.done ?? false;

  void _set(String id, DownloadStatus? s) {
    final next = {...state};
    if (s == null) {
      next.remove(id);
    } else {
      next[id] = s;
    }
    state = next;
  }

  /// Downloads the audio of [youtubeId]. Completes when the file is saved;
  /// throws if YouTube cannot be reached (nothing is left behind).
  Future<void> download(String youtubeId) async {
    if (state.containsKey(youtubeId)) return;
    _set(youtubeId, const DownloadStatus.running(0));
    final client = _yt ??= yt.YoutubeExplode();
    File? part;
    try {
      final manifest = await client.videos.streamsClient
          .getManifest(youtubeId)
          .timeout(const Duration(seconds: 30));
      // AAC in MP4 plays everywhere; fall back to whatever has most bitrate.
      final mp4 = manifest.audioOnly
          .where((s) => s.container == yt.StreamContainer.mp4)
          .toList();
      final info = mp4.isNotEmpty
          ? mp4.withHighestBitrate()
          : manifest.audioOnly.withHighestBitrate();
      final ext = info.container == yt.StreamContainer.mp4 ? 'm4a' : 'webm';
      final total = info.size.totalBytes;

      part = File('${DownloadPaths.fileFor(youtubeId, ext).path}.part');
      final sink = part.openWrite();
      var received = 0;
      final finished = Completer<void>();
      // Give up when nothing arrives for a while: when YouTube refuses the
      // stream the client keeps asking again without end.
      Timer? watchdog;
      void arm() {
        watchdog?.cancel();
        watchdog = Timer(const Duration(seconds: 30), () {
          if (!finished.isCompleted) {
            finished.completeError(TimeoutException('No data from YouTube'));
          }
        });
      }

      arm();
      final sub = client.videos.streamsClient.get(info).listen(
        (chunk) {
          arm();
          sink.add(chunk);
          received += chunk.length;
          if (total > 0) {
            _set(youtubeId,
                DownloadStatus.running((received / total).clamp(0.0, 1.0)));
          }
        },
        onError: (Object e) {
          if (!finished.isCompleted) finished.completeError(e);
        },
        onDone: () {
          if (!finished.isCompleted) finished.complete();
        },
        cancelOnError: true,
      );
      _running[youtubeId] = (sub: sub, done: finished);
      try {
        await finished.future;
      } finally {
        watchdog?.cancel();
        // Not awaited: cancelling may wait for the client's retry loop.
        unawaited(sub.cancel());
        await sink.close();
        _running.remove(youtubeId);
      }
      // Cancelled meanwhile: drop what was received.
      if (!state.containsKey(youtubeId)) {
        if (await part.exists()) await part.delete();
        return;
      }
      await part.rename(DownloadPaths.fileFor(youtubeId, ext).path);
      _set(youtubeId, const DownloadStatus.done());
    } catch (e) {
      _set(youtubeId, null);
      try {
        if (part != null && await part.exists()) await part.delete();
      } catch (_) {}
      rethrow;
    }
  }

  /// Stops a running download and throws away what was received.
  Future<void> cancel(String youtubeId) async {
    final r = _running.remove(youtubeId);
    _set(youtubeId, null);
    if (r != null && !r.done.isCompleted) r.done.complete();
    unawaited(r?.sub.cancel());
    for (final ext in DownloadPaths.extensions) {
      final f = File('${DownloadPaths.fileFor(youtubeId, ext).path}.part');
      try {
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }

  /// Deletes the downloaded file (or stops the download).
  Future<void> remove(String youtubeId) async {
    if (_running.containsKey(youtubeId)) return cancel(youtubeId);
    _set(youtubeId, null);
    for (final ext in DownloadPaths.extensions) {
      final f = DownloadPaths.fileFor(youtubeId, ext);
      try {
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }
}
