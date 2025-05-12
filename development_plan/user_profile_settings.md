# User Profile & Settings - Database Schema & Implementation Plan

**Version:** 1.0
**Date:** [Current Date]
**Author:** [Your Name/Team]

## 1. Introduction

This document outlines the database schema for storing user profile information and user-configurable settings, focusing on a hybrid approach (server-side truth, client-side caching for UI). It includes a dedicated `user_settings` table and details common settings relevant to an event and trip marketplace, especially granular notification preferences.

## 2. Core Tables Involved

*   **`profiles`**: Stores core user information linked to authentication.
*   **`user_settings`**: Stores user-configurable preferences and settings, linked one-to-one with `profiles`.

---

## 3. Detailed Table Definitions

### 3.1. `profiles` (User Accounts)

*Stores public and private information about authenticated users, extending `auth.users`.*
*   `id` (uuid, pk)
    *   References `auth.users.id` ON DELETE CASCADE.
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   `email` (text, unique, not null)
    *   Kept in sync or derived from `auth.users.email`.
*   `full_name` (text, nullable)
    *   User's display name.
*   `avatar_url` (text, nullable)
    *   URL to profile picture (e.g., Supabase Storage).
*   `phone_number` (text, nullable, unique)
    *   User's contact phone number, potentially verified (`phone_verified_at` timestamptz nullable).
*   `phone_verified_at` (timestamptz, nullable)
*   `date_of_birth` (date, nullable)
    *   For age verification, personalized offers, or event restrictions.
*   `bio` (text, nullable)
    *   Short user biography, visible on a public profile if enabled.
*   `home_city` (text, nullable)
    *   User's primary city for personalized local event suggestions.
*   `home_country_code` (text, nullable)
    *   E.g., "FI", "SE".
*   `address_primary` (jsonb, nullable)
    *   For billing/shipping if not collected per order. Schema: `{ "street": "...", "city": "...", "postal_code": "...", "country_code": "FI", "is_default_billing": true, "is_default_shipping": true }`
*   `last_login_at` (timestamptz, nullable)
*   `is_banned` (boolean, default: `false`, not null)
*   `ban_reason` (text, nullable)
*   `deletion_requested_at` (timestamptz, nullable) - For GDPR account deletion requests.
*   `data_export_requested_at` (timestamptz, nullable) - For GDPR data portability requests.

---

### 3.2. `user_settings` (User Configurable Preferences)

*Stores user-specific settings that are synced across devices and may influence backend behavior. Linked one-to-one with `profiles`.*
*   `profile_id` (uuid, pk)
    *   References `profiles(id)` ON DELETE CASCADE. (Ensures one settings row per profile).
*   `updated_at` (timestamptz, default: `now()`, not null)

    **Localization & Display:**
*   `preferred_language` (text, default: `'en'`, not null)
    *   ISO 639-1 code, e.g., 'en', 'fi', 'sv'. Influences UI and communication language.
*   `preferred_timezone` (text, default: `'Europe/Helsinki'`, not null)
    *   IANA timezone string. Influences display of event times.
*   `preferred_currency` (text, default: `'EUR'`, not null)
    *   ISO 4217 currency code. For display preference if multiple currencies supported.
*   `preferred_color_mode` (text, default: `'system'`, not null)
    *   E.g., `'light'`, `'dark'`, `'system'`. (Hybrid: Server truth, client instant apply).

    **Notification Settings - General:**
*   `allow_all_email_notifications` (boolean, default: `true`, not null) - Master switch for emails.
*   `allow_all_push_notifications` (boolean, default: `true`, not null) - Master switch for push.

    **Notification Settings - Email (Transactional & Informational):**
*   `email_order_confirmations` (boolean, default: `true`, not null) - Receipts, ticket delivery. (Usually non-negotiable, but good to list).
*   `email_event_updates_and_reminders` (boolean, default: `true`, not null) - For events they've booked (time changes, important info, "event starting soon").
*   `email_cancellations_and_refunds` (boolean, default: `true`, not null) - (Usually non-negotiable).
*   `email_account_activity` (boolean, default: `true`, not null) - Password changes, security alerts. (Usually non-negotiable).
*   `email_review_requests` (boolean, default: `false`, not null) - Request to review a past event.

    **Notification Settings - Email (Marketing & Discovery):**
