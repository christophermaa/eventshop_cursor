// Route names 

// Defines a class to hold all route names as static constants.
// This helps avoid typos and provides a single source of truth for route paths.

class RouteNames {
  RouteNames._(); // Private constructor to prevent instantiation

  static const String eventSlugParam = 'eventSlug';

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  
  static const String discovery = '/discovery'; // Main content discovery page
  static const String search = '/search'; // Search page
  static const String messages = '/messages'; // Messages page (future feature)
  
  static const String eventDetails = '/event/:eventSlug'; // Refactored to use slug
  // Helper function to build the eventDetails path with a slug
  static String eventDetailsPath(String eventSlug) => '/event/$eventSlug';

  static const String userProfile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String accountSettings = '/profile/settings';
  static const String userTickets = '/tickets';

  static const String bookingCart = '/booking/cart';
  static const String bookingCheckout = '/booking/checkout';
  static const String bookingConfirmation = '/booking/confirmation/:orderId';
  static String bookingConfirmationPath(String orderId) => '/booking/confirmation/$orderId';

  // Organization Admin Routes
  static const String orgAdminDashboard = '/org-admin/dashboard';
  static const String orgAdminEvents = '/org-admin/events';
  static const String orgAdminEventCreate = '/org-admin/events/create';
  static const String orgAdminEventEdit = '/org-admin/events/edit/:eventId';
  static String orgAdminEventEditPath(String eventId) => '/org-admin/events/edit/$eventId';
  // ... other org admin routes

  // Platform Admin Routes
  static const String platformAdminDashboard = '/platform-admin/dashboard';
  // ... other platform admin routes

  static const String unknown = '/404'; // For handling unknown routes

  // Authentication
  static const String otpVerification = '/otp';
  static const String forgotPassword = '/forgot-password';
  static const String changePassword = '/profile/change-password';

  // Onboarding Routes
  static const String onboardingProfileDetails = '/onboarding/profile-details';
  static const String onboardingConsents = '/onboarding/consents';
  static const String onboardingPreferences = '/onboarding/preferences';

  // Remove old onboarding route names if they are fully replaced
  // static const String onboardingProfile = '/onboarding-profile';
  // static const String onboardingConsents = '/onboarding-consents'; // Already matches
  // static const String onboardingPreferences = '/onboarding-preferences'; // Already matches

  // Password Reset
  static const String resetPassword = '/reset-password'; // Ensure leading slash for top-level route

  // Ensure Change Password is under profile as per router changes
  // static const String changePassword = '/profile/change-password'; // This is already defined correctly above

  // Add other route names here
} 