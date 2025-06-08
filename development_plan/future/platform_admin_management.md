# Platform Super Admin Implementation Plan (Flutter & Supabase)

**Version:** 1.0
**Date:** [Current Date]
**Author:** [Your Name/Team]

**Chosen Approach:** Dedicated `platform_admins` Table with Manual Granting (Option 2).

## 1. Introduction & Goals

This document outlines the plan to implement a secure mechanism for managing platform super administrator access within our Flutter-based event marketplace application. The goal is to ensure that super admin privileges are tightly controlled, granted manually, and not exposed to manipulation through standard application workflows or user profile modifications.

This approach enhances security by separating super admin designation from the regular `profiles` table and relying on out-of-band processes for privilege escalation.

## 2. Core Principle

*   A dedicated, highly restricted database table (`platform_admins`) will store the `profile_id`s of users designated as platform super administrators.
*   Granting/revoking super admin status will be a manual process performed by a trusted database administrator or via a highly secured, infrequently used server-side script/function.
*   The Flutter application will query a secure backend endpoint (Supabase Edge Function) to determine if the currently authenticated user is a platform super admin. This backend endpoint will use a privileged Supabase client (with `service_role` key) to read from the `platform_admins` table.

## 3. Database Schema Updates

*(This section details the `platform_admins` table and its necessary RLS policies. Other tables like `profiles`, `events`, `organizations`, etc., remain as previously defined in the "User & Organization Tier Architecture" document.)*

---

### 3.1. `platform_admins` Table Definition

*This table stores the `profile_id`s of users who have platform-wide super administrative privileges.*

*   **Table Name:** `platform_admins`
*   **Columns:**
    *   `profile_id` (uuid, pk)
        *   **Description:** The unique ID of the user from the `profiles` table (which references `auth.users.id`).
        *   **Constraints:** PRIMARY KEY, Foreign Key to `profiles(id)` ON DELETE CASCADE.
    *   `granted_at` (timestamptz, default: `now()`)
        *   **Description:** Timestamp of when super admin access was granted.
    *   `reason` (text, nullable)
        *   **Description:** An optional note explaining why or by whom access was granted (for internal auditing, to be filled manually during insertion).
    *   `granted_by_profile_id` (uuid, nullable, fk to `profiles.id`)
        *   **Description:** Optional: The `profile_id` of the admin who granted this privilege (if applicable and tracked). Requires manual input.

*   **SQL for Creation (Supabase SQL Editor):**
    ```sql
    CREATE TABLE platform_admins (
        profile_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
        granted_at TIMESTAMPTZ DEFAULT NOW(),
        reason TEXT NULL,
        granted_by_profile_id UUID NULL REFERENCES profiles(id) ON DELETE SET NULL -- Optional
    );

    COMMENT ON TABLE platform_admins IS 'Stores profile IDs of users with platform-wide super administrative privileges.';
    COMMENT ON COLUMN platform_admins.reason IS 'Manual note on why super admin access was granted.';
    ```

---

### 3.2. Row Level Security (RLS) for `platform_admins`

*This is critical for security. The aim is to prevent any standard API user, including regular admins of organizations, from reading or modifying this table.*

*   **Enable RLS:**
    ```sql
    ALTER TABLE platform_admins ENABLE ROW LEVEL SECURITY;
    ```

*   **Default Deny Policy:** By default, with RLS enabled and no permissive policies, no one can access the table. This is good.

*   **Policy for API Access (Strictly Deny):**
    *   This policy explicitly ensures that regular API calls using the `anon` or `authenticated` roles cannot interact with this table.
    ```sql
    CREATE POLICY "Deny all direct API access"
    ON platform_admins
    FOR ALL
    USING (false)       -- This condition always evaluates to false for SELECT, UPDATE, DELETE
    WITH CHECK (false); -- This condition always evaluates to false for INSERT, UPDATE
    ```
    *   **Rationale:** All modifications (granting/revoking) to this table will be done out-of-band (direct database access by a trusted DBA) or via a highly specific, secure Supabase Edge Function that uses the `service_role` key (see Phase 2). Reading the table to check a user's status will also be done by a specific Edge Function using `service_role`.

---

## 4. Development & Implementation Plan

### Phase 1: Database Setup (Manual / Supabase Studio)

