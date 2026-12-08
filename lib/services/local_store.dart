import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/video.dart';

/// A playlist as stored on the phone: the videos are referenced by YouTube
/// id and resolved against the library when read.
class StoredPlaylist {
  StoredPlaylist({
    required this.id,
    required this.name,
    required this.videoIds,
    required this.createdAt,
    required this.updatedAt,
    this.description = '',
  });

  final String id;
  String name;
  String description;
  final List<String> videoIds;
  final DateTime createdAt;
  DateTime updatedAt;

  factory StoredPlaylist.fromJson(Map<String, dynamic> j) => StoredPlaylist(
        id: j['id'] as String,
        name: j['name'] as String? ?? 'Playlist',
        description: j['description'] as String? ?? '',
        videoIds: [for (final v in (j['videoIds'] as List? ?? const [])) v as String],
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'videoIds': videoIds,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

/// Everything the user keeps (library, playlists, progress, favourites)
/// lives in one JSON file in the app's documents folder: no account and no
/// network needed. Videos are keyed by their YouTube id.
///
/// Reads are synchronous from memory; every change is written back to disk,
/// one write at a time, through a temporary file so a crash never leaves a
/// half-written library.
class LocalStore {
  LocalStore._(this._file);

  final File _file;

  /// Library videos, keyed by YouTube id, with when each was last added or
  /// played (the library is ordered by it, newest first).
  final Map<String, Video> videos = {};
  final Map<String, DateTime> updatedAt = {};
  final List<StoredPlaylist> playlists = [];

  /// When each video was added, for the free plan's hourly limit.
  final List<DateTime> additions = [];

  /// Accounts whose server library was already copied to this phone.
  final Set<String> importedAccounts = {};

  Future<void> _writing = Future.value();

  static Future<LocalStore> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final store = LocalStore._(File('${dir.path}/videospot_library.json'));
    await store._load();
    return store;
  }

  /// An empty store that is never saved (tests, previews).
  factory LocalStore.memory() => LocalStore._(File(''));

  Future<void> _load() async {
    if (!await _file.exists()) return;
    try {
      final j = jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
      for (final e in (j['videos'] as List? ?? const [])) {
        final m = e as Map<String, dynamic>;
        final v = Video.fromJson(m['video'] as Map<String, dynamic>);
        videos[v.id] = v;
        updatedAt[v.id] =
            DateTime.tryParse(m['updatedAt'] as String? ?? '') ?? DateTime.now();
      }
      for (final p in (j['playlists'] as List? ?? const [])) {
        playlists.add(StoredPlaylist.fromJson(p as Map<String, dynamic>));
      }
      for (final a in (j['additions'] as List? ?? const [])) {
        final t = DateTime.tryParse(a as String);
        if (t != null) additions.add(t);
      }
      importedAccounts.addAll(
          [for (final a in (j['importedAccounts'] as List? ?? const [])) a as String]);
    } catch (_) {
      // A corrupt file must not stop the app: keep it aside and start empty.
      try {
        await _file.rename('${_file.path}.broken');
      } catch (_) {}
    }
  }

  /// Library newest first.
  List<Video> library() {
    final list = videos.values.toList();
    list.sort((a, b) => (updatedAt[b.id] ?? DateTime(0))
        .compareTo(updatedAt[a.id] ?? DateTime(0)));
    return list;
  }

  /// Saves the current state. Writes never overlap; the last one wins.
  Future<void> save() {
    if (_file.path.isEmpty) return Future.value();
    final snapshot = jsonEncode({
      'version': 1,
      'videos': [
        for (final v in videos.values)
          {
            'video': v.toJson(),
            'updatedAt': (updatedAt[v.id] ?? DateTime.now()).toIso8601String(),
          },
      ],
      'playlists': [for (final p in playlists) p.toJson()],
      'additions': [for (final a in additions) a.toIso8601String()],
      'importedAccounts': importedAccounts.toList(),
    });
    _writing = _writing.then((_) async {
      final tmp = File('${_file.path}.tmp');
      await tmp.writeAsString(snapshot, flush: true);
      await tmp.rename(_file.path);
    }).catchError((_) {});
    return _writing;
  }
}
