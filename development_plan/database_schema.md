# Comprehensive Database Schema for Event Marketplace Platform

**Version:** 2.4.0 (Phase 2 Discovery & Trip Enhancements)
**Date:** May 2025
**Author:** [Your Name/Team]

## 1. Introduction

This document defines the complete database schema for the Event Marketplace Platform. It includes structures for diverse event types, detailed trip itineraries, participant custom data collection, group bookings, flexible ticketing/add-ons/merchandise, tiered organization accounts with subscriptions, robust user profile/preference management, detailed order tracking with Stripe integration, and community features. Security, scalability, and future extensibility are core principles.

All tables are intended for a PostgreSQL database, managed via Supabase. Row Level Security (RLS) must be applied rigorously. ENUM types are recommended for specific text fields where applicable.

## 2. Core Entities Overview

*   **Users & Authentication:** `profiles`, `user_settings`, `platform_admins`
*   **Organizations & Subscriptions:** `organizations`, `organization_members`, `plans`, `plan_features`, `organization_subscriptions`, `followed_organizations`
*   **Events & Content:** `events`, `trip_details`, `concert_details`, `itinerary_items`, `event_images`, `categories`, `tags`, `event_categories`, `event_tags`
*   **Products & Inventory:** `products`, `waitlist_entries`
*   **Orders & Payments:** `orders`, `order_groups`, `order_items`
*   **Entitlements & Verification:** `issued_tickets`, `participant_custom_field_definitions`, `participant_custom_field_values`
*   **Community & Marketing:** `reviews`, `saved_items`, `promo_codes`, `order_discounts`

## 2.1. ENUM Types

This section defines custom ENUM types used throughout the schema.

### 2.1 Canonical Database Enums

Below are the 13 canonical enums defined in the database and represented in Dart. Each table lists the DB enum name and its values.

#### organization_role
| Value   |
|---------|
| owner   |
| admin   |
| editor  |
| viewer  |
| finance |

#### entity_status
| Value                   |
|-------------------------|
| draft                   |
| pending_approval        |
| pending_invitation      |
| active                  |
| inactive                |
| private_published       |
| published               |
| unlisted                |
| canceled                |
| completed               |
| archived                |
| voided                  |
| checked_in              |
| trialing                |
| past_due                |
| unpaid                  |
| incomplete              |
| pending_payment         |
| awaiting_confirmation   |
| processing              |
| paid                    |
| failed                  |
| partially_refunded      |
| refunded                |
| waiting                 |
| notified_available      |
| booked_from_waitlist    |
| expired_notification    |
| canceled_by_user        |
| approved                |
| rejected                |
| pending                 |
| locked                  |

#### event_category_enum
| Value         |
|---------------|
| trip          |
| concert       |
| workshop      |
| conference    |
| student_event |
| general_event |
| online_event  |
| sports        |
| community     |

#### product_type_enum
| Value                |
|----------------------|
| ticket_base          |
| ticket_tier          |
| addon_activity       |
| addon_rental         |
| addon_service        |
| addon_food_bev       |
| merchandise_event    |
| merchandise_org      |

#### participant_field_type_enum
| Value           |
|-----------------|
| text_short      |
| text_long       |
| email           |
| phone           |
| date            |
| select_single   |
| select_multiple |
| checkbox        |
| number          |
| file_upload     |

#### review_entity_type_enum
| Value        |
|--------------|
| event        |
| organization |
| product      |

#### saved_item_entity_type_enum
| Value        |
|--------------|
| event        |
| product      |
| organization |

#### discount_type_enum
| Value            |
|------------------|
| percentage       |
| fixed_amount_cart|
| fixed_amount_item|

#### discount_application_enum
| Value                  |
|------------------------|
| all_products           |
| specific_products      |
| specific_event_tickets |
| order_total            |
| specific_categories    |

#### visibility_enum
| Value                |
|----------------------|
| public               |
| unlisted             |
| private_invite_only  |

#### itinerary_item_type_enum
| Value                      |
|----------------------------|
| activity                   |
| meal                       |
| transfer                   |
| accommodation_checkin       |
| accommodation_checkout      |
| free_time                  |
| briefing                   |
| flight                     |
| custom                     |
| accommodation_check_in_out  |
| train_journey              |
| boat_trip                  |
| guided_tour_slot           |
| workshop_session           |
| free_time_slot             |
| briefing_session           |
| debriefing_session         |
| custom_point_of_interest   |
| transit_connection         |
| other                      |

#### tour_type_enum
| Value           |
|-----------------|
| guided          |
| self-guided     |
| adventure       |
| cultural        |
| eco-tour        |
| sightseeing     |
| culinary        |
| wellness        |
| multi-day-hike  |
| city-break      |
| other           |

