# Row Level Security (RLS) Policies Documentation

**Platform:** Event Marketplace
**Schema Version:** 2.2.1 (with applied RLS)
**Date:** [Current Date]

## 1. Introduction

This document details the Row Level Security (RLS) policies implemented across the Event Marketplace Platform's database. RLS is a critical security layer that restricts data access at the database row level based on the currently authenticated user and their defined roles or attributes.

All application tables have RLS enabled by default, meaning access is denied unless explicitly granted by a policy. These policies work in conjunction with application-level authorization and backend API security.

## 2. Core RLS Principles Applied

*   **Default Deny:** If no policy matches or grants access for an operation, it's denied.
*   **Least Privilege:** Policies grant only the necessary permissions for a given role or user.
*   **Ownership & Membership:** Users manage their own data; organization members manage their organization's data based on roles.
*   **Helper Functions:** Reusable SQL functions (`is_platform_super_admin`, `is_org_member_with_role`, etc.) simplify complex RLS conditions.
*   **`auth.uid()`:** Primarily used to identify the current authenticated user.
*   **`service_role` Key:** Backend processes requiring elevated privileges (e.g., Stripe webhooks, critical admin tasks) use a Supabase client initialized with the `service_role` key, which bypasses RLS.

---

## 3. Prerequisite: RLS Helper Functions

*(These functions are used within many of the RLS policies below.)*

### `public.is_platform_super_admin()`
*   **Description:** Checks if the currently authenticated user is listed in the `platform_admins` table.
*   **Returns:** `BOOLEAN`
*   **Security Context:** `SECURITY DEFINER` (necessary to read `platform_admins` table which has restrictive RLS).
*   **Usage:** Identifies platform-wide administrators for granting overarching permissions.

### `public.get_my_organization_role(org_id UUID)`
*   **Description:** Returns the `role` (text) of the current authenticated user for a given `organization_id` if they are an active member. Returns `NULL` otherwise.
*   **Returns:** `TEXT`
*   **Security Context:** `SECURITY INVOKER` (assumes RLS on `organization_members` allows users to select their own active memberships).

### `public.is_org_member_with_role(p_organization_id UUID, p_required_roles TEXT[])`
*   **Description:** Checks if the current authenticated user is an active member of the specified `p_organization_id` and holds one of the roles listed in `p_required_roles`.
*   **Returns:** `BOOLEAN`
*   **Security Context:** `SECURITY INVOKER` (relies on `get_my_organization_role`).

---

## 4. RLS Policies by Table Group

*(For each table, RLS is assumed to be enabled: `ALTER TABLE public.<table> ENABLE ROW LEVEL SECURITY;`)*

### 4.1. User & Authentication (`profiles`, `user_settings`, `platform_admins`)

#### `public.profiles`
*   **Policy:** `"Users can view their own profile"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `auth.uid() = id`
*   **Policy:** `"Users can update their own profile"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `auth.uid() = id`
    *   **`WITH CHECK` Clause:** `auth.uid() = id`
*   **Policy:** `"Disallow direct profile deletion by users"`
    *   **Operation:** `DELETE`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
*   **Policy:** `"Platform super admins can manage all profiles"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`
*   **Notes:** Profile creation is typically handled by a `SECURITY DEFINER` trigger/function tied to `auth.users` creation (or an Auth Hook).

#### `public.user_settings`
*   **Policy:** `"Users can manage their own settings"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `auth.uid() = profile_id`
    *   **`WITH CHECK` Clause:** `auth.uid() = profile_id`
*   **Policy:** `"Platform super admins can manage all user_settings"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`
*   **Notes:** Row creation is handled by a trigger after `profiles` insert.

#### `public.platform_admins`
*   **Policy:** `"Deny all direct API access to platform_admins"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `false`
    *   **`WITH CHECK` Clause:** `false`
*   **Notes:** Managed out-of-band. Read by `is_platform_super_admin()` function using `service_role` or equivalent privileged context.

---

### 4.2. Organizations & Subscriptions (`organizations`, `organization_members`, `followed_organizations`, `plans`, `plan_features`, `organization_subscriptions`)

