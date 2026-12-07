import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user.dart';
import '../models/playlist.dart';
import '../models/subscription_plan.dart';
import '../models/video.dart';

/// Typed wrappers around the Supabase client. All Supabase I/O lives here so
/// providers can stay focused on state logic.
class SupabaseService {
  SupabaseService._(this._client);

  final SupabaseClient _client;

  static SupabaseService fromClient(SupabaseClient client) => SupabaseService._(client);

  SupabaseClient get client => _client;
  GoTrueClient get auth => _client.auth;

  // --------------------------------------------------------- auth helpers

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<Session?> currentSession() async => _client.auth.currentSession;
  Future<User?> currentUser() async => _client.auth.currentUser;

  /// Starts the Google OAuth flow in the external browser.
  ///
  /// After the user signs in, Supabase redirects to
  /// `com.videospot.app://login-callback`, which Android routes back into
  /// the app (see the intent-filter in AndroidManifest.xml) and
  /// supabase_flutter exchanges it for a session.
  /// The redirect URL must be allow-listed in the Supabase dashboard under
  /// Authentication → URL Configuration → Redirect URLs.
  ///
  /// Returns true when the browser was launched; the session itself arrives
  /// asynchronously through the deep link (see authStateChanges).
  Future<bool> signInWithGoogle() {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'com.videospot.app://login-callback',
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  /// Creates the user profile row that mirrors the auth user, if missing.
  Future<void> ensureUserProfile({
    required String id,
    required String email,
    required String name,
  }) async {
    final existing = await _client
        .from('users')
        .select('id')
        .eq('id', id)
        .maybeSingle();
    if (existing != null) return;
    await _client.from('users').insert({
      'id': id,
      'email': email,
      'name': name,
    });
  }

  Future<AppUser?> fetchUserProfile(String userId) async {
    final row = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    return AppUser.fromRow(row);
  }

  Future<void> updateUserProfile(AppUser user) async {
    await _client.from('users').update({
      'name': user.name,
      'avatar': user.avatarUrl,
    }).eq('id', user.id);
  }

  // --------------------------------------------------------------- videos

  /// Search for YouTube videos stored in the `videos` table.
  /// Falls back to inserting fresh rows when the title is unknown.
  Future<List<Video>> searchVideos(String query, {int limit = 20}) async {
    final rows = await _client
        .from('videos')
        .select()
        .textSearch('title', query)
        .limit(limit);
    return (rows as List)
        .cast<Map<String, dynamic>>()
        .map(Video.fromCoreRow)
        .toList();
  }

  /// Returns the user's library ordered by most recently played.
  Future<List<Video>> fetchLibrary({
    int page = 1,
    int limit = 50,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    final from = (page - 1) * limit;
    final to = from + limit - 1;

    final rows = await _client
        .from('user_videos')
        .select('*, videos(*)')
        .eq('user_id', user.id)
        .order('updated_at', ascending: false)
        .range(from, to);

    return (rows as List)
        .cast<Map<String, dynamic>>()
        .map(Video.fromUserVideosRow)
        .toList();
  }

  /// Pure metadata lookup (used when importing).
  Future<Video?> fetchVideoByYoutubeId(String youtubeId) async {
    final row = await _client
        .from('videos')
        .select()
        .eq('youtube_id', youtubeId)
        .maybeSingle();
    if (row == null) return null;
    return Video.fromCoreRow(row);
  }

  /// Insert (or update) a video into the global videos catalogue.
  Future<Video> upsertVideo(Map<String, dynamic> fields) async {
    final row = await _client
        .from('videos')
        .upsert(fields, onConflict: 'youtube_id')
        .select()
        .single();
    return Video.fromCoreRow(row);
  }

  /// Add a video to the current user's library. Re-adding one that is
  /// already there keeps its progress.
  ///
  /// Throws [FreeVideoLimit] when a free account has used its hourly
  /// allowance (enforced by a database trigger).
  Future<void> addToLibrary(String videoId) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not authenticated');
    await _guardLimit(() => _client.from('user_videos').upsert(
          {'user_id': user.id, 'video_id': videoId},
          onConflict: 'user_id,video_id',
          ignoreDuplicates: true,
        ));
  }

  /// Adds many videos to the catalogue and to the library in a few requests
  /// (channel import). Videos already in the library are left untouched.
  /// Returns how many were added. All or nothing: throws [FreeVideoLimit]
  /// if the server refuses the batch.
  Future<int> importVideos(List<Map<String, dynamic>> rows) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not authenticated');
    if (rows.isEmpty) return 0;

    final saved = await _client
        .from('videos')
        .upsert(rows, onConflict: 'youtube_id')
        .select('id');
    final ids = [for (final r in saved as List) r['id'] as String];

    final existing = await _client
        .from('user_videos')
        .select('video_id')
        .eq('user_id', user.id)
        .inFilter('video_id', ids);
    final have = {for (final r in existing as List) r['video_id'] as String};
    final fresh = ids.where((id) => !have.contains(id)).toList();
    if (fresh.isEmpty) return 0;

    await _guardLimit(() => _client.from('user_videos').insert([
          for (final id in fresh) {'user_id': user.id, 'video_id': id},
        ]));
    return fresh.length;
  }

