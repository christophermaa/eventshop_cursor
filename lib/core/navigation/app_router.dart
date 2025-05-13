import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../../shared/widgets/navigation/main_scaffold.dart'; // Import MainScaffold

// Import actual screen widgets
import '../../features/events_discovery/presentation/screens/discovery_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/user_tickets/presentation/screens/user_tickets_screen.dart';
import '../../features/messages/presentation/screens/messages_screen.dart';
import '../../features/user_profile/presentation/screens/user_profile_screen.dart';

// TODO: Import auth and other screen widgets as they are created
// Example: import '../../features/authentication/presentation/screens/login_screen.dart';

/// Manages the application's routing using GoRouter.
class AppRouter {
  AppRouter._(); // Private constructor

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>(); // Optional: for SnackBars etc.

  // The GoRouter configuration
  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    debugLogDiagnostics: true,
    initialLocation: RouteNames.splash,

    routes: <RouteBase>[
      GoRoute(
        path: RouteNames.splash,
        name: RouteNames.splash,
        builder: (context, state) => const Scaffold(body: Center(child: Text('Splash Screen'))), // TODO: Replace with actual Splash Screen
      ),
      GoRoute(
        path: RouteNames.login,
        name: RouteNames.login,
        builder: (context, state) => Scaffold(body: Center(child: Text('Login Screen'))), // TODO: Replace with actual Login Screen
      ),
      GoRoute(
        path: RouteNames.signup,
        name: RouteNames.signup,
        builder: (context, state) => Scaffold(appBar: AppBar(title: const Text('Sign Up')), body: const Center(child: Text('Sign Up Screen'))), // TODO: Replace
      ),
      GoRoute(
        path: RouteNames.onboarding,
        name: RouteNames.onboarding,
        builder: (context, state) => Scaffold(appBar: AppBar(title: const Text('Onboarding')), body: const Center(child: Text('Onboarding Screen'))), // TODO: Replace
      ),

      // ShellRoute for main app structure with persistent navigation
      ShellRoute(
        navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'shell'), // Use a unique key for the shell's navigator
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return MainScaffold(child: child);
        },
        routes: <RouteBase>[
          GoRoute(
            path: RouteNames.discovery,
            name: RouteNames.discovery,
            builder: (context, state) => const DiscoveryScreen(),
            routes: <RouteBase>[
              // Child routes of discovery, e.g., event details from discovery
              // Note: The MainScaffold will still be visible for these child routes.
              // If event details needs a different scaffold (e.g. no bottom nav), 
              // it should be a top-level route or a nested GoRoute outside this ShellRoute.
              GoRoute(
                path: 'event/:eventId', // Path relative to parent: /discovery/event/:eventId
                name: 'discovery_event_details', // Make sure name is unique or use a global one like RouteNames.eventDetails if appropriate contextually
                builder: (BuildContext context, GoRouterState state) {
                  final eventId = state.pathParameters['eventId']!;
                  // TODO: Replace with your actual EventDetailsScreen widget
                  return Scaffold(appBar: AppBar(title: Text('Event: $eventId from Discovery')), body: Center(child: Text('Details for event $eventId')));
                },
              ),
            ],
          ),
          GoRoute(
            path: RouteNames.search,
            name: RouteNames.search,
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: RouteNames.userTickets,
            name: RouteNames.userTickets,
            builder: (context, state) => const UserTicketsScreen(),
          ),
          GoRoute(
            path: RouteNames.messages,
            name: RouteNames.messages,
            builder: (context, state) => const MessagesScreen(),
          ),
          GoRoute(
            path: RouteNames.userProfile,
            name: RouteNames.userProfile,
            builder: (context, state) => const UserProfileScreen(),
          ),
          // Add other routes that should use the MainScaffold here
        ],
      ),
      
      // Example of a top-level route that would NOT use the MainScaffold (e.g. full screen modal or different UI structure)
      GoRoute(
        path: RouteNames.eventDetails, //  '/event/:eventId'
        name: RouteNames.eventDetails, // Global name for event details if it can be accessed from multiple places without the shell
        builder: (BuildContext context, GoRouterState state) {
          final eventId = state.pathParameters['eventId']!;
          // TODO: Replace with your actual EventDetailsScreen widget (if it needs its own scaffold)
          return Scaffold(appBar: AppBar(title: Text('Standalone Event: $eventId')), body: Center(child: Text('Standalone Details for event $eventId')));
        },
      ),
      // Define other top-level routes for flows like booking, admin panels, etc.
      // These will not have the MainScaffold unless nested under another ShellRoute
    ],

    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: Center(child: Text('Error: ${state.error?.message ?? "Page not found"}')),
      );
    },

    // TODO: Refine redirect logic based on AuthBloc and OnboardingBloc states
    redirect: (BuildContext context, GoRouterState state) {
      // Placeholder redirect logic (adapt with your actual auth/onboarding BLoC states)
      final bool loggedIn = false; // Replace with actual check: context.read<AuthBloc>().state is Authenticated;
      final bool onboardingComplete = false; // Replace with actual check
      
      final String currentLocation = state.uri.toString();

      if (currentLocation == RouteNames.splash) return null;

      if (!loggedIn) {
        if (currentLocation != RouteNames.login && currentLocation != RouteNames.signup) {
          return RouteNames.login;
        }
      } else { // Logged in
        if (!onboardingComplete && currentLocation != RouteNames.onboarding) {
          return RouteNames.onboarding;
        }
        if (onboardingComplete && (currentLocation == RouteNames.login || currentLocation == RouteNames.signup || currentLocation == RouteNames.onboarding)) {
          return RouteNames.discovery;
        }
      }
      return null; // No redirect needed
    },
  );
} 