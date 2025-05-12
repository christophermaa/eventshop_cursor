# Architecture Migration Plan: Flexible Events & Products

**Version:** 1.0
**Date:** [Current Date]
**Author:** [Your Name/Team]

## 1. Introduction & Goals

This document outlines the plan to migrate our existing event/trip platform's database architecture to a more flexible and scalable model. The current MVP architecture, while functional for simple trips and add-ons, needs to evolve to support:

*   Diverse event types (specific trips, general events, student events, concerts, workshops).
*   Multiple ticket types and tiers per event (e.g., GA, VIP, Early Bird).
*   Complex add-on structures (event-wide, ticket-specific).
*   Sale of merchandise (event-specific and organization-wide).
*   Clear verification processes for various entitlements (base tickets, specific add-ons).

The new architecture will center around a generic **`events`** table and a versatile **`products`** table, allowing most sellable items (tickets, add-ons, merchandise) to be treated as products. We will adopt a **Hybrid Verification Approach** for add-ons.

## 2. Current Architecture (Brief Overview - For Context)

*   Assumed current tables: `profiles`, `trips` (specific to trips), `addons` (linked to trips), `orders`, `tickets` (one QR per order for base trip), `order_addons`.
*   Limitations: Inflexible for different event types, limited ticket tiering, basic add-on linking.

## 3. Proposed New Database Architecture

*(This section reiterates the detailed schema discussed previously, serving as the target state.)*

### 3.1. Core Principles:

1.  **Base "Event" Concept:** Central `events` table for common information.
2.  **Specialized Event Type Details:** Separate tables (e.g., `trip_details`) or JSONB for unique event type data.
3.  **Flexible Product Definition:** `products` table for all sellable items (tickets, add-ons, merch).
4.  **Hierarchical Add-ons:** `products.parent_product_id` for linking.
5.  **Pricing & Availability:** Managed at the `products` level.

### 3.2. Table Definitions:

## Core Principles for a Flexible Schema:

1.  **Base "Event" Concept:** Have a central table for all "Events" (whether they are trips, concerts, workshops, etc.). This table holds common information.
2.  **Specialized Event Type Details:** Use separate tables to store details unique to specific event types (e.g., `trip_details`, `concert_details`). These link back to the base `events` table.
3.  **Flexible Product/Ticket Definition:** Decouple "Tickets" from the "Event" itself. An event can have multiple "Products" or "Ticket Types" (e.g., General Admission, VIP, Early Bird, Student Ticket).
4.  **Hierarchical Add-ons:** Allow add-ons to be general to an event or specific to a particular ticket type/tier.
5.  **Pricing & Availability:** Manage pricing, quotas (total available), and availability rules (sale start/end dates) at the Product/Ticket Type level.

## Proposed Database Schema (Supabase PostgreSQL):

Let's refine and expand the previous model.

**Core Tables:**

1.  **`profiles`** (Same as before)
    *   `id` (uuid, pk, references auth.users.id)
    *   `full_name` (text)
    *   `is_admin` (boolean)
    *   `phone` (text)
    *   ... (other profile fields)

2.  **`organizations`** (Optional, but good for future growth if multiple organizers)
    *   `id` (uuid, pk)
    *   `name` (text, not null)
    *   `owner_profile_id` (uuid, fk to `profiles.id`)
    *   ... (branding, contact, payout details for the org)

3.  **`events`** (Central table for all events/trips)
    *   `id` (uuid, pk)
    *   `organization_id` (uuid, fk to `organizations.id`, nullable if self-organized)
    *   `title` (text, not null)
    *   `slug` (text, unique, for user-friendly URLs)
    *   `description` (text)
    *   `short_description` (text)
    *   `category` (text, e.g., 'trip', 'concert', 'workshop', 'student_event', 'general')
    *   `status` (text, e.g., 'draft', 'published', 'cancelled', 'completed')
    *   `start_datetime` (timestamptz)
    *   `end_datetime` (timestamptz)
    *   `timezone` (text, e.g., 'Europe/Helsinki')
    *   `location_name` (text)
    *   `location_address` (text)
    *   `location_coordinates` (geography or point type, optional)
    *   `main_image_url` (text)
    *   `is_free` (boolean, default: false)
    *   `created_at` (timestamptz)
    *   `updated_at` (timestamptz)
    *   `published_at` (timestamptz, nullable)
    *   `created_by_profile_id` (uuid, fk to `profiles.id`)

