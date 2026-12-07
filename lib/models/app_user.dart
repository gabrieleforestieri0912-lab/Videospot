/// Domain user: the row in public.users that mirrors the Supabase auth user.
///
/// The subscription fields are written only by the RevenueCat Edge Functions
/// (a database trigger ignores client writes to them).
class AppUser {
  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final String role; // 'free' | 'premium'

  /// End of the paid period. Null with role 'premium' means a grant that does
  /// not expire (lifetime or promotional).
  final DateTime? currentPeriodEnd;
  final String? subscriptionProductId;

  /// 'play_store', 'app_store', 'stripe', 'promotional', …
  final String? subscriptionStore;

  /// 'normal', 'trial' or 'intro'.
  final String? subscriptionPeriodType;
  final bool? willRenew;
  final bool billingIssue;

  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.role = 'free',
    this.currentPeriodEnd,
    this.subscriptionProductId,
    this.subscriptionStore,
    this.subscriptionPeriodType,
    this.willRenew,
    this.billingIssue = false,
  });

  /// Plus is active: premium role and the period has not ended.
  bool get isPremium =>
      role == 'premium' &&
      (currentPeriodEnd == null || currentPeriodEnd!.isAfter(DateTime.now()));

  bool get isTrial => subscriptionPeriodType == 'trial';

  factory AppUser.fromRow(Map<String, dynamic> row) {
    DateTime? date(String key) =>
        row[key] != null ? DateTime.tryParse(row[key] as String)?.toLocal() : null;
    return AppUser(
      id: row['id'] as String,
      email: row['email'] as String,
      name: (row['name'] as String?) ?? 'Utente',
      avatarUrl: row['avatar'] as String?,
      role: (row['subscription_type'] as String?) ?? 'free',
      currentPeriodEnd: date('current_period_end') ?? date('subscription_expiry'),
      subscriptionProductId: row['subscription_product_id'] as String?,
      subscriptionStore: row['subscription_store'] as String?,
      subscriptionPeriodType: row['subscription_period_type'] as String?,
      willRenew: row['subscription_will_renew'] as bool?,
      billingIssue: (row['subscription_billing_issue'] as bool?) ?? false,
    );
  }
}