1.  **[ ] Create `platform_admins` Table:**
    *   Execute the SQL provided in section 3.1 in the Supabase SQL Editor for your development, staging, and production environments.
2.  **[ ] Apply RLS Policies:**
    *   Execute the SQL provided in section 3.2.
3.  **[ ] Initial Super Admin Granting (Manual):**
    *   Identify the `profile_id` (UUID) of the initial members of your internal team who need super admin access.
    *   Manually insert these `profile_id`s into the `platform_admins` table directly via the Supabase Studio table editor or by running SQL commands:
        ```sql
        -- Example: Replace 'your_super_admin_profile_uuid' with the actual UUID
        INSERT INTO platform_admins (profile_id, reason)
        VALUES ('your_super_admin_profile_uuid_1', 'Initial platform super admin - Dev Team Lead');

        INSERT INTO platform_admins (profile_id, reason)
        VALUES ('your_super_admin_profile_uuid_2', 'Initial platform super admin - Operations Head');
        ```

---

### Phase 2: Backend Logic - Supabase Edge Function

*   **Goal:** Create a secure Supabase Edge Function that the Flutter app can call to check if the currently authenticated user is a platform super admin. This function will use the `service_role` key to bypass RLS for reading the `platform_admins` table.

1.  **[ ] Create Supabase Edge Function (`is-platform-super-admin`):**
    *   **File:** `supabase/functions/is-platform-super-admin/index.ts`
    *   **Method:** POST (or GET, but POST is often preferred for functions that might involve auth checks)
    *   **Logic:**
        *   The function must be callable only by an authenticated user.
        *   It will extract the caller's `user_id` from the JWT.
        *   It will initialize a Supabase client using the `SUPABASE_SERVICE_ROLE_KEY`.
        *   It will query the `platform_admins` table to see if the caller's `user_id` exists.
        *   Return a boolean `isSuperAdmin`.
    *   **Prompt Idea for AI (Cursor):**
        ```
        "Generate a Supabase Edge Function in TypeScript named 'is-platform-super-admin'.
        This function should:
        1. Be invokable via a POST request.
        2. Ensure the caller is authenticated by extracting the user from the Authorization header (JWT). If not authenticated, return a 401 error.
        3. Initialize a Supabase admin client using `process.env.SUPABASE_URL` and `process.env.SUPABASE_SERVICE_ROLE_KEY`.
        4. Get the authenticated user's ID.
        5. Query the `platform_admins` table to check if a row exists where `profile_id` matches the user's ID.
        6. Return a JSON response: `{ "isSuperAdmin": true }` if found, or `{ "isSuperAdmin": false }` if not found or an error occurs (handle errors gracefully and return false, log errors server-side).
        Ensure proper error handling and secure practices for using the service role key.
        Include Deno `cors_headers` for cross-origin requests."
        ```
2.  **[ ] Secure Environment Variables:**
    *   Ensure `SUPABASE_SERVICE_ROLE_KEY` is set as a secret in your Supabase project settings for the Edge Function environment. **NEVER commit this key to your repository.**
3.  **[ ] Deploy Edge Function:**
    *   `supabase functions deploy is-platform-super-admin --no-verify-jwt` (If JWT verification is handled inside the function logic based on standard auth header. If Supabase handles JWT verification for functions automatically, you might not need `--no-verify-jwt`, but then the function needs to be explicitly protected). For this specific function, since it's a check *about* the user, it's okay if Supabase verifies the JWT initially.

---

### Phase 3: Flutter Application Integration

*   **Goal:** Allow the Flutter app to determine if the logged-in user has platform super admin privileges and adapt the UI/behavior accordingly.

1.  **[ ] Create a Service/Repository Method in Flutter:**
    *   In your Flutter data layer (e.g., `UserRepository` or a new `AdminRepository`), create a method to call the Edge Function.
    *   **Prompt Idea for AI (Cursor):**
        ```
        "In my Flutter project, within `lib/data/repositories/user_repository.dart` (or a suitable admin repository), add a method `Future<bool> checkPlatformSuperAdminStatus()`.
        This method should:
        1. Get the current Supabase auth token (`supabase.auth.currentSession?.accessToken`). If no token, return `false`.
        2. Make a POST request to the Supabase Edge Function named 'is-platform-super-admin'.
        3. Include the auth token in the 'Authorization: Bearer <token>' header.
        4. Include an 'apikey' header with the Supabase anon key.
        5. Parse the JSON response and return the boolean value of 'isSuperAdmin'.
        6. Handle network errors or non-200 responses gracefully, returning `false` and logging the error.
        Use the `http` package for the request."
        ```
