class AppConstants {
  static const String appName = 'Bull or Bear';
  static const String appVersion = '1.0.0';
  static const String apiBaseUrl = 'https://api.coingecko.com/api/v3';
  static const int apiTimeout = 30;
  static const int coinsPerPage = 50;
  static const int cacheExpiryMinutes = 5;
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 16.0;
  static const double smallBorderRadius = 8.0;
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  static const Map<String, int> chartTimeRanges = {
    '24H': 1,
    '7D': 7,
    '30D': 30,
    '90D': 90,
    '1Y': 365,
  };
}