# Feature Development Plan: Booking, Cart & Checkout Core

**Feature Module:** `features/booking/`
**Platform:** Event & Trip Marketplace
**Based on Schema:** v2.4.0 (with RLS, Functions, Triggers)
**Plan Version:** 4.0 (Comprehensive Merge)
**Date:** 2025-05-31

## 1. Feature Overview & Goals

This document details the architecture, design decisions, data flow, and step-by-step development plan for the **Booking, Cart, and Checkout** feature. This is a cornerstone of the platform, enabling users to select event tickets, trip packages, associated add-ons, provide necessary participant information, and securely complete their purchases.

**Key Goals for this Feature:**

*   **Intuitive Product Configuration:** Allow users to easily select base products (tickets/trips) and configure them with relevant tiers and add-ons, especially catering to group bookings where each "ticket instance" can be customized.
*   **Per-Ticket Customization:** Users can configure add-ons and (eventually) custom forms for each individual ticket within a single order, catering to group travel needs.
*   **Persistent & Synced Cart:** Implement a shopping cart that persists locally for anonymous users and syncs with a backend `user_carts` table for logged-in users, ensuring a seamless experience across devices and sessions. User cart state will be persisted on the backend for logged-in users (`user_carts` & `user_cart_items` tables) and locally for anonymous users, with mechanisms to sync/merge.
*   **Comprehensive Attendee Data Collection:** Facilitate the collection of custom participant data as defined by event organizers, using dynamic forms presented clearly to the user.
*   **Clear & Secure Checkout Flow:** Guide users through a multi-step checkout process (Attendee Details -> Order Review -> Payment -> Confirmation) that is mobile-first, transparent about costs (including VAT), and secure. A multi-step process for checkout (Attendee Details -> Review Order -> Payment -> Confirmation) optimized for mobile.
*   **Robust Server-Side Validation & Authority:** Ensure all business rules (pricing, availability, promo codes, add-on dependencies) are validated on the server before any payment is processed or order created. All pricing, availability, promo code validation, and rule enforcement (like add-on dependencies) are definitively handled server-side in Edge Functions.
*   **Reliable Stripe Integration:** Utilize Stripe Payment Intents for secure payment processing and webhooks for asynchronous order confirmation and ticket issuance.
*   **EU VAT Compliance:** Display prices inclusively and provide a VAT breakdown before final payment. Prices are generally inclusive of VAT. A VAT breakdown (based on a fixed percentage for MVP) will be shown before final payment.
*   **Mobile-First UX:** Design for mobile-first UX while ensuring web responsiveness.
*   **Automated Ticket Issuance:** Automate ticket issuance upon successful payment confirmation.

**Guiding Principles for this Module:**

*   **Per-Ticket Customization:** Users can configure add-ons and (eventually) custom forms for each individual ticket within a single order, catering to group travel needs.
*   **Persistent Cart:** User cart state will be persisted on the backend for logged-in users (user_carts & user_cart_items tables) and locally for anonymous users, with mechanisms to sync/merge.
*   **Clear UX Flow:** A multi-step process for checkout (Attendee Details -> Review Order -> Payment -> Confirmation) optimized for mobile.
*   **Server-Side Authority:** All pricing, availability, promo code validation, and rule enforcement (like add-on dependencies) are definitively handled server-side in Edge Functions.
*   **EU VAT Compliance:** Prices are generally inclusive of VAT. A VAT breakdown (based on a fixed percentage for MVP) will be shown before final payment.

## 2. Core User Flow & UX Considerations

The user flow is designed to be clear and manageable, especially for mobile users and group bookings. This is presented from a mobile-first perspective:

1.  **Product Discovery & Configuration (on Event Detail Screen):**
    *   User views an event/trip.
    *   User selects a base event/trip product (e.g., "Standard Trip Package").
    *   If booking for multiple people, user specifies quantity/number of travelers (e.g., 2 travelers).
    *   For *each* traveler/ticket instance, a **Product Configuration Flow** is initiated (e.g., within a multi-step modal, series of dialogs, or mobile stepper/tabs for each "Attendee X of Y"):
        *   **(Stepper/Tab Step 1 / Step A: Assign Attendee Name):** User assigns a name (e.g., "Traveler 1 - John Doe", "Traveler 2 - Jane Doe", defaults to "Attendee 1"). Stored with the `ClientCartItem` being configured.
        *   **(Stepper/Tab Step 2 / Step B: Select Ticket Tier - If Applicable):** If the base product has defined tiers (e.g., "Standard," "Comfort+"), user selects one for this specific traveler. The selected tier's `product_id` effectively becomes the `base_product_id` for this specific `ClientCartItem`.
        *   **(Stepper/Tab Step 3 / Step C: Select Add-ons):** UI displays add-ons relevant to the selected event AND the chosen base product/tier (respecting `products.parent_product_id` and `products.requires_event_ticket`). User selects desired add-ons and quantities for *this specific traveler's ticket instance*. These form the `List<ClientSelectedAddon>` for the `ClientCartItem`.
    *   After configuring for all travelers, user clicks "Add All [X] Tickets to Cart". This dispatches multiple `AddItemToCart` events to `CartBloc`.
    *   *Decision:* Full custom form filling for `participant_custom_field_definitions` is deferred to a dedicated "Attendee Details Screen" during the main checkout phase to keep this initial "add to cart" flow quicker and more focused.

