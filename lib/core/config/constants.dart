/// Global business constants for the Field Agent portal.
class AppConstants {
  AppConstants._();

  /// Default page size for every paginated endpoint.
  static const int pageSize = 20;

  /// Minimum Recurring Deposit share of a career target (10%).
  static const double rdMinRatio = 0.10;

  /// Maximum Fixed Deposit share of a career target (90% cap).
  static const double fdMaxCapRatio = 0.90;

  /// Debounce applied to every search input before hitting the API.
  static const Duration searchDebounce = Duration(milliseconds: 450);

  /// Debounce applied to the dynamic downline `next-id` lookup.
  static const Duration nextIdDebounce = Duration(milliseconds: 600);

  /// Max characters allowed in promotion request remarks.
  static const int maxRemarksLength = 500;

  /// Minimum password length enforced client side.
  static const int minPasswordLength = 6;

  /// Notifications page size.
  static const int notificationsPageSize = 20;

  /// Margin used when a paginated list is considered "all loaded".
  static const double infiniteScrollExtent = 320;
}
