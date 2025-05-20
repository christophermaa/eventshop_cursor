# Development Plan: User Profile & Settings Management

**Project Phase:** 1, Part 2 (as per `project_overview_and_roadmap.md`)
**Date:** [Current Date]
**Focus:** Implement User Profile Management screens & features, User Settings Management (notifications, accessibility, localization, avatar, etc.), and lay groundwork for related user-centric features accessible from the profile area.

## 1. Goals
- Allow users to view and edit their public profile information.
- Allow users to manage their application settings, including security, notification preferences, accessibility options, display settings, and privacy controls.
- Design the `ProfileScreen` as a central hub for user-specific features, including navigation to future functionalities like order history, wallet, and followed organizations.
- Ensure UI is modern, responsive, and aligns with `app_theme.dart`.
- Adhere to project architecture (BLoC, Repository pattern, feature-first) and coding standards outlined in `projectrules.mdc`.
- Utilize the `profiles` and `user_settings` tables from `database-schema.mdc`.
- Implement a hybrid approach for settings management (server-side truth, client-side caching/instant UI updates) and client-side only settings where appropriate.

## 2. Directory Structure (within `lib/features/user_profile/`)

```
lib/
└── features/
    └── user_profile/
        ├── data/
        │   ├── models/
        │   │   ├── profile_model.dart
        │   │   └── user_settings_model.dart
        │   └── repositories/
        │       └── user_profile_repository.dart
        ├── presentation/
        │   ├── bloc/
        │   │   ├── profile_bloc/
        │   │   │   ├── profile_bloc.dart
        │   │   │   ├── profile_event.dart
        │   │   │   └── profile_state.dart
        │   │   └── settings_bloc/
        │   │       ├── settings_bloc.dart
        │   │       ├── settings_event.dart
        │   │       └── settings_state.dart
        │   ├── screens/
        │   │   ├── profile_screen.dart         # Main hub for user features & navigation
        │   │   ├── edit_profile_screen.dart    # For editing name, bio, avatar etc.
        │   │   └── account_settings_screen.dart   # For detailed account and app settings
        │   └── widgets/                        # Widgets specific to this feature
        │       ├── profile_avatar_widget.dart
        │       ├── profile_summary_widget.dart # Displays avatar, name, email on ProfileScreen
        │       ├── settings_group_widget.dart
        │       ├── setting_tile_widget.dart
        │       └── notification_preferences_widget.dart
        └── user_profile.dart                   # Barrel file for exports
```
*Decision: The roadmap mentions `user_profile_repository.dart` directly under `data/`. For consistency with common practice where repositories might grow, I've placed it under `data/repositories/`. `user_settings_screen.dart` is now `account_settings_screen.dart` for clarity.*

## 3. Data Layer

### 3.1. Models (`lib/features/user_profile/data/models/`)

#### `profile_model.dart`
- Properties based on `profiles` table (id, email, **first_name**, **last_name**, avatar_url, phone_number, phone_verified_at, date_of_birth, bio, home_city, home_country_code, address_primary, onboarding_completed, terms_accepted_at, privacy_policy_accepted_at).
- `fromJson`, `toJson` methods.
- `copyWith` method.
- Extend `Equatable`.
- *Developer Note: Email is likely managed by Supabase Auth and might be read-only here or updated via separate auth flow. `onboarding_completed`, `terms_accepted_at`, `privacy_policy_accepted_at` might be managed during the onboarding flow but viewable here.*

