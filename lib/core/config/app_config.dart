import 'package:flutter/foundation.dart'; // For kReleaseMode
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Import flutter_dotenv

// Manages environment-specific configurations.
// This allows different settings for development, staging, and production builds.

enum Environment { dev, staging, prod }

class AppConfig {
  final Environment environment;
  final String appTitle;
  // Example: API base URL loaded from .env or set per environment
  final String apiBaseUrl;
  final bool enableDebugLogs;

  // Private constructor
  AppConfig._({
    required this.environment,
    required this.appTitle,
    required this.apiBaseUrl, // Added apiBaseUrl
    this.enableDebugLogs = false,
  });

  // --- Static instances for each environment --- 
  // Values can be defaults or loaded from .env in the initialize method

  static AppConfig devConfig = AppConfig._(
    environment: Environment.dev,
    appTitle: 'EventShop Dev',
    apiBaseUrl: dotenv.env['DEV_API_BASE_URL'] ?? 'https://default-dev-api.example.com',
    enableDebugLogs: true,
  );

  static AppConfig stagingConfig = AppConfig._(
    environment: Environment.staging,
    appTitle: 'EventShop Staging',
    apiBaseUrl: dotenv.env['STAGING_API_BASE_URL'] ?? 'https://default-staging-api.example.com',
    enableDebugLogs: true, 
  );

  static AppConfig prodConfig = AppConfig._(
    environment: Environment.prod,
    appTitle: 'EventShop',
    apiBaseUrl: dotenv.env['PROD_API_BASE_URL'] ?? 'https://default-prod-api.example.com',
    enableDebugLogs: false,
  );

  // --- Current active configuration --- 
  static AppConfig _currentConfig = devConfig; // Default to dev

  static AppConfig get current => _currentConfig;

  /// Initializes the AppConfig based on the compile-time environment variable 
  /// or kReleaseMode, and loads values from .env.
  /// Call this in main.dart before runApp() if you need AppConfig early.
  /// Ensure dotenv.load() has been called before this if AppConfig relies on .env for initialization.
  static void initialize() {
    // Ensure .env is loaded if not already done in main.dart prior to this call
    // if (dotenv.env.isEmpty) { 
    //   await dotenv.load(fileName: ".env");
    // }

    // Determine environment (example logic)
    const String envString = String.fromEnvironment('ENVIRONMENT', defaultValue: '');

    if (envString.toLowerCase() == 'prod' || (envString.isEmpty && kReleaseMode)) {
      _currentConfig = prodConfig;
    } else if (envString.toLowerCase() == 'staging') {
      _currentConfig = stagingConfig;
    } else { // dev or unspecifiied debug
      _currentConfig = devConfig;
    }

    // Re-initialize configs if they depend on .env values that are now loaded
    // This is useful if .env wasn't loaded when the static configs were first defined.
    // Or, structure so that .env is loaded first, then these configs are defined.
    devConfig = AppConfig._(
      environment: Environment.dev,
      appTitle: 'EventShop Dev',
      apiBaseUrl: dotenv.env['DEV_API_BASE_URL'] ?? _currentConfig.apiBaseUrl, // Fallback to potentially pre-loaded or default
      enableDebugLogs: true,
    );
    stagingConfig = AppConfig._(
      environment: Environment.staging,
      appTitle: 'EventShop Staging',
      apiBaseUrl: dotenv.env['STAGING_API_BASE_URL'] ?? _currentConfig.apiBaseUrl,
      enableDebugLogs: true,
    );
    prodConfig = AppConfig._(
      environment: Environment.prod,
      appTitle: 'EventShop',
      apiBaseUrl: dotenv.env['PROD_API_BASE_URL'] ?? _currentConfig.apiBaseUrl,
      enableDebugLogs: false,
    );
    
    // After potentially re-initializing, set the current config again based on determined environment
    if (_currentConfig.environment == Environment.prod) _currentConfig = prodConfig;
    else if (_currentConfig.environment == Environment.staging) _currentConfig = stagingConfig;
    else _currentConfig = devConfig;

    print('AppConfig initialized for ${_currentConfig.environment} environment.');
    print('API Base URL: ${_currentConfig.apiBaseUrl}');
  }
} 