2.  **Shopping Cart Screen (`cart_screen.dart`):**
    *   Displays all configured "ticket instances" (`ClientCartItem`). Each item shows:
        *   Base product/tier name & price.
        *   Assigned attendee name.
        *   List of its selected add-ons (name, quantity, price).
    *   Allows editing the configuration of any item (re-opens Product Configuration Flow pre-filled for that `ClientCartItem`).
    *   Allows item removal.
    *   Input for `promo_code` application (uses `CartBloc.ApplyPromoCode`).
    *   Displays estimated subtotal, discount (if code applied), estimated tax, and estimated grand total.
    *   "Proceed to Checkout" button (requires login if not already).

3.  **Checkout Step 1: Attendee Details (`attendee_details_main_screen.dart` or `attendee_details_screen.dart`):**
    *   Triggered after "Proceed to Checkout". User must be authenticated.
    *   **UX:** A mobile-friendly Stepper or Tabbed UI, with one step/tab per `ClientCartItem` (e.g., "Details for Attendee: John (Ticket 1 of 2)", then "Details for Attendee: Jane (Ticket 2 of 2)").
    *   For each ticket instance/attendee (`ClientCartItem`):
        *   Display/Confirm/edit `attendeeName`.
        *   Dynamically render all required custom forms based on `participant_custom_field_definitions` applicable to its specific `baseProductId` and selected `addonProductIds`. (Fetched via `BookingRepository`).
        *   Validate inputs; store in `CheckoutBloc.state.collectedCustomFormData` keyed by `ClientCartItem.id`.
    *   All required fields for all attendees must be validated and filled to proceed.
    *   "Continue to Review Order" button (enabled when all required fields for all tickets are valid).

