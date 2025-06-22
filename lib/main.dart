import 'dart:async';

import 'package:eventshop_cursor/core/utils/simple_bloc_observer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:eventshop_cursor/core/navigation/app_router.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:eventshop_cursor/features/authentication/presentation/bloc/auth_bloc/auth_bloc.dart' as app_auth;
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';
import 'package:eventshop_cursor/features/user_profile/data/repositories/user_profile_repository.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_state.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_event.dart';
import 'package:eventshop_cursor/core/services/local_storage_service.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Localization imports
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:eventshop_cursor/shared/localization/l10n/app_localizations.dart';

// Import for TicketConfigRepository
import 'package:eventshop_cursor/features/booking/data/repositories/ticket_config_repository.dart';
import 'package:eventshop_cursor/features/booking/data/repositories/booking_repository.dart'; // Added for BookingRepository
import 'package:eventshop_cursor/features/booking/presentation/bloc/cart_bloc/cart_bloc.dart'; // Added for CartBloc
import 'package:shared_preferences/shared_preferences.dart'; // Added for SharedPreferences

import 'package:flutter_web_plugins/url_strategy.dart';

Future<void> main() async {
  setUrlStrategy(PathUrlStrategy());
  final Logger logger = Logger();
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await dotenv.load(fileName: "assets/.env");

      final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
      final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

      if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
        logger.e("Supabase URL or Anon Key is missing in .env file.");
      }

      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );

      Bloc.observer = SimpleBlocObserver();

      final localStorageService = LocalStorageService();
      final SharedPreferences sharedPreferences = await SharedPreferences.getInstance(); // Initialize SharedPreferences

      runApp(
        MultiProvider(
          providers: [
            Provider<SupabaseClient>(create: (_) => Supabase.instance.client),
            Provider<LocalStorageService>.value(value: localStorageService),
            Provider<AuthRepositoryImpl>(
              create: (context) => AuthRepositoryImpl(
                context.read<SupabaseClient>(),
              ),
            ),
            Provider<UserProfileRepositoryImpl>(
              create: (context) => UserProfileRepositoryImpl(
                context.read<SupabaseClient>(),
              ),
            ),
            // Provide SupabaseTicketConfigRepository as TicketConfigRepository
            Provider<TicketConfigRepository>(
              create: (context) => SupabaseTicketConfigRepository(
                supabaseClient: context.read<SupabaseClient>(),
                now: DateTime.now(), // Pass current time for accurate sale period checks
              ),
            ),
            // Provide BookingRepository (using BookingRepositoryImpl)
            Provider<BookingRepository>(
              create: (context) => BookingRepositoryImpl(
                supabaseClient: context.read<SupabaseClient>(),
              ),
            ),
            // Provide SharedPreferences instance
            Provider<SharedPreferences>.value(value: sharedPreferences),
            BlocProvider<app_auth.AuthBloc>(
              create: (context) => app_auth.AuthBloc(
                authRepository: context.read<AuthRepositoryImpl>(),
              ),
            ),
            BlocProvider<ProfileBloc>(
              create: (context) => ProfileBloc(
                userProfileRepository: context.read<UserProfileRepositoryImpl>(),
              ),
            ),
            BlocProvider<SettingsBloc>(
              create: (context) {
                final settingsBloc = SettingsBloc(
                  userProfileRepository: context.read<UserProfileRepositoryImpl>(),
                  localStorageService: localStorageService, 
                );
                print("main.dart MultiProvider: Created SettingsBloc instance with hashCode: ${settingsBloc.hashCode}");
                return settingsBloc;
              },
            ),
            BlocProvider<CartBloc>(
              create: (context) => CartBloc(
                bookingRepository: context.read<BookingRepository>(),
                authBloc: context.read<app_auth.AuthBloc>(),
                sharedPreferences: context.read<SharedPreferences>(),
              ),
            ),
          ],
          child: BlocListener<app_auth.AuthBloc, app_auth.AuthState>(
            listener: (context, authState) {
              final settingsBloc = context.read<SettingsBloc>();
              if (authState.status == app_auth.AuthStatus.authenticated && authState.user.id.isNotEmpty) {
                print("AuthBloc Listener (main.dart): User authenticated (${authState.user.id}), dispatching LoadUserSettings.");
                settingsBloc.add(LoadUserSettings(authState.user.id));
              } else if (authState.status == app_auth.AuthStatus.unauthenticated) {
                print("AuthBloc Listener (main.dart): User became unauthenticated. Current SettingsBloc state: ${settingsBloc.state}. Consider if ClearSettings is always appropriate here vs. on explicit logout.");
              }
            },
            child: const EventShopApp(),
          ),
        ),
      );
    },
    (error, stackTrace) {
      logger.e('Unhandled error', error: error, stackTrace: stackTrace);
    },
  );
}

class EventShopApp extends StatelessWidget {
  const EventShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    print("EventShopApp (main.dart): Build method EXECUTED"); // Debug
    final appRouter = AppRouter(authBloc: context.watch<app_auth.AuthBloc>());
    
    // Access the SettingsBloc provided by MultiProvider
    // No need to use context.watch<SettingsBloc>() here unless you want this *exact* spot to rebuild on every SettingsBloc change.
    // The BlocBuilder below will handle reacting to SettingsBloc changes for theme/locale.
    // final settingsBlocInstance = context.read<SettingsBloc>(); // Can be used to get hashcode
    // print("EventShopApp (main.dart): Accessed SettingsBloc instance with hashCode: ${settingsBlocInstance.hashCode}");

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        ThemeMode currentThemeMode = ThemeMode.system;
        Locale? currentLocale;

        // You can get the hashCode of the SettingsBloc instance this builder is using:
        if (settingsState is SettingsInitial) { // Example: Print hashcode once when initial state is received
            final settingsBlocForBuilder = context.read<SettingsBloc>();
            print("EventShopApp (main.dart) BlocBuilder: Using SettingsBloc instance with hashCode: ${settingsBlocForBuilder.hashCode}");
        }

        if (settingsState.userSettings != null) {
          final UserSettingsModel currentSettings = settingsState.userSettings!;
          print("EventShopApp (main.dart) BlocBuilder: Received settingsState with ColorMode: ${currentSettings.preferredColorMode}, Language: ${currentSettings.preferredLanguage}");
          if (currentSettings.preferredColorMode == 'dark') {
            currentThemeMode = ThemeMode.dark;
          } else {
            currentThemeMode = ThemeMode.light;
          }

          // Using AppLocalizations from flutter_gen for supportedLocales
          if (AppLocalizations.supportedLocales.any((l) => l.languageCode == currentSettings.preferredLanguage)) {
            currentLocale = Locale(currentSettings.preferredLanguage);
          }
        } else {
          print("EventShopApp (main.dart) BlocBuilder: settingsState.userSettings is null. State is: $settingsState. Defaulting to light mode.");
          currentThemeMode = ThemeMode.light;
          currentLocale = null;
        }

        print("EventShopApp (main.dart) BlocBuilder: Applying ThemeMode: $currentThemeMode, Locale: $currentLocale");

        return MaterialApp.router(
          title: 'EventShop',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentThemeMode, // Apply the determined theme mode
          routerConfig: appRouter.router,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            CountryLocalizations.delegate, 
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            AppLocalizations.delegate, 
          ],
          supportedLocales: AppLocalizations.supportedLocales, 
          locale: currentLocale, 
        );
      },
    );
  }
}
