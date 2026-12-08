import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/account_screen.dart';
import '../screens/gallery_screen.dart';
import '../screens/home_shell.dart';
import '../screens/import_screen.dart';
import '../screens/player_screen.dart';
import '../screens/premium_screen.dart';
import '../screens/playlist_detail_screen.dart';
import '../screens/playlists_screen.dart';
import '../screens/welcome_screen.dart';
import '../theme/app_motion.dart';

/// Single source of truth for navigation. Routes change based on whether the
/// user has a valid session.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/gallery',
    refreshListenable: _AuthRefreshNotifier(ref),
    redirect: (context, state) {
      final userAsync = ref.read(currentUserProvider);

      // While the initial session is being restored, don't redirect yet:
      // otherwise a signed-in user is briefly bounced to /welcome on launch.
      if (userAsync.isLoading && !userAsync.hasValue) return null;

      final user = userAsync.valueOrNull;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      final isWelcome = state.matchedLocation == '/welcome';

      if (user == null && !isAuthRoute && !isWelcome) return '/welcome';
      if (user != null && (isAuthRoute || isWelcome)) return '/gallery';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      // Kept for old deep links: sign-in happens on the welcome screen.
      GoRoute(path: '/login', redirect: (_, __) => '/welcome'),
      GoRoute(path: '/register', redirect: (_, __) => '/welcome'),
      ShellRoute(
        builder: (_, __, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: '/gallery',
            builder: (_, __) => const GalleryScreen(),
          ),
          GoRoute(
            path: '/playlists',
            builder: (_, __) => const PlaylistsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => PlaylistDetailScreen(
                  playlistId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/account',
            builder: (_, __) => const AccountScreen(),
          ),
        ],
      ),
      // The player rises from the bottom edge, where the mini player and
      // the tapped row are (origin awareness), and is not opaque, so dragging
      // it down reveals the library underneath.
      GoRoute(
        path: '/player',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          opaque: false,
          transitionDuration: AppMotion.standard,
          reverseTransitionDuration: AppMotion.quick,
          child: const PlayerScreen(),
          transitionsBuilder: (context, animation, _, child) {
            if (AppMotion.reduced(context)) {
              return FadeTransition(opacity: animation, child: child);
            }
            return SlideTransition(
              position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                  .animate(CurvedAnimation(
                parent: animation,
                curve: AppMotion.enter,
                reverseCurve: AppMotion.exit,
              )),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: '/import',
        builder: (_, state) => ImportScreen(
          sharedLink: state.extra is String ? state.extra as String : null,
        ),
      ),
      GoRoute(
        path: '/premium',
        pageBuilder: (_, __) => const MaterialPage(
          fullscreenDialog: true,
          child: PremiumScreen(),
        ),
      ),
    ],
  );
});

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(currentUserProvider, (_, __) => notifyListeners());
  }
}