#### `public.organizations`
*   **Policy:** `"Authenticated users can view verified organizations"`
    *   **Operation:** `SELECT`
    *   **For Roles:** `authenticated`
    *   **`USING` Clause:** `is_verified = TRUE`
*   **Policy:** `"Organization members can view their own organization details"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_org_member_with_role(id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])`
*   **Policy:** `"Organization owners/admins can update their organization"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `public.is_org_member_with_role(id, ARRAY['owner', 'admin']::TEXT[])`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(id, ARRAY['owner', 'admin']::TEXT[])`
*   **Policy:** `"Authenticated users can create organizations for themselves"`
    *   **Operation:** `INSERT`
    *   **For Roles:** `authenticated`
    *   **`WITH CHECK` Clause:** `owner_profile_id = auth.uid()`
*   **Policy:** `"Platform super admins can delete organizations"`
    *   **Operation:** `DELETE`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
*   **Policy:** `"Platform super admins can manage all organizations"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.organization_members`
*   **Policy:** `"Users can view their own organization memberships"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `profile_id = auth.uid()`
*   **Policy:** `"Organization owners/admins can manage members of their organization"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin']::TEXT[])`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin']::TEXT[])`
*   **Policy:** `"Platform super admins can manage all organization_members"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.followed_organizations`
*   **Policy:** `"Users can manage their own followed organizations"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `profile_id = auth.uid()`
    *   **`WITH CHECK` Clause:** `profile_id = auth.uid()`
*   **Policy:** `"Platform super admins can view all followed_organizations"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_platform_super_admin()`

#### `public.plans`
*   **Policy:** `"Public can view active and public plans"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `is_active = TRUE AND is_public = TRUE`
*   **Policy:** `"Platform super admins can manage plans"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.plan_features`
*   **Policy:** `"Public can view features of active and public plans"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.plans p WHERE p.id = plan_features.plan_id AND p.is_active = TRUE AND p.is_public = TRUE)`
*   **Policy:** `"Platform super admins can manage plan_features"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.organization_subscriptions`
*   **Policy:** `"Organization owners/admins can view their subscription"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'finance']::TEXT[])`
*   **Policy:** `"Restrict direct user inserts into subscriptions"`
    *   **Operation:** `INSERT`
    *   **`WITH CHECK` Clause:** `false`
*   **Policy:** `"Platform super admins can update subscriptions"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`
*   **Policy:** `"Platform super admins can delete subscriptions"`
    *   **Operation:** `DELETE`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
*   **Policy:** `"Platform super admins can select all organization_subscriptions"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
*   **Notes:** Initial subscription creation handled by trigger; updates by secure backend/Stripe webhooks.

---

### 4.3. Event Core & Content (`categories`, `tags`, `events`, `event_categories`, `event_tags`, `trip_details`, `concert_details`, `itinerary_items`, `event_images`)

#### `public.categories`
*   **Policy:** `"Public can view categories"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `TRUE`
*   **Policy:** `"Platform super admins can manage categories"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.tags`
*   **Policy:** `"Public can view tags"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `TRUE`
*   **Policy:** `"Platform super admins can manage tags"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.events`
*   **Policy:** `"Public can view published and public events"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `status = 'published'::entity_status AND visibility = 'public'::visibility_enum`
*   **Policy:** `"Organization members can view their organizations events"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])`
*   **Policy:** `"Organization members can create events"`
    *   **Operation:** `INSERT`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]) AND created_by_profile_id = auth.uid()`
