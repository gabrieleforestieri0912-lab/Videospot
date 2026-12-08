import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where downloaded audio lives: `<documents>/audio/<youtubeId>.<ext>`.
/// Initialised once in `main.dart`, so the audio handler can check for a
/// file synchronously before asking YouTube for a stream.
class DownloadPaths {
  DownloadPaths._();

  static Directory? _dir;

  static const extensions = ['m4a', 'webm'];

  static Future<void> init() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/audio');
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
  }

  static Directory get dir {
    final d = _dir;
    if (d == null) throw StateError('DownloadPaths.init() was not called');
    return d;
  }

  static File fileFor(String youtubeId, String ext) =>
      File('${dir.path}/$youtubeId.$ext');

  /// The finished download for [youtubeId], if there is one.
  static File? existing(String youtubeId) {
    if (_dir == null) return null;
    for (final ext in extensions) {
      final f = fileFor(youtubeId, ext);
      if (f.existsSync()) return f;
    }
    return null;
  }

  /// YouTube ids of every finished download.
  static Set<String> all() {
    if (_dir == null) return {};
    final out = <String>{};
    for (final e in dir.listSync()) {
      final name = e.uri.pathSegments.last;
      final dot = name.lastIndexOf('.');
      if (dot <= 0) continue;
      if (extensions.contains(name.substring(dot + 1))) {
        out.add(name.substring(0, dot));
      }
    }
    return out;
  }
}
