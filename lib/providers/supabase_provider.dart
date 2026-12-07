import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/purchases_service.dart';
import '../services/supabase_service.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  throw UnimplementedError(
    'supabaseClientProvider must be overridden in ProviderScope.',
  );
});

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService.fromClient(ref.watch(supabaseClientProvider));
});

/// RevenueCat. Overridden in `main.dart` with the configured instance;
/// disabled by default (tests, desktop, missing key).
final purchasesServiceProvider = Provider<PurchasesService>((ref) {
  return PurchasesService.disabled();
});

final authStateProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange.map((event) => event.session?.user);
});