*   **Policy:** `"Organization members can update their events"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])`
*   **Policy:** `"Organization members can delete their draft/canceled events"`
    *   **Operation:** `DELETE`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]) AND status IN ('draft'::entity_status, 'canceled'::entity_status)`
*   **Policy:** `"Platform super admins can manage all events"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.event_categories` & `public.event_tags` (Junction Tables)
*   **Policy (event_categories):** `"Public can view event_categories of public events"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.events e WHERE e.id = event_categories.event_id AND e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum)`
*   **Policy (event_categories):** `"Org event editors can manage event_categories"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.events e WHERE e.id = event_categories.event_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))`
    *   **`WITH CHECK` Clause:** (Same as `USING`)
*   **Policy (event_categories):** `"Platform super admins can manage all event_categories"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`
*   *(Repeat similar policies for `public.event_tags`)*

#### `public.trip_details`, `public.concert_details`, `public.itinerary_items`, `public.event_images`
*(General pattern for these event-detail related tables)*
*   **Policy (e.g., trip_details):** `"Users can view details of accessible events"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.events e WHERE e.id = <detail_table>.event_id AND ((e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum) OR public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]) OR public.is_platform_super_admin() OR EXISTS (SELECT 1 FROM public.issued_tickets it WHERE it.event_id = e.id AND it.user_id = auth.uid())))`
*   **Policy (e.g., trip_details):** `"Org event editors can manage details of their events"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.events e WHERE e.id = <detail_table>.event_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))`
    *   **`WITH CHECK` Clause:** (Same as `USING`)
*   **Policy (e.g., trip_details):** `"Platform super admins can manage all details"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`
*   *(Apply this pattern to `concert_details`, `itinerary_items`, `event_images`, replacing `<detail_table>`)*

---

### 4.4. Products & Inventory (`products`, `waitlist_entries`)

#### `public.products`
*   **Policy:** `"Public can view active products"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `is_active = TRUE AND ((event_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.events e WHERE e.id = products.event_id AND e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum)) OR (event_id IS NULL AND type = 'merchandise_org'::product_type_enum AND is_standalone = TRUE))`
*   **Policy:** `"Org members can view their organizations products"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])`
*   **Policy:** `"Organization members can manage their products"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]) AND (event_id IS NULL OR EXISTS (SELECT 1 FROM public.events e WHERE e.id = products.event_id AND e.organization_id = products.organization_id)) AND organization_id = (SELECT om.organization_id FROM public.organization_members om WHERE om.profile_id = auth.uid() AND om.organization_id = products.organization_id LIMIT 1)`
*   **Policy:** `"Platform super admins can manage all products"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.waitlist_entries`
*   **Policy:** `"Users can manage their own waitlist entries"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `profile_id = auth.uid()`
    *   **`WITH CHECK` Clause:** `profile_id = auth.uid()`
*   **Policy:** `"Organization members can view waitlists for their products"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.products p WHERE p.id = waitlist_entries.product_id AND public.is_org_member_with_role(p.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]))`
*   **Policy:** `"Organization members can manage status of their product waitlist entries"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.products p WHERE p.id = waitlist_entries.product_id AND public.is_org_member_with_role(p.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))`
    *   **`WITH CHECK` Clause:** `EXISTS (SELECT 1 FROM public.products p WHERE p.id = waitlist_entries.product_id AND public.is_org_member_with_role(p.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))`
*   **Policy:** `"Platform super admins can manage all waitlist_entries"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

---

### 4.5. Orders, Payments & Group Bookings (`order_groups`, `orders`, `order_items`)

#### `public.order_groups`
*   **Policy:** `"Lead bookers can manage their order groups"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `lead_booker_profile_id = auth.uid()`
    *   **`WITH CHECK` Clause:** `lead_booker_profile_id = auth.uid()`
*   **Policy:** `"Organization members can manage their event order groups"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])`
*   **Policy:** `"Platform super admins can manage all order_groups"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.orders`
*   **Policy:** `"Users can view their own orders"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `user_id = auth.uid()`
*   **Policy:** `"Authenticated users can create orders"`
    *   **Operation:** `INSERT`
    *   **For Roles:** `authenticated`
    *   **`WITH CHECK` Clause:** `user_id = auth.uid() AND status = 'pending_payment'::entity_status`