#### activity_level_enum
| Value      |
|------------|
| easy       |
| moderate   |
| challenging|
| strenuous  |
| all-levels |

---
## 3. Table Definitions

---

### 3.1. Users & Authentication

#### `profiles` (User Accounts)
*Stores public and private information about authenticated users, extending `auth.users`.*
*   `id` (uuid, pk)
    *   References `auth.users.id` ON DELETE CASCADE.
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   `email` (text, unique, not null)
    *   Kept in sync or derived from `auth.users.email`. Constraint: `CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')`.
*   `first_name` (text, nullable)
*   `last_name` (text, nullable)
    *   User's display name.
*   `avatar_url` (text, nullable)
    *   URL to profile picture (e.g., Supabase Storage).
*   `phone_number` (text, nullable, unique)
    *   User's contact phone number, potentially verified.
*   `phone_verified_at` (timestamptz, nullable)
*   `date_of_birth` (date, nullable)
    *   For age verification, personalized offers, or event restrictions.
*   `bio` (text, nullable)
    *   Short user biography, visible on a public profile if enabled via `user_settings`.
*   `home_city` (text, nullable)
    *   User's primary city for personalized local event suggestions.
*   `home_country_code` (text, nullable)
    *   E.g., "FI", "SE". Consider FK to a countries table if needed.
*   `address_primary` (jsonb, nullable)
    *   For billing/shipping if not collected per order. Schema: `{ "street": "...", "city": "...", "postal_code": "...", "country_code": "FI", "is_default_billing": true, "is_default_shipping": true }`
*   `last_login_at` (timestamptz, nullable)
    *   Updated on successful login.
*   `is_banned` (boolean, default: `false`, not null)
    *   Platform level ban.
*   `ban_reason` (text, nullable)
    *   If banned.
*   `onboarding_completed` (boolean, default: `false`, not null)
    *   Flag indicating if the user has completed the mandatory onboarding flow.
*   `terms_accepted_at` (timestamptz, nullable)
    *   Timestamp when the user explicitly accepted the Terms of Service.
*   `privacy_policy_accepted_at` (timestamptz, nullable)
    *   Timestamp when the user explicitly accepted the Privacy Policy.
*   `deletion_requested_at` (timestamptz, nullable) - For GDPR account deletion requests.
*   `data_export_requested_at` (timestamptz, nullable) - For GDPR data portability requests.

#### `user_settings` (User Configurable Preferences)
*Stores user-specific settings that are synced across devices and may influence backend behavior. Linked one-to-one with `profiles`.*
*   `profile_id` (uuid, pk)
    *   References `profiles(id)` ON DELETE CASCADE.
*   `updated_at` (timestamptz, default: `now()`, not null)

    *   **Localization & Display:**
*   `preferred_language` (text, default: `'en'`, not null)
    *   ISO 639-1 code, e.g., 'en', 'fi', 'sv'.
*   `preferred_timezone` (text, default: `'Europe/Helsinki'`, not null)
    *   IANA timezone string.
*   `preferred_currency` (text, default: `'EUR'`, not null)
    *   ISO 4217 currency code.
*   `preferred_color_mode` (text, default: `'system'`, not null)
    *   Constraint: `CHECK (preferred_color_mode IN ('light', 'dark', 'system'))`.

    *   **Notification Settings - General:**
*   `allow_all_email_notifications` (boolean, default: `true`, not null)
*   `allow_all_push_notifications` (boolean, default: `true`, not null)

    *   **Notification Settings - Email (Transactional & Informational):**
*   `email_order_confirmations` (boolean, default: `true`, not null)
*   `email_event_updates_and_reminders` (boolean, default: `true`, not null)
*   `email_cancellations_and_refunds` (boolean, default: `true`, not null)
*   `email_account_activity` (boolean, default: `true`, not null)
*   `email_review_requests` (boolean, default: `false`, not null)

    *   **Notification Settings - Email (Marketing & Discovery):**
*   `email_newsletter_general` (boolean, default: `false`, not null)
*   `email_new_events_in_preferred_categories` (boolean, default: `false`, not null)
*   `email_events_in_home_city` (boolean, default: `false`, not null)
*   `email_saved_event_alerts` (boolean, default: `false`, not null)
*   `email_organizer_promotions_followed` (boolean, default: `false`, not null)

    *   **Notification Settings - Push (Transactional & Informational):**
*   `push_order_confirmations_and_tickets` (boolean, default: `true`, not null)
*   `push_event_updates_and_reminders` (boolean, default: `true`, not null)
*   `push_cancellations_and_refunds` (boolean, default: `true`, not null)
*   `push_account_activity` (boolean, default: `true`, not null)

    *   **Notification Settings - Push (Marketing & Discovery):**
