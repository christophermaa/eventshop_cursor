# Database Functions & Triggers Documentation

**Platform:** Event Marketplace
**Schema Version:** Based on v2.2.1 with implemented functions/triggers
**Date:** [Current Date]

## 1. Introduction

This document provides an overview and detailed explanation of the database functions and triggers currently implemented in the platform's PostgreSQL database (managed via Supabase). These automated processes are crucial for maintaining data integrity, handling user lifecycle events, and performing denormalization tasks.

This document should be kept up-to-date as new functions and triggers are added or existing ones are modified.

## 2. General Principles & Best Practices Followed

*   **Modularity:** Functions are designed to be as specific as possible to a single task.
*   **Idempotency:** Where feasible, functions and triggers are designed so that re-running them (e.g., during a failed migration retry or if a trigger fires unexpectedly multiple times for the same logical event) does not cause adverse effects or duplicate data (e.g., using `IF NOT EXISTS` checks).
*   **`updated_at` Automation:** A generic trigger function is used across multiple tables to consistently update modification timestamps.
*   **User Lifecycle Automation:** Triggers and functions (often called by Supabase Auth Hooks via Edge Functions) automate the creation of related user data like `profiles` and `user_settings`.
*   **Organization Setup Automation:** Default settings and memberships for newly created organizations.
*   **Denormalization with Care:** Triggers are used for some denormalization tasks (e.g., `events.lowest_ticket_price_cents`), with awareness of potential complexity.
*   **`SECURITY DEFINER` vs. `SECURITY INVOKER`:** `SECURITY DEFINER` is used sparingly and only when necessary (e.g., for functions called by Auth Hooks that need to write to tables the user might not directly own or have RLS insert permission for at that exact moment). The security implications are considered.
*   **Error Handling & Logging:** Functions include `RAISE LOG` or `RAISE WARNING` for better traceability during development and debugging. Production error handling might involve more robust logging or specific error propagation.
*   **Clarity & Comments:** SQL code includes comments explaining the purpose of functions, triggers, and complex logic.

---

## 3. Implemented Functions & Triggers

### 3.1. Utility: Timestamp Management

#### Function: `public.trigger_set_timestamp()`
*   **Description:** A generic function designed to be called by `BEFORE UPDATE` triggers. It sets the `updated_at` column of the row being updated to the current transaction timestamp (`NOW()`).
*   **Language:** `plpgsql`
*   **Returns:** `TRIGGER`
*   **Security Context:** `SECURITY INVOKER` (runs with permissions of the user performing the update).
*   **SQL Definition:**
    ```sql
    CREATE OR REPLACE FUNCTION public.trigger_set_timestamp()
    RETURNS TRIGGER AS $$
    BEGIN
      NEW.updated_at = NOW();
      RETURN NEW;
    END;
    $$ LANGUAGE plpgsql;
    ```

#### Triggers: `set_<table_name>_updated_at`
*   **Description:** A series of triggers, one for each table containing an `updated_at` column. Each trigger calls `public.trigger_set_timestamp()` before an update operation on its respective table.
*   **Event:** `BEFORE UPDATE`
*   **Tables Applied To (Examples - full list from migration):**
    *   `public.profiles`
    *   `public.user_settings`
    *   `public.organizations`
    *   `public.events`
    *   `public.products`
    *   `public.orders`
    *   `public.issued_tickets`
    *   *(...and all other tables with an `updated_at` column.)*
*   **Example Trigger SQL (for `profiles`):**
    ```sql
    DROP TRIGGER IF EXISTS set_profiles_updated_at ON public.profiles;
    CREATE TRIGGER set_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();
    ```

---

### 3.2. User Account & Profile Automation (Revised Flow)