4.  **Checkout Step 2: Review Order (`review_order_screen.dart`):**
    *   Comprehensive summary:
        *   Each `ClientCartItem`: base product, add-ons, attendee name. Quick link to view/edit its custom field data (navigates back to the relevant step in Attendee Details).
        *   Subtotal.
        *   Applied Promo Code (name/string). Actual discount amount (now confirmed by server if pre-checked, or will be by `/create-payment-intent`).
        *   **VAT Breakdown:** Display "Prices include VAT ([Fixed X]%)". Line item "VAT ([Fixed X]%): €Y.YY" (calculated server-side based on items marked `is_taxable` with the platform's fixed EU VAT rate for MVP).
        *   Grand Total.
    *   Billing address section (pre-filled from `profiles.address_primary`, editable).
    *   "Proceed to Payment" button.

5.  **Checkout Step 3: Payment (`payment_screen.dart`):**
    *   App calls backend (`/create-payment-intent`) with all cart details, attendee form data, promo code ID, and billing address.
    *   Backend performs final validation (product availability, active status, sale dates, prices, add-on eligibility, promo code applicability), creates pending `orders` record and associated `order_items` (snapshotting price, name, type, attendee info), `participant_custom_field_values`, and `order_discounts`. Creates Stripe PaymentIntent.
    *   Backend returns Stripe `client_secret`, final `order_id`, and final calculated amounts (total, tax, discount).
    *   UI displays final confirmed amounts. User enters card details via Stripe Elements (`flutter_stripe`'s `CardField` or `PaymentSheet`).
    *   User confirms payment (e.g., `Stripe.instance.confirmPayment(...)`).

6.  **Order Confirmation (`order_confirmation_screen.dart`):**
    *   Frontend handles Stripe payment confirmation result.
    *   On success: Display "Order Confirmed!", order ID, brief summary. Link to "My Orders". Inform user tickets are being generated and will be available in "My Tickets" (due to asynchronous webhook processing).
    *   On failure: Display error message, allow retry.

7.  **Backend Asynchronous Processing (`/stripe-webhooks` Edge Function):**
    *   `payment_intent.succeeded`: Verify webhook. Update `orders.status` to `paid`, `paid_at`. Store Stripe transaction details (payment_intent_id, charge_id, receipt_url, payment_method_details_json). Trigger `issued_tickets` creation logic.
    *   `payment_intent.payment_failed`: Update `orders.status` to `failed`.
    *   **Ticket Issuance Logic:** For each `order_item` in the paid order:
        *   Fetch its `product` to check `product.requires_separate_verification_qr`.
        *   If true OR `product.type` is `ticket_base` or `ticket_tier`:
            *   For `order_item.quantity` (usually 1 for these configured items): Generate unique `qr_code_data`. Create `issued_tickets` record, linking to `order_item_id`, buyer's `user_id` (or specific attendee if possible to link), `event_id`, `product_id`. Use `attendee_name_override` from `order_items.attendee_information`.

## 3. Key Product, Add-on, and Data Relationships

### 3.1. Relationship between `user_cart_items` and `order_items`:

They are distinct.

*   **`user_cart_items`**: Represents the user's current shopping cart contents before an order is placed. It's ephemeral in the sense that it changes frequently.
*   **`order_items`**: Represents the actual line items of a confirmed order after payment processing is initiated. This is a historical record of what was purchased at what price.

**Workflow**: When the user proceeds to create a payment intent (checkout), the contents of `user_cart_items` (for the current user/cart) are used to populate new `order_items` records within a new `orders` record. The `user_cart` might be cleared after successful order placement or kept for reference.

### 3.2. Handling "Per-Ticket Instance" Data in `user_cart_items` (Option B Logic):

If `ConfigurableTicketItem` was our client-side model, and we're moving to a relational `user_cart_items`, this is how we represent multiple instances of the same base product but with different add-ons/forms if a user buys, say, 2 "Adult Base Tickets" and configures them differently:

*   **Solution for `user_cart_items`**: Each row in `user_cart_items` should represent one uniquely configured ticket instance.
    *   So, if a user buys 2 "Adult Base Tickets" and customizes them differently, there will be two rows in `user_cart_items` for that `profile_id` and `cart_id`, both pointing to the same `base_product_id` but having different `selected_addons_json` or `custom_form_data_json`.
    *   The `quantity` column in `user_cart_items` for such items would typically be **1**.
    *   The concept of "quantity of a base product" is then derived by counting how many `user_cart_items` rows exist for that `base_product_id` within the user's active cart.
*   This makes each `user_cart_items` row directly map to a potential `ConfigurableTicketItem` (or `ClientCartItem`) on the client.

### 3.3. Clarifying Add-on Handling in Cart & Product Relationships:

*   **`user_cart_items.selected_addons_json` storing `List<{productId: UUID, quantity: int}>`**:
    *   This is the best approach for `user_cart_items`. It keeps the cart item itself lightweight.
    *   The actual details of the add-on (name, price, description) are fetched from the `products` table when displaying the cart or calculating totals. This ensures that if an add-on's price or name changes before checkout, the cart reflects the most current information.
    *   The price is then "snapshotted" into `order_items` upon actual order creation.

*   **`products.requires_event_ticket` (BOOLEAN)**:
    *   **Purpose**: This flag on an add-on product determines if it can only be purchased in conjunction with a base ticket for the same event.
    *   **Logic**:
        *   If `TRUE` (most common for activity/service add-ons): The UI should only allow adding this product if a base ticket for `products.event_id` is already in the cart or being configured as part of the same "ticket instance". The backend (`/create-payment-intent`) MUST validate this rule.
        *   If `FALSE` (e.g., for event-specific merchandise that can be bought separately, or org-wide merchandise where `event_id` is NULL): This product can be added to the cart independently.

*   **`products.parent_product_id` (UUID, FK to `products.id`)**:
    *   **Purpose**: This flag creates a hierarchy, making an add-on available only if a specific parent product (typically a specific ticket tier) is selected.
    *   **Logic**:
        *   If `NULL`: The add-on is "event-wide" (or org-wide if `event_id` is also NULL). If `requires_event_ticket` is true, it can be added with any base ticket for that event.
        *   If `NOT NULL` (points to another `products.id` which is a `ticket_tier` or `ticket_base`): This add-on should only be presented/selectable IF the user has selected that specific `parent_product_id` as their base ticket or tier for the current "ticket instance" they are configuring.
        *   **Example**: A "VIP Lounge Access" add-on would have `parent_product_id` pointing to the "VIP Ticket" product. It wouldn't show up as an option if the user selected a "General Admission Ticket."

### 3.4. Cleanest Approach & Scalability (Integrating with `user_cart_items`):

The `user_cart_items` structure with `base_product_id` and `selected_addons_json` (containing `productId` and `quantity` for add-ons) is excellent. Here's how it all ties together:

1.  **Adding to Cart (Product Configuration Flow):**
    *   User selects a `base_product_id` (e.g., "Lapland Winter Trip - Standard Ticket").
    *   The UI then fetches and displays potential add-on products by querying `products` where:
        *   `products.event_id` matches the event of the `base_product_id`.
        *   `products.type` indicates it's an add-on.
        *   `products.is_active` is true.
        *   AND (`products.parent_product_id` IS NULL OR `products.parent_product_id` = selected `base_product_id` (or selected tier's product ID)).
    *   User selects desired add-ons from this filtered list.
    *   A single `user_cart_items` row is created (or `ClientCartItem` in Flutter state) with:
        *   `base_product_id`: The ID of the main ticket.
        *   `selected_addons_json`: `[{ "productId": "addon1_uuid", "quantity": 1 }, { "productId": "addon2_uuid", "quantity": 2 }]`

2.  **Cart Display & Totals:**
    *   When displaying the cart, for each `user_cart_items` row:
        *   Fetch the `products` record for `base_product_id`.
        *   Iterate through `selected_addons_json`. For each entry, fetch the `products` record for `addon_product_id`.
        *   Sum up prices to calculate totals.

3.  **Checkout (`/create-payment-intent`):**
    *   The backend receives the cart structure.
    *   For each cart item:
        *   It re-fetches the `base_product_id` from the database.
        *   It re-fetches each `addon_product_id` from `selected_addons_json`.
        *   It re-validates all rules:
            *   `is_active`, sale dates.
            *   `requires_event_ticket` (is there a base ticket for the event?).
            *   `parent_product_id` (if add-on has a parent, is that parent the `base_product_id` of this cart item?).
            *   Availability/quantity.
        *   This server-side validation is crucial.

This approach is:
*   **Clean**: `user_cart_items` clearly separates the main purchased item from its associated add-ons, while `selected_addons_json` keeps the add-on list itself concise within the cart item.
*   **Robust**: Server-side re-validation ensures all product relationship rules are enforced.
*   **Scalable**: Handles complex scenarios where different base tickets/tiers unlock different sets of add-ons. Fetching product details on demand keeps cart data relatively light and current.

## 4. Data Structures & State Management

### 4.1. Database Tables for Persistent Cart

*   **`user_carts`**:
    *   `id` (UUID, PK, default: `uuid_generate_v4()`)
    *   `profile_id` (UUID, FK to `profiles.id`, nullable)
    *   `session_id` (TEXT, nullable, indexed) - For future anonymous cart persistence. For MVP, focus on `profile_id`.
    *   `status` (TEXT, default: `'active'`, not null, e.g., `'active'`, `'merged'`, `'abandoned'`)
    *   `applied_promo_code_id` (UUID, nullable, FK to `promo_codes.id`)
    *   `created_at` (TIMESTAMPTZ, default: `now()`, not null)
    *   `updated_at` (TIMESTAMPTZ, default: `now()`, not null)
    *   **RLS**: User can CRUD their own active cart (`profile_id = auth.uid()` AND `status = 'active'`).
    *   **Reasoning**: Stores the header for a user's active cart. A single active cart per logged-in user. `profile_id` links it to logged-in users.

*   **`user_cart_items`**:
    *   `id` (UUID, PK, default: `uuid_generate_v4()`) - Unique ID for this cart item instance.
    *   `cart_id` (UUID, FK to `user_carts.id` ON DELETE CASCADE, not null)
    *   `base_product_id` (UUID, FK to `products.id`, not null) - The main ticket/product being configured.
    *   `quantity` (INTEGER, default: 1, not null) - This will **always be 1** for ConfigurableTicketItem logic, as each row represents one unique configuration.
    *   `attendee_name` (TEXT, nullable) - Name assigned by the booker to this specific ticket instance.
    *   `selected_addons_json` (JSONB, nullable)
        *   Structure: `List<{"productId": "addon_uuid", "quantity": 1}>`. Stores only IDs and quantities. Full add-on details (name, price) are fetched from the `products` table for display.
    *   `custom_form_data_json` (JSONB, nullable)
        *   Structure: `Map<String (customFieldDefId), dynamic (value)>`. Initially empty, populated during checkout. (Could also store basic fields part of initial product config if any).
    *   `unit_price_at_add_cents` (INTEGER, nullable) - Snapshot of `base_product_id` price when added.
    *   `added_at` (TIMESTAMPTZ, default: `now()`, not null)
    *   **RLS**: User can CRUD items belonging to their own active cart.
    *   **Reasoning for Relational Cart**: This structure (Option B from previous discussion) is chosen for better server-side queryability (e.g., analytics on popular add-ons in carts), easier data management if individual cart items need to be updated server-side, and aligns well with the `order_items` structure for a smoother transition during checkout. Storing only IDs for add-ons in `selected_addons_json` keeps the cart data light and ensures displayed add-on details are current until checkout. Each row is a uniquely configured ticket instance. Storing add-on/custom form data as JSONB here balances relational structure with flexibility for varied selections per item.

### 4.2. Flutter Client-Side Models (`features/booking/data/models/`)

*   **`ClientCartItem`**: Mirrors `user_cart_items` but enriched with resolved names/prices for display. Represents one uniquely configured ticket instance within the cart.
    *   `id`: `user_cart_items.id` (from DB) or client-generated UUID before sync.
    *   `cartId`: `user_carts.id`.
    *   `baseProductId`: UUID of the main `products` table entry (ticket/tier).
    *   `baseProductName`: String, fetched from `products`.
    *   `baseProductPriceCents`: Integer, fetched from `products`.
    *   `attendeeName`: String, nullable.
    *   `selectedAddons`: `List<ClientSelectedAddon>`.
    *   `customFormData`: `Map<String (customFieldDefId), dynamic (value)>`.
    *   `quantity`: Integer, always 1 for this model, as each represents one configured instance.

*   **`ClientSelectedAddon`**:
    *   `productId`: UUID of the add-on `products` table entry.
    *   `productName`: String, fetched from `products`.
    *   `productPriceCents`: Integer, fetched from `products`.
    *   `quantity`: Integer.

*   **`ClientCart`**:
    *   `id`: `user_carts.id` (from DB) or client-generated UUID before sync.
    *   `items`: `List<ClientCartItem>`.
    *   `appliedPromoCodeId`: Nullable UUID.
    *   `appliedPromoCodeString`: Nullable String.
    *   `profileId`: Nullable UUID (useful for client-side logic if needed).

*   **(Other models may include):** `PaymentIntentRequestModel`, `PaymentIntentResponseModel`, `CustomFieldValueModel`, `OrderSummaryModel`.

### 4.3. Flutter BLoCs (`features/booking/presentation/bloc/`)

*   **`CartBloc`**:
    *   **State:** `CartState(currentCart: ClientCart?, status: CartStatusEnum, displaySubtotalCents, displayDiscountAmountCents, displayTaxAmountCents, displayGrandTotalCents)`.
        *   `CartStatusEnum`: `CartInitial, CartLoading, CartLoaded, CartSyncing, CartError`.
    *   **Events:** `LoadCart()`, `AddConfiguredItemToCart(ClientCartItem item)`, `UpdateConfiguredItemInCart(ClientCartItem item)`, `RemoveItemFromCart(String cartItemId)`, `ApplyPromoCode(String promoCodeString)`, `RemovePromoCode()`, `ClearCart()`.
    *   **Responsibilities/Logic:**
        *   Manages `currentCart` state.
        *   For display, fetches full product details for `baseProductId` and each `addonProductId` to populate `ClientCartItem` and `ClientSelectedAddon` with names/prices (likely via `BookingRepository`).
        *   Calculates display totals (client-side estimation before server confirmation).
        *   Handles local `shared_preferences` caching for anonymous carts and quick local cache for logged-in users.
        *   Triggers server sync via `BookingRepository` for cart modifications (add, update, remove, apply/remove promo, clear).
        *   `LoadCart`: Fetch from server if logged in. Update `shared_preferences`.
        *   Cart modification events: Optimistically update BLoC state, call repository to sync with backend, then update local cache on success. Rollback on failure.

*   **`CheckoutBloc`**:
    *   **State:** `CheckoutState(currentStepEnum, clientCart: ClientCart, collectedCustomFormData: Map<String cartItemId, Map<String customFieldDefId, dynamic value>>, paymentStatusEnum, orderId, clientSecret, finalAmountsFromServer: {total, tax, discount})`.
    *   **Events:** `InitializeCheckout(ClientCart cart)`, `SubmitAttendeeDetails(Map<String, Map<String, dynamic>> formsData)`, `ProceedToReview()`, `ProceedToPayment()`, `CreatePaymentIntentAndPay(billingAddress)`, `ConfirmStripePayment()`.
    *   **Responsibilities/Logic:**
        *   Guides user through checkout steps (Attendee Details, Review, Payment).
        *   Manages collection and validation of `participant_custom_field_values` (custom form data).
        *   Orchestrates `/create-payment-intent` call via `BookingRepository`.
        *   Handles Stripe payment confirmation flow.

*   **`TicketConfigCubit` / `TicketConfigBloc` (for Product Configuration Flow)**:
    *   **State**: `TicketConfigState(currentAttendeeIndex, totalAttendees, currentConfigStep, ClientCartItem currentTicketConfig, List<ClientCartItem> allConfiguredTickets)`.
    *   **Responsibilities**: Manages the state of the multi-traveler, multi-step configuration flow (attendee name, tier selection, add-on selection) for each individual ticket instance before it's added to the main cart.

## 5. Detailed Development Phases & Tasks

**Overall Estimated Time:** 6-8 Weeks

**Phase 1: Cart Core & Persistent Relational Cart (Est. 2.5-3.5 Weeks)**

*   **Sub-Module 1.1: Database Schema for `user_carts` & `user_cart_items` (New)**
    *   Task 1 (DB Migration): Implement new tables for persistent cart storage as defined in section 4.1, including columns, PKs, FKs, defaults, and RLS policies.
        *   `user_carts` table.
        *   `user_cart_items` table.
    *   Reasoning for Relational Cart: This structure is chosen for better server-side queryability, easier data management, and alignment with `order_items` structure. Storing only IDs for add-ons in `selected_addons_json` keeps cart data light.

*   **Sub-Module 1.2: Cart State Management (`CartBloc`) & Data Structures (Flutter)**
    *   Task 1 (Flutter Models): Define `ClientCartItem`, `ClientSelectedAddon`, `ClientCart` as specified in section 4.2.
    *   Task 2 (BLoC): Define `CartState` (to hold `ClientCart? currentCart`, calculated `displaySubtotal`, `displayDiscountAmount`, `displayTaxAmount`, `displayGrandTotal`) and `CartStatusEnum` (`CartInitial, CartLoading, CartLoaded, CartSyncing, CartError`).
    *   Task 3 (BLoC): Define `CartEvents`: `LoadCart()`, `AddConfiguredItemToCart(ClientCartItem item)`, `UpdateConfiguredItemInCart(ClientCartItem item)`, `RemoveItemFromCart(String cartItemId)`, `ApplyPromoCode(String promoCodeString)`, `RemovePromoCode()`, `ClearCart()`.
    *   Task 4 (BLoC): Implement `CartBloc` core logic:
        *   Manages `currentCart` state.
        *   For display, orchestrates fetching full product details for `baseProductId` and each `addonProductId` (via `BookingRepository`) to populate `ClientCartItem` and `ClientSelectedAddon` with names/prices.
        *   Calculates display totals (client-side estimation).

*   **Sub-Module 1.3: Cart Persistence & Repository (`BookingRepository` & Edge Functions)**
    *   Task 1 (Backend - Edge Functions):
        *   Create `/get-user-cart`: Fetches active cart for `auth.uid()` from `user_carts` and `user_cart_items`, reconstructs and returns `ClientCart`-like structure.
        *   Create `/sync-user-cart` (or individual functions for add/update/remove): Accepts client cart data, performs necessary validations (e.g., product existence, basic price check if desired), and upserts/modifies `user_carts` and `user_cart_items` records. This could be a single comprehensive function or broken down.
            *   For `addItemToUserCartOnServer`: This would create a `user_cart_items` record.
            *   For `applyPromoCodeToUserCartOnServer`: This would update `user_carts.applied_promo_code_id`.
    *   Task 2 (Flutter - Repository): Implement `BookingRepository` methods:
        *   `Future<ClientCart?> getActiveUserCartFromServer()`
        *   `Future<ClientCartItem> addItemToUserCartOnServer(baseProductId, attendeeName, List<{productId, quantity}> selectedAddons)` (returns the created `user_cart_items` record mapped to `ClientCartItem`).
        *   `Future<ClientCartItem> updateItemOnServer(ClientCartItem item)`
        *   `Future<void> removeItemFromUserCartOnServer(String cartItemId)`
        *   `Future<ClientCart?> applyPromoCodeToUserCartOnServer(String cartId, String promoCodeString)` (server validates code minimally, returns updated cart with `appliedPromoCodeId`).
        *   `Future<void> clearUserCartOnServer(String cartId)`.
    *   Task 3 (BLoC Integration & Local Cache):
        *   Integrate `BookingRepository` calls into `CartBloc` for all cart modification events and `LoadCart`.
        *   `LoadCart`: Fetch from server if logged in. Update `shared_preferences` as a quick local cache for UI responsiveness and basic anonymous cart persistence.
        *   Cart modification events: Optimistically update BLoC state, call repository to sync with backend. On success, update local cache. On failure, revert BLoC state and show error.
    *   Task 4 (UI Prompt): Implement "Login to save your cart across devices." logic and UI elements. Handle merging local anonymous cart with server cart upon login if applicable.

**Phase 2: Product Configuration & Adding to Cart (Est. 1.5-2.5 Weeks)**

*   **Sub-Module 2.1: UI for Configuring a `ClientCartItem` (Per-Ticket Customization)**
    *   Task 1 (UI/BLoC - Event Detail Screen / Product Config Flow): When user intends to book a base product and specifies number of travelers (e.g., 2):
        *   Initiate a configuration flow for each traveler using `TicketConfigCubit` or similar.
        *   UI Flow (Mobile Stepper/Tabs for each "Attendee X of Y"):
            *   Step 1: Assign Attendee Name: Input for "Attendee Name" (e.g., "John Doe", defaults to "Attendee 1"). Stored with the `ClientCartItem` being configured.
            *   Step 2: Select Ticket Tier (if applicable): If the chosen `base_product_id` has ticket_tier options, allow selection. The selected tier's `product_id` effectively becomes the `base_product_id` for this specific `ClientCartItem`.
            *   Step 3: Select Add-ons:
                *   Fetch and display available products (`type` addon_..., `is_active`, within sale dates) where:
                    *   `event_id` matches the current event.
                    *   AND (`parent_product_id` IS NULL OR `parent_product_id` = selected base/tier `product_id`). This ensures only relevant add-ons for the chosen ticket are shown.
                    *   Respect `products.requires_event_ticket`.
                *   Allow selection and quantity for each add-on. These form the `List<ClientSelectedAddon>` (initially just with IDs and quantities) for the `ClientCartItem` being configured.
    *   Task 2 (State): Implement and manage the state of this multi-traveler, multi-step configuration flow (e.g., using `TicketConfigCubit` or local widget state).
    *   Task 3 (Action): "Confirm Configuration for Attendee X" action saves one `ClientCartItem` (locally in `TicketConfigCubit` state). After all attendees are configured, an "Add All [X] Tickets to Cart" button dispatches multiple `AddConfiguredItemToCart` events to `CartBloc` with the fully configured `ClientCartItem`s.
    *   *Decision Point Reminder*: Custom form filling (`participant_custom_field_definitions`) is deferred to the dedicated "Attendee Details Screen" in the checkout phase to keep this initial configuration focused and faster.

*   **Sub-Module 2.2: Cart Screen UI Enhancements (`cart_screen.dart`)**
    *   Task 1 (UI): Display each `ClientCartItem` in the `CartScreen`: base product/tier name & price, assigned attendee name, list of selected add-ons with their names, quantities & prices (fetched on demand by `CartBloc`).
    *   Task 2 (UI): "Edit Configuration" button per item: Re-opens the configuration UI (Sub-Module 2.1) pre-filled for that `ClientCartItem`.
    *   Task 3 (UI): "Remove" button per item, calling `CartBloc.RemoveItemFromCart`.
    *   Task 4 (UI): Promo code input field and "Apply" button, using `CartBloc.ApplyPromoCode`. Display applied promo code and discount. Allow promo code removal.

**Phase 3: Checkout Flow - Attendee Details & Order Review (Est. 2-2.5 Weeks)**

*   Context: User proceeds from Cart Screen. Requires authentication.
*   **Sub-Module 3.1: Attendee Details Screen (`attendee_details_screen.dart`)**
    *   Task 1 (BLoC): Initialize `CheckoutBloc` with `ClientCart` from `CartBloc`.
        *   `CheckoutState` holds cart items and `Map<String cartItemId, Map<String customFieldDefId, dynamic> collectedCustomFormData>`.
    *   Task 2 (Data Fetching): `BookingRepository` method to fetch all `participant_custom_field_definitions` relevant to all `base_product_id` and selected `addon_product_ids` present in the `ClientCartItems`.
    *   Task 3 (UI - Stepper/Tabbed Flow per Cart Item "Ticket"):
        *   Navigation: "Attendee Details (Ticket X of Y)". User navigates through each ticket instance.
        *   For each `ClientCartItem`:
            *   Display/Confirm/Edit `attendeeName`.
            *   Dynamically render forms based on its specific `participant_custom_field_definitions` (for its base product and selected add-ons) using a `DynamicFormFieldRendererWidget`.
            *   Validate inputs; store in `CheckoutBloc.state.collectedCustomFormData` keyed by `ClientCartItem.id`.
    *   Task 4 (Navigation): "Continue to Review Order" button (enabled when all required fields for all tickets are valid).

*   **Sub-Module 3.2: Review Order Screen (`review_order_screen.dart`)**
    *   Task 1 (UI): Comprehensive summary:
        *   Each `ClientCartItem`: base product, add-ons, attendee name. Quick link to view/edit its custom field data (navigates back to the relevant step in Attendee Details).
        *   Subtotal.
        *   Applied Promo Code (name/string) and confirmed discount amount.
        *   VAT Breakdown: Display "Prices include VAT ([Fixed X]%)". Line item "VAT ([Fixed X]%): €Y.YY" (calculated based on items marked `is_taxable` with the platform's fixed EU VAT rate for MVP; actual calculation confirmed by backend in next step).
        *   Grand Total.
    *   Task 2 (UI): Billing address section (pre-fill from profile if available, editable).
    *   Task 3 (Navigation): "Proceed to Payment" button.

**Phase 4: Payment & Confirmation (Est. 1.5-2 Weeks)**

*   **Sub-Module 4.1: Backend - `/create-payment-intent` Edge Function**
    *   Task 1 (Edge Function - Implementation):
        *   Input: `List<ClientCartItemPayload>` (derived from `CheckoutBloc` state - includes `baseProductId`, `attendeeName`, `List<{productId, quantity}> selectedAddons`, `Map<customFieldDefId, value> customFormData`), `promoCodeIdIfApplied`, `billingAddress`.
        *   Server-Side Validation & Calculation:
            *   Re-fetch and re-validate product availability, active status, sale dates, prices from DB.
            *   Re-validate add-on eligibility (parent product, requires ticket) based on DB truth.
            *   If `promoCodeIdIfApplied`, fetch `promo_codes` record, validate applicability (organization, event, products, usage limits, dates, min order value), calculate actual discount amount.
            *   Calculate tax for each taxable item based on fixed VAT rate and `products.is_taxable`.
            *   Calculate final total.
        *   Database Writes (within a Transaction):
            *   Create `orders` record (status = `'pending_payment'`, link `order_group_id` if applicable, store calculated amounts: subtotal, discount, tax, total, billing address, `profile_id`).
            *   If promo code applied, create `order_discounts` record linking to `orders.id` and `promo_codes.id`.
            *   For each `ClientCartItemPayload`:
                *   Create `order_items` for base product (snapshotting `product_id`, price, name, type). Store `attendeeName` in `order_items.attendee_information` (JSONB or dedicated column).
                *   Create `order_items` for each selected add-on (snapshotting `product_id`, price, name, type).
                *   Create `participant_custom_field_values` records from `customFormData`, linking to the new `order_items.id` (for the base product item) and `profile_id` of the buyer.
        *   Create Stripe PaymentIntent: `amount` (final total in cents), `currency`, `metadata: { order_id: newOrderId, user_id: auth.uid() }`.
        *   Return `{ client_secret, order_id, calculatedTotal, calculatedTax, calculatedDiscount }` (so frontend can display final confirmed amounts before payment).

*   **Sub-Module 4.2: Flutter - Payment Screen (`payment_screen.dart`) & Stripe Integration**
    *   Task 1 (UI & BLoC): `CheckoutBloc` calls `/create-payment-intent` via `BookingRepository`.
    *   Task 2 (UI): Upon receiving `client_secret`, `order_id`, and final calculated amounts from `/create-payment-intent` response:
        *   Display final confirmed amounts again.
        *   Integrate `flutter_stripe`'s `CardField` or `PaymentSheet` for card input.
    *   Task 3 (Stripe Payment): Use `Stripe.instance.confirmPayment(...)` with the `client_secret` and payment details.
    *   Task 4 (UI Feedback): On success, navigate to Order Confirmation. On failure, show error message from Stripe/backend and allow retry. Update `CheckoutBloc` state accordingly.

*   **Sub-Module 4.3: Backend - `/stripe-webhooks` Edge Function & Ticket Issuance**
    *   Task 1 (Edge Function - `payment_intent.succeeded`):
        *   Verify Stripe webhook signature.
        *   Retrieve `order_id` from `PaymentIntent` metadata.
        *   Update `orders` record: `status = 'paid'`, `paid_at = now()`, store Stripe IDs (`payment_intent_id`, `charge_id`, `receipt_url`, `payment_method_details_json`).
        *   Ticket Issuance Logic: For each `order_item` in the paid order:
            *   Fetch its `product` details (especially `product.requires_separate_verification_qr` and `product.type`).
            *   If `product.requires_separate_verification_qr` is true OR `product.type` is `ticket_base` or `ticket_tier`:
                *   For `order_item.quantity` (which is 1 for per-ticket configured items):
                    *   Generate unique `qr_code_data` (e.g., UUID).
                    *   Create `issued_tickets` record, linking to `order_item_id`, `profile_id` (buyer), `event_id`, `product_id`. Use `attendee_name_override` from `order_items.attendee_information`.
    *   Task 2 (Edge Function - `payment_intent.payment_failed`):
        *   Verify Stripe webhook signature.
        *   Update `orders.status` to `'failed'` or `'payment_failed'`.
        *   Optionally, log details or notify admin.

*   **Sub-Module 4.4: Order Confirmation Screen (Flutter) (`order_confirmation_screen.dart`)**
    *   Task 1 (Screen): Display "Order Confirmed!" message, `order_id`, and a brief summary of the order.
    *   Task 2 (Navigation): Provide a link to "My Orders" or "My Tickets" page.
    *   Task 3 (Info): Inform the user that their tickets are being generated (if applicable) and will be available in "My Tickets" shortly (acknowledging asynchronous webhook processing).

## 6. Directory Structure (Focus on `features/booking/`)

lib/
└── features/
    └── booking/
      ├── data/
      │   ├── models/
      │   │   ├── client_cart_model.dart              # Defines ClientCart
      │   │   ├── client_cart_item_model.dart         # Defines ClientCartItem, ClientSelectedAddon
      │   │   ├── persistent_cart_models.dart       # (Optional) For direct mapping of DB table structures if different from client models
      │   │   ├── order_summary_model.dart            # Model for ReviewOrderScreen if needed
      │   │   ├── payment_intent_request_model.dart   # Payload to /create-payment-intent
      │   │   ├── payment_intent_response_model.dart  # Response from /create-payment-intent
      │   │   └── custom_field_value_model.dart       # Model for custom form data if needed separately
      │   └── repositories/
      │       ├── booking_repository.dart             # Interface and implementation using Supabase client
      ├── presentation/
      │   ├── bloc/
      │   │   ├── cart_bloc/
      │   │   │   ├── cart_bloc.dart
      │   │   │   ├── cart_event.dart
      │   │   │   └── cart_state.dart
      │   │   ├── checkout_bloc/
      │   │   │   ├── checkout_bloc.dart
      │   │   │   ├── checkout_event.dart
      │   │   │   └── checkout_state.dart
      │   │   ├── ticket_config_bloc/
      │   │   │   ├── ticket_config_bloc.dart
      │   │   │   ├── ticket_config_event.dart
      │   │   │   └── ticket_config_state.dart # State management for this specific flow
      │   ├── screens/
      │   │   ├── product_config_flow/                # UI for configuring a single ticket instance
      │   │   │   ├── configure_ticket_main_screen.dart # Hosts stepper/tabs for one ticket
      │   │   │   └── widgets/
      │   │   │      ├── attendee_name_step_view_widget.dart
      │   │   │      ├── tier_selection_step_view_widget.dart
      │   │   │      ├── addon_selection_step_view_widget.dart
      │   │   │      └── configured_item_summary_widget.dart # Small summary used in this flow
      │   │   ├── cart_screen/
      │   │   │   ├── cart_screen.dart
      │   │   │   └── widgets/
      │   │   │      ├── cart_item_card_widget.dart
      │   │   │      ├── cart_summary_widget.dart
      │   │   │      └── empty_cart_widget.dart
      │   │   ├── attendee_details_flow/
      │   │   │   ├── attendee_details_main_screen.dart # Hosts stepper/tabs per cart item for custom forms
      │   │   │   └── widgets/
      │   │   │      ├── attendee_ticket_form_section_widget.dart # One form section per ticket
      │   │   │      └── dynamic_form_field_widget.dart # Renders based on CustomFieldDefinition
      │   │   ├── review_order_screen/
      │   │   │   ├── review_order_screen.dart
      │   │   │   └── widgets/
      │   │   │      └── review_order_summary_widget.dart # Summary of the order
      │   │   ├── payment_screen/
      │   │   │   ├── payment_screen.dart
      │   │   │   └── widgets/
      │   │   │      └── 
      │   │   ├── order_confirmation_screen/
      │   │   │   ├── order_confirmation_screen.dart
      │   │   │   └── widgets/
      │   │   │      └── 
      │   └── widgets/                            # Common widgets for the booking feature
      │       └── product_price_display_widget.dart # Example common widget
      └── booking.dart                            # Barrel file for exporting relevant classes/widgets

## 7. Success Metrics for this Feature

*   **High completion rate of the booking funnel:** Track the percentage of users who start the checkout process (e.g., add to cart and proceed) and successfully complete a payment.
*   **Low error rates during checkout and payment processing:** Monitor logs for errors in Edge Functions (`/create-payment-intent`, `/stripe-webhooks`) and client-side payment steps.
*   **Reduced cart abandonment rate:** While some abandonment is normal, a decrease after implementation would be positive.
*   **Positive user feedback:** Gather feedback on the ease of configuring tickets/add-ons, understanding costs, and the clarity of the overall checkout process (via surveys, reviews, support tickets).
*   **Accurate data creation:** Verify the correct and complete creation of all related database records (`orders`, `order_items`, `participant_custom_field_values`, `issued_tickets`, `order_discounts`).
*   **Average time to complete checkout:** A reasonably short time indicates an efficient flow.
*   **Successful promo code application rate:** If promo codes are a key strategy, track their usage and success.