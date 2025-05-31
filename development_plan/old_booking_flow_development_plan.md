# Comprehensive Development Plan & Roadmap: Event & Trip Marketplace Platform

**Document Version:** 2.0 (Integrated Booking Flow & Full Detail)
**Based on Schema:** v2.2.1 (with RLS, Functions, Triggers)
**Date:** [Current Date]


**Key Goals:**
*   Provide a **user-friendly and intuitive** flow for selecting products, configuring options (especially for group travel/per-ticket customization), and completing purchases.
*   Ensure **data persistence** for user carts across sessions and devices for logged-in users.
*   Implement **robust server-side validation** for pricing, availability, and business rules.
*   Integrate **securely with Stripe** using the Payment Intents API.
*   Automate **ticket issuance** upon successful payment confirmation.
*   Adhere to **EU VAT display** practices (prices inclusive, breakdown at review).
*   Design for **mobile-first UX** while ensuring web responsiveness.

## 2. Core User Flow (Mobile-First Perspective)

1.  **Product Discovery & Configuration (on Event Detail Screen):**
    *   User views an event/trip.
    *   User selects a base ticket/product (e.g., "Standard Trip Package").
    *   If booking for multiple people, user specifies quantity (e.g., 2 travelers).
    *   A **Product Configuration Flow** is initiated for *each* of the 2 travelers (ticket instances):
        *   **(Stepper/Tab Step 1: Attendee Name):** User assigns a name (e.g., "Traveler 1 - John", "Traveler 2 - Jane").
        *   **(Stepper/Tab Step 2: Tier Selection - If Applicable):** If the base product has tiers (e.g., "Standard," "Comfort+"), user selects one for this specific traveler.
        *   **(Stepper/Tab Step 3: Add-on Selection):** UI displays add-ons relevant to the selected event AND the chosen base product/tier (respecting `products.parent_product_id` and `products.requires_event_ticket`). User selects add-ons and quantities for *this specific traveler*.
    *   After configuring all travelers, user clicks "Add [X] Tickets to Cart".

2.  **Shopping Cart (`cart_screen.dart`):**
    *   User can view all configured "ticket instances" (`ClientCartItem`) with their selected base products, add-ons, and assigned attendee names.
    *   User can edit the configuration of any item (re-enters the Product Configuration Flow for that item).
    *   User can remove items.
    *   User can apply a `promo_code`.
    *   Displays estimated subtotal, discount (if code applied), estimated tax, and estimated grand total.
    *   User clicks "Proceed to Checkout". (Login required if not already).

3.  **Checkout Step 1: Attendee Details (`attendee_details_main_screen.dart`)**
    *   A stepper/tabbed UI, one step/tab per `ClientCartItem` from the cart ("Details for Attendee: John", "Details for Attendee: Jane").
    *   For each attendee/ticket:
        *   Confirm/edit attendee name.
        *   Dynamically render and collect data for all `participant_custom_field_definitions` linked to their specific base product and selected add-ons.
    *   All required fields must be filled for all attendees to proceed.
    *   User clicks "Continue to Review Order".

4.  **Checkout Step 2: Review Order (`review_order_screen.dart`)**
    *   Displays a final, comprehensive summary of the entire order:
        *   Each configured ticket instance with its base product, add-ons, attendee name.
        *   A way to quickly view (e.g., in a modal) the custom form data submitted for each attendee.
        *   Subtotal.
        *   Applied promo code and actual discount amount (now confirmed by server if pre-checked, or will be by `create-payment-intent`).
        *   VAT amount (calculated server-side, based on fixed % and taxable items).
        *   Grand Total.
        *   Billing address (pre-filled, editable).
    *   User clicks "Proceed to Payment".