#### `user_settings_model.dart`
- Properties based on `user_settings` table, ensuring comprehensive coverage:
    - `profile_id` (uuid, pk)
    - **Localization & Display:** `preferred_language`, `preferred_timezone`, `preferred_currency`, `preferred_color_mode`.
    - **Notification Settings - General:** `allow_all_email_notifications`, `allow_all_push_notifications`.
    - **Notification Settings - Email (Transactional & Informational):** `email_order_confirmations`, `email_event_updates_and_reminders`, `email_cancellations_and_refunds`, `email_account_activity`, `email_review_requests`.
    - **Notification Settings - Email (Marketing & Discovery):** `email_newsletter_general`, `email_new_events_in_preferred_categories`, `email_events_in_home_city`, `email_saved_event_alerts`, `email_organizer_promotions_followed`.
    - **Notification Settings - Push (Transactional & Informational):** `push_order_confirmations_and_tickets`, `push_event_updates_and_reminders`, `push_cancellations_and_refunds`, `push_account_activity`.
    - **Notification Settings - Push (Marketing & Discovery):** `push_new_events_in_preferred_categories`, `push_events_in_home_city_nearby`, `push_saved_event_alerts`, `push_organizer_promotions_followed`, `push_flash_sales_and_special_offers`.
    - **Privacy & Data Settings:** `profile_visibility`, `activity_sharing`, `data_processing_for_personalization`.
    - **Accessibility Settings:** `accessibility_high_contrast_mode`, `accessibility_reduced_motion`.
- `fromJson`, `toJson` methods.
- `copyWith` method.
- Extend `Equatable`.

### 3.2. Repository (`lib/features/user_profile/data/repositories/user_profile_repository.dart`)

**`UserProfileRepository`** (Interface)
```dart
abstract class UserProfileRepository {
  Future<ProfileModel> getProfile(String userId);
  Future<void> updateProfile(ProfileModel profile);
  Future<String?> uploadAvatar(String userId, File imageFile); // Returns new avatar URL
  Future<UserSettingsModel> getUserSettings(String userId);
  Future<void> updateUserSettings(UserSettingsModel settings);
}
```

**`UserProfileRepositoryImpl`** (Implementation)
- Constructor takes `SupabaseClient`.
- Implement methods using `supabaseClient.from('profiles')...` and `supabaseClient.from('user_settings')...`.
- For `uploadAvatar`: use `supabaseClient.storage.from('avatars').upload(...)` or `update(...)`. Generate a unique file name like `avatars/{userId}/avatar_{timestamp}.png`.
- Graceful error handling (e.g., mapping Supabase exceptions to custom `Failure` objects from `lib/core/error_handling/failure.dart`).

## 4. Presentation Layer - BLoCs

### 4.1. Profile BLoC (`lib/features/user_profile/presentation/blocs/profile_bloc/`)

**`ProfileEvent.dart`**
```dart
abstract class ProfileEvent extends Equatable { const ProfileEvent(); @override List<Object?> get props => []; }
class LoadProfile extends ProfileEvent { final String userId; const LoadProfile(this.userId); @override List<Object?> get props => [userId];}
class UpdateProfileInfo extends ProfileEvent { final ProfileModel updatedProfile; const UpdateProfileInfo(this.updatedProfile); @override List<Object?> get props => [updatedProfile];}
class UpdateAvatar extends ProfileEvent { final String userId; final File imageFile; const UpdateAvatar(this.userId, this.imageFile); @override List<Object?> get props => [userId, imageFile];}
// Add other events as needed (e.g., for individual field updates if necessary)
```

**`ProfileState.dart`**
```dart
abstract class ProfileState extends Equatable { const ProfileState(); @override List<Object?> get props => []; }
class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileLoaded extends ProfileState { final ProfileModel profile; const ProfileLoaded(this.profile); @override List<Object?> get props => [profile]; }
class ProfileUpdateInProgress extends ProfileState {}
class ProfileUpdateSuccess extends ProfileState { final ProfileModel updatedProfile; const ProfileUpdateSuccess(this.updatedProfile); @override List<Object?> get props => [updatedProfile];}
class ProfileError extends ProfileState { final String message; const ProfileError(this.message); @override List<Object?> get props => [message]; }
```

**`ProfileBloc.dart`**
- Depends on `UserProfileRepository`.
- Handles `LoadProfile`: Fetches profile, emits `ProfileLoaded` or `ProfileError`.
- Handles `UpdateProfileInfo`: Calls repository, emits `ProfileUpdateInProgress`, then `ProfileUpdateSuccess` (with updated profile) or `ProfileError`.
- Handles `UpdateAvatar`: Calls repository, updates `avatar_url` in current profile state or reloads profile, emits relevant states.