*   `email_newsletter_general` (boolean, default: `false`, not null) - General platform news and promotions.
*   `email_new_events_in_preferred_categories` (boolean, default: `false`, not null) - Based on user's interests (if tracked).
*   `email_events_in_home_city` (boolean, default: `false`, not null) - New events in their `profiles.home_city`.
*   `email_saved_event_alerts` (boolean, default: `false`, not null) - Alerts for events they've saved/wishlisted (e.g., "tickets running low", "price drop").
*   `email_organizer_promotions_followed` (boolean, default: `false`, not null) - If they follow specific organizers.

    **Notification Settings - Push (Transactional & Informational):**
*   `push_order_confirmations_and_tickets` (boolean, default: `true`, not null) - "Your order is confirmed!", "Your tickets are here!".
*   `push_event_updates_and_reminders` (boolean, default: `true`, not null) - "Event X starts in 1 hour!", "Important update for Event Y".
*   `push_cancellations_and_refunds` (boolean, default: `true`, not null)
*   `push_account_activity` (boolean, default: `true`, not null) - Security alerts primarily.

    **Notification Settings - Push (Marketing & Discovery):**
*   `push_new_events_in_preferred_categories` (boolean, default: `false`, not null)
*   `push_events_in_home_city_nearby` (boolean, default: `false`, not null) - Can leverage device location if permitted for "nearby now".
*   `push_saved_event_alerts` (boolean, default: `false`, not null)
*   `push_organizer_promotions_followed` (boolean, default: `false`, not null)
*   `push_flash_sales_and_special_offers` (boolean, default: `false`, not null) - High-value, time-sensitive platform offers.

    **Privacy & Data Settings:**
*   `profile_visibility` (text, default: `'private'`, not null)
    *   E.g., `'public'` (visible to all), `'friends_only'` (if social features added), `'private'` (not visible).
*   `activity_sharing` (boolean, default: `false`, not null)
    *   E.g., "Share my event attendance with friends" (if social features).
*   `data_processing_for_personalization` (boolean, default: `true`, not null)
    *   Consent for using their data to personalize event recommendations. (GDPR related).

    **Accessibility Settings (Example):**
*   `accessibility_high_contrast_mode` (boolean, default: `false`, not null) - If this needs to be synced.
*   `accessibility_reduced_motion` (boolean, default: `false`, not null)

*   **Trigger for Creation:** A new row in `user_settings` should be automatically created (with default values) when a new `profiles` row is created. This can be done using a Supabase Database Function (Trigger).
    ```sql
    -- Example Trigger Function (Conceptual)
    CREATE OR REPLACE FUNCTION public.handle_new_user_settings()
    RETURNS TRIGGER AS $$
    BEGIN
      INSERT INTO public.user_settings (profile_id)
      VALUES (new.id);
      RETURN new;
    END;
    $$ LANGUAGE plpgsql SECURITY DEFINER;

    CREATE TRIGGER on_auth_user_created_create_settings
      AFTER INSERT ON public.profiles
      FOR EACH ROW EXECUTE FUNCTION public.handle_new_user_settings();
    ```

---

## 4. Implementation of Settings (Hybrid Approach Details)

The general flow for settings managed with a hybrid approach (Client Cache + Server Sync) in a Flutter app:

1.  **App Initialization / User Login:**
    *   When the user logs in or the app starts with an authenticated session:
        *   Fetch the user's `profiles` data.
        *   Fetch the user's `user_settings` data (or ensure it's joined with the profile fetch).
        *   Store these settings in a dedicated BLoC/Cubit/Provider state (e.g., `SettingsBloc` or part of `AuthBloc`/`UserProfileBloc` state).
        *   Optionally, write relevant settings to `shared_preferences` for even faster cold start access before full state hydration (e.g., `preferred_color_mode`, `preferred_language`).

2.  **UI Display:**
    *   Widgets responsible for displaying settings (e.g., a Settings Screen, parts of the main UI that adapt to language/theme) read from the BLoC state.

