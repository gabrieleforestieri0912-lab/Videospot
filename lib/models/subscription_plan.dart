class SubscriptionPlan {
  final String id;
  final String name;
  final double price;
  final String currency;
  final String interval; // 'month', 'year'
  final List<String> features;
  final bool highlight;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.interval,
    required this.features,
    this.highlight = false,
  });

  factory SubscriptionPlan.fromRow(Map<String, dynamic> row) {
    final name = row['name'] as String? ?? 'Plan';
    return SubscriptionPlan(
      id: row['id'] as String,
      name: name,
      price: (row['price'] as num?)?.toDouble() ?? 0,
      currency: (row['currency'] as String?) ?? 'EUR',
      interval: (row['interval'] as String?) ?? 'month',
      features:
          ((row['features'] as List?) ?? const []).map((e) => e.toString()).toList(),
      highlight: ((row['price'] as num?) ?? 0) > 0,
    );
  }

  bool get isYearly => interval == 'year';

  /// "4,99 €" (no interval).
  String get displayAmount {
    if (price == 0) return 'Gratis';
    final fixed = price.toStringAsFixed(2).replaceAll('.', ',');
    return currency.toUpperCase() == 'EUR' ? '$fixed €' : '$fixed $currency';
  }

  /// "4,99 € al mese".
  String get displayPeriod =>
      price == 0 ? 'Gratis' : '$displayAmount ${isYearly ? 'all’anno' : 'al mese'}';

  String get displayPrice {
    if (price == 0) return 'Free';
    final symbol = switch (currency.toUpperCase()) {
      'EUR' => '€',
      'USD' => r'$',
      'GBP' => '£',
      _ => '$currency ',
    };
    final fixed = price.toStringAsFixed(2);
    return '$symbol$fixed / $interval';
  }
}