*   **Policy:** `"Organization members can view their organizations orders"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'finance', 'viewer', 'editor']::TEXT[])`
*   **Policy:** `"Organization admins can update certain order fields"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])`
*   **Policy:** `"Platform super admins can manage all orders"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.order_items`
*   **Policy:** `"Users can view their own order items"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_items.order_id AND o.user_id = auth.uid())`
*   **Policy:** `"Organization members can view their organizations order items"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_items.order_id AND public.is_org_member_with_role(o.organization_id, ARRAY['owner', 'admin', 'finance', 'viewer', 'editor']::TEXT[]))`
*   **Policy:** `"Restrict direct insert of order_items"`
    *   **Operation:** `INSERT`
    *   **`WITH CHECK` Clause:** `false`
*   **Policy:** `"Restrict direct update of order_items"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `false`
*   **Policy:** `"Restrict direct delete of order_items"`
    *   **Operation:** `DELETE`
    *   **`USING` Clause:** `false`
*   **Policy:** `"Platform super admins can manage order_items"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

---

### 4.6. Entitlements & Participant Custom Fields (`participant_custom_field_definitions`, `participant_custom_field_values`, `issued_tickets`)

#### `public.participant_custom_field_definitions`
*   **Policy:** `"Organization members can manage their custom field definitions"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])`
*   **Policy:** `"Authenticated users can view applicable custom field definitions"`
    *   **Operation:** `SELECT`
    *   **For Roles:** `authenticated`
    *   **`USING` Clause:** `is_active = TRUE AND (event_id IS NULL OR EXISTS (SELECT 1 FROM public.events e WHERE e.id = participant_custom_field_definitions.event_id AND e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum))`
*   **Policy:** `"Platform super admins can manage all custom field definitions"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.participant_custom_field_values`
*   **Policy:** `"Users can manage their own custom field values"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `profile_id = auth.uid()`
    *   **`WITH CHECK` Clause:** `profile_id = auth.uid()`
*   **Policy:** `"Organization members can view participant data for their events"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `(EXISTS (SELECT 1 FROM public.order_items oi JOIN public.orders o ON oi.order_id = o.id WHERE oi.id = participant_custom_field_values.order_item_id AND public.is_org_member_with_role(o.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]))) OR (EXISTS (SELECT 1 FROM public.issued_tickets it JOIN public.events e ON it.event_id = e.id WHERE it.id = participant_custom_field_values.issued_ticket_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])))`
*   **Policy:** `"Platform super admins can manage all custom field values"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.issued_tickets`
*   **Policy:** `"Users can view their own issued tickets"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `user_id = auth.uid()`
*   **Policy:** `"Organization members can view tickets for their events"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.events e WHERE e.id = issued_tickets.event_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'viewer', 'finance', 'editor']::TEXT[]))`
*   **Policy:** `"Organization event staff can verify (check-in) tickets"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.events e WHERE e.id = issued_tickets.event_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))`
    *   **`WITH CHECK` Clause:** `EXISTS (SELECT 1 FROM public.events e WHERE e.id = issued_tickets.event_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))`
*   **Policy:** `"Restrict direct user insert of tickets"`
    *   **Operation:** `INSERT`
    *   **`WITH CHECK` Clause:** `false`
*   **Policy:** `"Restrict direct user delete of tickets"`
    *   **Operation:** `DELETE`
    *   **`USING` Clause:** `false`
*   **Policy:** `"Platform super admins can manage all issued_tickets"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

---

### 4.7. Community & Marketing (`reviews`, `saved_items`, `promo_codes`, `order_discounts`)

#### `public.reviews`
*   **Policy:** `"Authenticated users can create reviews"`
    *   **Operation:** `INSERT`
    *   **For Roles:** `authenticated`
    *   **`WITH CHECK` Clause:** `profile_id = auth.uid() AND status = 'pending_approval'::entity_status`