3.  **User Modifies a Setting in UI:**
    *   **Instant UI Feedback:** The UI widget (e.g., a Switch for a notification preference) immediately updates its visual state and dispatches an event to the `SettingsBloc`.
    *   **Update BLoC State:** The `SettingsBloc` updates its internal state with the new setting value. This causes UI listening to this part of the state to rebuild.
    *   **Update Local Cache (Optional but good):** If using `shared_preferences` for some settings, update it as well.
    *   **Asynchronous Server Sync:** The `SettingsBloc` (or a repository it calls) then makes an API call to a Supabase Edge Function or a secure backend endpoint.
        *   This endpoint receives the `profile_id` (implicitly from the authenticated user) and the setting(s) to be updated.
        *   The backend updates the corresponding row in the `user_settings` table.
        *   Handle API call success/failure. On failure, you might revert the BLoC state or show an error to the user.

4.  **Backend Usage:**
    *   Server-side processes (e.g., a nightly cron job sending newsletters, a service sending event reminders) query the `user_settings` table directly to determine if a notification should be sent to a user.

---

## 5. Client-Side Only Settings (Examples & Implementation)

These settings primarily affect the local device experience and don't need server-side persistence or cross-device sync. They are typically managed using Flutter's `shared_preferences` package or similar local storage mechanisms.

*   **Potential Client-Side Only Settings:**
    *   **UI Theme Details (Beyond basic Light/Dark):** Specific accent colors chosen from a limited palette, if you offer such customization that doesn't need to sync.
    *   **"Do Not Show Again" Flags:** For one-time informational pop-ups or tutorials within the app.
    *   **Last Visited Tab/Screen:** To reopen the app where the user left off (within reason, not for sensitive navigation history).
    *   **Sort Order Preference for a List (if not critical):** E.g., user prefers to see events sorted by date vs. relevance on a specific device, but this doesn't need to be their universal preference.
    *   **Drafts of Unsent Messages/Posts (if applicable):** Stored locally until submitted.

*   **Implementation (Flutter with `shared_preferences`):**
    1.  **Add Dependency:** `flutter pub add shared_preferences`
    2.  **Service/Wrapper:** Create a service to encapsulate `shared_preferences` usage:
        ```dart
        // lib/services/local_storage_service.dart
        import 'package:shared_preferences/shared_preferences.dart';

        class LocalStorageService {
          SharedPreferences? _prefs;

          Future<void> _init() async {
            _prefs ??= await SharedPreferences.getInstance();
          }

          // Example: Color Mode (could also be hybrid)
          Future<String?> getColorMode() async {
            await _init();
            return _prefs?.getString('color_mode');
          }

          Future<void> setColorMode(String mode) async {
            await _init();
            await _prefs?.setString('color_mode', mode);
          }

          // Example: "Don't Show Welcome Tour"
          Future<bool> getDontShowWelcomeTour() async {
            await _init();
            return _prefs?.getBool('dont_show_welcome_tour') ?? false;
          }

          Future<void> setDontShowWelcomeTour(bool value) async {
            await _init();
            await _prefs?.setBool('dont_show_welcome_tour', value);
          }
        }
        ```
    3.  **State Management:** Your BLoCs/Cubits can interact with this `LocalStorageService` to load initial values for client-side settings and save them when changed by the user. UI rebuilds based on BLoC state.

## 6. Security and RLS Considerations

*   **`profiles` & `user_settings` RLS:**
    *   Users can SELECT and UPDATE their *own* `profiles` and `user_settings` rows (`profile_id = auth.uid()`).
    *   Specific fields within `profiles` might have more restrictive update policies (e.g., `email` might only be updatable via a verification flow, `is_banned` only by platform admins).
    *   Platform admins (identified via `platform_admins` table check in backend logic) might have broader read access for support purposes, but write access should be highly restricted.
*   **API Endpoints for Settings:** Ensure backend endpoints that update user settings are authenticated and only allow a user to modify their own settings.

This detailed schema and implementation strategy provides a robust way to handle user profiles and a wide array of settings, balancing immediate user experience with data persistence and backend requirements.