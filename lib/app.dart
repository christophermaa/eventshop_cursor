import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:supabase_flutter/supabase_flutter.dart'; // No longer needed here
// import 'package:eventshop_cursor/features/user_profile/data/repositories/user_profile_repository.dart'; // No longer needed here
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_bloc.dart'; // Still needed for BlocBuilder type
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_state.dart'; // Still needed for BlocBuilder type
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart'; // Still needed for model usage
// import 'package:flutter_localizations/flutter_localizations.dart'; // Likely moved to main.dart or EventShopApp
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// This widget might be deprecated if EventShopApp in main.dart is the true root.
/// If it is used, it should consume SettingsBloc from an ancestor provider,
/// not provide it itself.
class App extends StatelessWidget {
  final GoRouter router; 

  const App({
    super.key,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    print("App.dart: App widget build method EXECUTED (if this widget is still in use)");
    // This widget should ideally not be providing these if main.dart handles it.
    // It should consume SettingsBloc from the context if it needs it.
    // For now, let's assume main.dart's EventShopApp is the primary UI root builder.

    // The BlocBuilder logic for theme/locale will be in EventShopApp (main.dart)
    return BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          ThemeMode currentThemeMode = ThemeMode.system;
          Locale? currentLocale;
          
          // This print helps see if THIS builder is ever called
          print("App.dart (potentially deprecated): BlocBuilder executing. State: $settingsState");

          if (settingsState.userSettings != null) {
            final UserSettingsModel currentSettings = settingsState.userSettings!;
            if (currentSettings.preferredColorMode == 'light') {
              currentThemeMode = ThemeMode.light;
            } else if (currentSettings.preferredColorMode == 'dark') {
              currentThemeMode = ThemeMode.dark;
            } else {
              currentThemeMode = ThemeMode.system;
            }
            if (currentSettings.preferredLanguage != null &&
                AppLocalizations.supportedLocales.any((l) => l.languageCode == currentSettings.preferredLanguage)) {
              currentLocale = Locale(currentSettings.preferredLanguage!);
            }
          } else {
            currentThemeMode = ThemeMode.system;
            currentLocale = null;
          }

          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            themeMode: currentThemeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates, // These should be in main.dart's MaterialApp
            supportedLocales: AppLocalizations.supportedLocales, // These should be in main.dart's MaterialApp
            locale: currentLocale,
            title: 'EventShop (from app.dart)',
          );
        },
      );
  }
} 