*   `push_new_events_in_preferred_categories` (boolean, default: `false`, not null)
*   `push_events_in_home_city_nearby` (boolean, default: `false`, not null)
*   `push_saved_event_alerts` (boolean, default: `false`, not null)
*   `push_organizer_promotions_followed` (boolean, default: `false`, not null)
*   `push_flash_sales_and_special_offers` (boolean, default: `false`, not null)

    *   **Privacy & Data Settings:**
*   `profile_visibility` (text, default: `'private'`, not null)
    *   Constraint: `CHECK (profile_visibility IN ('public', 'friends_only', 'private'))`.
*   `activity_sharing` (boolean, default: `false`, not null)
*   `data_processing_for_personalization` (boolean, default: `true`, not null)

    *   **Accessibility Settings (Example):**
*   `accessibility_high_contrast_mode` (boolean, default: `false`, not null)
*   `accessibility_reduced_motion` (boolean, default: `false`, not null)
*   **Trigger:** A trigger `on_profile_created_create_user_settings` (associated with `handle_new_user_create_settings` function) should auto-create a row here when a `profiles` row is inserted.

#### `platform_admins` (Platform Super Administrators)
*Stores `profile_id`s of users with platform-wide super admin privileges. Managed out-of-band.*
*   `profile_id` (uuid, pk)
    *   References `profiles(id)` ON DELETE CASCADE.
*   `granted_at` (timestamptz, default: `now()`, not null)
*   `reason` (text, nullable)
    *   Internal note for granting access.
*   `granted_by_profile_id` (uuid, nullable)
    *   References `profiles(id)` ON DELETE SET NULL. Optional, for audit.
*   **RLS:** Must have a policy like `"Deny all direct API access" ON platform_admins FOR ALL USING (false) WITH CHECK (false);`.

---

### 3.2. Organizations & Subscriptions

#### `organizations` (Organizer Entities)
*Represents the event organizer's entity/company.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   `owner_profile_id` (uuid, not null)
    *   References `profiles(id)`.
*   `name` (text, not null)
*   `slug` (text, unique, not null)
*   `description` (text, nullable)
*   `logo_url` (text, nullable)
*   `banner_url` (text, nullable)
*   `website_url` (text, nullable)
*   `contact_email` (text, nullable)
*   `contact_phone` (text, nullable)
*   `address` (jsonb, nullable)
*   `default_currency` (text, default: `'EUR'`, not null)
*   `default_timezone` (text, default: `'Europe/Helsinki'`, not null)
*   `is_verified` (boolean, default: `false`, not null)
*   `stripe_customer_id` (text, unique, nullable)
*   `stripe_account_id` (text, unique, nullable)
    *   The Stripe Connected Account ID (`acct_...`) for this organization.
*   `stripe_account_status` (text, nullable)
    *   E.g., 'pending', 'verified', 'restricted', 'disabled'. Check: `CHECK (stripe_account_status IN ('pending', 'verified', 'restricted', 'disabled'))`.

#### `organization_members` (Linking Users to Organizations)
*Junction table defining user roles within an organization.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `organization_id` (uuid, not null)
    *   References `organizations(id)` ON DELETE CASCADE.
*   `profile_id` (uuid, not null)
    *   References `profiles(id)` ON DELETE CASCADE.
*   `role` (organization_role, not null)
    *   Uses the `organization_role` ENUM type (`owner`, `admin`, `editor`, `viewer`, `finance`).
*   `status` (entity_status, default: `'pending_invitation'`, not null)
    *   Uses the `entity_status` ENUM type (`active`, `inactive`, `pending_invitation`).
*   `joined_at` (timestamptz, nullable)
*   `invited_by_profile_id` (uuid, nullable)
    *   References `profiles(id)` ON DELETE SET NULL.
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   **Constraint:** `UNIQUE (organization_id, profile_id)`

#### `followed_organizations` (User follows Organization)
*Allows users to follow organizations for updates.*
*   `profile_id` (uuid, not null)
    *   References `profiles(id)` ON DELETE CASCADE.
*   `organization_id` (uuid, not null)
    *   References `organizations(id)` ON DELETE CASCADE.
*   `followed_at` (timestamptz, default: `now()`, not null)
*   **Constraint:** `PRIMARY KEY (profile_id, organization_id)`

#### `plans` (Subscription Plans for Organizations)
*Defines available subscription tiers.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `name` (text, not null, unique)
*   `slug` (text, not null, unique)
*   `description` (text, nullable)
*   `stripe_price_id` (text, unique, nullable)
*   `price_cents` (integer, default: 0, not null)
*   `currency` (text, default: `'EUR'`, not null)
*   `billing_interval` (text, nullable)
    *   Constraint: `CHECK (billing_interval IN ('day', 'week', 'month', 'year'))`.