2.  **[ ] State Management for Super Admin Status:**
    *   When a user logs in, or when the app starts with an active session, call `checkPlatformSuperAdminStatus()`.
    *   Store the result in your application's state (e.g., within your `AuthBloc`'s state, or a separate `AppConfigBloc` or similar).
    *   **Prompt Idea for AI (Cursor):**
        ```
        "Integrate the `checkPlatformSuperAdminStatus()` call into my existing `AuthBloc`.
        When the `AuthBloc` transitions to an `Authenticated` state, or upon an initial app load event if already authenticated:
        1. Call `userRepository.checkPlatformSuperAdminStatus()`.
        2. Add a new field `isPlatformSuperAdmin` (boolean) to the `Authenticated` state.
        3. Update the `Authenticated` state with the result.
        Ensure this check doesn't block the main authentication flow; it can be an asynchronous update to the user's authenticated profile/state."
        ```
3.  **[ ] Conditional UI/Navigation for Super Admins:**
    *   Based on the `isPlatformSuperAdmin` flag in your app's state:
        *   Show/hide specific UI elements (e.g., a "Platform Admin Panel" button in a settings menu or main navigation).
        *   Protect routes using `go_router`'s redirect capabilities or by conditionally rendering widgets.
    *   **Prompt Idea for AI (Cursor):**
        ```
        "In my Flutter app's main navigation widget (e.g., a Drawer or AppBar menu), use a `BlocBuilder` on the `AuthBloc`.
        If the state is `Authenticated` and `state.isPlatformSuperAdmin` is true, display an additional navigation item 'Platform Admin Dashboard' that navigates to a route like '/platform-admin'."

        "Using `go_router`, ensure that the '/platform-admin' route and its children are protected. In the `redirect` logic for these routes, check the `AuthBloc`'s state. If the user is not authenticated OR `state.isPlatformSuperAdmin` is false, redirect them to the home page or a 'Forbidden' page."
        ```
4.  **[ ] Build Platform Admin Screens (Placeholder Initially):**
    *   Create placeholder screens for the platform admin dashboard where super admin specific functionalities will reside (e.g., managing `plans`, viewing all `organizations`, etc.).

---

### Phase 4: Security Review & Testing

1.  **[ ] RLS Policy Test:** Manually attempt to query/modify the `platform_admins` table using the Supabase client with `anon` and `authenticated` roles (e.g., from a test script or browser console) to confirm access is denied.
2.  **[ ] Edge Function Security Test:**
    *   Attempt to call the `is-platform-super-admin` Edge Function without an auth token (expect 401).
    *   Attempt to call it with a valid token for a non-super-admin (expect `{"isSuperAdmin": false}`).
    *   Call it with a valid token for a designated super admin (expect `{"isSuperAdmin": true}`).
3.  **[ ] Flutter UI Test:** Verify that super admin UI elements and routes are only accessible when the user is correctly identified as a super admin.
4.  **[ ] Test Revocation:** Manually remove a user from the `platform_admins` table in the database. After they log out and log back in (or their app state refreshes the check), ensure they no longer have super admin access in the Flutter app.

## 5. Super Admin Management Process (Operational)

*   **Granting Access:**
    1.  A request for super admin access is made through internal team channels.
    2.  Request is approved by designated authority (e.g., CTO, Head of Engineering).
    3.  A trusted Database Administrator (DBA) or developer with direct DB write access (or access to a secure granting script) obtains the user's `profile_id`.
    4.  The DBA manually inserts the `profile_id` into the `platform_admins` table with an appropriate `reason`.
*   **Revoking Access:**
    1.  When access is no longer needed, the DBA manually deletes the corresponding row from the `platform_admins` table.
*   **Auditing:** Periodically review the contents of the `platform_admins` table and the `reason` / `granted_at` fields.

This plan provides a robust and secure method for managing platform super admin privileges by keeping the granting mechanism out-of-band and leveraging secure backend checks.