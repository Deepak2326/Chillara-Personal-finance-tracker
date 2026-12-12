// app_constants.dart — App-wide constant values.
//
// Keep magic strings and numbers here instead of scattering them
// throughout the code. Makes them easy to find and update.

class AppConstants {
  AppConstants._();

  // ─── App Info ───────────────────────────────────────────────────────────────
  static const String appName = 'Chillara';
  static const String appTagline = 'Know where your money goes.';
  static const String appVersion = '1.0.0';

  // ─── Currency ───────────────────────────────────────────────────────────────
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';
  static const String currencyLocale = 'en_IN';

  // ─── API ────────────────────────────────────────────────────────────────────
  // Development — points to your local FastAPI server
  static const String apiBaseUrlDev = 'http://10.0.2.2:8000/api/v1';
  // Production — will be your GCP Cloud Run URL
  static const String apiBaseUrlProd = 'https://api.chillara.app/api/v1';

  // ─── Local Storage Keys ──────────────────────────────────────────────────────
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyThemeMode = 'theme_mode';

  // ─── Pagination ──────────────────────────────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int maxSearchResults = 50;

  // ─── Validation ──────────────────────────────────────────────────────────────
  static const int minPasswordLength = 8;
  static const double maxTransactionAmount = 10000000; // ₹1 crore
  static const int maxDescriptionLength = 255;
  static const int maxNotesLength = 1000;

  // ─── Animation Durations ─────────────────────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);

  // ─── Budget Alert Thresholds ─────────────────────────────────────────────────
  static const double budgetWarningThreshold = 0.70;   // 70% used
  static const double budgetDangerThreshold = 0.90;    // 90% used
  static const double budgetExceededThreshold = 1.00;  // 100% used
}
