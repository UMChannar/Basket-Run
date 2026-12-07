abstract final class AppConstants {
  static const String appName = 'Basket Run';
  static const String dbName = 'basket_run.db';
  static const int dbVersion = 2;

  /// Pricing rules in integer minor units (cents).
  static const int minOrderCents = 1500; // $15.00
  static const int freeDeliveryThresholdCents = 3500; // $35.00
  static const int standardDeliveryFeeCents = 299; // $2.99
  static const int peakDeliveryFeeCents = 399; // $3.99
  static const int offPeakDeliveryFeeCents = 199; // $1.99

  /// Stock policy threshold.
  static const int lowStockThreshold = 5;

  /// Demo defaults.
  static const String demoUserId = 'user_demo_001';
  static const String demoOtpCode = '123456';
}
