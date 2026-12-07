/// A row of `subscription_plans`: copy and fallback price for one package.
/// The price actually charged is the store's, read from RevenueCat.
class SubscriptionPlan {
  final String id;
  final String planKey; // 'free' | 'plus_monthly' | 'plus_yearly'
  final String name;
  final double price;
  final String currency;
  final String interval; // 'month' | 'year'
  final List<String> features;
  final String? entitlement;
  final String? rcPackageId; // '$rc_monthly' | '$rc_annual'

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.interval,
    required this.features,
    this.planKey = '',
    this.entitlement,
    this.rcPackageId,
  });

  factory SubscriptionPlan.fromRow(Map<String, dynamic> row) => SubscriptionPlan(
        id: row['id'] as String,
        planKey: (row['plan_key'] as String?) ?? '',
        name: (row['name'] as String?) ?? 'Piano',
        price: (row['price'] as num?)?.toDouble() ?? 0,
        currency: (row['currency'] as String?) ?? 'EUR',
        interval: (row['interval'] as String?) ?? 'month',
        features: ((row['features'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        entitlement: row['entitlement'] as String?,
        rcPackageId: row['rc_package_id'] as String?,
      );

  bool get isPaid => price > 0;
  bool get isYearly => interval == 'year';

  /// "4,99 €", formatted the Italian way.
  String get displayAmount => formatEuro(price, currency);
}

String formatEuro(double amount, [String currency = 'EUR']) {
  final fixed = amount.toStringAsFixed(2).replaceAll('.', ',');
  return currency.toUpperCase() == 'EUR' ? '$fixed €' : '$fixed $currency';
}
