class AppConstants {
  // Cities
  static const List<Map<String, dynamic>> ethiopianCities = [
    {
      'id': 'dire_dawa',
      'name': 'Dire Dawa',
      'nameAm': 'ድሬ ዳዋ',
      'nameOr': 'Dirre Dhawaa',
      'lat': 9.5931,
      'lng': 41.8661,
      'zoom': 13.0,
    },
    {
      'id': 'addis_ababa',
      'name': 'Addis Ababa',
      'nameAm': 'አዲስ አበባ',
      'nameOr': 'Finfinnee',
      'lat': 9.0320,
      'lng': 38.7469,
      'zoom': 12.0,
    },
    {
      'id': 'harar',
      'name': 'Harar',
      'nameAm': 'ሐረር',
      'nameOr': 'Hara',
      'lat': 9.3119,
      'lng': 42.1197,
      'zoom': 14.0,
    },
  ];

  // Restaurant categories
  static const List<String> restaurantCategories = [
    'Restaurant',
    'Fast Food',
    'Cafe',
    'Bakery',
    'Grocery',
    'Street Food',
    'Traditional',
    'Seafood',
    'Grill',
    'Juice Bar',
  ];

  // Price levels
  static const List<Map<String, String>> priceLevels = [
    {'id': 'budget', 'label': 'Budget', 'symbol': '₿'},
    {'id': 'moderate', 'label': 'Moderate', 'symbol': '₿₿'},
    {'id': 'upscale', 'label': 'Upscale', 'symbol': '₿₿₿'},
  ];

  // Halal confidence thresholds
  static const int halalHighConfidence = 80;
  static const int halalMediumConfidence = 60;
  static const int halalLowConfidence = 40;

  // Firestore collections
  static const String restaurantsCollection = 'restaurants';
  static const String reviewsCollection = 'reviews';
  static const String usersCollection = 'users';
  static const String reportsCollection = 'reports';
  static const String submissionsCollection = 'submissions';

  // Hive boxes
  static const String favoritesBox = 'favorites';
  static const String cachedRestaurantsBox = 'cached_restaurants';
  static const String settingsBox = 'settings';

  // Settings keys
  static const String selectedCityKey = 'selected_city';
  static const String selectedLanguageKey = 'selected_language';
  static const String onboardingDoneKey = 'onboarding_done';
  static const String themeKey = 'theme_mode';

  // Default city
  static const String defaultCity = 'dire_dawa';

  // Search radius (meters)
  static const double defaultSearchRadius = 5000;
  static const double maxSearchRadius = 50000;

  // Pagination
  static const int pageSize = 20;
}