#### Function: `public.handle_new_auth_user_to_profile()`
*   **Description:** This function is designed to be called by a trigger on the `auth.users` table. It creates or updates a corresponding row in `public.profiles` when a new user signs up in `auth.users` or when an existing `auth.users` record is updated (e.g., `last_sign_in_at`). It also extracts potential `full_name` and `avatar_url` from metadata provided by `auth.users`.
*   **Parameters (Implicit via `NEW` record in trigger context):**
    *   `NEW.id UUID`: The `id` from `auth.users`.
    *   `NEW.email TEXT`: The `email` from `auth.users`.
    *   `NEW.raw_app_meta_data JSONB`: The `raw_app_meta_data` from `auth.users`.
    *   `NEW.raw_user_meta_data JSONB`: The `raw_user_meta_data` from `auth.users`.
    *   `NEW.created_at TIMESTAMPTZ`: The `created_at` from `auth.users`.
    *   `NEW.updated_at TIMESTAMPTZ`: The `updated_at` from `auth.users`.
    *   `NEW.last_sign_in_at TIMESTAMPTZ`: The `last_sign_in_at` from `auth.users`.
*   **Language:** `plpgsql`
*   **Returns:** `TRIGGER` (specifically `NEW` or `OLD` depending on operation, or `NULL` for `AFTER` triggers not modifying the row).
*   **Security Context:** `SECURITY DEFINER`. **This is absolutely critical** if this function is called by a trigger on `auth.users`. The trigger on `auth.users` will likely execute in a restricted auth context. `SECURITY DEFINER` allows the function to run with the privileges of its owner (e.g., `postgres` or the role that created the function), enabling it to write to `public.profiles`. **Ensure the function logic is very secure and only uses data from the `NEW` record to prevent SQL injection or privilege escalation.**
*   **Workflow:**
    1.  A new user is inserted into `auth.users` OR an existing user in `auth.users` is updated.
    2.  The `on_auth_user_change_sync_profile` trigger fires.
    3.  This function (`public.handle_new_auth_user_to_profile`) is executed.
    4.  It checks if a `public.profiles` row exists for `NEW.id`.
    5.  If not, it inserts a new row into `public.profiles`, populating `id`, `email`, `full_name` (if available from metadata), `avatar_url` (if available), `created_at`, `updated_at`, and `last_login_at` from the `NEW` `auth.users` record.
    6.  If a profile exists, it updates fields like `email` (if it can change and needs syncing), `full_name`, `avatar_url` (if new values are provided and different), and `last_login_at`.
*   **SQL Definition:**
    ```sql
    CREATE OR REPLACE FUNCTION public.handle_new_auth_user_to_profile()
    RETURNS TRIGGER AS $$
    DECLARE
      profile_exists BOOLEAN;
      v_full_name TEXT;
      v_avatar_url TEXT;
    BEGIN
      -- Extract potential full_name and avatar_url from metadata
      v_full_name := COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', NEW.raw_app_meta_data->'provider_claims'->>'name');
      v_avatar_url := COALESCE(NEW.raw_user_meta_data->>'avatar_url', NEW.raw_user_meta_data->>'picture', NEW.raw_app_meta_data->'provider_claims'->>'picture');

      SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = NEW.id) INTO profile_exists;

      IF TG_OP = 'INSERT' THEN
        IF profile_exists THEN
            -- This case should ideally not happen if IDs are unique and trigger is AFTER INSERT
            -- but as a safeguard, update if it somehow exists.
            UPDATE public.profiles
            SET
              email = NEW.email,
              full_name = COALESCE(v_full_name, public.profiles.full_name),
              avatar_url = COALESCE(v_avatar_url, public.profiles.avatar_url),
              last_login_at = NEW.last_sign_in_at,
              updated_at = GREATEST(NEW.updated_at, NOW())
            WHERE id = NEW.id;
            RAISE LOG 'Profile updated on auth user INSERT (unexpected existing profile) for user_id: %', NEW.id;
        ELSE
            INSERT INTO public.profiles (id, email, full_name, avatar_url, created_at, updated_at, last_login_at)
            VALUES (NEW.id, NEW.email, v_full_name, v_avatar_url, NEW.created_at, NEW.updated_at, NEW.last_sign_in_at);
            -- The AFTER INSERT trigger on public.profiles (handle_new_profile_create_settings)
            -- will then create the user_settings row.
            RAISE LOG 'Profile created on auth user INSERT for user_id: %', NEW.id;
        END IF;
      ELSIF TG_OP = 'UPDATE' THEN
        IF profile_exists THEN
            UPDATE public.profiles
            SET
              email = NEW.email, -- Sync email if it changes in auth.users
              full_name = COALESCE(v_full_name, public.profiles.full_name), -- Update if social login provides new name
              avatar_url = COALESCE(v_avatar_url, public.profiles.avatar_url), -- Update if social login provides new avatar
              last_login_at = NEW.last_sign_in_at, -- Always update last login
              updated_at = GREATEST(NEW.updated_at, NOW()) -- Use the later of auth.users.updated_at or current time
            WHERE id = NEW.id;
            RAISE LOG 'Profile updated on auth user UPDATE for user_id: %', NEW.id;
        ELSE
            -- If auth.users record was updated but no profile exists (e.g., if initial creation failed or was missed)
            INSERT INTO public.profiles (id, email, full_name, avatar_url, created_at, updated_at, last_login_at)
            VALUES (NEW.id, NEW.email, v_full_name, v_avatar_url, NEW.created_at, NEW.updated_at, NEW.last_sign_in_at);
            RAISE LOG 'Profile created on auth user UPDATE (missing profile) for user_id: %', NEW.id;
        END IF;
      END IF;
      RETURN NEW; -- For AFTER triggers, the return value is ignored but required.
    END;
    $$ LANGUAGE plpgsql SECURITY DEFINER;

    COMMENT ON FUNCTION public.handle_new_auth_user_to_profile()
    IS 'Trigger function for auth.users. Creates or updates a public.profiles entry based on the NEW auth.users record. Must use SECURITY DEFINER.';
    ```

