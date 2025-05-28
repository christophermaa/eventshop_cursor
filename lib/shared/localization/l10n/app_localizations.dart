import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fi'),
  ];

  /// No description provided for @profileScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileScreenTitle;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsThemeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get settingsThemeModeLabel;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get themeModeDark;

  /// No description provided for @logoutButtonText.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButtonText;

  /// Title for the Edit Profile screen
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileScreenTitle;

  /// No description provided for @accountSettingsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettingsScreenTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFinnish.
  ///
  /// In en, this message translates to:
  /// **'Suomi (Finnish)'**
  String get languageFinnish;

  /// No description provided for @languageSwedish.
  ///
  /// In en, this message translates to:
  /// **'Svenska (Swedish)'**
  String get languageSwedish;

  /// No description provided for @pleaseLogInToViewProfile.
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your profile.'**
  String get pleaseLogInToViewProfile;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @viewYourPastOrdersAndTickets.
  ///
  /// In en, this message translates to:
  /// **'View your past orders and tickets'**
  String get viewYourPastOrdersAndTickets;

  /// No description provided for @myOrdersFeatureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'My Orders feature coming soon!'**
  String get myOrdersFeatureComingSoon;

  /// No description provided for @walletPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Wallet / Payment Methods'**
  String get walletPaymentMethods;

  /// No description provided for @manageYourSavedPaymentOptions.
  ///
  /// In en, this message translates to:
  /// **'Manage your saved payment options'**
  String get manageYourSavedPaymentOptions;

  /// No description provided for @walletFeatureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Wallet feature coming soon!'**
  String get walletFeatureComingSoon;

  /// No description provided for @followedOrganizations.
  ///
  /// In en, this message translates to:
  /// **'Followed Organizations'**
  String get followedOrganizations;

  /// No description provided for @seeUpdatesFromOrganizationsYouFollow.
  ///
  /// In en, this message translates to:
  /// **'See updates from organizations you follow'**
  String get seeUpdatesFromOrganizationsYouFollow;

  /// No description provided for @followedOrganizationsFeatureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Followed Organizations feature coming soon!'**
  String get followedOrganizationsFeatureComingSoon;

  /// No description provided for @loggingOut.
  ///
  /// In en, this message translates to:
  /// **'Logging out...'**
  String get loggingOut;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found.'**
  String get noDataFound;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: '**
  String get errorPrefix;

  /// No description provided for @settingsUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Settings updated successfully!'**
  String get settingsUpdatedSuccessfully;

  /// No description provided for @couldNotLoadSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not load settings: '**
  String get couldNotLoadSettings;

  /// No description provided for @userNotIdentifiedCannotLoadSettings.
  ///
  /// In en, this message translates to:
  /// **'User not identified. Cannot load settings.'**
  String get userNotIdentifiedCannotLoadSettings;

  /// No description provided for @goBackButton.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBackButton;

  /// No description provided for @settingsUnavailablePleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Settings are not available. Please try again.'**
  String get settingsUnavailablePleaseTryAgain;

  /// No description provided for @retryLoadingSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Retry Loading Settings'**
  String get retryLoadingSettingsButton;

  /// No description provided for @criticalErrorSettingsNull.
  ///
  /// In en, this message translates to:
  /// **'Critical error: Settings are null despite checks. Please report this.'**
  String get criticalErrorSettingsNull;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettingsTitle;

  /// No description provided for @notificationSettingsUnavailableUserIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Notification settings unavailable: User ID missing.'**
  String get notificationSettingsUnavailableUserIdMissing;

  /// No description provided for @privacyAndDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data'**
  String get privacyAndDataTitle;

  /// No description provided for @personalizedContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalized Content'**
  String get personalizedContentTitle;

  /// No description provided for @personalizedContentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow us to personalize content based on your activity'**
  String get personalizedContentSubtitle;

  /// No description provided for @manageYourDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Your Data'**
  String get manageYourDataTitle;

  /// No description provided for @manageYourDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Request or delete your personal data'**
  String get manageYourDataSubtitle;

  /// No description provided for @dataManagementFeatureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Data Management feature coming soon!'**
  String get dataManagementFeatureComingSoon;

  /// No description provided for @accessibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibilityTitle;

  /// No description provided for @textSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get textSizeTitle;

  /// No description provided for @textSizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust the app text size (Not yet implemented)'**
  String get textSizeSubtitle;

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra Large'**
  String get textSizeExtraLarge;

  /// No description provided for @textScalingNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'Text scaling update not yet implemented globally.'**
  String get textScalingNotImplemented;

  /// No description provided for @highContrastModeTitle.
  ///
  /// In en, this message translates to:
  /// **'High Contrast Mode'**
  String get highContrastModeTitle;

  /// No description provided for @highContrastModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Improve visibility with higher contrast (Not yet implemented)'**
  String get highContrastModeSubtitle;

  /// No description provided for @highContrastModeNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'High Contrast Mode not yet implemented.'**
  String get highContrastModeNotImplemented;

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTitle;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordButton;

  /// No description provided for @notificationsMasterControlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Master Notification Controls'**
  String get notificationsMasterControlsTitle;

  /// No description provided for @notificationsAllowEmail.
  ///
  /// In en, this message translates to:
  /// **'Allow Email Notifications'**
  String get notificationsAllowEmail;

  /// No description provided for @notificationsAllowPush.
  ///
  /// In en, this message translates to:
  /// **'Allow Push Notifications'**
  String get notificationsAllowPush;

  /// No description provided for @notificationsEmailTransactionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Notifications - Transactional'**
  String get notificationsEmailTransactionalTitle;

  /// No description provided for @notificationsEmailOrderConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Order Confirmations & Tickets'**
  String get notificationsEmailOrderConfirmations;

  /// No description provided for @notificationsEmailEventUpdates.
  ///
  /// In en, this message translates to:
  /// **'Event Updates & Reminders'**
  String get notificationsEmailEventUpdates;

  /// No description provided for @notificationsEmailCancellations.
  ///
  /// In en, this message translates to:
  /// **'Cancellations & Refunds'**
  String get notificationsEmailCancellations;

  /// No description provided for @notificationsEmailAccountActivity.
  ///
  /// In en, this message translates to:
  /// **'Account Activity (Security Alerts, etc.)'**
  String get notificationsEmailAccountActivity;

  /// No description provided for @notificationsEmailReviewRequests.
  ///
  /// In en, this message translates to:
  /// **'Review Requests after Events'**
  String get notificationsEmailReviewRequests;

  /// No description provided for @notificationsEmailMarketingDiscoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Notifications - Marketing & Discovery'**
  String get notificationsEmailMarketingDiscoveryTitle;

  /// No description provided for @notificationsEmailNewsletterGeneral.
  ///
  /// In en, this message translates to:
  /// **'General Newsletter'**
  String get notificationsEmailNewsletterGeneral;

  /// No description provided for @notificationsEmailNewEventsPreferredCategories.
  ///
  /// In en, this message translates to:
  /// **'New Events in Preferred Categories'**
  String get notificationsEmailNewEventsPreferredCategories;

  /// No description provided for @notificationsEmailEventsHomeCity.
  ///
  /// In en, this message translates to:
  /// **'Events in Your Home City'**
  String get notificationsEmailEventsHomeCity;

  /// No description provided for @notificationsEmailSavedEventAlerts.
  ///
  /// In en, this message translates to:
  /// **'Saved Event Alerts (Price Drops, Last Minute)'**
  String get notificationsEmailSavedEventAlerts;

  /// No description provided for @notificationsEmailPromotionsFollowed.
  ///
  /// In en, this message translates to:
  /// **'Promotions from Followed Organizers'**
  String get notificationsEmailPromotionsFollowed;

  /// No description provided for @notificationsPushTransactionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications - Transactional'**
  String get notificationsPushTransactionalTitle;

  /// No description provided for @notificationsPushOrderConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Push - Order Confirmations & Tickets'**
  String get notificationsPushOrderConfirmations;

  /// No description provided for @notificationsPushEventUpdates.
  ///
  /// In en, this message translates to:
  /// **'Push - Event Updates & Reminders'**
  String get notificationsPushEventUpdates;

  /// No description provided for @notificationsPushCancellations.
  ///
  /// In en, this message translates to:
  /// **'Push - Cancellations & Refunds'**
  String get notificationsPushCancellations;

  /// No description provided for @notificationsPushAccountActivity.
  ///
  /// In en, this message translates to:
  /// **'Push - Account Activity (Security Alerts, etc.)'**
  String get notificationsPushAccountActivity;

  /// No description provided for @notificationsPushMarketingDiscoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications - Marketing & Discovery'**
  String get notificationsPushMarketingDiscoveryTitle;

  /// No description provided for @notificationsPushNewEventsPreferredCategories.
  ///
  /// In en, this message translates to:
  /// **'Push - New Events in Preferred Categories'**
  String get notificationsPushNewEventsPreferredCategories;

  /// No description provided for @notificationsPushEventsHomeCityNearby.
  ///
  /// In en, this message translates to:
  /// **'Push - Events in Your Home City / Nearby'**
  String get notificationsPushEventsHomeCityNearby;

  /// No description provided for @notificationsPushSavedEventAlerts.
  ///
  /// In en, this message translates to:
  /// **'Push - Saved Event Alerts (Price Drops, Last Minute)'**
  String get notificationsPushSavedEventAlerts;

  /// No description provided for @notificationsPushPromotionsFollowed.
  ///
  /// In en, this message translates to:
  /// **'Push - Promotions from Followed Organizers'**
  String get notificationsPushPromotionsFollowed;

  /// No description provided for @notificationsPushFlashSalesSpecialOffers.
  ///
  /// In en, this message translates to:
  /// **'Push - Flash Sales & Special Offers'**
  String get notificationsPushFlashSalesSpecialOffers;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @profileUpdateFailedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Profile update failed: '**
  String get profileUpdateFailedPrefix;

  /// No description provided for @editProfileErrorUserNotIdentified.
  ///
  /// In en, this message translates to:
  /// **'Could not identify user. Please try again.'**
  String get editProfileErrorUserNotIdentified;

  /// No description provided for @editProfileErrorCouldNotIdentifyUser.
  ///
  /// In en, this message translates to:
  /// **'Could not identify user. Please go back and try again.'**
  String get editProfileErrorCouldNotIdentifyUser;

  /// No description provided for @editProfileHintFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get editProfileHintFirstName;

  /// No description provided for @editProfileHintLastName.
  ///
  /// In en, this message translates to:
  /// **'Your last name'**
  String get editProfileHintLastName;

  /// No description provided for @editProfileValidatorFirstNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'First name cannot be empty.'**
  String get editProfileValidatorFirstNameEmpty;

  /// No description provided for @editProfileValidatorFirstNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'First name is too long (max 50 characters).'**
  String get editProfileValidatorFirstNameTooLong;

  /// No description provided for @editProfileValidatorLastNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Last name cannot be empty.'**
  String get editProfileValidatorLastNameEmpty;

  /// No description provided for @editProfileValidatorLastNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Last name is too long (max 50 characters).'**
  String get editProfileValidatorLastNameTooLong;

  /// No description provided for @editProfileLabelPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get editProfileLabelPhoneNumber;

  /// No description provided for @editProfileHintPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get editProfileHintPhoneNumber;

  /// Validation error for phone number required in edit profile
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get editProfileValidatorPhoneNumberRequired;

  /// Validation error for invalid phone number in edit profile
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number.'**
  String get editProfileValidatorPhoneNumberInvalid;

  /// No description provided for @editProfileLabelBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get editProfileLabelBio;

  /// No description provided for @editProfileHintBio.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about yourself (optional)'**
  String get editProfileHintBio;

  /// No description provided for @editProfileValidatorBioTooLong.
  ///
  /// In en, this message translates to:
  /// **'Bio is too long (max 250 characters).'**
  String get editProfileValidatorBioTooLong;

  /// No description provided for @editProfileButtonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get editProfileButtonSaving;

  /// No description provided for @editProfileButtonSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editProfileButtonSaveChanges;

  /// No description provided for @drawerDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Discovery'**
  String get drawerDiscovery;

  /// No description provided for @drawerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get drawerSearch;

  /// No description provided for @drawerMyTickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get drawerMyTickets;

  /// No description provided for @drawerMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get drawerMessages;

  /// No description provided for @drawerFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get drawerFavorites;

  /// No description provided for @drawerFavoritesNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'Favorites screen not implemented yet.'**
  String get drawerFavoritesNotImplemented;

  /// No description provided for @drawerProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get drawerProfile;

  /// No description provided for @drawerSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get drawerSettings;

  /// No description provided for @drawerCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get drawerCart;

  /// No description provided for @drawerLoginSignUp.
  ///
  /// In en, this message translates to:
  /// **'Login / Sign Up'**
  String get drawerLoginSignUp;

  /// No description provided for @drawerLogoutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Logged out successfully.'**
  String get drawerLogoutSuccess;

  /// No description provided for @searchBarHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchBarHint;

  /// AppBar title for the onboarding profile details screen
  ///
  /// In en, this message translates to:
  /// **'Complete Your Profile'**
  String get onboardingProfileDetailsTitle;

  /// Header text for the onboarding profile details screen
  ///
  /// In en, this message translates to:
  /// **'Tell us a bit about yourself'**
  String get onboardingProfileDetailsHeader;

  /// Label for the first name input field in onboarding
  ///
  /// In en, this message translates to:
  /// **'First Name*'**
  String get onboardingProfileDetailsFirstNameLabel;

  /// Validation message for empty first name in onboarding
  ///
  /// In en, this message translates to:
  /// **'Please enter your first name'**
  String get onboardingProfileDetailsFirstNameValidator;

  /// Label for the last name input field in onboarding
  ///
  /// In en, this message translates to:
  /// **'Last Name*'**
  String get onboardingProfileDetailsLastNameLabel;

  /// Validation message for empty last name in onboarding
  ///
  /// In en, this message translates to:
  /// **'Please enter your last name'**
  String get onboardingProfileDetailsLastNameValidator;

  /// Label for the phone number input field in onboarding
  ///
  /// In en, this message translates to:
  /// **'Phone Number*'**
  String get onboardingProfileDetailsPhoneNumberLabel;

  /// Hint text for the phone number input field in onboarding
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get onboardingProfileDetailsPhoneNumberHint;

  /// Label for the date of birth picker in onboarding
  ///
  /// In en, this message translates to:
  /// **'Date of Birth*'**
  String get onboardingProfileDetailsDateOfBirthLabel;

  /// Tooltip for the date of birth picker in onboarding
  ///
  /// In en, this message translates to:
  /// **'Required by event organizers for age verification and to ensure compliance with age restrictions for certain events.'**
  String get onboardingProfileDetailsDateOfBirthTooltip;

  /// Hint text for the date of birth picker input in onboarding
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get onboardingProfileDetailsSelectDateHint;

  /// Generic 'Continue' button text for onboarding screens
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinueButton;

  /// Snackbar message when phone number is invalid in onboarding profile details
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number.'**
  String get onboardingProfileDetailsInvalidPhoneSnackbar;

  /// Snackbar message when date of birth is not selected in onboarding profile details
  ///
  /// In en, this message translates to:
  /// **'Please select your date of birth.'**
  String get onboardingProfileDetailsMissingDobSnackbar;

  /// AppBar title for the onboarding preferences screen
  ///
  /// In en, this message translates to:
  /// **'Set Your Preferences'**
  String get onboardingPreferencesTitle;

  /// Header text for the onboarding preferences screen
  ///
  /// In en, this message translates to:
  /// **'Customize your experience'**
  String get onboardingPreferencesHeader;

  /// Label for the language selection dropdown in onboarding
  ///
  /// In en, this message translates to:
  /// **'Preferred Language'**
  String get onboardingPreferencesLanguageLabel;

  /// Label for the theme selection dropdown in onboarding
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get onboardingPreferencesThemeLabel;

  /// Label for the location/country picker section in onboarding
  ///
  /// In en, this message translates to:
  /// **'Your Location'**
  String get onboardingPreferencesLocationLabel;

  /// Tooltip for the location/country picker in onboarding
  ///
  /// In en, this message translates to:
  /// **'This helps us suggest events and trips relevant to your area. You can change this later.'**
  String get onboardingPreferencesLocationTooltip;

  /// Hint text for the country picker search field in onboarding
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get onboardingPreferencesSearchCountryHint;

  /// Snackbar message when country is not selected in onboarding preferences
  ///
  /// In en, this message translates to:
  /// **'Please select your country.'**
  String get onboardingPreferencesMissingCountrySnackbar;

  /// Snackbar message when onboarding preferences are submitted successfully
  ///
  /// In en, this message translates to:
  /// **'Onboarding completed! Redirecting...'**
  String get onboardingPreferencesCompleteSnackbar;

  /// AppBar title for the onboarding consents screen
  ///
  /// In en, this message translates to:
  /// **'Legal & Consents'**
  String get onboardingConsentsTitle;

  /// Snackbar message when a URL could not be launched from consents screen
  ///
  /// In en, this message translates to:
  /// **'Could not launch {urlString}'**
  String onboardingConsentsCouldNotLaunchUrlSnackbar(String urlString);

  /// Snackbar message when terms of service are not accepted in onboarding
  ///
  /// In en, this message translates to:
  /// **'You must accept the Terms of Service to continue.'**
  String get onboardingConsentsTermsRequiredSnackbar;

  /// Snackbar message when privacy policy is not accepted in onboarding
  ///
  /// In en, this message translates to:
  /// **'You must accept the Privacy Policy to continue.'**
  String get onboardingConsentsPrivacyPolicyRequiredSnackbar;

  /// Header text for the onboarding consents screen
  ///
  /// In en, this message translates to:
  /// **'Please review and accept the following:'**
  String get onboardingConsentsHeader;

  /// Part of the terms of service checkbox text in onboarding
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get onboardingConsentsAgreeTo;

  /// Link text for Terms of Service in onboarding
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get onboardingConsentsTermsOfServiceLink;

  /// Part of the privacy policy checkbox text in onboarding
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the '**
  String get onboardingConsentsReadAndAgreeTo;

  /// Link text for Privacy Policy in onboarding
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get onboardingConsentsPrivacyPolicyLink;

  /// Text for the marketing consent checkbox in onboarding
  ///
  /// In en, this message translates to:
  /// **'Yes, I\'d like to receive occasional emails with exclusive travel deals, event news, and platform updates! (You can unsubscribe anytime).'**
  String get onboardingConsentsMarketingCheckboxText;

  /// Button text to finish onboarding on the consents screen
  ///
  /// In en, this message translates to:
  /// **'Finish Onboarding'**
  String get onboardingConsentsFinishButton;

  /// Snackbar message when onboarding is fully completed
  ///
  /// In en, this message translates to:
  /// **'Onboarding complete! Welcome!'**
  String get onboardingConsentsCompleteWelcomeSnackbar;

  /// Label for the first name input field
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get editProfileFirstNameLabel;

  /// Label for the last name input field
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get editProfileLastNameLabel;

  /// Label for the bio input field
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get editProfileBioLabel;

  /// Label for phone number input
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get editProfilePhoneNumberLabel;

  /// Hint text for phone number input
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get editProfilePhoneNumberHint;

  /// Label for date of birth input
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get editProfileDateOfBirthLabel;

  /// Hint text for date picker for date of birth
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get editProfileSelectDateHint;

  /// Placeholder text when no date of birth is selected
  ///
  /// In en, this message translates to:
  /// **'Please select your date of birth'**
  String get editProfileSelectDatePlaceholder;

  /// Text for the save button on edit profile screen
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editProfileSaveButtonText;

  /// Text for the save button when saving is in progress
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get editProfileSavingButtonText;

  /// Snackbar message when profile is updated successfully
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get editProfileSuccessSnackbar;

  /// Snackbar message when avatar is updated successfully
  ///
  /// In en, this message translates to:
  /// **'Avatar updated successfully!'**
  String get editProfileAvatarUpdateSuccessSnackbar;

  /// Prefix for error messages in snackbar
  ///
  /// In en, this message translates to:
  /// **'Error: '**
  String get editProfileErrorSnackbarPrefix;

  /// Error message if profile data is not loaded in edit screen
  ///
  /// In en, this message translates to:
  /// **'Profile data not available. Please try again.'**
  String get editProfileErrorNoProfileLoaded;

  /// Validation error if first name is empty
  ///
  /// In en, this message translates to:
  /// **'First name cannot be empty.'**
  String get editProfileValidatorFirstNameRequired;

  /// Validation error if last name is empty
  ///
  /// In en, this message translates to:
  /// **'Last name cannot be empty.'**
  String get editProfileValidatorLastNameRequired;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EventShop'**
  String get appTitle;

  /// No description provided for @helloWorld.
  ///
  /// In en, this message translates to:
  /// **'Hello World!'**
  String get helloWorld;

  /// No description provided for @loginButtonText.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButtonText;

  /// No description provided for @signupButtonText.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signupButtonText;

  /// No description provided for @emailLabelText.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabelText;

  /// No description provided for @passwordLabelText.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabelText;

  /// No description provided for @forgotPasswordLinkText.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordLinkText;

  /// No description provided for @settingsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsScreenTitle;

  /// No description provided for @saveChangesButtonText.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChangesButtonText;

  /// No description provided for @onboardingScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to EventShop!'**
  String get onboardingScreenTitle;

  /// No description provided for @onboardingCompleteProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Complete Your Profile'**
  String get onboardingCompleteProfileButton;

  /// No description provided for @onboardingSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip for Now'**
  String get onboardingSkipButton;

  /// No description provided for @avatarUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Avatar updated successfully!'**
  String get avatarUpdatedSuccessfully;

  /// Error message when avatar update fails.
  ///
  /// In en, this message translates to:
  /// **'Avatar update failed: {error}'**
  String avatarUpdateFailed(String error);

  /// Error message when the selected avatar image exceeds the size limit.
  ///
  /// In en, this message translates to:
  /// **'Avatar too large. Max size: {maxSizeMB}MB.'**
  String avatarTooLargeError(String maxSizeMB);

  /// Error message when picking or cropping an avatar image fails.
  ///
  /// In en, this message translates to:
  /// **'Could not pick or crop image: {error}'**
  String avatarPickCropError(String error);

  /// No description provided for @cropperToolbarTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Image'**
  String get cropperToolbarTitle;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @rotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate Left'**
  String get rotateLeft;

  /// No description provided for @rotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate Right'**
  String get rotateRight;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom In'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom Out'**
  String get zoomOut;

  /// No description provided for @drawerCartNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'Cart Not Implemented Yet'**
  String get drawerCartNotImplemented;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fi':
      return AppLocalizationsFi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
