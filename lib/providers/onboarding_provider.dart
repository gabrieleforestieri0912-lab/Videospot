import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';

/// Whether the welcome screen was already passed. Read from disk in
/// `main.dart`; [finishOnboarding] saves it.
final onboardedProvider = StateProvider<bool>((ref) => false);

Future<void> finishOnboarding(WidgetRef ref) async {
  ref.read(onboardedProvider.notifier).state = true;
  await LocalStorageService.setOnboarded();
}