*   **Policy:** `"Users can manage their own pending reviews"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `profile_id = auth.uid() AND status = 'pending_approval'::entity_status`
    *   **`WITH CHECK` Clause:** `profile_id = auth.uid()`
*   **Policy:** `"Users can delete their own pending reviews"`
    *   **Operation:** `DELETE`
    *   **`USING` Clause:** `profile_id = auth.uid() AND status = 'pending_approval'::entity_status`
*   **Policy:** `"Public can view approved reviews"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `status = 'approved'::entity_status`
*   **Policy:** `"Organization members can view reviews for their entities"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `(entity_type = 'event'::review_entity_type_enum AND EXISTS (SELECT 1 FROM public.events e WHERE e.id = reviews.entity_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]))) OR (entity_type = 'organization'::review_entity_type_enum AND public.is_org_member_with_role(reviews.entity_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]))`
*   **Policy:** `"Organization admins can moderate reviews for their entities"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `(entity_type = 'event'::review_entity_type_enum AND EXISTS (SELECT 1 FROM public.events e WHERE e.id = reviews.entity_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin']::TEXT[]))) OR (entity_type = 'organization'::review_entity_type_enum AND public.is_org_member_with_role(reviews.entity_id, ARRAY['owner', 'admin']::TEXT[]))`
    *   **`WITH CHECK` Clause:** (Same as `USING`)
*   **Policy:** `"Platform super admins can manage all reviews"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.saved_items`
*   **Policy:** `"Users can manage their own saved items"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `profile_id = auth.uid()`
    *   **`WITH CHECK` Clause:** `profile_id = auth.uid()`
*   **Policy:** `"Platform super admins can view all saved_items"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_platform_super_admin()`

#### `public.promo_codes`
*   **Policy:** `"Organization members can manage their promo codes"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'finance']::TEXT[])`
    *   **`WITH CHECK` Clause:** `public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'finance']::TEXT[])`
*   **Policy:** `"Restrict public select on promo_codes"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
*   **Policy:** `"Platform super admins can manage all promo_codes"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

#### `public.order_discounts`
*   **Policy:** `"Users can view discounts on their own orders"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_discounts.order_id AND o.user_id = auth.uid())`
*   **Policy:** `"Organization members can view discounts on their orders"`
    *   **Operation:** `SELECT`
    *   **`USING` Clause:** `EXISTS (SELECT 1 FROM public.orders o JOIN public.promo_codes pc ON order_discounts.promo_code_id = pc.id WHERE o.id = order_discounts.order_id AND o.organization_id = pc.organization_id AND public.is_org_member_with_role(o.organization_id, ARRAY['owner', 'admin', 'finance', 'viewer', 'editor']::TEXT[]))`
*   **Policy:** `"Restrict direct insert of order_discounts"`
    *   **Operation:** `INSERT`
    *   **`WITH CHECK` Clause:** `false`
*   **Policy:** `"Restrict direct update of order_discounts"`
    *   **Operation:** `UPDATE`
    *   **`USING` Clause:** `false`
*   **Policy:** `"Restrict direct delete of order_discounts"`
    *   **Operation:** `DELETE`
    *   **`USING` Clause:** `false`
*   **Policy:** `"Platform super admins can manage all order_discounts"`
    *   **Operation:** `ALL`
    *   **`USING` Clause:** `public.is_platform_super_admin()`
    *   **`WITH CHECK` Clause:** `public.is_platform_super_admin()`

---

## 5. Final Notes on RLS Implementation

*   **Thorough Testing:** This cannot be overstated. Test every policy with every relevant user role and operation.
*   **Backend Authorization:** RLS is a database security layer. Your application's backend API (Edge Functions, Next.js API routes) must *still* perform its own authorization checks for business logic and finer-grained control (e.g., "can this 'editor' role change the *status* of an event, or only its description?").
*   **Performance:** Complex RLS policies, especially those with many subqueries or joins, can impact query performance. Monitor query performance and optimize policies or underlying queries as needed. Use `EXPLAIN ANALYZE` to understand how RLS is affecting your queries.
*   **Clarity vs. Conciseness:** While `FOR ALL` is concise, sometimes separate policies for `SELECT`, `INSERT`, `UPDATE`, `DELETE` can be clearer if their conditions differ significantly.
*   **Iterative Refinement:** RLS policies are not static. As your application features evolve, you will need to revisit and update these policies.

This comprehensive documentation should serve as a strong reference for understanding and maintaining your platform's Row Level Security.