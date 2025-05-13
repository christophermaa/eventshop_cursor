import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';

/// The main application widget.
/// This widget is the root of your application.
class App extends StatelessWidget {
  final GoRouter router; // Expect the configured router

  const App({
    super.key,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false, // Disable the debug banner
      
      // --- Theme Configuration ---
      themeMode: ThemeMode.system, // Or ThemeMode.light, ThemeMode.dark, or a user-preference based value
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // --- Router Configuration ---
      routerConfig: router, // Use the passed router directly
      
      // --- Localization (Example) ---
      // localizationsDelegates: [
      //   // Add your localization delegates here
      //   // e.g., AppLocalizations.delegate,
      //   GlobalMaterialLocalizations.delegate,
      //   GlobalWidgetsLocalizations.delegate,
      //   GlobalCupertinoLocalizations.delegate,
      // ],
      // supportedLocales: [
      //   // Add your supported locales here
      //   // e.g., Locale('en', ''), Locale('fi', '')
      // ],
      // locale: Locale('en'), // Or your default/detected locale

      // --- App Title ---
      title: 'EventShop', // Replace with your actual app title
      
      // TODO: Consider wrapping with necessary global BlocProviders if any
      // Example: MultiBlocProvider(
      //   providers: [
      //     BlocProvider<AuthBloc>(create: (context) => AuthBloc()..add(AuthAppStarted())),
      //   ],
      //   child: MaterialApp.router(...)
      // )
    );
  }
} 