*   `billing_interval_count` (integer, nullable, default: 1)
*   `trial_period_days` (integer, default: 0, not null)
*   `is_active` (boolean, default: `true`, not null)
*   `is_public` (boolean, default: `true`, not null)
*   `display_order` (integer, default: 0, not null)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)

#### `plan_features` (Features & Limits per Plan)
*Details specific offerings of each plan.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `plan_id` (uuid, not null)
    *   References `plans(id)` ON DELETE CASCADE.
*   `feature_key` (text, not null)
*   `feature_value` (text, not null)
*   `description` (text, nullable)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   **Constraint:** `UNIQUE (plan_id, feature_key)`

#### `organization_subscriptions` (Organization's Active Plan)
*Tracks an organization's current subscription.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `organization_id` (uuid, not null, unique)
    *   References `organizations(id)` ON DELETE CASCADE.
*   `plan_id` (uuid, not null)
    *   References `plans(id)`.
*   `stripe_subscription_id` (text, unique, nullable)
*   `stripe_customer_id` (text, not null)
*   `status` (entity_status, not null)
    *   Uses `entity_status` ENUM (`trialing`, `active`, `past_due`, `canceled`, `unpaid`, `incomplete`).
*   `current_period_start` (timestamptz, nullable)
*   `current_period_end` (timestamptz, nullable)
*   `trial_start_at` (timestamptz, nullable)
*   `trial_end_at` (timestamptz, nullable)
*   `canceled_at` (timestamptz, nullable)
*   `cancel_at_period_end` (boolean, default: `false`, not null)
*   `metadata` (jsonb, nullable)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)

---

### 3.3. Events & Content

#### `categories` (Hierarchical Event Categories)
*For structured event classification and discovery.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `name` (text, not null, unique)
*   `slug` (text, not null, unique)
*   `description` (text, nullable)
*   `parent_category_id` (uuid, nullable)
    *   References `categories(id)` ON DELETE SET NULL.
*   `image_url` (text, nullable)
*   `display_order` (integer, default: 0, not null)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)

#### `tags` (Event Tags)
*For flexible, user-generated or admin-defined event tagging.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `name` (text, not null, unique)
*   `slug` (text, not null, unique)
*   `created_at` (timestamptz, default: `now()`, not null)

#### `events` (Central table for all events/trips)
*Core table for any type of event or trip.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `organization_id` (uuid, not null)
    *   References `organizations(id)` ON DELETE CASCADE.
*   `created_by_profile_id` (uuid, not null)
    *   References `profiles(id)`.
*   `title` (text, not null)
*   `slug` (text, unique, not null)
*   `description_html` (text, nullable)
*   `short_summary` (text, nullable)
*   `primary_category_id` (uuid, nullable)
    *   References `categories(id)` ON DELETE SET NULL.
*   `event_type` (event_category_enum, default: 'general_event', not null)
*   `status` (entity_status, default: `'draft'`, not null)
    *   Uses `entity_status` ENUM (`draft`, `pending_approval`, `published`, `private_published`, `canceled`, `completed`, `archived`).
*   `start_datetime` (timestamptz, not null)
*   `end_datetime` (timestamptz, not null)
*   `timezone` (text, not null)
*   `is_online_event` (boolean, default: `false`, not null)
*   `online_event_url` (text, nullable)
*   `location_name` (text, nullable)
*   `location_address_street` (text, nullable)
*   `location_address_city` (text, nullable)
*   `location_address_postal_code` (text, nullable)
*   `location_address_country_code` (text, nullable)
*   `location_coordinates` (geography(POINT, 4326), nullable)
*   `main_image_url` (text, nullable)
*   `video_url` (text, nullable)
*   `capacity` (integer, nullable)
*   `is_free` (boolean, default: `false`, not null)
*   `lowest_ticket_price_cents` (integer, nullable)
*   `visibility` (visibility_enum, default: `'public'`, not null)
    *   Uses `visibility_enum` (`public`, `unlisted`, `private_invite_only`).
*   `published_at` (timestamptz, nullable)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   **Constraint:** `CHECK (end_datetime >= start_datetime)`

#### `event_categories` (Junction Table: Event to Categories)
*Allows an event to belong to multiple categories.*
*   `event_id` (uuid, not null)
    *   References `events(id)` ON DELETE CASCADE.
*   `category_id` (uuid, not null)
    *   References `categories(id)` ON DELETE CASCADE.
*   **Constraint:** `PRIMARY KEY (event_id, category_id)`

