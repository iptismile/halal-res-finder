import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('am'), // Amharic
    Locale('om'), // Afaan Oromo
  ];

  static final Map<String, Map<String, String>> _localizedStrings = {
    'en': {
      'app_name': 'HalalFinder',
      'tagline': 'Find Trusted Halal Food Near You',
      'home': 'Home',
      'map': 'Map',
      'favorites': 'Favorites',
      'profile': 'Profile',
      'search': 'Search',
      'search_hint': 'Search restaurants, food...',
      'nearby': 'Nearby',
      'all_cities': 'All Cities',
      'dire_dawa': 'Dire Dawa',
      'addis_ababa': 'Addis Ababa',
      'harar': 'Harar',
      'halal_verified': 'Halal Verified',
      'community_trusted': 'Community Trusted',
      'prayer_space': 'Prayer Space',
      'family_friendly': 'Family Friendly',
      'open_now': 'Open Now',
      'closed': 'Closed',
      'reviews': 'Reviews',
      'write_review': 'Write a Review',
      'submit_restaurant': 'Submit a Restaurant',
      'login': 'Login',
      'register': 'Register',
      'logout': 'Logout',
      'guest_mode': 'Continue as Guest',
      'email': 'Email',
      'password': 'Password',
      'full_name': 'Full Name',
      'sign_in_google': 'Sign in with Google',
      'no_favorites': 'No favorites yet',
      'add_to_favorites': 'Add to Favorites',
      'remove_from_favorites': 'Remove from Favorites',
      'directions': 'Directions',
      'call': 'Call',
      'share': 'Share',
      'report': 'Report',
      'halal_score': 'Halal Trust Score',
      'distance': 'Distance',
      'rating': 'Rating',
      'price': 'Price',
      'category': 'Category',
      'filters': 'Filters',
      'apply_filters': 'Apply Filters',
      'clear_filters': 'Clear Filters',
      'scan_barcode': 'Scan Barcode',
      'offline_mode': 'Offline Mode',
      'settings': 'Settings',
      'language': 'Language',
      'theme': 'Theme',
      'about': 'About',
      'version': 'Version',
      'no_results': 'No results found',
      'loading': 'Loading...',
      'error_occurred': 'An error occurred',
      'retry': 'Retry',
      'submit': 'Submit',
      'cancel': 'Cancel',
      'save': 'Save',
      'delete': 'Delete',
      'confirm': 'Confirm',
      'restaurant_name': 'Restaurant Name',
      'address': 'Address',
      'phone': 'Phone Number',
      'description': 'Description',
      'photos': 'Photos',
      'add_photo': 'Add Photo',
      'halal_certificate': 'Halal Certificate',
      'submission_success': 'Restaurant submitted successfully!',
      'review_success': 'Review submitted successfully!',
      'best_near_me': 'Best Halal Near Me',
      'featured': 'Featured',
      'top_rated': 'Top Rated',
      'new_places': 'New Places',
    },
    'am': {
      'app_name': 'ሃላልፋይንደር',
      'tagline': 'ቅርብዎ ሃላል ምግብ ያግኙ',
      'home': 'ቤት',
      'map': 'ካርታ',
      'favorites': 'ተወዳጆች',
      'profile': 'መገለጫ',
      'search': 'ፈልግ',
      'search_hint': 'ምግብ ቤቶችን ፈልግ...',
      'nearby': 'ቅርብ',
      'all_cities': 'ሁሉም ከተሞች',
      'dire_dawa': 'ድሬ ዳዋ',
      'addis_ababa': 'አዲስ አበባ',
      'harar': 'ሐረር',
      'halal_verified': 'ሃላል ተረጋግጧል',
      'community_trusted': 'ማህበረሰብ ታምኗል',
      'prayer_space': 'የጸሎት ቦታ',
      'family_friendly': 'ለቤተሰብ ምቹ',
      'open_now': 'አሁን ክፍት',
      'closed': 'ተዘግቷል',
      'reviews': 'ግምገማዎች',
      'write_review': 'ግምገማ ጻፍ',
      'submit_restaurant': 'ምግብ ቤት አስገባ',
      'login': 'ግባ',
      'register': 'ተመዝገብ',
      'logout': 'ውጣ',
      'guest_mode': 'እንደ እንግዳ ቀጥል',
      'halal_score': 'የሃላል እምነት ነጥብ',
      'filters': 'ማጣሪያዎች',
      'no_results': 'ምንም ውጤት አልተገኘም',
      'loading': 'በመጫን ላይ...',
      'error_occurred': 'ስህተት ተከስቷል',
      'retry': 'እንደገና ሞክር',
      'submit': 'አስገባ',
      'cancel': 'ሰርዝ',
      'save': 'አስቀምጥ',
    },
    'om': {
      'app_name': 'HalalFinder',
      'tagline': 'Nyaata Halaal Siif Dhiyoo Argadhu',
      'home': 'Mana',
      'map': 'Kaartaa',
      'favorites': 'Jaalatamoo',
      'profile': 'Profaayilii',
      'search': 'Barbaadi',
      'search_hint': 'Mana nyaataa barbaadi...',
      'nearby': 'Dhiyoo',
      'all_cities': 'Magaalota Hunda',
      'dire_dawa': 'Dirre Dhawaa',
      'addis_ababa': 'Finfinnee',
      'harar': 'Hara',
      'halal_verified': 'Halaal Mirkanaaye',
      'community_trusted': 'Hawaasni Amanee',
      'prayer_space': 'Bakka Kadhannaa',
      'family_friendly': 'Maatii Mijaa\'aa',
      'open_now': 'Amma Banaa',
      'closed': 'Cufame',
      'reviews': 'Yaadota',
      'write_review': 'Yaada Barreessi',
      'submit_restaurant': 'Mana Nyaataa Galchi',
      'login': 'Seeni',
      'register': 'Galmaa\'i',
      'logout': 'Ba\'i',
      'guest_mode': 'Keessummaatti Itti Fufi',
      'halal_score': 'Qabxii Amanamummaa Halaal',
      'filters': 'Filtera',
      'no_results': 'Bu\'aan hin argamne',
      'loading': 'Fe\'aa jira...',
      'error_occurred': 'Dogoggorri uumame',
      'retry': 'Irra deebi\'i yaali',
      'submit': 'Galchi',
      'cancel': 'Haquu',
      'save': 'Kuusi',
    },
  };

  String translate(String key) {
    final langCode = locale.languageCode;
    return _localizedStrings[langCode]?[key] ??
        _localizedStrings['en']?[key] ??
        key;
  }

  String get appName => translate('app_name');
  String get tagline => translate('tagline');
  String get home => translate('home');
  String get map => translate('map');
  String get favorites => translate('favorites');
  String get profile => translate('profile');
  String get search => translate('search');
  String get searchHint => translate('search_hint');
  String get nearby => translate('nearby');
  String get allCities => translate('all_cities');
  String get direDawa => translate('dire_dawa');
  String get addisAbaba => translate('addis_ababa');
  String get harar => translate('harar');
  String get halalVerified => translate('halal_verified');
  String get communityTrusted => translate('community_trusted');
  String get prayerSpace => translate('prayer_space');
  String get familyFriendly => translate('family_friendly');
  String get openNow => translate('open_now');
  String get closed => translate('closed');
  String get reviews => translate('reviews');
  String get writeReview => translate('write_review');
  String get submitRestaurant => translate('submit_restaurant');
  String get login => translate('login');
  String get register => translate('register');
  String get logout => translate('logout');
  String get guestMode => translate('guest_mode');
  String get halalScore => translate('halal_score');
  String get filters => translate('filters');
  String get noResults => translate('no_results');
  String get loading => translate('loading');
  String get errorOccurred => translate('error_occurred');
  String get retry => translate('retry');
  String get submit => translate('submit');
  String get cancel => translate('cancel');
  String get save => translate('save');
  String get bestNearMe => translate('best_near_me');
  String get featured => translate('featured');
  String get topRated => translate('top_rated');
  String get newPlaces => translate('new_places');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'am', 'om'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
