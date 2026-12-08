import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'providers/audio_providers.dart';
import 'providers/library_provider.dart';
import 'providers/onboarding_provider.dart';
import 'providers/supabase_provider.dart';
import 'services/download_paths.dart';
import 'services/local_store.dart';
import 'services/purchases_service.dart';
import 'services/storage_service.dart';
import 'services/youtube_audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Loads .env (and silently no-ops if missing, AppConfig will then fail).
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // User is expected to drop a .env before run.
  }

  // Initialise Supabase using credentials from .env.
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );

  // The library lives on the phone: load it (and find downloaded audio)
  // before the first frame, so it shows at once, even offline.
  await DownloadPaths.init();
  final store = await LocalStore.open();
  // Users signed in before this version already know the app.
  final onboarded = await LocalStorageService.onboarded() ||
      Supabase.instance.client.auth.currentSession != null;

  // RevenueCat: a missing key or a device without a store must not stop the
  // app from starting; purchases are simply unavailable then.
  final purchases = await PurchasesService.init();

  // Bring up the background-audio service exposing our [VideoSpotAudioHandler].
  // This must happen before runApp() so the lockscreen notification is ready.
  final audioHandler = await AudioService.init<VideoSpotAudioHandler>(
    builder: () => VideoSpotAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: AppConfig.audioChannelId,
      androidNotificationChannelName: AppConfig.audioChannelName,
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
    ),
  );

  // Hydrate the handler with the user's last saved playback speed BEFORE the
  // first frame so the lockscreen / mini-player never advertises a phantom
  // 1.0x.
  final lastSpeed = await LocalStorageService.lastSpeed();
  await audioHandler.setSpeed(lastSpeed);

  runApp(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audioHandler),
        supabaseClientProvider.overrideWithValue(Supabase.instance.client),
        purchasesServiceProvider.overrideWithValue(purchases),
        localStoreProvider.overrideWithValue(store),
        onboardedProvider.overrideWith((ref) => onboarded),
      ],
      child: const VideoSpotApp(),
    ),
  );
}