#### Trigger: `on_auth_user_change_sync_profile`
*   **Description:** Calls `public.handle_new_auth_user_to_profile()` after a new row is inserted into `auth.users` or an existing row is updated.
*   **Event:** `AFTER INSERT OR UPDATE`
*   **Table:** `auth.users`
*   **Important Note on Permissions:** Creating this trigger requires special permissions, as `auth.users` is owned by an internal Supabase role. If this `CREATE TRIGGER` statement was indeed successful for you, it implies you executed it with sufficient privileges.
*   **SQL Definition:**
    ```sql
    -- Ensure the function public.handle_new_auth_user_to_profile() is created first.
    DROP TRIGGER IF EXISTS on_auth_user_change_sync_profile ON auth.users;
    CREATE TRIGGER on_auth_user_change_sync_profile
      AFTER INSERT OR UPDATE OF email, raw_user_meta_data, raw_app_meta_data, last_sign_in_at ON auth.users -- Specify columns to optimize
      FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user_to_profile();

    COMMENT ON TRIGGER on_auth_user_change_sync_profile ON auth.users IS 'When a new auth.users record is created or relevant fields are updated, automatically create/update the corresponding public.profiles record.';
    ```

#### Function: `public.handle_new_profile_create_settings()`
*   **Description:** Creates a default row in `public.user_settings` for a newly created `public.profiles` row.
*   **Language:** `plpgsql`
*   **Returns:** `TRIGGER`
*   **Security Context:** `SECURITY DEFINER` (or `SECURITY INVOKER` if RLS allows self-insert).
*   **Workflow:**
    1.  A new row is inserted into `public.profiles` (by `handle_new_auth_user_to_profile`).
    2.  The `on_profile_created_create_user_settings` trigger fires.
    3.  This function is executed, inserting a new row into `public.user_settings`.
*   **SQL Definition:** (As provided in "Core Database Functions & Triggers" - Migration File 2, including idempotency check)

#### Trigger: `on_profile_created_create_user_settings`
*   **Description:** Calls `public.handle_new_profile_create_settings()` after a new row is inserted into `public.profiles`.
*   **Event:** `AFTER INSERT`
*   **Table:** `public.profiles`
*   **SQL Definition:** (As provided previously)

---

### 3.3. Organization Setup Automation

