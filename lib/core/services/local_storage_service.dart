import 'package:shared_preferences/shared_preferences.dart';

/// A service class for managing local storage using shared_preferences.
/// This class provides methods to save and retrieve simple app settings like
/// theme mode and preferred language.
class LocalStorageService {
  /// Key for storing the preferred theme mode (e.g., 'light', 'dark', 'system').
  static const String _themeModeKey = 'app_theme_mode';
  
  /// Key for storing the preferred language code (e.g., 'en', 'fi').
  static const String _languageCodeKey = 'app_language_code';

  SharedPreferences? _prefs;

  /// Initializes the SharedPreferences instance.
  /// This method should be called before any other storage operation.
  Future<void> _initPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Retrieves the saved theme mode from local storage.
  /// Returns null if no theme mode is found.
  Future<String?> getThemeMode() async {
    await _initPrefs();
    return _prefs?.getString(_themeModeKey);
  }

  /// Saves the given theme mode to local storage.
  Future<void> setThemeMode(String themeMode) async {
    await _initPrefs();
    await _prefs?.setString(_themeModeKey, themeMode);
    print("LocalStorageService: Saved theme mode: $themeMode"); // Debug
  }

  /// Retrieves the saved language code from local storage.
  /// Returns null if no language code is found.
  Future<String?> getLanguageCode() async {
    await _initPrefs();
    return _prefs?.getString(_languageCodeKey);
  }

  /// Saves the given language code to local storage.
  Future<void> setLanguageCode(String languageCode) async {
    await _initPrefs();
    await _prefs?.setString(_languageCodeKey, languageCode);
    print("LocalStorageService: Saved language code: $languageCode"); // Debug
  }

  /// Clears all preferences managed by this service.
  /// Useful for logout or reset scenarios.
  Future<void> clearAllAppSettings() async {
    await _initPrefs();
    await _prefs?.remove(_themeModeKey);
    await _prefs?.remove(_languageCodeKey);
    print("LocalStorageService: Cleared all app settings."); // Debug
  }
} 