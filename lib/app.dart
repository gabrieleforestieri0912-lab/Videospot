import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/onboarding_provider.dart';
import 'router/app_router.dart';
import 'services/share_intent_service.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class VideoSpotApp extends ConsumerStatefulWidget {
  const VideoSpotApp({super.key});

  @override
  ConsumerState<VideoSpotApp> createState() => _VideoSpotAppState();
}

class _VideoSpotAppState extends ConsumerState<VideoSpotApp> {
  StreamSubscription<String>? _shareSub;
  late final GoRouter _router = ref.read(appRouterProvider);

  /// A link shared from another app, waiting for the router to be on a
  /// screen.
  String? _sharedLink;

  @override
  void initState() {
    super.initState();
    // The router settles on a screen after start-up and after sign-in:
    // both are moments when a waiting shared link can be opened.
    _router.routerDelegate.addListener(_scheduleShare);
    _shareSub = ShareIntentService.instance.links.listen((link) {
      _sharedLink = link;
      _scheduleShare();
    });
    ShareIntentService.instance.start();

    // Status and navigation bars blend into the black background.
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _shareSub?.cancel();
    _router.routerDelegate.removeListener(_scheduleShare);
    super.dispose();
  }

  // Not straight from a router notification: navigating while the router is
  // notifying its listeners is not allowed.
  void _scheduleShare() {
    if (_sharedLink != null) Future.microtask(_openSharedLink);
  }

  /// Opens the import screen with the shared link, which adds it right away.
  void _openSharedLink() {
    final link = _sharedLink;
    if (link == null || !mounted) return;
    final router = _router;
    final config = router.routerDelegate.currentConfiguration;
    // Not on a screen yet.
    if (config.isEmpty) return;
    // Sharing a first video is as good as tapping "Inizia": the router then
    // moves to the library, and its notification brings us back here.
    if (config.uri.path == '/welcome') {
      unawaited(finishOnboarding(ref));
      return;
    }
    _sharedLink = null;
    if (config.uri.path == '/import') {
      router.pushReplacement('/import', extra: link);
    } else {
      router.push('/import', extra: link);
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Videospot',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      locale: const Locale('it'),
      supportedLocales: const [Locale('it'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        // Respect the system text size, but cap it so the player controls
        // still fit on small phones.
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