#### Function: `public.handle_new_organization_setup()`
*   **Description:** Automates initial setup tasks when a new organization is created in `public.organizations`.
*   **Language:** `plpgsql`
*   **Returns:** `TRIGGER`
*   **Security Context:** `SECURITY INVOKER` (typically, the user creating the organization is the owner and should have implicit permission to create these related records for their new org through application logic that this trigger assists). If RLS is very restrictive, `SECURITY DEFINER` might be considered, but application-level handling with appropriate privileges for the "create organization" API endpoint is often preferred.
*   **Workflow:**
    1.  A new row is inserted into `public.organizations` (e.g., via an API call from the Flutter app where a user creates an organization).
    2.  The `on_organization_created_setup_defaults` trigger fires.
    3.  This function is executed:
        *   It inserts a row into `public.organization_members` making the `NEW.owner_profile_id` (the organization creator) an 'owner' of the new organization with 'active' status.
        *   It queries the `public.plans` table for the default "free" plan.
        *   If found, it inserts a new row into `public.organization_subscriptions` linking the new organization to this free plan, setting its status to 'active' and recording the current period start. It uses `NEW.stripe_customer_id` if available (this ID might be created in the same application transaction or shortly after).
*   **SQL Definition:** (As provided in previous "Core Database Functions & Triggers" migration, including idempotency checks and handling for `stripe_customer_id`)

#### Trigger: `on_organization_created_setup_defaults`
*   **Description:** Calls `public.handle_new_organization_setup()` after a new row is inserted into `public.organizations`.
*   **Event:** `AFTER INSERT`
*   **Table:** `public.organizations`
*   **SQL Definition:** (As provided previously)

---

### 3.4. Denormalization: Event Pricing