  /// Library additions a free account has left this hour; null for Plus.
  Future<int?> freeVideosLeft() async {
    final left = await _client.rpc('free_videos_left');
    return (left as num?)?.toInt();
  }

  Future<void> _guardLimit(Future<dynamic> Function() write) async {
    try {
      await write();
    } on PostgrestException catch (e) {
      if (e.message.contains('free_video_limit')) throw const FreeVideoLimit();
      rethrow;
    }
  }

  Future<void> removeFromLibrary(String videoId) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client
        .from('user_videos')
        .delete()
        .eq('user_id', user.id)
        .eq('video_id', videoId);
  }

  Future<bool> toggleFavorite(String videoId) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not authenticated');

    final existing = await _client
        .from('user_videos')
        .select('is_favorite')
        .eq('user_id', user.id)
        .eq('video_id', videoId)
        .maybeSingle();

    final current =
        (existing?['is_favorite'] as bool?) ?? false;
    final next = !current;

    await _client.from('user_videos').upsert(
      {
        'user_id': user.id,
        'video_id': videoId,
        'is_favorite': next,
      },
      onConflict: 'user_id,video_id',
    );
    return next;
  }

  Future<void> updateProgress({
    required String videoId,
    required double position,
    required double duration,
    bool touchLastPlayed = false,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    final fields = <String, dynamic>{
      'user_id': user.id,
      'video_id': videoId,
      'progress_position': position,
      'progress_duration': duration,
      'completed': position >= duration - 5 && duration > 0,
    };
    // Only bump last_played when a track actually starts, not on every
    // throttled progress tick (which would reorder the library via the
    // updated_at trigger on user_videos).
    if (touchLastPlayed) {
      fields['last_played'] = DateTime.now().toIso8601String();
    }
    await _client.from('user_videos').upsert(fields, onConflict: 'user_id,video_id');
  }

  // ----------------------------------------------------------- playlists

  Future<List<Playlist>> fetchPlaylists() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];
    final rows = await _client
        .from('playlists')
        .select(
          '*, playlist_videos(*, videos(*))',
        )
        .eq('user_id', user.id)
        .order('updated_at', ascending: false);
    return (rows as List)
        .cast<Map<String, dynamic>>()
        .map(Playlist.fromRow)
        .toList();
  }

  Future<Playlist> createPlaylist({
    required String name,
    String description = '',
    bool isPublic = false,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not authenticated');
    final row = await _client
        .from('playlists')
        .insert({
          'user_id': user.id,
          'name': name,
          'description': description,
          'is_public': isPublic,
        })
        .select(
          '*, playlist_videos(*, videos(*))',
        )
        .single();
    return Playlist.fromRow(row);
  }

  Future<void> deletePlaylist(String id) async {
    await _client.from('playlists').delete().eq('id', id);
  }

  Future<void> addVideoToPlaylist({
    required String playlistId,
    required String videoId,
  }) async {
    final last = await _client
        .from('playlist_videos')
        .select('position')
        .eq('playlist_id', playlistId)
        .order('position', ascending: false)
        .limit(1)
        .maybeSingle();
    final nextPos = ((last?['position'] as num?)?.toInt() ?? -1) + 1;

    await _client.from('playlist_videos').insert({
      'playlist_id': playlistId,
      'video_id': videoId,
      'position': nextPos,
    });
  }

  Future<void> removeVideoFromPlaylist({
    required String playlistId,
    required String videoId,
  }) async {
    await _client
        .from('playlist_videos')
        .delete()
        .eq('playlist_id', playlistId)
        .eq('video_id', videoId);
  }

  // ------------------------------------------------------------ feedback

  /// Stores a user-submitted feedback row (read by the owner, not by the app).
  Future<void> submitFeedback({
    required String message,
    String name = '',
    String email = '',
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not authenticated');
    await _client.from('feedback').insert({
      'user_id': user.id,
      if (name.isNotEmpty) 'name': name,
      if (email.isNotEmpty) 'email': email,
      'message': message,
    });
  }

  // ---------------------------------------------------- account deletion

  /// Permanently deletes the signed-in user and all their data, through the
  /// `delete_my_account` database function (see supabase/schema.sql).
  /// Both stores require in-app account deletion for apps with sign-in.
  Future<void> deleteAccount() async {
    await _client.rpc('delete_my_account');
    await _client.auth.signOut();
  }

  // ---------------------------------------------- subscription / plans

  /// Asks the server to read the subscription from RevenueCat and store it
  /// on the user row. Called right after a purchase or restore so Plus
  /// unlocks without waiting for the webhook.
  Future<void> syncSubscription() async {
    await _client.functions.invoke('revenuecat-sync');
  }

  Future<List<SubscriptionPlan>> fetchPlans() async {
    final rows = await _client
        .from('subscription_plans')
        .select()
        .eq('is_active', true)
        .order('sort_order');
    return (rows as List)
        .cast<Map<String, dynamic>>()
        .map(SubscriptionPlan.fromRow)
        .toList();
  }
}
/// The free plan's hourly limit on new library videos was reached.
class FreeVideoLimit implements Exception {
  const FreeVideoLimit();
}