5.  **Checkout Step 3: Payment (`payment_screen.dart`)**
    *   Application calls backend (`/create-payment-intent`) with all cart, attendee, promo, and billing data.
    *   Backend validates everything, creates `orders` and `order_items` (status `pending_payment`), creates `participant_custom_field_values`, and returns Stripe `client_secret` and final calculated amounts.
    *   UI displays final confirmed amounts.
    *   User enters card details using Stripe Elements (`flutter_stripe`).
    *   User confirms payment.

6.  **Order Confirmation (`order_confirmation_screen.dart`):**
    *   Stripe processes payment. Frontend gets success/failure.
    *   On success: Display "Order Confirmed!", order ID, brief summary. Inform user tickets will be generated and available in "My Tickets" (due to asynchronous webhook processing).
    *   On failure: Display error message, allow retry.

7.  **Backend (Asynchronous): Stripe Webhook & Ticket Issuance**
    *   Stripe sends `payment_intent.succeeded` to `/stripe-webhooks` Edge Function.
    *   Edge Function verifies webhook, updates `orders.status` to `paid`, stores Stripe details.
    *   Triggers logic to create `issued_tickets` records for each purchased `order_item` that requires a QR code.

## 3. Data Structures & State Management

### 3.1. Flutter Client-Side Cart/Booking Models:
*   **`ClientCartItem`**: Represents one uniquely configured ticket instance within the cart.
    *   `id`: Unique client-side generated ID (or server-side `user_cart_items.id` once synced).
    *   `baseProductId`: UUID of the main `products` table entry (ticket/tier).
    *   `baseProductName`, `baseProductPriceCents`: Fetched from `products`.
    *   `attendeeName`: String.
    *   `selectedAddons`: `List<ClientSelectedAddon>`.
    *   `customFormData`: `Map<String (customFieldDefId), dynamic (value)>`.
    *   `quantity`: Always 1 for this model, as each represents one configured instance.
*   **`ClientSelectedAddon`**:
    *   `productId`: UUID of the add-on `products` table entry.
    *   `productName`, `productPriceCents`: Fetched from `products`.
    *   `quantity`: Integer.
*   **`ClientCart`**:
    *   `id`: UUID of the `user_carts` record if synced.
    *   `items`: `List<ClientCartItem>`.
    *   `appliedPromoCodeId`: Nullable UUID.
    *   `appliedPromoCodeString`: Nullable String.

### 3.2. Flutter BLoCs:
*   **`CartBloc`**:
    *   **State:** `CartState(cart: ClientCart?, status: CartStatus, subtotal, discount, tax, total)`.
    *   **Events:** Load, Add Item, Update Item, Remove Item, Apply/Remove Promo, Clear.
    *   **Logic:** Manages `ClientCart`. For display purposes, it will need to orchestrate fetching of `product` details (name, price) for all `baseProductId`s and `addonProductId`s in the cart items, likely via the `BookingRepository`. Handles local `shared_preferences` caching and triggers server sync via `BookingRepository`.
*   **`CheckoutBloc`**:
    *   **State:** `CheckoutState(currentStep, ClientCart cartToBook, Map<cartItemId, Map<customFieldDefId, value>> collectedFormsData, paymentStatus, orderId, clientSecret, finalAmounts)`.
    *   **Events:** ProceedToAttendeeDetails, SubmitAttendeeForms, ProceedToReview, ProceedToPayment, CreatePaymentIntent, ConfirmStripePayment.
    *   **Logic:** Guides user through checkout steps, collects custom form data, calls `BookingRepository` to create payment intent, handles Stripe payment confirmation.

### 3.3. Backend Database Tables for Cart Persistence:
*   **`user_carts`**: `id (PK)`, `profile_id (FK)`, `session_id (nullable)`, `status`, `applied_promo_code_id (FK)`, `updated_at`.
    *   **Reasoning:** Stores the header for a user's active cart. `profile_id` links it to logged-in users.