#### Function: `public.update_event_lowest_ticket_price()`
*   **Description:** Recalculates and updates the `lowest_ticket_price_cents` and `is_free` columns on the `public.events` table whenever a relevant `product` (of type 'ticket_base' or 'ticket_tier') associated with an event is inserted, updated, or deleted.
*   **Language:** `plpgsql`
*   **Returns:** `TRIGGER`
*   **Security Context:** `SECURITY INVOKER` (the user modifying the product should have permissions that indirectly allow updating the related event's denormalized price).
*   **Workflow:**
    1.  A `product` row is inserted, updated (specifically `unit_price_cents`, `event_id`, `type`, `is_active`), or deleted.
    2.  The `on_product_change_update_event_price` trigger fires.
    3.  This function is executed:
        *   It determines the `event_id` affected based on `NEW` or `OLD` product data.
        *   It queries all active, priced ticket products for that event to find the minimum `unit_price_cents`.
        *   It updates the `events.lowest_ticket_price_cents` and `events.is_free` for the affected event(s).
        *   It handles cases where a product's `event_id` changes (product moved between events), updating both the old and new event.
*   **SQL Definition:** (As provided in the corrected version from our discussion about the `WHEN` clause error)

#### Trigger: `on_product_change_update_event_price`
*   **Description:** Calls `public.update_event_lowest_ticket_price()` after relevant changes to `public.products`.
*   **Event:** `AFTER INSERT OR UPDATE OF unit_price_cents, event_id, type, is_active OR DELETE`
*   **Table:** `public.products`
*   **FOR EACH ROW**
*   **SQL Definition:** (As provided in the corrected version, without the problematic `WHEN` clause in the trigger definition itself)

---

## 4. Anticipated Future Functions & Triggers (Based on Schema & Best Practices)

This section outlines functions and triggers that are not yet implemented but are likely to be needed or beneficial as the platform evolves.

### 4.1. Inventory Management (If `products.remaining_quantity` is directly managed)
    *   **Function:** `update_product_remaining_quantity()`
    *   **Trigger:** `on_order_item_change_or_status_update` (on `order_items` and potentially `orders` for status changes like 'paid' or 'canceled').
    *   **Description:** Atomically increments/decrements `products.remaining_quantity` when order items are confirmed (paid) or canceled/refunded.
    *   **Challenge:** High concurrency and race conditions. This is very difficult to get perfectly right with simple triggers. Consider optimistic locking in application code, a dedicated inventory service, or calculating availability on demand for critical items.
    *   **Status:** **High Caution / Advanced.**

### 4.2. Aggregated Data for Organizations/Events (Denormalization)
    *   **Function:** `update_organization_stats()` (e.g., total events, total sales).
    *   **Trigger:** On `events` (insert/delete, status change), `orders` (status change to 'paid').
    *   **Description:** Updates denormalized counters on the `organizations` table for quick dashboard displays.
    *   **Status:** **Consider for Performance.** Can be done via scheduled jobs/views as well.

    *   **Function:** `update_event_attendee_count()`
    *   **Trigger:** On `issued_tickets` (insert/delete, status change).
    *   **Description:** Updates a denormalized `attendee_count` on the `events` table.
    *   **Status:** **Consider for Performance.**

### 4.3. Audit Logging
    *   **Function:** `log_change()`
    *   **Trigger:** `on_sensitive_table_change` (`AFTER INSERT OR UPDATE OR DELETE` on tables like `orders`, `organizations`, `plans`, `platform_admins`, `organization_members` roles).
    *   **Description:** Inserts a record into an `audit_log` table (schema to be defined: `timestamp`, `user_id`, `action`, `table_name`, `row_id`, `changed_fields_old_json`, `changed_fields_new_json`).
    *   **Status:** **Highly Recommended for Mature Platforms.** Supabase offers some built-in audit capabilities for tables, but custom triggers provide more granular control.

### 4.4. Notification Queueing
    *   **Function:** `queue_notification()`
    *   **Trigger:** Various events (e.g., new order `paid`, event reminder time approaching, new review `pending_approval`).
    *   **Description:** Inserts a record into a `notification_queue` table. A separate backend worker process (e.g., scheduled Edge Function) would read from this queue and send emails/push notifications. This decouples notification sending from the main transaction.
    *   **Status:** **Recommended for Scalable Notifications.**

### 4.5. Soft Delete Implementation
    *   **Function:** `handle_soft_delete()`
    *   **Trigger:** `INSTEAD OF DELETE` on tables where you want soft deletes (e.g., `events`, `products`).
    *   **Description:** The function would set an `is_deleted` flag to true and `deleted_at` timestamp instead of actually deleting the row. Views would then exclude soft-deleted records for normal queries.
    *   **Status:** **Consider for Data Recovery / Auditing.** Adds complexity to queries.

### 4.6. Waitlist Notification Logic
    *   **Function:** `process_waitlist_for_product()`
    *   **Trigger:** When `products.remaining_quantity` increases (if managed) OR when an `issued_ticket` is `voided`/`canceled`. Can also be a scheduled function.
    *   **Description:** Checks `waitlist_entries` for the product, notifies the next eligible user(s), and updates their `waitlist_entries.status` and `notified_at`, `notification_expires_at`.
    *   **Status:** **Important if Waitlists are a Key Feature.**

### 4.7. Stripe Data Synchronization (More Robust)
    *   **Function:** `sync_stripe_subscription_status()` (callable by webhook handler)
    *   **Description:** Takes Stripe subscription data from a webhook and updates the `organization_subscriptions` table accurately.
    *   **Function:** `sync_stripe_account_status()` (callable by webhook handler)
    *   **Description:** Takes Stripe connected account data from a webhook and updates `organizations.stripe_account_status`.
    *   **Status:** **Essential for Stripe Integration.** While much of this logic lives in the Edge Function webhook handler, reusable DB functions can help keep the DB updates consistent.

## 5. Review & Maintenance

*   **Regular Review:** Periodically review all functions and triggers for performance, security, and correctness, especially after schema changes or PostgreSQL upgrades.
*   **Testing:** Maintain a suite of tests that cover trigger behavior.
*   **Logging:** Ensure adequate logging (e.g., `RAISE LOG` in dev, more structured logging in prod) to debug issues with automated processes.
*   **Documentation:** Keep this document (or a similar one) updated.

This documentation should provide a clear reference for your current automated database logic and a roadmap for future enhancements.