### 4.2. Settings BLoC (`lib/features/user_profile/presentation/blocs/settings_bloc/`)

**`SettingsEvent.dart`**
```dart
abstract class SettingsEvent extends Equatable { const SettingsEvent(); @override List<Object?> get props => []; }
class LoadUserSettings extends SettingsEvent { final String userId; const LoadUserSettings(this.userId); @override List<Object?> get props => [userId];}
class UpdateUserSettingsRequested extends SettingsEvent { final UserSettingsModel updatedSettings; const UpdateUserSettingsRequested(this.updatedSettings); @override List<Object?> get props => [updatedSettings];}
// Granular events for specific settings if complex interactions are needed later
// e.g., class UpdateNotificationPreference extends SettingsEvent { ... }
```

**`SettingsState.dart`**
```dart
abstract class SettingsState extends Equatable { const SettingsState(); @override List<Object?> get props => []; }
class SettingsInitial extends SettingsState {}
class SettingsLoading extends SettingsState {}
class SettingsLoaded extends SettingsState { final UserSettingsModel settings; const SettingsLoaded(this.settings); @override List<Object?> get props => [settings]; }
class SettingsUpdateInProgress extends SettingsState {}
class SettingsUpdateSuccess extends SettingsState { final UserSettingsModel updatedSettings; const SettingsUpdateSuccess(this.updatedSettings); @override List<Object?> get props => [updatedSettings];} // Consider if returning updated settings is always needed or just a success signal
class SettingsError extends SettingsState { final String message; const SettingsError(this.message); @override List<Object?> get props => [message]; }
```

**`SettingsBloc.dart`**
- Depends on `UserProfileRepository` (and potentially `LocalStorageService` for hybrid settings).
- Handles `LoadUserSettings`: Fetches settings, emits `SettingsLoaded` or `SettingsError`.
- Handles `UpdateUserSettingsRequested`:
    - Updates its BLoC state immediately for instant UI feedback.
    - Calls repository to persist changes to Supabase.
    - Emits `SettingsUpdateInProgress`, then `SettingsUpdateSuccess` or `SettingsError`. If error, may need to revert BLoC state or signal UI to show persistent error.
  - *Developer Note: For settings like `preferred_color_mode`, the BLoC should also interact with a `ThemeService` or similar to apply the theme change in the app immediately, and potentially update `shared_preferences` if it's used for initial fast loading.*

## 5. Hybrid & Client-Side Settings Strategy

### 5.1. Hybrid Settings (Server Truth, Client Cache/Instant Apply)
- **Examples:** `preferred_color_mode`, `preferred_language`.
- **Flow:**
    1.  **App Init/Login:** Fetch from `user_settings` (via `SettingsBloc`), store in BLoC state. Optionally load from `shared_preferences` for faster initial UI before BLoC is ready.
    2.  **UI Display:** Read from `SettingsBloc` state.
    3.  **User Modifies:**
        a.  UI updates instantly (e.g., theme changes).
        b.  Event dispatched to `SettingsBloc`.
        c.  `SettingsBloc` updates its state.
        d.  `SettingsBloc` (or repository) asynchronously calls Supabase to update `user_settings` table.
        e.  (Optional) Update `shared_preferences`.
    4.  **Error Handling:** If server sync fails, notify user. Decide on rollback strategy for BLoC state.

### 5.2. Client-Side Only Settings (`shared_preferences`)
- **Examples:** "Do Not Show Again" flags for tutorials, last visited tab (non-critical).
- **Implementation:**
    - Create a `LocalStorageService` (e.g., in `lib/core/services/` or `lib/shared/services/`) to encapsulate `shared_preferences` logic.
        ```dart
        // Example: lib/core/services/local_storage_service.dart
        import 'package:shared_preferences/shared_preferences.dart';

        class LocalStorageService {
          SharedPreferences? _prefs;

          Future<void> _init() async => _prefs ??= await SharedPreferences.getInstance();

          // Example: Get/Set "Don't Show Welcome Tour"
          Future<bool> getDontShowWelcomeTour() async { await _init(); return _prefs?.getBool('dont_show_welcome_tour') ?? false; }
          Future<void> setDontShowWelcomeTour(bool value) async { await _init(); await _prefs?.setBool('dont_show_welcome_tour', value); }
        }
        ```
    - BLoCs or UI can interact with this service. These settings do not involve `UserProfileRepository` or `SettingsBloc`'s server interactions.

