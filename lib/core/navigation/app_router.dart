import 'dart:async'; // Added for StreamSubscription
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Import Supabase

import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/presentation/bloc/auth_bloc/auth_bloc.dart' as app_auth;
import '../../features/authentication/presentation/bloc/login_bloc/login_bloc.dart';
import '../../features/authentication/presentation/bloc/signup_bloc/signup_bloc.dart'; // Commented out
import '../../features/authentication/presentation/bloc/otp_bloc/otp_bloc.dart';
import '../../features/authentication/presentation/bloc/forgot_password_bloc/forgot_password_bloc.dart';
import '../../features/authentication/presentation/bloc/change_password_bloc/change_password_bloc.dart'; // Added import
import '../../features/authentication/presentation/bloc/onboarding_bloc/onboarding_bloc.dart'; // Added OnboardingBloc
import '../../features/authentication/presentation/bloc/reset_password_bloc/reset_password_bloc.dart'; // Import ResetPasswordBloc
// Import OTPBloc and OnboardingBloc when created

import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/signup_screen.dart'; // Commented out
import '../../features/authentication/presentation/screens/otp_verification_screen.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/authentication/presentation/screens/change_password_screen.dart'; // Added import
import '../../features/authentication/presentation/screens/reset_password_screen.dart'; // Import ResetPasswordScreen
// Import OTPScreen and Onboarding screens when created
import '../../features/authentication/presentation/screens/onboarding/onboarding_profile_details_screen.dart';
import '../../features/authentication/presentation/screens/onboarding/onboarding_consents_screen.dart';
import '../../features/authentication/presentation/screens/onboarding/onboarding_preferences_screen.dart';

import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/events_discovery/presentation/screens/discovery_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/messages/presentation/screens/messages_screen.dart';
import '../../features/user_profile/presentation/screens/profile_screen.dart';
import '../../features/user_profile/presentation/screens/edit_profile_screen.dart'; // Added
import '../../features/user_profile/presentation/screens/account_settings_screen.dart'; // Added
import '../../features/user_tickets/presentation/screens/my_tickets_screen.dart'; // Added import
// Import other feature screens as needed
import '../../features/event_details/presentation/screens/event_detail_screen.dart'; // Import EventDetailScreen
import '../../features/event_details/data/repositories/event_detail_repository.dart'; // Import EventDetailRepository
import '../../features/event_details/presentation/bloc/event_detail_bloc.dart'; // Import EventDetailBloc
import '../../features/booking/presentation/screens/cart_screen/cart_screen.dart'; // Import CartScreen

import '../../shared/widgets/navigation/main_scaffold.dart'; // Import MainScaffold
import 'route_names.dart';
import 'route_parameters.dart'; // Added for RouteParameters

// Private navigators
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();
final _onboardingNavigatorKey = GlobalKey<NavigatorState>(); // Key for onboarding shell

/// Manages the application's routing using GoRouter.
class AppRouter {
  final app_auth.AuthBloc authBloc; 

  AppRouter({required this.authBloc});

