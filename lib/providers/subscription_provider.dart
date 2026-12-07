import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../models/subscription_plan.dart';
import '../services/purchases_service.dart';
import '../services/supabase_service.dart';
import 'auth_provider.dart';
import 'supabase_provider.dart';

/// Plans from `subscription_plans`: features copy and fallback prices.
final subscriptionProvider =
    AsyncNotifierProvider<SubscriptionController, List<SubscriptionPlan>>(
        SubscriptionController.new);

class SubscriptionController extends AsyncNotifier<List<SubscriptionPlan>> {
  late SupabaseService _supabase;

  @override
  Future<List<SubscriptionPlan>> build() async {
    _supabase = ref.watch(supabaseServiceProvider);
    // Plans are protected by RLS: wait for a signed-in user.
    final user = await ref.watch(currentUserProvider.future);
    if (user == null) return const [];
    return _supabase.fetchPlans();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_supabase.fetchPlans);
  }
}

/// The RevenueCat offering marked "current". Null when purchases are not
/// available on this device.
final offeringProvider = FutureProvider<Offering?>((ref) async {
  // Waiting for the user makes sure RevenueCat has been told who they are.
  await ref.watch(currentUserProvider.future);
  return ref.watch(purchasesServiceProvider).currentOffering();
});

/// Live RevenueCat customer info for the signed-in user.
final customerInfoProvider = StreamProvider<CustomerInfo?>((ref) async* {
  final purchases = ref.watch(purchasesServiceProvider);
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) {
    yield null;
    return;
  }
  yield await purchases.customerInfo();
  yield* purchases.customerInfoUpdates();
});

/// Whether Plus features are unlocked. The server row is the reference;
/// RevenueCat's local answer covers the seconds between a purchase and the
/// server catching up.
final isPlusProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  final info = ref.watch(customerInfoProvider).valueOrNull;
  return (user?.isPremium ?? false) || PurchasesService.hasPlus(info);
});

/// One choice on the paywall: a store package, its copy, and how to show it.
class PlanOption {
  const PlanOption({required this.yearly, this.package, this.plan});

  final bool yearly;
  final Package? package;
  final SubscriptionPlan? plan;

  /// False when the store could not be reached: the price is shown from the
  /// database but the button is disabled.
  bool get purchasable => package != null;

  StoreProduct? get _product => package?.storeProduct;

  double get price => _product?.price ?? plan?.price ?? 0;

  /// Price as the store formats it for the user's country ("4,99 €").
  String get priceString =>
      _product?.priceString ?? plan?.displayAmount ?? formatEuro(price);

  /// "3,33 € al mese" for yearly plans.
  String? get perMonthString {
    if (!yearly) return null;
    final fromStore = _product?.pricePerMonthString;
    return '${fromStore ?? formatEuro(price / 12)} al mese';
  }

  String get periodLabel => yearly ? 'all’anno' : 'al mese';

  /// Free trial length, from the store: "7 giorni", "1 mese"… or null.
  String? get trialLabel {
    final product = _product;
    if (product == null) return null;
    // Google Play: free phase of the default offer.
    final free = product.defaultOption?.freePhase?.billingPeriod;
    if (free != null) return _period(free.unit, free.value);
    // App Store: introductory offer at price 0.
    final intro = product.introductoryPrice;
    if (intro != null && intro.price == 0) {
      return _period(intro.periodUnit, intro.periodNumberOfUnits * intro.cycles);
    }
    return null;
  }

  static String? _period(PeriodUnit unit, int n) => switch (unit) {
        PeriodUnit.day => n == 1 ? '1 giorno' : '$n giorni',
        PeriodUnit.week => n == 1 ? '1 settimana' : '$n settimane',
        PeriodUnit.month => n == 1 ? '1 mese' : '$n mesi',
        PeriodUnit.year => n == 1 ? '1 anno' : '$n anni',
        PeriodUnit.unknown => null,
      };
}

/// Paywall options: store packages when available, otherwise the database
/// plans (shown but not purchasable). Yearly first.
List<PlanOption> buildPlanOptions(
  Offering? offering,
  List<SubscriptionPlan> plans,
) {
  final paid = plans.where((p) => p.isPaid).toList();
  SubscriptionPlan? planFor(Package p) =>
      paid.where((x) => x.rcPackageId == p.identifier).firstOrNull ??
      paid
          .where((x) => x.isYearly == (p.packageType == PackageType.annual))
          .firstOrNull;

  if (offering != null) {
    final packages = [
      if (offering.annual != null) offering.annual!,
      if (offering.monthly != null) offering.monthly!,
    ];
    if (packages.isNotEmpty) {
      return [
        for (final p in packages)
          PlanOption(
            yearly: p.packageType == PackageType.annual,
            package: p,
            plan: planFor(p),
          ),
      ];
    }
  }
  final fallback = [...paid]
    ..sort((a, b) => (b.isYearly ? 1 : 0) - (a.isYearly ? 1 : 0));
  return [for (final p in fallback) PlanOption(yearly: p.isYearly, plan: p)];
}

/// Purchase and restore, plus the server sync that follows them.
final purchaseActionsProvider = Provider<PurchaseActions>(PurchaseActions.new);

class PurchaseActions {
  PurchaseActions(this._ref);
  final Ref _ref;

  PurchasesService get _purchases => _ref.read(purchasesServiceProvider);

  /// Returns true when Plus is active afterwards, false if the user
  /// cancelled. Throws on store errors (see [PurchasesService.describeError]).
  Future<bool> buy(PlanOption option) async {
    final package = option.package;
    if (package == null) throw const PurchasesUnavailable();
    final info = await _purchases.purchase(package);
    if (info == null) return false;
    await _afterChange();
    return PurchasesService.hasPlus(info);
  }

  /// Returns true when restoring found an active Plus subscription.
  Future<bool> restore() async {
    final info = await _purchases.restore();
    await _afterChange();
    return PurchasesService.hasPlus(info);
  }

  /// Writes the new state to Supabase now, rather than waiting for the
  /// webhook, then reloads the profile. A failure here is not fatal: the
  /// webhook will catch up and the local entitlement already unlocks Plus.
  Future<void> _afterChange() async {
    try {
      await _ref.read(supabaseServiceProvider).syncSubscription();
    } catch (e) {
      debugPrint('Subscription sync failed, waiting for webhook: $e');
    }
    await _ref.read(currentUserProvider.notifier).refresh();
  }
}
