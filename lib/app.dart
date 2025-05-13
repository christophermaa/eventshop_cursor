import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/navigation/app_router.dart'; // Assuming your GoRouter config is here

/// The main application widget.
/// This widget is the root of your application.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // Here, you would typically get the GoRouter instance.
    // For this example, I'm assuming AppRouter.router is a static getter or instance.
    // You might initialize it differently based on your DI setup or preferences.
    final router = AppRouter.router; // Placeholder for your router instance

    return MaterialApp.router(
      debugShowCheckedModeBanner: false, // Disable the debug banner
      
      // --- Theme Configuration ---
      themeMode: ThemeMode.system, // Or ThemeMode.light, ThemeMode.dark, or a user-preference based value
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // --- Router Configuration ---
      routerDelegate: router.routerDelegate,
      routeInformationParser: router.routeInformationParser,
      routeInformationProvider: router.routeInformationProvider,
      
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