*   **`user_cart_items`**: `id (PK)`, `cart_id (FK)`, `base_product_id (FK)`, `quantity (always 1)`, `attendee_name`, `selected_addons_json (JSONB of List<{productId, quantity}>)`, `custom_form_data_json (JSONB of Map<fieldDefId, value>)`, `unit_price_at_add_cents`.
    *   **Reasoning:** Each row is a uniquely configured ticket instance. Storing add-on/custom form data as JSONB here balances relational structure with flexibility for varied selections per item. Add-on IDs are stored, details fetched on demand.

## 4. Key Product & Add-on Logic Integration

*   **`products.requires_event_ticket`**: Enforced server-side during `/create-payment-intent` and client-side when displaying add-ons (an add-on with this flag true should not be selectable unless a base ticket for the event is part of the current `ClientCartItem` configuration).
*   **`products.parent_product_id`**: Used by client-side UI during the "Add-on Selection" step of Product Configuration to filter and show only add-ons whose `parent_product_id` matches the selected base ticket/tier, or are event-wide (parent ID is NULL). Also re-validated server-side.
*   **`products.requires_separate_verification_qr`**: Used by the `/stripe-webhooks` handler after successful payment to determine if an `issued_tickets` record (and thus a QR code) should be generated for an `order_item`.

## 5. Detailed Development Phases & Tasks

*(This section incorporates and refines the previously outlined phases for Booking/Cart/Checkout, with added detail based on decisions.)*

**Phase 1: Cart Core & Persistent Relational Cart (Est. 2.5-3.5 Weeks)**
    *   **Sub-Module 1.1: Database Schema for `user_carts` & `user_cart_items`**
        *   Task 1: DB Migration - Create `user_carts` and `user_cart_items` tables with specified columns, FKs, and RLS.
    *   **Sub-Module 1.2: Cart State Management (`CartBloc`) & Flutter Data Structures**
        *   Task 1: Flutter - Define `ClientCartItem`, `ClientSelectedAddon`, `ClientCart` models.
        *   Task 2: Flutter - Define `CartState` and `CartEvents`.
        *   Task 3: Flutter - Implement `CartBloc` core logic (item management, placeholder total calculations).
    *   **Sub-Module 1.3: Cart Persistence & Repository**
        *   Task 1: Backend - Create Edge Function `/sync-user-cart` (accepts `ClientCart` JSON, upserts to `user_carts` & `user_cart_items`).
        *   Task 2: Backend - Create Edge Function `/get-user-cart` (fetches and reconstructs `ClientCart` for user).
        *   Task 3: Flutter - Implement `BookingRepository` methods for `getActiveUserCartFromServer`, `addItemToUserCartOnServer`, `updateItemOnServer`, `removeItemFromUserCartOnServer`, `applyPromoCodeToUserCartOnServer`, `clearUserCartOnServer`. These will call the new Edge Functions.
        *   Task 4: Flutter - Integrate repository calls into `CartBloc` for loading and syncing. Implement `shared_preferences` as a client-side cache.
        *   Task 5: Flutter UI - Implement "Login to save cart" prompts/logic.

**Phase 2: Product Configuration & Adding to Cart (Est. 1.5-2.5 Weeks)**
    *   **Sub-Module 2.1: UI for Configuring a `ClientCartItem` (Per-Ticket Customization)**
        *   Task 1: Flutter - Design and implement the multi-step (Stepper/Tabs) Product Configuration Flow UI (as a modal or series of dialogs/screens) accessible from Event Detail screen.
            *   Step 1: Attendee Name input.
            *   Step 2: Ticket Tier selection (if applicable for the base product).
            *   Step 3: Add-on Selection:
                *   Logic to fetch relevant `products` (add-ons) based on event, selected base/tier, and `parent_product_id`.
                *   UI to display these add-ons with quantity selectors.
        *   Task 2: Flutter - Implement local state management (e.g., `TicketConfigCubit`) for this flow.
        *   Task 3: Flutter - "Add to Cart" action: constructs `ClientCartItem` and dispatches to `CartBloc`. Handles configuring multiple distinct `ClientCartItem`s if user is booking for >1 person.
    *   **Sub-Module 2.2: Cart Screen UI Enhancements (`cart_screen.dart`)**
        *   Task 1: Flutter - Implement `CartScreen` to display `ClientCartItem`s. Fetch full product details for display names/prices of base items and selected add-ons.
        *   Task 2: Flutter - Implement "Edit Configuration" and "Remove" for each cart item.
        *   Task 3: Flutter - Implement "Apply Promo Code" UI and `CartBloc` integration.