## 6. Presentation Layer - Screens & Widgets

### 6.1. Screens (`lib/features/user_profile/presentation/screens/`)

#### `profile_screen.dart`
- **Purpose:** Main navigation hub for all user-centric features.
- **Content:**
    - `ProfileSummaryWidget` displaying user's avatar, name, and email (from `ProfileBloc`).
    - Navigation List Tiles / Cards:
        - "Edit Profile" (navigates to `EditProfileScreen`).
        - "Account Settings" (navigates to `AccountSettingsScreen`).
        - "My Orders" (placeholder, navigates to future order history screen).
        - "Wallet / Payment Methods" (placeholder, navigates to future wallet screen).
        - "Followed Organizations" (placeholder, navigates to future followed orgs screen).
    - "Logout" button/tile.
- **BLoC Interaction:** Primarily uses `ProfileBloc` for summary display. `AuthBloc` for logout.

#### `edit_profile_screen.dart`
- **Purpose:** Allows editing of profile fields like first name, last name, bio, phone, DOB, location.
- **Content:**
    - Form with `TextFormField`s for editable fields from `ProfileModel`.
    - `ProfileAvatarWidget` for avatar management.
    - Save button.
- **BLoC Interaction:**
    - Reads initial data from `ProfileBloc.state` (if `ProfileLoaded`).
    - Dispatches `UpdateProfileInfo` and `UpdateAvatar` events from `ProfileBloc`.
    - Uses `BlocListener` to show success/error messages and potentially navigate back.
- **UI:** Use `Form` widget for validation. Fields pre-filled.

#### `account_settings_screen.dart` (formerly `user_settings_screen.dart`)
- **Purpose:** Main screen for managing account-specific and application-wide user settings.
- **Content:** Structured using `SettingsGroupWidget` for different categories:
    - **Security & Account Management:**
        - "Change Password" (navigates to existing change password flow/screen).
        - *(Future consideration: "Delete Account" option, perhaps in a sub-menu or with strong confirmation)*.
    - **Display & Localization:** Language (Dropdown), Timezone (picker/input), Currency (Dropdown), Color Mode (Segmented button: Light/Dark/System).
    - **Notifications:**
        - Master toggles: `allow_all_email_notifications`, `allow_all_push_notifications`.
        - `data_processing_for_personalization` toggle (with info icon).
        - Section for "Marketing Communications" (master toggle, then granular for `email_newsletter_general`, `email_new_events_in_preferred_categories`, etc.).
        - Section for "Transactional Communications" (toggles for `email_order_confirmations`, `email_event_updates_and_reminders`, etc. - some might be non-negotiable and displayed as informational).
    - **Accessibility:** High Contrast Mode (Toggle), Reduced Motion (Toggle).
    - **Privacy & Data:** Profile Visibility (Dropdown/Segmented button), Activity Sharing (Toggle).
- **BLoC Interaction:**
    - Reads initial data from `SettingsBloc.state` (if `SettingsLoaded`).
    - For each setting change, constructs an updated `UserSettingsModel` and dispatches `UpdateUserSettingsRequested` to `SettingsBloc`.
    - Uses `BlocListener` for feedback.
- **UI:** Use `SettingTileWidget` for toggles, dropdowns, navigation.

### 6.2. Widgets (`lib/features/user_profile/presentation/widgets/`)

#### `profile_avatar_widget.dart`
- Displays current avatar (from URL or placeholder).
- On tap, uses `image_picker` to select a new image.
- Shows a preview/confirmation.
- Triggers avatar upload (via `ProfileBloc`).
- Shows loading state during upload.