#### `event_tags` (Junction Table: Event to Tags)
*Allows an event to have multiple tags.*
*   `event_id` (uuid, not null)
    *   References `events(id)` ON DELETE CASCADE.
*   `tag_id` (uuid, not null)
    *   References `tags(id)` ON DELETE CASCADE.
*   **Constraint:** `PRIMARY KEY (event_id, tag_id)`

#### `trip_details` (Enhanced details for Trip-type events)
*Details specific to events linked via `events.primary_category_id` to a 'Trip', 'Tour', or similar travel-focused category.*
*   `event_id` (uuid, pk)
    *   References `events(id)` ON DELETE CASCADE.
*   `destination_city` (text, nullable)
*   `destination_country_code` (text, nullable)
*   `key_destinations_summary` (text[], nullable)
    *   *Example:* `ARRAY['Paris', 'Rome', 'Barcelona']`. A quick summary of main places visited.
*   `itinerary_summary_html` (text, nullable)
    *   Concise summary of the itinerary, potentially with basic HTML for formatting.
*   `transport_overview_short` (text, nullable)
    *   *Example:* "Flights from Helsinki, private coach transfers." Brief plain-text summary.
*   `accommodation_overview_short` (text, nullable)
    *   *Example:* "3-star city hotels (3 nights), charming guesthouses (2 nights)." Brief plain-text summary.
*   `includes_transport` (boolean, default: `false`, not null)
*   `includes_accommodation` (boolean, default: `false`, not null)
*   `min_age_requirement` (integer, nullable)
*   `min_group_size` (integer, nullable)
    *   Minimum participants for the trip to proceed or for group pricing.
*   `max_group_size` (integer, nullable)
    *   Maximum capacity for this specific trip/tour.
*   `private_booking_possible` (boolean, default: `false`, not null)
    *   Indicates if the tour can be booked exclusively by a private group.
*   `tour_type` (tour_type_enum, nullable)
    *   Uses `tour_type_enum` (e.g., 'guided', 'adventure', 'culinary').
*   `activity_level` (activity_level_enum, nullable)
    *   Uses `activity_level_enum` (e.g., 'easy', 'moderate', 'strenuous').
*   `guide_languages` (text[], nullable)
    *   Array of ISO 639-1 language codes (e.g., `ARRAY['en', 'es', 'fr']`).
*   `meeting_point_details` (jsonb, nullable)
    *   Structured information for the trip's start.
    *   *Example JSON structure:*
    *   `{ "description": "Main entrance of the Grand Hotel", "address": "123 Main St, Anytown, USA", "coordinates": {"latitude": 40.7128, "longitude": -74.0060}, "time": "08:30", "instructions_html": "<p>Look for our guide with a blue flag.</p>" }`
*   `ending_point_details` (jsonb, nullable)
    *   Structured information for the trip's end. Similar structure to `meeting_point_details`.
*   `key_information_sections` (jsonb, nullable)
    *   Flexible sections for detailed trip information (e.g., What's Included/Excluded, What to Bring, Safety).
    *   *Example JSON structure:*
    *   `[ { "title": "What's Included", "content_html": "<p>List of inclusions...</p>", "icon_identifier": "check_circle_outline" }, { "title": "What to Bring", "content_html": "<p>Packing list guidelines...</p>", "icon_identifier": "luggage" } ]`

#### `concert_details` (Example of event-specific data)
*Details specific to events linked via `events.primary_category_id` to a 'Concert' category.*
*   `event_id` (uuid, pk)
    *   References `events(id)` ON DELETE CASCADE.
*   `artist_names` (text[], nullable)
*   `genre_tags` (text[], nullable)
*   `age_restriction_details` (text, nullable)
*   `set_times_json` (jsonb, nullable)

#### `itinerary_items` (Detailed Schedule/Itinerary for Trips/Events)
*Stores day-by-day or item-by-item schedule points.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `event_id` (uuid, not null)
    *   References `events(id)` ON DELETE CASCADE.
*   `day_number` (integer, nullable)
*   `start_time` (time, nullable)
*   `end_time` (time, nullable)
*   `duration_minutes` (integer, nullable)
*   `title` (text, not null)
*   `description_html` (text, nullable)
*   `location_name` (text, nullable)
*   `location_address` (text, nullable)
*   `location_coordinates` (geography(POINT, 4326), nullable)
*   `item_type` (itinerary_item_type_enum, not null)
    *   Uses expanded `itinerary_item_type_enum`.
*   `is_optional` (boolean, default: `false`, not null)
*   `display_order` (integer, default: 0, not null)
*   `supplier_info_json` (jsonb, nullable)
    *   Structured information about third-party suppliers for this item.
    *   *Example JSON structure:*
    *   `{ "supplier_name": "Local Adventures Co.", "supplier_internal_ref": "LA001", "contact_name": "Maria", "contact_phone": "555-1234", "booking_reference": "BKNGREF001", "notes": "Confirm dietary restrictions 24h prior." }`
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)

