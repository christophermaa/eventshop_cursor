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
import '../../features/splash/splash.dart';
import '../../features/booking/booking.dart'; // Corrected import for BookingCartScreen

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
        builder: (context, state) => const SplashScreen(),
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
      // Example: Booking Flow
      GoRoute(
        path: RouteNames.bookingCart,
        name: RouteNames.bookingCart,
        builder: (context, state) => const BookingCartScreen(),
      ),
      // GoRoute(
      //   path: RouteNames.bookingCheckout,
      //   name: RouteNames.bookingCheckout,
      //   builder: (context, state) => const BookingCheckoutScreen(), // Placeholder
      // ),
      // GoRoute(
      // path: RouteNames.bookingConfirmationPath(':orderId'),
      // name: RouteNames.bookingConfirmation,
      // builder: (context, state) => BookingConfirmationScreen(orderId: state.pathParameters['orderId']!),
      // ),

      // Define other top-level routes for flows like booking, admin panels, etc.
      // These will not have the MainScaffold unless nested under another ShellRoute

      // TODO: Add Onboarding, Auth routes (login, signup, password reset)
      // TODO: Add Organization Admin routes
      // TODO: Add Platform Admin routes
    ],

    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: Center(child: Text('Error: ${state.error?.message ?? "Page not found"}')),
      );
    },

    // TODO: Refine redirect logic based on AuthBloc and OnboardingBloc states
    redirect: (BuildContext context, GoRouterState state) {
      // Placeholder for actual authentication state.
      // Replace with: final bool loggedIn = context.watch<AuthBloc>().state is Authenticated;
      final bool loggedIn = false; // Simulate not logged in for now

      // Placeholder for actual onboarding completion state.
      // Replace with: final bool onboardingComplete = context.watch<UserProfileBloc>().state.onboardingCompleted;
      final bool onboardingComplete = false; // Simulate onboarding not complete for now

      final String currentPath = state.uri.toString().split('?').first; // Get path without query parameters

      // Define public route paths and path prefixes that do not require authentication.
      final List<String> publicExactPaths = [
        RouteNames.splash,
        RouteNames.login,
        RouteNames.signup,
        RouteNames.discovery,
        RouteNames.search,
        RouteNames.bookingCart,
      ];

      final List<String> publicPathPrefixes = [
        '/event/', // Matches /event/:id and any sub-routes like /event/:id/details
        '${RouteNames.discovery}/event/' // Matches /discovery/event/:id...
      ];

      // Check if the current path is public
      bool isPublic = publicExactPaths.contains(currentPath) || 
                      publicPathPrefixes.any((prefix) => currentPath.startsWith(prefix));

      // Allow splash screen to proceed; it handles its own navigation.
      if (currentPath == RouteNames.splash) {
        return null;
      }

      if (!loggedIn) {
        // If the user is not logged in and not trying to access a public path,
        // redirect to login.
        if (!isPublic) {
          // Consider saving the intended location (state.uri.toString()) 
          // to redirect back after successful login (future enhancement).
          return RouteNames.login;
        }
        // If not logged in but accessing a public path, allow (return null).
      } else { // User is loggedIn
        // If logged in but onboarding is not complete, and not already on onboarding page,
        // redirect to onboarding.
        if (!onboardingComplete && currentPath != RouteNames.onboarding) {
          return RouteNames.onboarding;
        }

        // If logged in and onboarding is complete, but user is on login, signup, or onboarding pages,
        // redirect them to the discovery screen.
        if (onboardingComplete &&
            (currentPath == RouteNames.login ||
             currentPath == RouteNames.signup ||
             currentPath == RouteNames.onboarding)) {
          return RouteNames.discovery;
        }
      }

      // If none of the above conditions met, no redirect is needed.
      return null;
    },
  );
} 