#### `profile_summary_widget.dart` (New/Refined)
- **Purpose:** Displays a compact user summary (avatar, name, email) typically at the top of `ProfileScreen`.
- **Content:** Circular avatar, user's name, user's email.
- **BLoC Interaction:** Reads data from `ProfileBloc`'s state.

#### `settings_group_widget.dart`
- A visual container for a group of related settings.
- Takes a title (e.g., "Notifications") and a list of child widgets (usually `SettingTileWidget`s).
- Styled to match `app_theme.dart`.

#### `setting_tile_widget.dart`
- **Purpose:** A versatile row widget for an individual setting.
- **Properties:** `title`, `subtitle` (optional), `leadingIcon` (optional), `trailingWidget`.
- Handles `onTap` or callbacks for value changes.

#### `notification_preferences_widget.dart`
- Specifically lays out notification toggles.

## 7. Key Decisions & Considerations (Updated)

1.  **`ProfileScreen` as Hub:** The `ProfileScreen` now serves as a clear navigation hub, improving discoverability for current and future user-centric features.
2.  **`AccountSettingsScreen` Focus:** Renaming `UserSettingsScreen` to `AccountSettingsScreen` clarifies its purpose. It now includes security aspects like "Change Password".
3.  **Future Feature Integration:** The plan explicitly states that features like "My Orders" or "Wallet" will have their own BLoCs/Repositories and feature folders, ensuring the current BLoCs (`ProfileBloc`, `SettingsBloc`) remain focused.
4.  **BLoC Granularity:** Confirmed: `ProfileBloc` and `SettingsBloc` with shared `UserProfileRepository`.
5.  **Data Flow for Updates:** Clarified for hybrid settings.
6.  **Avatar Upload:** Confirmed.
7.  **Navigation:** Confirmed: `GoRouter`. `ProfileScreen` will manage navigation to sub-features/screens.
8.  **Error Handling:** Confirmed.
9.  **UI Styling and Responsiveness:** Confirmed.
10. **Loading States:** Confirmed.
11. **Shared Widgets:** `SettingTileWidget` and `SettingsGroupWidget` remain candidates for `lib/shared/widgets/` if their use becomes widespread.
12. **GDPR & Privacy:** Emphasized clear labels and considerations for "Delete Account" in the future.
13. **Database Trigger for `user_settings`:** Confirmed.
14. **`shared_preferences` Usage:** Confirmed for `LocalStorageService`.
15. **Logout Functionality:** Added to `ProfileScreen`. This will typically involve calling an event on an `AuthBloc`.

## 8. Development Steps (High-Level - largely same, with service integration and screen adjustments)

1.  **Setup:** Create/adjust directories and empty files as per the updated structure.
2.  **Models:** Implement/verify `ProfileModel` and `UserSettingsModel`.
3.  **(Optional but Recommended):** Implement `LocalStorageService`.
4.  **Repository:** Implement `UserProfileRepository`.
5.  **Profile BLoC:** Implement.
6.  **Settings BLoC:** Implement.
7.  **Core Widgets:** Develop `ProfileAvatarWidget`, `ProfileSummaryWidget`, `SettingsGroupWidget`, `SettingTileWidget`.
8.  **Screens - Phase 1 (Profile Hub & Edit):**
    *   `ProfileScreen`: Build the hub layout with `ProfileSummaryWidget` and navigation tiles (including Logout).
    *   `EditProfileScreen`: Build the form, integrate with `ProfileBloc`.
9.  **Screens - Phase 2 (Account Settings):**
    *   `AccountSettingsScreen`: Build layout with new groups (Security, refined Notifications), integrate with `SettingsBloc` and Change Password flow.
10. **Integration & Navigation:** Wire up navigation. Ensure `AuthBloc` is accessible for logout.
11. **Styling & Theming:** Apply `app_theme.dart`.
12. **Testing:** Unit tests for BLoCs, Repository, Services. Widget tests.
13. **Refinement:** Address responsiveness, UX, error handling.

This updated plan provides a more holistic view of the user profile and account management area, better preparing for future feature integrations while maintaining a clear and organized structure for current development. 