#### `event_images` (Gallery images for an event)
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `event_id` (uuid, not null)
    *   References `events(id)` ON DELETE CASCADE.
*   `image_url` (text, not null)
*   `alt_text` (text, nullable)
*   `caption` (text, nullable)
*   `display_order` (integer, default: 0, not null)
*   `created_at` (timestamptz, default: `now()`, not null)

---

### 3.4. Products & Inventory (Tickets, Add-ons, Merchandise)

#### `products`
*All sellable items: tickets, tiers, add-ons, merchandise.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `event_id` (uuid, nullable)
    *   References `events(id)` ON DELETE CASCADE. Null if org-wide merchandise.
*   `organization_id` (uuid, not null)
    *   References `organizations(id)` ON DELETE CASCADE.
*   `name` (text, not null)
*   `description_html` (text, nullable)
*   `type` (product_type_enum, not null)
    *   Uses `product_type_enum` (`ticket_base`, `ticket_tier`, `addon_activity`, etc.).
*   `parent_product_id` (uuid, nullable)
    *   References `products(id)` ON DELETE SET NULL.
*   `unit_price_cents` (integer, default: 0, not null)
*   `currency` (text, not null)
*   `total_quantity_available` (integer, nullable)
*   `remaining_quantity` (integer, nullable)
*   `max_per_order` (integer, nullable)
*   `min_per_order` (integer, default: 1, nullable)
*   `sale_start_datetime` (timestamptz, nullable)
*   `sale_end_datetime` (timestamptz, nullable)
*   `is_taxable` (boolean, default: `true`, not null)
*   `tax_code_id` (text, nullable)
*   `requires_event_ticket` (boolean, default: `false`, not null)
*   `requires_separate_verification_qr` (boolean, default: `false`, not null)
*   `is_standalone` (boolean, default: `false`, not null)
*   `is_active` (boolean, default: `true`, not null)
*   `display_order` (integer, default: 0, not null)
*   `metadata` (jsonb, nullable)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   `image_url` (text, nullable)

#### `waitlist_entries` (For Sold-Out Products)
*Allows users to join a waitlist for products that are currently unavailable.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `product_id` (uuid, not null)
    *   References `products(id)` ON DELETE CASCADE.
*   `profile_id` (uuid, not null)
    *   References `profiles(id)` ON DELETE CASCADE.
*   `event_id` (uuid, nullable)
    *   References `events(id)` ON DELETE CASCADE. Denormalized.
*   `quantity_desired` (integer, default: 1, not null)
*   `status` (entity_status, default: `'waiting'`, not null)
    *   Uses `entity_status` ENUM (`waiting`, `notified_available`, `booked_from_waitlist`, `expired_notification`, `canceled_by_user`).
*   `requested_at` (timestamptz, default: `now()`, not null)
*   `notified_at` (timestamptz, nullable)
*   `notification_expires_at` (timestamptz, nullable)
*   `notes` (text, nullable)
*   **Constraint:** `UNIQUE (product_id, profile_id)`

---

### 3.5. Orders & Payments

#### `order_groups` (For Group Bookings)
*Links multiple orders or a single order to a named group, managed by a lead booker.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `event_id` (uuid, not null)
    *   References `events(id)` ON DELETE CASCADE.
*   `group_name` (text, nullable)
*   `lead_booker_profile_id` (uuid, not null)
    *   References `profiles(id)`.
*   `organization_id` (uuid, not null)
    *   References `organizations(id)`.
*   `notes` (text, nullable)
*   `status` (entity_status, default: `'active'`, not null)
    *   Uses `entity_status` ENUM (`pending`, `active`, `locked`, `completed`).
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)

#### `orders` (Customer Transactions)
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `user_id` (uuid, nullable)
    *   References `profiles(id)` ON DELETE SET NULL.
*   `organization_id` (uuid, not null)
    *   References `organizations(id)`.
*   `order_group_id` (uuid, nullable)
    *   References `order_groups(id)` ON DELETE SET NULL.
*   `guest_checkout_email` (text, nullable)
*   `status` (entity_status, not null)
    *   Uses `entity_status` ENUM (`pending_payment`, `awaiting_confirmation`, `processing`, `paid`, `failed`, `partially_refunded`, `refunded`, `canceled`).
*   `subtotal_amount_cents` (integer, not null)
*   `discount_amount_cents` (integer, default: 0, not null)
*   `tax_amount_cents` (integer, default: 0, not null)
*   `total_amount_cents` (integer, not null)
*   `application_fee_amount_cents` (integer, nullable)
    *   For Stripe Connect platform fee.