4.  **`event_specific_details`** 
    *   `trip_details`
        *   `event_id` (uuid, pk, fk to `events.id`)
        *   `destination_city` (text)
        *   `itinerary_summary` (text)
        *   `includes_transport` (boolean)
        *   `transport_details` (text)
        *   `includes_accommodation` (boolean)
        *   `accommodation_details` (text)
    *   `concert_details`
        *   `event_id` (uuid, pk, fk to `events.id`)
        *   `artist_name` (text)
        *   `genre` (text)
        *   `age_restriction` (integer)
        *   ... (other tables like `workshop_details`, `student_event_details`)

5.  **`products`** (Represents sellable items: tickets, add-ons, merchandise)
    *   `id` (uuid, pk)
    *   `event_id` (uuid, fk to `events.id`, nullable - *see note below*)
    *   `name` (text, not null)
    *   `description` (text)
    *   `type` (text, e.g., 'ticket_base', 'ticket_tier', 'addon_activity', 'addon_rental', 'merchandise')
    *   `is_standalone` (boolean, default: false) - *True if this product can be bought without a base ticket for the SAME event (e.g., merchandise). If false, usually means it's an add-on or a ticket for the event.*
    *   `parent_product_id` (uuid, fk to `products.id`, nullable) - *For hierarchical add-ons, e.g., an add-on that's only available if you buy a specific ticket tier.*
    *   `unit_price_cents` (integer, not null)
    *   `currency` (text, e.g., 'EUR', default: 'EUR')
    *   `total_quantity_available` (integer, nullable - null means unlimited or managed elsewhere)
    *   `max_per_order` (integer, nullable)
    *   `sale_start_datetime` (timestamptz, nullable)
    *   `sale_end_datetime` (timestamptz, nullable)
    *   `requires_event_ticket` (boolean, default: true for add-ons, false for base tickets) - *Indicates if this product requires the customer to also have a base ticket for the event in their cart/order.*
    *   `requires_separate_verification_qr` (boolean, default: false) - *Key for Hybrid Verification. If true, an `issued_tickets` record will be generated for this product type.*
    *   `metadata` (jsonb, for custom fields like seating section, dietary notes, etc.)

    *Note on `products.event_id`: If an add-on could theoretically be sold across multiple events (unlikely for specific activities but possible for generic merchandise), then `event_id` might be nullable, and you'd associate it at the order/cart level. For MVP, keeping `event_id` NOT NULL on products makes sense.*

