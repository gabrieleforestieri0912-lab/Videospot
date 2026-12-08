import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/playlist.dart';
import '../services/local_store.dart';
import 'library_provider.dart';

/// The user's playlists, saved on the phone with the library.
final playlistsProvider =
    AsyncNotifierProvider<PlaylistsController, List<Playlist>>(
        PlaylistsController.new);

class PlaylistsController extends AsyncNotifier<List<Playlist>> {
  late LocalStore _store;

  @override
  Future<List<Playlist>> build() async {
    _store = ref.watch(localStoreProvider);
    // Rebuild when the library changes (a removed video leaves its
    // playlists, progress shows in the playlist rows, the server import
    // adds playlists).
    ref.watch(libraryProvider);
    return _read();
  }

  List<Playlist> _read() {
    final list = [
      for (final p in _store.playlists)
        Playlist(
          id: p.id,
          userId: 'local',
          name: p.name,
          description: p.description,
          videos: [
            for (final id in p.videoIds)
              if (_store.videos[id] != null) _store.videos[id]!,
          ],
          createdAt: p.createdAt,
          updatedAt: p.updatedAt,
        ),
    ];
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  void _publish() => state = AsyncValue.data(_read());

  Future<void> refresh() async => _publish();

  Future<Playlist?> create({
    required String name,
    String description = '',
    bool isPublic = false,
  }) async {
    final now = DateTime.now();
    final p = StoredPlaylist(
      id: const Uuid().v4(),
      name: name,
      description: description,
      videoIds: [],
      createdAt: now,
      updatedAt: now,
    );
    _store.playlists.add(p);
    _publish();
    await _store.save();
    return state.value?.firstWhere((x) => x.id == p.id);
  }

  Future<void> delete(String playlistId) async {
    _store.playlists.removeWhere((p) => p.id == playlistId);
    _publish();
    await _store.save();
  }

  Future<void> addVideo({
    required String playlistId,
    required String videoId,
  }) async {
    final p = _find(playlistId);
    if (p == null || p.videoIds.contains(videoId)) return;
    p.videoIds.add(videoId);
    p.updatedAt = DateTime.now();
    _publish();
    await _store.save();
  }

  Future<void> removeVideo({
    required String playlistId,
    required String videoId,
  }) async {
    final p = _find(playlistId);
    if (p == null) return;
    p.videoIds.remove(videoId);
    p.updatedAt = DateTime.now();
    _publish();
    await _store.save();
  }

  StoredPlaylist? _find(String id) =>
      _store.playlists.where((p) => p.id == id).firstOrNull;
}
