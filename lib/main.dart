import 'dart:async';

import 'package:eventshop_cursor/core/utils/simple_bloc_observer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:eventshop_cursor/core/navigation/app_router.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:eventshop_cursor/features/authentication/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/data/repositories/user_profile_repository.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_bloc.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Localization imports
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:country_code_picker/country_code_picker.dart';
// Import your app-specific localizations if/when you create them, e.g.:
// import 'package:eventshop_cursor/shared/localization/app_localizations.dart'; 

Future<void> main() async {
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

      runApp(
        MultiProvider(
          providers: [
            Provider<SupabaseClient>(create: (_) => Supabase.instance.client),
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
            BlocProvider<AuthBloc>(
              create: (context) => AuthBloc(
                authRepository: context.read<AuthRepositoryImpl>(),
              ),
            ),
            BlocProvider<ProfileBloc>(
              create: (context) => ProfileBloc(
                userProfileRepository: context.read<UserProfileRepositoryImpl>(),
              ),
            ),
            BlocProvider<SettingsBloc>(
              create: (context) => SettingsBloc(
                userProfileRepository: context.read<UserProfileRepositoryImpl>(),
              ),
            ),
          ],
          child: const EventShopApp(),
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
    final appRouter = AppRouter(authBloc: context.watch<AuthBloc>());
    return MaterialApp.router(
      title: 'EventShop',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: appRouter.router,
      debugShowCheckedModeBanner: false,

      // --- Localization Configuration ---
      localizationsDelegates: const [
        CountryLocalizations.delegate, // For country_code_picker
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        // Add AppLocalizations.delegate here when you set up your own app strings
        // AppLocalizations.delegate, 
      ],
      supportedLocales: const [
        Locale('en', ''), // English, no country code (for general app)
        Locale('fi', ''), // Finnish, no country code (for general app)
        // country_code_picker provides its own translations for country names for many locales
      ],
      // locale: Locale('en'), // Optionally set a default locale, or let system decide
    );
  }
}