*   `currency` (text, not null)
*   `payment_gateway` (text, default: `'stripe'`, not null)
*   `stripe_checkout_session_id` (text, unique, nullable)
*   `stripe_payment_intent_id` (text, unique, nullable)
*   `stripe_charge_id` (text, unique, nullable)
*   `stripe_invoice_id` (text, unique, nullable)
*   `stripe_receipt_url` (text, nullable)
*   `stripe_customer_id` (text, nullable)
    *   Stripe Customer ID associated with the payment method used.
*   `payment_method_details_json` (jsonb, nullable)
*   `payment_metadata` (jsonb, nullable)
*   `billing_address` (jsonb, nullable)
*   `shipping_address` (jsonb, nullable)
*   `notes_from_customer` (text, nullable)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   `paid_at` (timestamptz, nullable)
*   `fulfilled_at` (timestamptz, nullable)
*   `refunded_at` (timestamptz, nullable)

#### `order_items` (Line Items within an Order)
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `order_id` (uuid, not null)
    *   References `orders(id)` ON DELETE CASCADE.
*   `product_id` (uuid, not null)
    *   References `products(id)`.
*   `event_id` (uuid, nullable)
    *   References `events(id)` ON DELETE SET NULL. Denormalized.
*   `quantity` (integer, not null)
*   `product_name_at_purchase` (text, not null)
*   `product_type_at_purchase` (product_type_enum, not null)
*   `unit_price_cents_at_purchase` (integer, not null)
*   `subtotal_cents_at_purchase` (integer, not null)
*   `discount_amount_cents_at_purchase` (integer, default: 0, not null)
*   `tax_amount_cents_at_purchase` (integer, default: 0, not null)
*   `total_cents_at_purchase` (integer, not null)
*   `attendee_information` (jsonb, nullable)
*   `metadata` (jsonb, nullable)
*   `created_at` (timestamptz, default: `now()`, not null)

---

### 3.6. Entitlements & Verification

#### `participant_custom_field_definitions` (Defines Custom Form Fields for Events/Products)
*Allows organizers to define custom data they need to collect per participant.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `organization_id` (uuid, not null)
    *   References `organizations(id)` ON DELETE CASCADE.
*   `event_id` (uuid, nullable)
    *   References `events(id)` ON DELETE CASCADE.
*   `product_id` (uuid, nullable)
    *   References `products(id)` ON DELETE CASCADE.
*   `field_name_internal` (text, not null)
*   `field_label_public` (text, not null)
*   `field_type` (participant_field_type_enum, not null)
    *   Uses `participant_field_type_enum`.
*   `options_json` (jsonb, nullable)
*   `placeholder_text` (text, nullable)
*   `help_text` (text, nullable)
*   `is_required_for_checkout` (boolean, default: `false`, not null)
*   `is_required_post_checkout` (boolean, default: `false`, not null)
*   `validation_rules_json` (jsonb, nullable)
*   `display_order` (integer, default: 0, not null)
*   `is_active` (boolean, default: `true`, not null)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   **Constraint:** `UNIQUE(organization_id, event_id, product_id, field_name_internal)`

#### `participant_custom_field_values` (Stores User-Provided Values for Custom Fields)
*Values submitted by users for the defined custom fields.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `issued_ticket_id` (uuid, nullable)
    *   References `issued_tickets(id)` ON DELETE CASCADE.
*   `order_item_id` (uuid, not null)
    *   References `order_items(id)` ON DELETE CASCADE.
*   `profile_id` (uuid, not null)
    *   References `profiles(id)` ON DELETE CASCADE.
*   `custom_field_definition_id` (uuid, not null)
    *   References `participant_custom_field_definitions(id)` ON DELETE CASCADE.
*   `field_value_text` (text, nullable)
*   `field_value_json` (jsonb, nullable)
*   `submitted_at` (timestamptz, default: `now()`, not null)
*   **Constraint:** `UNIQUE (issued_ticket_id, custom_field_definition_id)` or `UNIQUE (order_item_id, profile_id, custom_field_definition_id)` (choose based on granularity needed).

#### `issued_tickets` (Scannable Entitlements)
*Represents a unique, scannable ticket or voucher.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `order_item_id` (uuid, not null)
    *   References `order_items(id)` ON DELETE CASCADE.
*   `user_id` (uuid, nullable)
    *   References `profiles(id)` ON DELETE SET NULL.
*   `event_id` (uuid, not null)
    *   References `events(id)` ON DELETE CASCADE.
*   `product_id` (uuid, not null)
    *   References `products(id)`.