6.  **`orders`** (Represents a customer's transaction)
    *   `id` (uuid, pk)
    *   `user_id` (uuid, fk to `profiles.id`)
    *   `status` (text, e.g., 'pending_payment', 'processing', 'paid', 'failed', 'cancelled', 'refunded')
    *   `total_amount_cents` (integer)
    *   `currency` (text)
    *   `stripe_checkout_session_id` (text, unique, nullable)
    *   `stripe_payment_intent_id` (text, unique, nullable)
    *   `created_at` (timestamptz)
    *   `updated_at` (timestamptz)
    *   `paid_at` (timestamptz, nullable)

7.  **`order_items`** (Line items within an order - links orders to products)
    *   `id` (uuid, pk)
    *   `order_id` (uuid, fk to `orders.id`, cascade on delete)
    *   `product_id` (uuid, fk to `products.id`)
    *   `quantity` (integer, not null)
    *   `unit_price_cents_at_purchase` (integer, not null) - *Snapshot of price at time of purchase*
    *   `total_price_cents_at_purchase` (integer, not null)
    *   `product_name_at_purchase` (text) - *Snapshot of name*
    *   `metadata` (jsonb, for attendee-specific info for THIS item, e.g., name on ticket if different from buyer)

8.  **`issued_tickets`** (Represents the actual unique, scannable "ticket" or entitlement)
    *   `id` (uuid, pk)
    *   `order_item_id` (uuid, fk to `order_items.id`, cascade on delete) - *Links to the specific line item that resulted in this ticket.*
    *   `user_id` (uuid, fk to `profiles.id`) - *Attendee (might be same as order.user_id or different if bought for someone else)*
    *   `event_id` (uuid, fk to `events.id`)
    *   `product_id` (uuid, fk to `products.id`) - *The type of ticket this is.*
    *   `qr_code_data` (text, unique, not null)
    *   `is_verified` (boolean, default: false)
    *   `verified_at` (timestamptz, nullable)
    *   `verified_by_profile_id` (uuid, fk to `profiles.id`, nullable)
    *   `attendee_name` (text, nullable - if explicitly provided for this specific ticket)
    *   `created_at` (timestamptz)

**Supporting Tables:**

9.  **`event_images`**
    *   `id` (uuid, pk)
    *   `event_id` (uuid, fk to `events.id`)
    *   `image_url` (text)
    *   `is_primary` (boolean)
    *   `caption` (text)

10. **`product_availability_rules`** (If complex rules beyond `products` table are needed)
    *   `id` (uuid, pk)
    *   `product_id` (uuid, fk to `products.id`)
    *   `rule_type` (text, e.g., 'member_only', 'student_only', 'requires_specific_product')
    *   `value` (text or jsonb)

## How this Addresses Your Requirements:

*   **Different Event Types:**
    *   The `events.category` field allows basic categorization.
    *   The `event_specific_details` (either JSONB or separate tables like `trip_details`) stores unique data for each category.
*   **Trips with Add-ons:**
    *   A "Trip" is an `event` with `category = 'trip'`. Its details are in `trip_details`.
    *   Base trip ticket is a `product` with `type = 'ticket_base'` linked to the trip's `event_id`.
    *   Add-ons (activities, rentals) are also `products` linked to the trip's `event_id`, with `type = 'addon_activity'` etc. Their `requires_event_ticket = true`.
*   **Ticket Types and Tiers:**
    *   For an event, you can create multiple `products` with `type = 'ticket_tier'`.
    *   Examples:
        *   Product 1: Name "General Admission", `event_id` = X, `type` = 'ticket_tier', `unit_price_cents` = 5000.
        *   Product 2: Name "VIP Pass", `event_id` = X, `type` = 'ticket_tier', `unit_price_cents` = 15000, `metadata` = `{"perks": ["front_row", "free_drink"]}`.
        *   Product 3: Name "Early Bird GA", `event_id` = X, `type` = 'ticket_tier', `unit_price_cents` = 4000, `sale_end_datetime` = ...
*   **Add-ons Per Event/Ticket Type:**
    *   Add-ons are `products`.
    *   To link an add-on to a specific event, set `products.event_id`.
    *   To make an add-on available *only* if a specific ticket tier is purchased, use `products.parent_product_id` to link the add-on product to the parent ticket tier product.
*   **Large/Small/Free Events:**
    *   `events.is_free = true` handles free events. For these, `products` might still exist with `unit_price_cents = 0` if you need to track "registrations" or "free tickets".
    *   Scale is handled by the database itself; this structure doesn't inherently limit event size. `products.total_quantity_available` controls capacity.

---

## 4. Add-on Mapping & Logic (Hybrid Verification Approach)

### 4.1. Definitions:

*   **Event-Wide Add-ons:** Available to anyone buying *any* base ticket for the event.
    *   `products.event_id` = Event's ID
    *   `products.parent_product_id` = `NULL`
    *   `products.requires_event_ticket` = `true`
*   **Ticket-Specific Add-ons:** Only available if a *specific* base ticket/tier is purchased.
    *   `products.event_id` = Event's ID
    *   `products.parent_product_id` = ID of the required parent ticket `product`.
    *   `products.requires_event_ticket` = `true`
*   **Standalone Add-ons/Merchandise:** Can be purchased without an event ticket (or without a specific event context).
    *   `products.event_id` = Event's ID (for event-specific merch) OR `NULL` (for org-wide merch).
    *   `products.is_standalone` = `true`.
    *   `products.requires_event_ticket` = `false`.

### 4.2. Hybrid Verification:

*   The `products.requires_separate_verification_qr` flag determines if an individual `issued_tickets` record (and thus a QR code) is generated for an `order_item` of that product.
*   **Always True for:** Base tickets (`type = 'ticket_base'`, `'ticket_tier'`).
*   **Conditionally True for Add-ons:**
    *   Set to `true` for add-ons needing distinct scannable verification (e.g., physical item collection like merchandise, high-value rentals, specific activity check-in).
    *   Set to `false` for add-ons where entitlement is implied by the main ticket or doesn't need a separate scan (e.g., "premium view," a simple meal voucher collected with main ticket scan).
*   **Admin/User Experience:**
    *   User sees all relevant QR codes in their "My Tickets" area.
    *   Admin scanning any QR code sees:
        1.  Details of the scanned `issued_ticket` and its associated `product`.
        2.  A list of ALL `order_items` (including other add-ons) from the same parent `order`, providing full context.

## 5. Migration & Implementation Steps

This will be an iterative process. **It's crucial to perform these changes in a development/staging environment first and test thoroughly.** Existing data migration will be challenging and requires careful scripting.

**Phase 0: Preparation & Planning (Before Code/Schema Changes)**

1.  **[ ] Backup Existing Database:** Absolutely critical.
2.  **[ ] Finalize New Schema Details:** Review all table definitions, column types, constraints, and especially the `product.type` enum values you'll use. Define initial values for `products.requires_separate_verification_qr` for different add-on types.
3.  **[ ] Map Existing Data:**
    *   How will existing `trips` data map to the new `events` and `trip_details` tables?
    *   How will existing `addons` data map to the new `products` table (as `type='addon_activity'` etc.)?
    *   How will existing `tickets` (from old system) map to `orders`, `order_items`, and `issued_tickets`? This is the trickiest part for live data. *For a fresh start or if few past orders, manual re-entry or simplified mapping might be feasible. For many orders, a complex script is needed.*
4.  **[ ] Identify Code Impact:** List all areas in the frontend and backend (API routes/Supabase Edge Functions) that will be affected by schema changes (data fetching, mutations, display logic).

---

**Phase 1: Database Schema Changes (AI Prompts for Supabase SQL/Migrations)**

*   **Goal:** Create the new tables and alter existing ones where necessary.
*   **Method:** Use Supabase Migrations (`supabase db diff`, `supabase migration new`, apply SQL).

1.  **[ ] Create `events` Table:**
    *   *Prompt Idea:* "Generate Supabase SQL to create the `events` table as defined in the architecture document, including columns for `id`, `organization_id` (nullable), `title`, `slug`, `description`, `short_description`, `category`, `status`, `start_datetime`, `end_datetime`, `timezone`, `location_name`, `location_address`, `main_image_url`, `is_free`, `created_at`, `updated_at`, `published_at`, `created_by_profile_id`. Include primary key, foreign keys (e.g., to `organizations`, `profiles`), indexes on `slug`, `category`, `status`, `start_datetime`."
2.  **[ ] Create Event-Specific Detail Tables (e.g., `trip_details`):**
    *   *Prompt Idea:* "Generate Supabase SQL to create the `trip_details` table. It should have `event_id` (UUID, PK, FK to `events.id` with ON DELETE CASCADE), `destination_city` (TEXT), `itinerary_summary` (TEXT), `includes_transport` (BOOLEAN), `transport_details` (TEXT), `includes_accommodation` (BOOLEAN), `accommodation_details` (TEXT). Add appropriate indexes."
    *   Repeat for other initial event-specific tables like `concert_details`, `workshop_details` if defined.
3.  **[ ] Create `products` Table:**
    *   *Prompt Idea:* "Generate Supabase SQL for the `products` table with columns: `id`, `event_id` (nullable FK to `events.id`), `name`, `description`, `type` (TEXT, e.g., 'ticket_base', 'addon_activity'), `is_standalone`, `parent_product_id` (nullable FK to `products.id`), `unit_price_cents`, `currency`, `total_quantity_available`, `max_per_order`, `sale_start_datetime`, `sale_end_datetime`, `requires_event_ticket`, `requires_separate_verification_qr`, `metadata` (JSONB). Include PK, FKs, and indexes on `event_id`, `type`, `parent_product_id`."
4.  **[ ] Modify `orders` Table:**
    *   *Prompt Idea:* "Generate Supabase SQL to ALTER the existing `orders` table. Ensure it has `user_id`, `status`, `total_amount_cents`, `currency`, `stripe_checkout_session_id`, `stripe_payment_intent_id`, `created_at`, `updated_at`, `paid_at`. Remove any direct links to old `trips` or `tickets` if they existed here, as items are now in `order_items`." (Review existing `orders` table carefully).
5.  **[ ] Create `order_items` Table:**
    *   *Prompt Idea:* "Generate Supabase SQL for the `order_items` table with columns: `id`, `order_id` (FK to `orders.id` ON DELETE CASCADE), `product_id` (FK to `products.id`), `quantity`, `unit_price_cents_at_purchase`, `total_price_cents_at_purchase`, `product_name_at_purchase`, `metadata` (JSONB). Include PK, FKs, indexes."
6.  **[ ] Create `issued_tickets` Table:**
    *   *Prompt Idea:* "Generate Supabase SQL for the `issued_tickets` table with columns: `id`, `order_item_id` (FK to `order_items.id` ON DELETE CASCADE), `user_id` (FK to `profiles.id`), `event_id` (FK to `events.id`), `product_id` (FK to `products.id`), `qr_code_data` (TEXT, UNIQUE), `is_verified`, `verified_at`, `verified_by_profile_id` (nullable FK to `profiles.id`). Include PK, FKs, unique constraint, indexes."
7.  **[ ] Create `event_images` Table:** (If not already part of an existing structure)
    *   *Prompt Idea:* "Generate Supabase SQL for `event_images` table: `id`, `event_id` (FK to `events.id`), `image_url`, `is_primary`, `caption`."
8.  **[ ] Set up RLS Policies (Initial Pass):**
    *   *Prompt Idea:* "For the new `events` table, generate initial Supabase RLS policies: Public users can SELECT published events. Authenticated users can SELECT published events. Admins (where `profiles.is_admin=true`) can perform CRUD operations."
    *   Repeat for `products` (public select, admin CRUD), `orders` (user selects own, admin selects all), `order_items` (user selects own via order, admin selects all), `issued_tickets` (user selects own, admin selects all and can UPDATE verification fields).
    *   **Comment:** RLS will need refinement as features are built. This is a starting point.

---

**Phase 2: Data Migration (Scripting - Potentially AI-Assisted for specific transformations)**

*   **Goal:** Move data from old tables to new tables. This is highly dependent on your existing data.
*   **Method:** Write SQL scripts or server-side scripts (e.g., a Node.js script using `supabase-js`).

1.  **[ ] Migrate `trips` to `events` and `trip_details`:**
    *   *Prompt Idea (Conceptual for a script):* "Write a SQL query to select data from the old `trips` table. For each row, insert into `events` (mapping fields like title, description, dates, image_url, setting `category='trip'`). Then, insert into `trip_details` using the new `events.id` and trip-specific fields from the old `trips` table."
2.  **[ ] Migrate `addons` to `products`:**
    *   *Prompt Idea (Conceptual):* "For each row in the old `addons` table, create a new row in `products`. Map name, description, price. Set `type` based on old addon category (e.g., 'addon_activity'). Link to the corresponding new `events.id` (migrated from `trips.id`). Set `requires_event_ticket=true`. Decide initial `requires_separate_verification_qr` based on addon nature."
3.  **[ ] Migrate Historical `orders`, `tickets` (old), `order_addons` to new `orders`, `order_items`, `issued_tickets`:**
    *   This is the most complex.
    *   For each old order:
        *   Create a new `orders` record (if structure changed significantly).
        *   For the base "trip ticket" in the old order:
            *   Create a "base ticket" `product` if one doesn't exist for that old trip (this might be done once per old trip type).
            *   Create an `order_items` record linking the order to this base ticket `product`.
            *   Create an `issued_tickets` record based on this `order_item`, migrating old QR data if possible or generating new.
        *   For each old `order_addons` entry:
            *   Ensure a corresponding add-on `product` exists (from step 2.2).
            *   Create an `order_items` record linking the order to this add-on `product`.
            *   If this add-on type `requires_separate_verification_qr=true`, create an `issued_tickets` record for it.
    *   **Comment:** This step might require significant manual review or simplified logic if perfect historical accuracy for complex old orders is not paramount.

---

**Phase 3: Backend API/Service Layer Modifications (AI Prompts for Next.js Route Handlers / Supabase Edge Functions)**

*   **Goal:** Update backend logic to use the new schema.

1.  **[ ] Update Event Fetching Logic:**
    *   *Prompt Idea (Next.js Route Handler):* "Modify the API route `/api/events` to fetch data from the new `events` table. It should support pagination and filtering by `category`. For events of `category='trip'`, it should also LEFT JOIN and include data from `trip_details`. Return data in a structured format."
2.  **[ ] Update Product Fetching Logic (for an event):**
    *   *Prompt Idea (Next.js Server Component / Route Handler):* "Create a function/endpoint that accepts an `eventId`. It should query the `products` table for all products where `event_id = eventId` OR (`event_id IS NULL` AND `type = 'merchandise'` AND `is_standalone = true` for general merch). Order them by type (tickets first, then add-ons). This will be used to display available tickets and add-ons on an event detail page."
3.  **[ ] Update Cart/Checkout Logic - Stripe Session Creation:**
    *   *Prompt Idea (Route Handler/Server Action):* "Refactor the Stripe Checkout session creation logic. Input will be a list of `[{ productId: string, quantity: number }]`. For each item:
        1. Fetch the `product` details (name, `unit_price_cents`) from Supabase. **CRITICAL: Never trust client-side prices.**
        2. Construct Stripe `line_items`.
        3. Before creating the session, create an `orders` record (status 'pending_payment') and `order_items` records for each cart item, storing `unit_price_cents_at_purchase`.
        4. Pass the new `orders.id` as `client_reference_id` to Stripe."
4.  **[ ] Update Stripe Webhook Handler:**
    *   *Prompt Idea (Route Handler):* "Modify the Stripe webhook handler for `checkout.session.completed`.
        1. Retrieve the `orders.id` from `client_reference_id`.
        2. Update `orders.status` to 'paid' and set `paid_at`.
        3. Iterate through the `order_items` for this order. For each `order_item`:
            a. Fetch its associated `product` details (specifically `product.type` and `product.requires_separate_verification_qr`).
            b. If the product is a base ticket OR `product.requires_separate_verification_qr` is true, generate a unique `qr_code_data` and create a new record in the `issued_tickets` table, linking it to the `order_item_id`, `user_id`, `event_id`, and `product_id`."
5.  **[ ] Update "My Tickets/Orders" Backend Logic:**
    *   *Prompt Idea (Route Handler):* "Create an API endpoint for authenticated users to fetch their orders. For each order, include its `order_items`. For each `order_item`, include details of the `product`. Also, fetch all `issued_tickets` associated with those `order_items`."
6.  **[ ] Update Admin Backend Logic (CRUD for Events, Products; Viewing Orders, Attendees, Verifying Tickets):**
    *   *Event CRUD:* Modify/create endpoints for creating/updating `events` and their associated `event_specific_details` (e.g., `trip_details`).
    *   *Product CRUD:* Endpoints for managing `products` linked to events or standalone.
    *   *Attendee List:* Endpoint to fetch users and their `order_items` / `issued_tickets` for a specific event.
    *   *Ticket Verification:* Endpoint to take `qr_code_data`, find the `issued_tickets` record, check `is_verified`, and update it if valid. Return details of the ticket and associated order/attendee.

---

**Phase 4: Frontend Modifications (AI Prompts for React Components)**

*   **Goal:** Update UI components to reflect new data structures and backend APIs.

1.  **[ ] Update Event List & Detail Pages:**
    *   Modify components to fetch and display data from the new event fetching API.
    *   Conditionally render different detail sections based on `event.category` (e.g., show trip itinerary if `category='trip'`).
    *   On event detail page, display available `products` (tickets and add-ons) fetched from the new product API, categorized appropriately.
2.  **[ ] Update Cart & Checkout UI:**
    *   Cart logic now adds `productId` and quantity.
    *   Checkout UI passes this structured cart to the backend.
3.  **[ ] Update "My Tickets/Orders" UI:**
    *   Display orders, with each order showing its `order_items` (base tickets, add-ons).
    *   For items that have an `issued_tickets` record, display the QR code. Clearly label what each QR code is for if multiple exist (e.g., "Main Entry - Event X", "Ski Rental Voucher - Event X").
4.  **[ ] Update Admin UI:**
    *   Forms for creating/editing generic `events` and then adding event-specific details.
    *   Interface for managing `products` (defining ticket tiers, add-ons, merchandise, prices, quantities, `requires_separate_verification_qr` flag).
    *   Updated attendee lists showing all purchased items.
    *   Updated QR scanning interface to display richer context from the scanned `issued_ticket` and its parent order.

---

**Phase 5: Testing & Refinement**

1.  **[ ] Thorough End-to-End Testing:** Test all user flows: event creation, product definition, public browsing, purchasing various combinations of tickets/add-ons, "My Tickets" view, QR code generation, admin views, ticket verification for different product types.
2.  **[ ] Data Integrity Checks:** Verify migrated data.
3.  **[ ] Performance Review:** Check query performance, especially for fetching events and products. Optimize with indexes or Supabase Views if needed.
4.  **[ ] RLS Policy Review:** Test RLS policies rigorously for all user roles.

## 6. Rollback Plan (Brief)

*   In case of critical failure during migration in production (not development/staging):
    1.  Restore database from backup taken before migration.
    2.  Revert codebase to pre-migration commit.
    3.  Analyze failure, fix, and reschedule migration.
*   **Key is thorough testing in staging to minimize production risks.**

## 7. Open Questions/Future Considerations

*   How will product variations (e.g., T-shirt sizes/colors) be handled within the `products` table? (Metadata vs. separate `product_variants` table). *Initial: Keep simple, maybe use metadata. Defer `product_variants`.*
*   Detailed UI for managing `products.parent_product_id` relationships in admin.
*   Advanced pricing rules (discounts, coupons) - deferred.

This detailed plan provides a roadmap for the migration. Each step, especially within Phases 1, 3, and 4, can be broken down further into smaller, AI-promptable tasks for specific files or functions. Good luck!