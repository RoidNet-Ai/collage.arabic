/// Store products for the Pro tier. Prices live in Google Play / App Store
/// and are read back through RevenueCat; the app never invents a price.
///
/// What Pro sells here is extra frames, two more caption fonts, the full
/// background palette and no ads. Export quality and the first complete save
/// are free for everyone, so they are not products.
abstract final class IAPConfig {
  static const weekly = 'pro_weekly';
  static const monthly = 'pro_monthly';
  static const yearly = 'pro_yearly';
  static const lifetime = 'pro_lifetime';
  static const yearlyDiscount = 'pro_yearly_discount';
  static const lifetimeDiscount = 'pro_lifetime_discount';

  /// Paywall order: shortest period first, lifetime last.
  static const productIds = [weekly, monthly, yearly, lifetime];

  /// Real discount products shown when the first paywall is closed.
  static const discountProductIds = [yearlyDiscount, lifetimeDiscount];

  static const entitlementId = 'pro';
  static const offeringId = 'default';

  static bool isSubscription(String productId) =>
      productId != lifetime && productId != lifetimeDiscount;
}