*   `qr_code_data` (text, unique, not null)
*   `status` (entity_status, default: `'active'`, not null)
    *   Uses `entity_status` ENUM (`active`, `voided`, `checked_in`, `transferred`).
*   `checked_in_at` (timestamptz, nullable)
*   `checked_in_by_profile_id` (uuid, nullable)
    *   References `profiles(id)` ON DELETE SET NULL.
*   `verification_point_id` (text, nullable)
*   `attendee_name_override` (text, nullable)
*   `seat_info` (text, nullable)
*   `valid_from` (timestamptz, nullable)
*   `valid_to` (timestamptz, nullable)
*   `transfer_history_json` (jsonb, nullable)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)

---

### 3.7. Community & Marketing

#### `reviews` (User Reviews for Events/Organizers)
*Allows users to rate and review past events or organizations.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `profile_id` (uuid, not null)
    *   References `profiles(id)` ON DELETE CASCADE.
*   `entity_type` (review_entity_type_enum, not null)
    *   Uses `review_entity_type_enum` (`event`, `organization`).
*   `entity_id` (uuid, not null)
*   `order_id` (uuid, nullable)
    *   References `orders(id)` ON DELETE SET NULL.
*   `rating` (smallint, not null)
    *   Constraint: `CHECK (rating >= 1 AND rating <= 5)`.
*   `title` (text, nullable)
*   `comment_text` (text, nullable)
*   `is_anonymous` (boolean, default: `false`, not null)
*   `status` (entity_status, default: `'pending_approval'`, not null)
    *   Uses `entity_status` ENUM (`pending_approval`, `approved`, `rejected`).
*   `moderator_notes` (text, nullable)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)
*   **Indexes:** `(entity_type, entity_id)`

#### `saved_items` (User Wishlist/Saved Events/Products)
*Allows users to save items for later.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `profile_id` (uuid, not null)
    *   References `profiles(id)` ON DELETE CASCADE.
*   `entity_type` (saved_item_entity_type_enum, not null)
    *   Uses `saved_item_entity_type_enum` (`event`, `product`, `organization`).
*   `entity_id` (uuid, not null)
*   `notes` (text, nullable)
*   `saved_at` (timestamptz, default: `now()`, not null)
*   **Constraint:** `UNIQUE (profile_id, entity_type, entity_id)`

#### `promo_codes` (Discount/Promotional Codes)
*Defines promotional codes that can be applied to orders.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `organization_id` (uuid, not null)
    *   References `organizations(id)` ON DELETE CASCADE.
*   `code` (text, not null, unique)
*   `description` (text, nullable)
*   `discount_type` (discount_type_enum, not null)
    *   Uses `discount_type_enum` (`percentage`, `fixed_amount_cart`, `fixed_amount_item`).
*   `discount_value` (numeric(10,2), not null)
*   `applies_to_entity_type` (discount_application_enum, nullable)
    *   Uses `discount_application_enum` (`all_products`, `specific_products`, `specific_event_tickets`, `order_total`, `specific_categories`).
*   `applicable_product_ids` (uuid[], nullable)
*   `applicable_event_ids` (uuid[], nullable)
*   `applicable_category_ids` (uuid[], nullable)
*   `max_uses_total` (integer, nullable)
*   `max_uses_per_user` (integer, nullable, default: 1)
*   `current_total_uses` (integer, default: 0, not null)
*   `min_order_value_cents` (integer, nullable)
*   `valid_from_datetime` (timestamptz, default: `now()`, not null)
*   `valid_until_datetime` (timestamptz, nullable)
*   `is_active` (boolean, default: `true`, not null)
*   `created_at` (timestamptz, default: `now()`, not null)
*   `updated_at` (timestamptz, default: `now()`, not null)

#### `order_discounts` (Applied Discounts on an Order)
*Junction table to record which promo codes were applied to an order.*
*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `order_id` (uuid, not null)
    *   References `orders(id)` ON DELETE CASCADE.
*   `promo_code_id` (uuid, not null)
    *   References `promo_codes(id)`.
*   `discount_amount_cents_applied` (integer, not null)
*   `applied_at` (timestamptz, default: `now()`, not null)
*   **Constraint:** `UNIQUE (order_id, promo_code_id)`

---

## 4. PostGIS Extension

*   Ensure the PostGIS extension is enabled in your Supabase project for `geography` data types:
    ```sql
    -- Run once if not already enabled
    CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;
    COMMENT ON EXTENSION postgis IS 'PostGIS geometry, geography, and raster spatial types and functions';
    ```

This document now reflects the comprehensive schema including user settings, detailed trip features, marketplace enhancements, and Stripe Connect preparation fields. Remember to implement appropriate triggers, functions, RLS policies, and indexes for optimal functionality, security, and performance.