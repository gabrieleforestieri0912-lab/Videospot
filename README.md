# Videospot (Flutter)

A pure-black + violet Flutter app to listen to YouTube audio in the background, with lockscreen / Android Auto controls, playlists, favourites, sleep timer and a Plus subscription sold through Google Play and the App Store (via RevenueCat).

## Tech stack

- **Flutter 3.44+**
- **RevenueCat** (`purchases_flutter`) for in-app subscriptions
- **Riverpod** for state management
- **Supabase** for auth + Postgres + RLS (no Node.js backend anymore)
- **`just_audio` + `audio_service`** for background playback with media notifications
- **`youtube_explode_dart`** to lazily resolve YouTube audio streams (URLs expire, so we resolve at play time)
- **`go_router`** for navigation
- **`cached_network_image`** for thumbnails

## Project structure

```
lib/
├── main.dart                     # bootstrap: env, Supabase, AudioService
├── app.dart                      # root Material + dark theme
├── config/app_config.dart        # .env loader
├── theme/                        # black + violet palette + gradients + ThemeData
├── models/                       # AppUser, Video, Playlist, SubscriptionPlan
├── services/
│   ├── supabase_service.dart     # typed CRUD around postgres
│   ├── youtube_service.dart      # URL parsing + metadata extraction
│   ├── youtube_audio_handler.dart# the heart: just_audio + lockscreen wiring
│   ├── import_queue_service.dart # offline-safe import queue (SharedPreferences)
│   └── storage_service.dart      # small user prefs (speed, repeat, shuffle)
├── providers/                    # Riverpod: auth, library, playlists, player…
├── widgets/                      # GradientBackground, MiniPlayer, VideoTile, …
├── router/app_router.dart        # go_router with auth-aware redirect
└── screens/
    ├── auth/login_screen.dart
    ├── auth/register_screen.dart
    ├── home_shell.dart
    ├── gallery_screen.dart
    ├── playlists_screen.dart
    ├── playlist_detail_screen.dart
    ├── account_screen.dart
    ├── import_screen.dart
    └── player_screen.dart
```

## Prerequisites

- Flutter SDK 3.22+ (`flutter --version`)
- Dart 3.4+
- Android Studio / Xcode for emulators
- A Supabase project (free tier is fine)

## Setup

### 1. Clone & install

```bash
git clone <your repo>
cd videospot
flutter pub get
```

### 2. Environment variables

Copy the example file and fill in your Supabase keys.

```bash
cp .env.example .env
```

Edit `.env` (only **public** keys — it is bundled into the app):

```
SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOi...
REVENUECAT_ANDROID_KEY=goog_...
REVENUECAT_IOS_KEY=appl_...
```

> Never put `SUPABASE_SERVICE_ROLE_KEY` or the RevenueCat secret key (`sk_...`) in `.env`.
> Those belong to the Supabase Edge Function secrets, not to the client app.

### 3. Supabase database

The complete schema lives in **`supabase/schema.sql`**. Paste it into the
Supabase SQL editor (or run it with `psql`) on a fresh project. It creates the
tables `users`, `videos`, `user_videos`, `playlists`, `playlist_videos`,
`subscription_plans`, `feedback` — plus Row Level Security so users only see
their own data, the INSERT/UPDATE policies the import flow needs on the shared
`videos` catalog, the subscription plans, and the server-side checks for Plus.

On an existing database run the files in `supabase/migrations/` in order
instead.

### 4. Configure Auth providers

In your Supabase project:

- Enable **Email / password** in *Authentication → Providers*.
- Disable email confirmation if you want instant sign-ups (optional).
- Add these redirect URLs (none required for native apps, but handy for development).

### 5. Generate platform projects

If you cloned an existing repo that has only the `lib/` Dart code, regenerate the native shells:

```bash
flutter create --org com.videospot --project-name videospot --platforms=android,ios .
```

Then merge/replace with the provided native config files in this repo:

- `android/app/src/main/AndroidManifest.xml`
- `android/app/build.gradle.kts` (minSdk **23** required by audio_service)
- `ios/Runner/Info.plist` (`UIBackgroundModes = audio` is essential)
- `ios/Runner/AppDelegate.swift`

### 6. Run

```bash
flutter run             # auto-detect device
flutter run -d android  # or
flutter run -d ios
```

## Background playback behaviour

- `audio_service` registers a foreground service on Android (visible media notification) and uses the audio background mode on iOS.
- A single **`VideoSpotAudioHandler`** lives for the whole app lifetime, owned by Riverpod (`audioHandlerProvider`).
- Queue: a list of `YtMediaItem`. **Stream URLs are resolved lazily** inside `skipToQueueItem(index)` because YouTube URLs expire (~6h).
- Auto-advance on track end (`ProcessingState.completed`) by calling `skipToNext()` inside the handler.

## Subscriptions (Plus)

Purchases go through Google Play Billing and StoreKit via RevenueCat. The
Edge Functions `revenuecat-webhook` and `revenuecat-sync` write the state to
`public.users`; clients cannot change it. Free accounts can add 10 videos per
hour (database trigger), Plus accounts are unlimited and can import whole
channels. Setup steps: `docs/AUDIT_STORE.md`, section 4.3.

## Troubleshooting

- **"Supabase env missing"** — `.env` not loaded or empty. Run `cp .env.example .env` and edit it.
- **Lockscreen controls don't appear** — confirm `AudioService.init` ran in `main()` *before* `runApp()`.
- **Network errors during import** — nothing is saved; the import screen asks to retry.
- **YouTube block** — `youtube_explode_dart` periodically gets 429 from Google. Cached stream URLs (`_resolvedUrls`) make replays resilient.

## License

MIT