**Phase 3: Checkout Flow - Attendee Details & Order Review (Est. 2-2.5 Weeks)**
    *   **Sub-Module 3.1: Attendee Details Screen (`attendee_details_screen.dart`)**
        *   Task 1: Flutter - Create `CheckoutBloc`; initialize with `ClientCart` data.
        *   Task 2: Flutter - `BookingRepository` method to fetch all relevant `participant_custom_field_definitions` for all products in the cart.
        *   Task 3: Flutter UI - Implement Stepper/Tabbed UI on `AttendeeDetailsScreen`. For each `ClientCartItem`:
            *   Display section header "Attendee: [Name]". Allow name edit.
            *   Dynamically render forms using `DynamicFormFieldRendererWidget` based on fetched custom field definitions.
            *   Validate and store form data in `CheckoutBloc` state, associated with the `ClientCartItem.id`.
        *   Task 4: Flutter - "Continue to Review Order" button, enabled upon full validation.
    *   **Sub-Module 3.2: Review Order Screen (`review_order_screen.dart`)**
        *   Task 1: Flutter UI - Display comprehensive order summary: each `ClientCartItem` (base, add-ons, attendee name), promo code, subtotal, VAT breakdown (fixed %, inclusive pricing model), grand total.
        *   Task 2: Flutter UI - Billing address section (pre-fill from profile, editable).
        *   Task 3: Flutter UI - "Proceed to Payment" button.

**Phase 4: Payment & Confirmation (Est. 1.5-2 Weeks)**
    *   **Sub-Module 4.1: Backend - `/create-payment-intent` Edge Function**
        *   Task 1: Edge Function - Implement to accept full payload (cart items with configurations, custom form data, promo code, billing address).
        *   Task 2: Edge Function - Robust server-side validation (availability, pricing, add-on rules, promo code).
        *   Task 3: Edge Function - Tax calculation (fixed VAT % on taxable items).
        *   Task 4: Edge Function - DB Transaction: Create `orders`, `order_items` (with snapshotted prices, attendee info), `participant_custom_field_values`, and `order_discounts`.
        *   Task 5: Edge Function - Create Stripe PaymentIntent; return `client_secret`, `order_id`, final calculated amounts.
    *   **Sub-Module 4.2: Flutter - Payment Screen (`payment_screen.dart`) & Stripe Integration**
        *   Task 1: Flutter - `CheckoutBloc` calls `/create-payment-intent`.
        *   Task 2: Flutter UI - Display final confirmed amounts. Integrate `flutter_stripe` Elements.
        *   Task 3: Flutter - Handle Stripe payment confirmation.
    *   **Sub-Module 4.3: Backend - `/stripe-webhooks` Edge Function & Ticket Issuance**
        *   Task 1: Edge Function - Implement webhook handler for `payment_intent.succeeded` (update `orders` status, store Stripe IDs) and `payment_intent.payment_failed`.
        *   Task 2: Edge Function - Add logic for `issued_tickets` creation upon `payment_intent.succeeded` based on `products.requires_separate_verification_qr` and `order_items` (handle quantity > 1 per item if needed).
    *   **Sub-Module 4.4: Order Confirmation Screen (Flutter)**
        *   Task 1: Flutter UI - Display success message, order ID.

This comprehensive plan, incorporating your decisions, should guide the development of a robust and user-centric booking experience. Remember to test each sub-module thoroughly.