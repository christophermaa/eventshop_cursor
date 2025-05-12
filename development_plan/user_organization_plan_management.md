# User & Organization Tier Architecture

**Version:** 1.0
**Date:** [Current Date]
**Author:** [Your Name/Team]

## 1. Introduction

This document outlines an updated database schema to support different tiers of users and organizations, including distinct roles, permissions, and subscription-based plans for organizations. This architecture aims to future-proof the platform for varying levels of access, feature sets based on payment tiers, and multi-user organization management.

## 2. Core Entities & Relationships

*   **`profiles`**: Represents individual authenticated users.
*   **`organizations`**: Represents the entities that create and manage events (your clients).
*   **`organization_members`**: A junction table linking `profiles` to `organizations`, defining a user's role within that organization.
*   **`plans`**: Defines available subscription plans for organizations (e.g., Free, Basic, Pro).
*   **`plan_features`**: Details the specific features and limits associated with each plan.
*   **`organization_subscriptions`**: Tracks the current active subscription for each organization.

## 3. Detailed Table Definitions

*(Previous tables like `events`, `products`, `orders`, etc., remain largely the same but will now have FKs to `organizations.id` where relevant, e.g., `events.organization_id`)*

---

### 3.1. `profiles` (User Accounts)

*(Largely unchanged from previous definitions, but `is_admin` might become less relevant for platform-wide admin if that's handled by a specific role in an "internal" super-organization. For simplicity, we can keep `is_admin` for now for platform super-admins.)*

*   `id` (uuid, pk, references `auth.users.id` ON DELETE CASCADE) - User's unique ID from Supabase Auth.
*   `created_at` (timestamptz, default: `now()`)
*   `updated_at` (timestamptz, default: `now()`)
*   `full_name` (text, nullable)
*   `avatar_url` (text, nullable) - Link to profile picture in Supabase Storage.
*   `email` (text, unique, not null) - *Often derived from `auth.users` but useful to have denormalized or via a view.*
*   `phone_number` (text, nullable)

---

### 3.2. `organizations` (Organizer Entities)

*This table represents the event organizer's entity. It's the account that will subscribe to plans.*

*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `created_at` (timestamptz, default: `now()`)
*   `updated_at` (timestamptz, default: `now()`)
*   `name` (text, not null) - The official name of the organization.
*   `slug` (text, unique, nullable) - For unique URLs, e.g., `yourplatform.com/organizer/cool-events-inc`.
*   `description` (text, nullable)
*   `logo_url` (text, nullable) - Link to organization logo in Supabase Storage.
*   `website_url` (text, nullable)
*   `contact_email` (text, nullable)
*   `contact_phone` (text, nullable)
*   `address` (jsonb, nullable) - Structured address (street, city, postal_code, country).
*   `is_verified` (boolean, default: `false`) - Platform might verify organizations.
*   `owner_profile_id` (uuid, not null, fk to `profiles.id`) - The primary user who created/owns this organization. This profile has inherent top-level admin rights for this specific organization.

---

### 3.3. `organization_members` (Linking Users to Organizations with Roles)

*This junction table allows multiple users from `profiles` to be members of an `organization` with specific roles.*

*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `organization_id` (uuid, not null, fk to `organizations.id` ON DELETE CASCADE)
*   `profile_id` (uuid, not null, fk to `profiles.id` ON DELETE CASCADE)
*   `role` (text, not null, e.g., `'admin'`, `'editor'`, `'viewer'`, `'finance'`) - Defines the user's permissions within *this specific organization*.
*   `status` (text, default: `'pending_invitation'`, e.g., `'active'`, `'inactive'`, `'pending_invitation'`)
*   `joined_at` (timestamptz, nullable)
*   `invited_by_profile_id` (uuid, nullable, fk to `profiles.id`)
*   `created_at` (timestamptz, default: `now()`)
*   `updated_at` (timestamptz, default: `now()`)
*   **Constraint:** `UNIQUE (organization_id, profile_id)` - A user can only be a member of an organization once with one primary role. (Multiple roles could be handled by an array or separate permissions table if more granular).

---

### 3.4. `plans` (Subscription Plans for Organizations)

*Defines the available subscription tiers organizations can purchase.*

*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `name` (text, not null, unique) - E.g., "Free Tier", "Basic Monthly", "Pro Annual".
*   `slug` (text, not null, unique) - E.g., "free", "basic-monthly", "pro-annual".
*   `description` (text, nullable)
*   `stripe_price_id` (text, unique, nullable) - The ID of the corresponding Price object in Stripe for recurring subscriptions. Nullable for free plans.
*   `price_cents` (integer, default: 0) - Price in cents (for one-time purchases or to display).
*   `currency` (text, default: `'EUR'`)
*   `billing_interval` (text, nullable, e.g., `'month'`, `'year'`) - For recurring Stripe subscriptions.
*   `billing_interval_count` (integer, nullable, default: 1) - E.g., 1 for monthly, 1 for yearly, 3 for quarterly.
*   `trial_period_days` (integer, default: 0) - For Stripe trial periods.
*   `is_active` (boolean, default: `true`) - Whether this plan is currently offered.
*   `display_order` (integer, default: 0) - For ordering plans on a pricing page.
*   `created_at` (timestamptz, default: `now()`)
*   `updated_at` (timestamptz, default: `now()`)

---

### 3.5. `plan_features` (Features & Limits per Plan)

*Details what each plan offers. This table enables dynamic feature gating.*

*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `plan_id` (uuid, not null, fk to `plans.id` ON DELETE CASCADE)
*   `feature_key` (text, not null) - A unique programmatic key for the feature/limit (e.g., `'max_events_monthly'`, `'max_team_members'`, `'custom_branding_enabled'`, `'transaction_fee_percentage'`).
*   `feature_value` (text, not null) - The value for this feature/limit (e.g., "10", "5", "true", "5.0"). Type casting will be needed in application logic.
*   `description` (text, nullable) - User-friendly description of the feature for this plan.
*   `created_at` (timestamptz, default: `now()`)
*   `updated_at` (timestamptz, default: `now()`)
*   **Constraint:** `UNIQUE (plan_id, feature_key)`

---

### 3.6. `organization_subscriptions` (Organization's Active Plan)

*Tracks which plan an organization is currently subscribed to.*

*   `id` (uuid, pk, default: `uuid_generate_v4()`)
*   `organization_id` (uuid, not null, unique, fk to `organizations.id` ON DELETE CASCADE) - An organization has one active subscription at a time.
*   `plan_id` (uuid, not null, fk to `plans.id`)
*   `stripe_subscription_id` (text, unique, nullable) - The ID of the active Stripe Subscription object, if applicable.
*   `status` (text, not null, e.g., `'active'`, `'trialing'`, `'past_due'`, `'canceled'`, `'incomplete'`) - Mirrored or derived from Stripe status.
*   `current_period_start` (timestamptz, nullable) - Start of the current billing cycle.
*   `current_period_end` (timestamptz, nullable) - End of the current billing cycle (when next renewal/cancellation happens).
*   `trial_start_at` (timestamptz, nullable)
*   `trial_end_at` (timestamptz, nullable)
*   `canceled_at` (timestamptz, nullable) - If the subscription was canceled but is still active until period end.
*   `cancel_at_period_end` (boolean, default: `false`)
*   `created_at` (timestamptz, default: `now()`)
*   `updated_at` (timestamptz, default: `now()`)

---

### 3.7. Impact on Existing Tables (Examples)

*   **`events` Table:**
    *   Add `organization_id` (uuid, not null, fk to `organizations.id` ON DELETE CASCADE) - Every event must belong to an organization.
    *   Remove `created_by_profile_id` if event creation is always tied to an organization context. The `organization_members` table shows who *can* create it. Audit logs might track the specific profile.

*   **`products` Table:**
    *   If products (like merchandise) can be organization-specific but not event-specific, you might add:
        *   `owner_organization_id` (uuid, nullable, fk to `organizations.id`) - Use this if `event_id` is `NULL`.

## 4. Key Scenarios & Logic

### 4.1. User Registration & Organization Creation:
1.  User signs up (`profiles` record created via Supabase Auth trigger).
2.  User decides to create an organization.
3.  An `organizations` record is created with the user as `owner_profile_id`.
4.  An `organization_members` record is automatically created linking this user to this organization with role `'admin'` (or `'owner'`).
5.  The new organization is automatically assigned a default plan (e.g., "Free Tier") by creating an `organization_subscriptions` record.

### 4.2. Organization Member Management:
1.  An organization admin (`organization_members.role = 'admin'`) can invite other `profiles` to join their `organization`.
2.  This creates an `organization_members` record with `status = 'pending_invitation'` and a specific role.
3.  Invited user accepts, status becomes `'active'`.

### 4.3. Access Control (Backend Logic):
*   When a user tries to perform an action (e.g., create an event, view sales):
    1.  Identify the target `organization_id`.
    2.  Check `organization_members` to see if the current `profile_id` is a member of that organization and has the required `role`.
    3.  Check `organization_subscriptions` and linked `plan_features` to see if the organization's current plan allows the action (e.g., `max_events_monthly` limit not exceeded, `custom_branding_enabled` is true).

### 4.4. Subscription Management:
1.  Organizations can upgrade/downgrade plans from a pricing page.
2.  This involves:
    *   Interacting with Stripe API to create/update subscriptions (using `plans.stripe_price_id`).
    *   Updating the `organization_subscriptions` table based on Stripe webhook events (`invoice.paid`, `customer.subscription.updated`, `customer.subscription.deleted`, etc.).
    *   A Stripe webhook handler (Next.js Route Handler or Supabase Edge Function) is essential for this.

### 4.5. Feature Gating:
*   Application code (frontend and backend) will query `organization_subscriptions` -> `plans` -> `plan_features` for the current organization to determine:
    *   **Limits:** e.g., `SELECT feature_value FROM plan_features WHERE plan_id = ? AND feature_key = 'max_events_monthly'`. Compare this to the current count of events created by the organization in the current month.
    *   **Boolean Features:** e.g., `SELECT feature_value FROM plan_features WHERE plan_id = ? AND feature_key = 'custom_branding_enabled'`. If 'true', enable UI options.
    *   **Fees:** e.g., `SELECT feature_value FROM plan_features WHERE plan_id = ? AND feature_key = 'transaction_fee_percentage'`. Use this to calculate platform fees on sales.

## 5. RLS Considerations

*   **`organizations`**: A user can SELECT organizations they are a member of. The `owner_profile_id` or an `organization_members` with 'admin' role can UPDATE.
*   **`organization_members`**: Users can SELECT their own memberships. Organization admins can manage members of *their* organization.
*   **`plans`**: Publicly SELECTable (for pricing pages). Platform admins CRUD.
*   **`plan_features`**: Publicly SELECTable (often joined with plans). Platform admins CRUD.
*   **`organization_subscriptions`**: Organization admins can SELECT their own organization's subscription. Platform admins can SELECT all and potentially manage (though most updates come via Stripe webhooks).
*   **`events`**: An `organization_member` with appropriate role (e.g., 'editor', 'admin') can CRUD events for *their* `organization_id`.

## 6. Implementation Steps (High-Level)

1.  **Database Schema:** Implement the new tables and update existing ones (Phase 1 of previous migration plan).
2.  **Data Migration:** Plan for migrating existing users if they need to be associated with "default" organizations.
3.  **Authentication & Authorization Logic:**
    *   Modify auth flow to handle organization context.
    *   Implement role-based access control within organizations.
    *   Implement feature gating based on `plan_features`.
4.  **Subscription Management UI & Backend:**
    *   Pricing page displaying `plans`.
    *   Stripe Checkout flow for subscribing to plans.
    *   Stripe Webhook handler for subscription updates.
    *   UI for organization admins to manage their subscription.
5.  **Admin UI for Organizations:** Update UI for event creation, sales viewing, etc., to operate within the context of the selected/active organization for the logged-in user.
6.  **Platform Admin UI:** Interface for managing `plans`, `plan_features`, verifying `organizations`, and viewing all `organization_subscriptions`.

This architecture provides a robust foundation for tiered access and future monetization strategies, separating user identity from organizational context and linking features to subscription plans.