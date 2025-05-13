import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Import flutter_dotenv
// TODO: Import your app_config.dart if you plan to use it for Supabase URL/Anon Key
// import 'core/config/app_config.dart'; 
import 'app.dart'; // Your main App widget

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Error loading .env file: $e");
    // Optionally, handle the error more gracefully or exit if .env is critical
  }

  // Initialize Supabase
  // IMPORTANT: Ensure SUPABASE_URL and SUPABASE_ANON_KEY are in your .env file
  final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    debugPrint("Supabase URL or Anon Key is missing in .env file or environment variables.");
    // Handle this critical error: perhaps show an error screen or exit.
    // For this example, we'll proceed, but Supabase initialization will likely fail.
  }

  try {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      // authFlowType: AuthFlowType.pkce, // Optional: Consider PKCE for web/mobile
    );
    debugPrint("Supabase initialized successfully.");
  } catch (e) {
    // Handle Supabase initialization error, perhaps log it or show a fallback UI.
    // For a production app, you might want more sophisticated error reporting.
    debugPrint("Error initializing Supabase: $e");
    // You could potentially re-throw or exit if Supabase is critical for app start.
  }
  
  // TODO: Initialize other core services here if needed (e.g., dependency injection, logging via AppConfig)
  // AppConfig.initialize(); // If you use AppConfig for other .env-loaded settings

  runApp(const App());
}
