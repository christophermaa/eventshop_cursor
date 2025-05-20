// Contains application-wide constants.

class AppConstants {
  AppConstants._(); // Private constructor to prevent instantiation

  // --- General App Constants ---
  static const String appName = 'EventShop'; // As defined in project overview
  static const String appVersion = '0.0.1'; // Initial version
  static const String defaultLanguageCode = 'en';
  static const String defaultCountryCode = 'FI'; // For Finland focus
  static const String defaultCurrencyCode = 'EUR';

  // --- API Related Constants ---
  // Base URLs for different environments would typically go into AppConfig or be loaded from .env
  // static const String apiBaseUrlDev = 'https://dev.example.com/api';
  // static const String apiBaseUrlProd = 'https://api.example.com/api';

  // For Supabase, URL and AnonKey are initialized in main.dart, but you might store other API keys here if needed.
  // static const String someOtherApiKey = 'YOUR_OTHER_API_KEY';

  // --- UI Constants ---
  static const double defaultPadding = 16.0; // Consistent padding value
  static const double defaultBorderRadius = 8.0;
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);

  // --- Responsive Breakpoints ---
  static const double mobileBreakpoint = 700.0; // Max width for mobile layout (BottomNavigationBar)
  static const double tabletBreakpoint = 700.0; // Max width for tablet layout (NavigationRail)
  static const double desktopBreakpoint = 1100.0; // Min width for desktop-specific layout (e.g., adaptive AppBar with search)
  static const double maxContentWidth = 700.0; // Added: Max width for centered content on large screens
  // Above tabletBreakpoint can be considered desktop (potentially different nav)

  // --- Storage Keys (for SharedPreferences or SecureStorage) ---
  static const String storageKeyThemeMode = 'themeMode';
  static const String storageKeyUserToken = 'userToken'; // Example
  static const String storageKeyOnboardingComplete = 'onboardingComplete';

  // --- Feature Specific Constants (can also be in their respective feature folders) ---
  // Example for Events Discovery
  static const int eventsPerPage = 20;

  // --- Regular Expressions ---
  // Basic email validation regex (consider a more robust one for production)
  static final RegExp emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
  // Password strength (example: at least 8 chars, 1 uppercase, 1 lowercase, 1 digit)
  // static final RegExp passwordRegex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d]{8,}$');

  // --- Limits ---
  static const int maxBioLength = 250;
  static const int maxEventTitleLength = 100;
} 