  late final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authBloc.stream.cast<app_auth.AuthState>()),
    redirect: (BuildContext context, GoRouterState state) {
      final authStatus = authBloc.state.status;
      final subLocation = state.uri.toString();

      const publicPaths = [
        RouteNames.splash,
        RouteNames.discovery,
        RouteNames.search,
        '/event', // Base path for event details
      ];

      const authProcessPaths = [
        RouteNames.login,
        RouteNames.signup,
        RouteNames.otpVerification,
        RouteNames.forgotPassword,
        RouteNames.resetPassword, // Add resetPassword to accessible paths
      ];
      
      final List<String> onboardingPaths = [
        RouteNames.onboardingProfileDetails,
        RouteNames.onboardingConsents,
        RouteNames.onboardingPreferences,
      ];
      final bool isOnboardingPath = onboardingPaths.contains(subLocation);
      final bool isPublicPath = publicPaths.any((path) => subLocation.startsWith(path));
      final bool isAuthProcessPath = authProcessPaths.any((path) => subLocation.startsWith(path));

      if (authStatus == app_auth.AuthStatus.unknown) {
        return subLocation == RouteNames.splash ? null : RouteNames.splash;
      }

      if (authStatus == app_auth.AuthStatus.unauthenticated) {
        if (isPublicPath || isAuthProcessPath) {
          return null; 
        }
        return RouteNames.login; 
      }

      if (authStatus == app_auth.AuthStatus.needsOnboarding) {
        if (isOnboardingPath) {
          return null; 
        }
        return RouteNames.onboardingProfileDetails;
      }
      
      if (authStatus == app_auth.AuthStatus.authenticated) {
        if (isOnboardingPath || isAuthProcessPath) {
            return RouteNames.discovery;
        }
        if (subLocation == RouteNames.login) return RouteNames.discovery;
      }
      
      return null; 
    },
    routes: <RouteBase>[
      GoRoute(
        path: RouteNames.eventDetails, // Uses '/event/:eventSlug' directly
        name: RouteNames.eventDetails,
        parentNavigatorKey: _rootNavigatorKey, // Ensure it uses the root navigator
        builder: (context, state) {
          final eventSlug = state.pathParameters[RouteParameters.eventSlug]!;
          // Provide EventDetailRepository specifically for this route
          return RepositoryProvider<EventDetailRepository>(
            create: (context) => EventDetailRepository(
              supabaseClient: Supabase.instance.client,
            ),
            child: BlocProvider<EventDetailBloc>(
            create: (context) => EventDetailBloc(
              eventDetailRepository: context.read<EventDetailRepository>(),
            )..add(LoadEventDetail(eventSlug: eventSlug)),
            child: EventDetailScreen(eventSlug: eventSlug),
          ),
          );
        },
      ),
      GoRoute(
        path: RouteNames.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        name: RouteNames.login,
        builder: (context, state) => BlocProvider(
          create: (context) => LoginBloc(
            authRepository: context.read<AuthRepositoryImpl>(),
          ),
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.signup,
        name: RouteNames.signup,
        builder: (context, state) => BlocProvider(
          create: (context) => SignupBloc(
            authRepository: context.read<AuthRepositoryImpl>(),
          ),
          child: const SignupScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.otpVerification,
        name: RouteNames.otpVerification,
        builder: (context, state) {
          final email = state.extra as String?;
          return BlocProvider(
            create: (context) => OtpBloc(
              authRepository: context.read<AuthRepositoryImpl>(),
            ),
            child: OtpVerificationScreen(email: email),
          );
        },
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        name: RouteNames.forgotPassword,
        builder: (context, state) => BlocProvider(
          create: (context) => ForgotPasswordBloc(
            authRepository: context.read<AuthRepositoryImpl>(),
          ),
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.resetPassword, // Path should be /reset-password
        name: RouteNames.resetPassword,
        builder: (context, state) {
          // Supabase client handles session from URL fragment (access_token, etc.)
          // when app is launched via the password recovery link.
          // The AuthStateListenable in SupabaseFlutter (used by onAuthStateChange)
          // should pick this up and set a recovery session.
          return BlocProvider<ResetPasswordBloc>(
            create: (context) => ResetPasswordBloc(
              authRepository: context.read<AuthRepositoryImpl>(),
            ),
            child: const ResetPasswordScreen(),
          );
        },
      ),
      // Cart Screen Route
      GoRoute(
        path: RouteNames.bookingCart,
        name: RouteNames.bookingCart,
        parentNavigatorKey: _rootNavigatorKey, // Uses root navigator as it's a full screen
        builder: (context, state) => const CartScreen(),
      ),
      // Removed the duplicate top-level ChangePassword route
      ShellRoute(
        navigatorKey: _onboardingNavigatorKey, 
        builder: (context, state, child) {
          return BlocProvider<OnboardingBloc>(
            create: (context) => OnboardingBloc(
              authRepository: context.read<AuthRepositoryImpl>(),
              authBloc: context.read<app_auth.AuthBloc>(),
            )..add(const OnboardingLoadCurrentStep()), 
            child: child, 
          );
        },
        routes: [
          GoRoute(
            path: RouteNames.onboardingProfileDetails,
            name: RouteNames.onboardingProfileDetails,
            builder: (context, state) => const OnboardingProfileDetailsScreen(),
          ),
          GoRoute(
            path: RouteNames.onboardingConsents,
            name: RouteNames.onboardingConsents,
            builder: (context, state) => const OnboardingConsentsScreen(),
          ),
          GoRoute(
            path: RouteNames.onboardingPreferences,
            name: RouteNames.onboardingPreferences,
            builder: (context, state) => const OnboardingPreferencesScreen(),
          ),
        ],
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (BuildContext context, GoRouterState state, Widget child) {
          // This is where you could provide BLoCs specific to this shell, if any.
          // For now, relying on global providers from main.dart for AuthBloc, ProfileBloc, SettingsBloc.
          return RepositoryProvider<EventDetailRepository>(
            create: (context) => EventDetailRepository(
              supabaseClient: Supabase.instance.client,
            ),
            child: MainScaffold(child: child),
          );
        },
        routes: <RouteBase>[
          GoRoute(
            path: RouteNames.discovery,
            name: RouteNames.discovery,
            builder: (context, state) => const DiscoveryScreen(),
          ),
          GoRoute(
            path: RouteNames.search,
            name: RouteNames.search,
            builder: (context, state) => const SearchScreen(), 
          ),
          GoRoute(
            path: RouteNames.userTickets,
            name: RouteNames.userTickets,
            builder: (context, state) => const MyTicketsScreen(),
          ),
          GoRoute(
            path: RouteNames.messages,
            name: RouteNames.messages,
            builder: (context, state) => const MessagesScreen(),
          ),
          GoRoute(
            path: RouteNames.userProfile,
            name: RouteNames.userProfile,
            builder: (context, state) => const ProfileScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'edit', // Relative path: /profile/edit
                name: RouteNames.editProfile, // Assuming you have this in RouteNames
                builder: (context, state) => const EditProfileScreen(),
              ),
              GoRoute(
                path: 'settings', // Relative path: /profile/settings
                name: RouteNames.accountSettings, // Assuming you have this in RouteNames
                builder: (context, state) => const AccountSettingsScreen(),
              ),
              GoRoute(
                path: 'change-password', // Relative path: /profile/change-password
                name: RouteNames.changePassword, // Assuming you have this in RouteNames
                builder: (context, state) => BlocProvider<ChangePasswordBloc>(
                  create: (context) => ChangePasswordBloc(
                    authRepository: context.read<AuthRepositoryImpl>(),
                  ),
                  child: const ChangePasswordScreen(),
                ),
              ),
            ],
          ),
          // TODO: Add other main feature routes here as GoRoutes within this ShellRoute
          // Example: Event Details, Booking, etc.
        ],
      ),
    ],
  );
}

// Helper class for GoRouter's refreshListenable
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  // Assume the stream emits AuthState objects from your AuthBloc
  GoRouterRefreshStream(Stream<app_auth.AuthState> stream) {
    notifyListeners(); // Initial notification

    // Use distinct to only listen to changes in AuthState.status
    _subscription = stream
        .distinct((previous, next) => previous.status == next.status)
        .listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
} 