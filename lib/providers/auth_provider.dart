import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import 'supabase_provider.dart';

/// Holds the *current* authenticated profile (the row in the `users` table).
/// `null` means either a guest or a state where the auth claim is present but
/// the profile hasn't been fetched yet.
final currentUserProvider =
    AsyncNotifierProvider<CurrentUserController, AppUser?>(
        CurrentUserController.new);

class CurrentUserController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    // Rebuild whenever Supabase auth changes (sign-in, sign-out, or the
    // OAuth deep link coming back from Google) so the router can redirect.
    ref.watch(authStateProvider);

    final supabase = ref.watch(supabaseServiceProvider);
    final session = await supabase.currentSession();
    if (session == null) return null;

    final user = await supabase.fetchUserProfile(session.user.id);
    if (user != null) {
      await _identifyPurchases(user.id);
      return user;
    }

    // The auth user exists but the profile row is missing (e.g. sign-up with
    // email confirmation enabled never created it). Create it on the fly so
    // the router doesn't bounce an authenticated user back to /login forever.
    await supabase.ensureUserProfile(
      id: session.user.id,
      email: session.user.email ?? '',
      name: (session.user.userMetadata?['name'] as String?) ?? 'User',
    );
    await _identifyPurchases(session.user.id);
    return supabase.fetchUserProfile(session.user.id);
  }

  /// Tells RevenueCat which Supabase user is buying, so purchases and the
  /// webhook point at the same row. Never blocks sign-in.
  Future<void> _identifyPurchases(String userId) async {
    try {
      await ref.read(purchasesServiceProvider).identify(userId);
    } catch (_) {}
  }

  Future<void> _resetPurchases() async {
    try {
      await ref.read(purchasesServiceProvider).reset();
    } catch (_) {}
  }

  /// Starts Google sign-in.
  ///
  /// This only launches the browser; the session arrives asynchronously via
  /// the `com.videospot.app://login-callback` deep link, which rebuilds this
  /// provider through [authStateProvider] and lets the router move the user
  /// to the library.
  Future<void> signInWithGoogle() async {
    final supabase = ref.read(supabaseServiceProvider);
    final launched = await supabase.signInWithGoogle();
    if (!launched) {
      throw Exception('Could not open the Google sign-in page.');
    }
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    await _resetPurchases();
    await ref.read(supabaseServiceProvider).signOut();
    ref.invalidateSelf();
    state = const AsyncValue.data(null);
  }

  /// Deletes the account and everything in it, then signs out.
  Future<void> deleteAccount() async {
    await ref.read(supabaseServiceProvider).deleteAccount();
    await _resetPurchases();
    ref.invalidateSelf();
    state = const AsyncValue.data(null);
  }

  /// Re-reads the profile (e.g. after a purchase) without showing a
  /// loading state.
  Future<void> refresh() async {
    final session = await ref.read(supabaseServiceProvider).currentSession();
    if (session == null) return;
    final user =
        await ref.read(supabaseServiceProvider).fetchUserProfile(session.user.id);
    state = AsyncValue.data(user);
  }
}