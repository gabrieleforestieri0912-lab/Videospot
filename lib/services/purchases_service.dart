import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../config/app_config.dart';

/// Thin wrapper around RevenueCat.
///
/// Every method is safe to call when RevenueCat is not configured (no key in
/// `.env`, desktop, tests): reads return null/false and purchases throw
/// [PurchasesUnavailable], so the rest of the app never has to check.
class PurchasesService {
  PurchasesService._(this.enabled);

  /// A service that never talks to a store.
  factory PurchasesService.disabled() => PurchasesService._(false);

  final bool enabled;

  /// Configures RevenueCat with the platform's public key, if there is one.
  static Future<PurchasesService> init() async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return PurchasesService.disabled();
    }
    final key = Platform.isIOS
        ? AppConfig.revenueCatIosKey
        : AppConfig.revenueCatAndroidKey;
    if (key.isEmpty) return PurchasesService.disabled();
    try {
      if (kDebugMode) await Purchases.setLogLevel(LogLevel.debug);
      await Purchases.configure(PurchasesConfiguration(key));
      return PurchasesService._(true);
    } catch (e) {
      debugPrint('RevenueCat could not be configured: $e');
      return PurchasesService.disabled();
    }
  }

  /// Ties purchases to the Supabase user, so the webhook can find them.
  Future<void> identify(String userId) async {
    if (!enabled) return;
    await Purchases.logIn(userId);
  }

  /// Back to an anonymous RevenueCat user (on sign-out).
  Future<void> reset() async {
    if (!enabled) return;
    if (await Purchases.isAnonymous) return;
    await Purchases.logOut();
  }

  /// The offering marked "current" in the RevenueCat dashboard.
  Future<Offering?> currentOffering() async {
    if (!enabled) return null;
    return (await Purchases.getOfferings()).current;
  }

  /// Buys [package]. Returns null if the user closed the store sheet.
  Future<CustomerInfo?> purchase(Package package) async {
    if (!enabled) throw const PurchasesUnavailable();
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return result.customerInfo;
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError) {
        return null;
      }
      rethrow;
    }
  }

  Future<CustomerInfo> restore() async {
    if (!enabled) throw const PurchasesUnavailable();
    return Purchases.restorePurchases();
  }

  Future<CustomerInfo?> customerInfo() async {
    if (!enabled) return null;
    return Purchases.getCustomerInfo();
  }

  /// Emits every time RevenueCat learns something new about the user
  /// (purchase, renewal, refund, restore on another device).
  Stream<CustomerInfo> customerInfoUpdates() {
    if (!enabled) return const Stream.empty();
    late final StreamController<CustomerInfo> controller;
    void listener(CustomerInfo info) => controller.add(info);
    controller = StreamController<CustomerInfo>(
      onListen: () => Purchases.addCustomerInfoUpdateListener(listener),
      onCancel: () => Purchases.removeCustomerInfoUpdateListener(listener),
    );
    return controller.stream;
  }

  static bool hasPlus(CustomerInfo? info) =>
      info?.entitlements.active.containsKey(AppConfig.plusEntitlement) ??
      false;

  /// Human-readable message for a failed purchase or restore.
  static String describeError(Object e) {
    if (e is PurchasesUnavailable) {
      return 'Gli acquisti non sono disponibili su questo dispositivo.';
    }
    if (e is PlatformException) {
      return switch (PurchasesErrorHelper.getErrorCode(e)) {
        PurchasesErrorCode.networkError ||
        PurchasesErrorCode.offlineConnectionError =>
          'Sei offline. Riprova appena torna la connessione.',
        PurchasesErrorCode.paymentPendingError =>
          'Pagamento in attesa di conferma: Plus si attiva appena lo store lo approva.',
        PurchasesErrorCode.purchaseNotAllowedError =>
          'Su questo dispositivo gli acquisti sono bloccati (controlla le restrizioni dell’account).',
        PurchasesErrorCode.productAlreadyPurchasedError =>
          'Hai già questo abbonamento. Tocca Ripristina per riattivarlo.',
        PurchasesErrorCode.storeProblemError =>
          'Lo store non risponde. Riprova tra qualche minuto.',
        _ => 'Acquisto non riuscito. Riprova tra qualche minuto.',
      };
    }
    return 'Acquisto non riuscito. Riprova tra qualche minuto.';
  }
}

class PurchasesUnavailable implements Exception {
  const PurchasesUnavailable();
}
