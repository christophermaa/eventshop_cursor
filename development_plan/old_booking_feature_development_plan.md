# Feature Development Plan: Booking, Cart & Checkout Core

**Feature Module:** `features/booking/`
**Platform:** Event & Trip Marketplace
**Based on Schema:** v2.2.1 (with RLS, Functions, Triggers)
**Plan Version:** 3.0
**Date:** [Current Date]

## 1. Feature Overview & Goals

This document details the architecture, design decisions, data flow, and step-by-step development plan for the **Booking, Cart, and Checkout** feature. This is a cornerstone of the platform, enabling users to select event tickets, trip packages, associated add-ons, provide necessary participant information, and securely complete their purchases.

**Key Goals for this Feature:**
*   **Intuitive Product Configuration:** Allow users to easily select base products (tickets/trips) and configure them with relevant tiers and add-ons, especially catering to group bookings where each "ticket instance" can be customized.
*   **Persistent & Synced Cart:** Implement a shopping cart that persists locally for anonymous users and syncs with a backend `user_carts` table for logged-in users, ensuring a seamless experience across devices and sessions.
*   **Comprehensive Attendee Data Collection:** Facilitate the collection of custom participant data as defined by event organizers, using dynamic forms presented clearly to the user.
*   **Clear & Secure Checkout Flow:** Guide users through a multi-step checkout process (Attendee Details -> Order Review -> Payment) that is mobile-first, transparent about costs (including VAT), and secure.
*   **Robust Server-Side Validation:** Ensure all business rules (pricing, availability, promo codes, add-on dependencies) are validated on the server before any payment is processed or order created.
*   **Reliable Stripe Integration:** Utilize Stripe Payment Intents for secure payment processing and webhooks for asynchronous order confirmation and ticket issuance.
*   **EU VAT Compliance:** Display prices inclusively and provide a VAT breakdown before final payment.

## 2. Core User Flow & UX Considerations

The user flow is designed to be clear and manageable, especially for mobile users and group bookings:

1.  **From Event Detail Page - Product Configuration:**
    *   User selects a base event/trip product.
    *   User specifies the number of travelers/tickets.
    *   For *each* traveler/ticket instance, a **Product Configuration Flow** is initiated (e.g., within a multi-step modal or series of dialogs):
        *   **Step A: Assign Attendee Name:** (e.g., "Traveler 1 - Your Name", "Traveler 2 - Guest Name").
        *   **Step B: Select Ticket Tier (if applicable):** If the base product has defined tiers.
        *   **Step C: Select Add-ons:** Display relevant add-ons based on the event and selected base/tier product (respecting `products.parent_product_id` and `products.requires_event_ticket`). User selects desired add-ons and quantities for *this specific traveler's ticket instance*.
    *   After configuring for all travelers, user clicks "Add All to Cart".
    *   *Decision:* Full custom form filling for `participant_custom_field_definitions` is deferred to a dedicated "Attendee Details Screen" during the main checkout phase to keep this initial "add to cart" flow quicker.

2.  **Shopping Cart Screen (`cart_screen.dart`):**
    *   Displays all configured "ticket instances" (`ClientCartItem`). Each item shows:
        *   Base product/tier name & price.
        *   Assigned attendee name.
        *   List of its selected add-ons (name, quantity, price).
    *   Allows editing the configuration of any item (re-opens Product Configuration Flow).
    *   Allows item removal.
    *   Input for `promo_code` application.
    *   Displays estimated subtotal, discount (if code applied), estimated tax, and estimated grand total.
    *   "Proceed to Checkout" button (requires login if not already).

3.  **Checkout Step 1: Attendee Details (`attendee_details_main_screen.dart`):**
    *   Triggered after "Proceed to Checkout". User must be authenticated.
    *   **UX:** A mobile-friendly Stepper or Tabbed UI, with one step/tab per `ClientCartItem` (e.g., "Details for Attendee: John", then "Details for Attendee: Jane").
    *   For each ticket instance/attendee:
        *   Confirm/edit `attendeeName`.
        *   Dynamically render all required custom forms based on `participant_custom_field_definitions` applicable to its specific `baseProductId` and selected `addonProductIds`.
    *   All required fields for all attendees must be validated and filled to proceed.
    *   "Continue to Review Order" button.

4.  **Checkout Step 2: Review Order (`review_order_screen.dart`):**
    *   Comprehensive summary: Each ticket instance (base, add-ons, attendee name), quick link to view/edit its custom data (navigates back to relevant Attendee Details step).
    *   Subtotal, applied promo code & actual discount (if pre-validated by server, or still an estimate until payment intent).
    *   **VAT Breakdown:** "Prices include VAT ([Fixed X]%)". Line item "VAT ([Fixed X]%): €Y.YY".
    *   Grand Total.
    *   Billing address (pre-filled from `profiles.address_primary`, editable).
    *   "Proceed to Payment" button.

5.  **Checkout Step 3: Payment (`payment_screen.dart`):**
    *   App calls backend (`/create-payment-intent`) with all cart, attendee form data, promo, and billing info.
    *   Backend performs final validation, creates pending `orders` record and associated `order_items`, `participant_custom_field_values`, and `order_discounts`. Creates Stripe PaymentIntent.
    *   Backend returns Stripe `client_secret`, final `order_id`, and final calculated amounts.
    *   UI displays final confirmed amounts. User enters card details via Stripe Elements (`flutter_stripe`).
    *   User confirms payment.

6.  **Order Confirmation (`order_confirmation_screen.dart`):**
    *   Frontend handles Stripe payment confirmation result.
    *   On success: Display "Order Confirmed!", order ID, brief summary. Inform user tickets are being generated (asynchronous webhook).
    *   On failure: Display error, allow retry.

7.  **Backend Asynchronous Processing (`/stripe-webhooks`):**
    *   `payment_intent.succeeded`: Verify webhook. Update `orders.status` to `paid`. Store Stripe transaction details. Trigger `issued_tickets` creation logic.
    *   `payment_intent.payment_failed`: Update `orders.status` to `failed`.

## 3. Data Structures & State Management

### 3.1. Database Tables for Persistent Cart
*   **`user_carts`**:
    *   `id` (UUID, PK), `profile_id` (FK to `profiles.id`, nullable for future anonymous carts), `status` (TEXT, default: `'active'`), `applied_promo_code_id` (UUID, nullable, FK to `promo_codes.id`), `updated_at` (TIMESTAMPTZ).
    *   **Reasoning:** Stores the header for a user's active cart. A single active cart per logged-in user.
*   **`user_cart_items`**:
    *   `id` (UUID, PK), `cart_id` (FK to `user_carts.id`), `base_product_id` (FK to `products.id`), `quantity` (INTEGER, always 1 for this model), `attendee_name` (TEXT), `selected_addons_json` (JSONB of `List<{productId: UUID, quantity: int}>`), `custom_form_data_json` (JSONB of `Map<fieldDefId, value>`), `unit_price_at_add_cents` (INTEGER).
    *   **Reasoning:** Each row represents one uniquely configured ticket instance. Storing only IDs for add-ons in `selected_addons_json` keeps the cart data light; full add-on details (name, price) are fetched from `products` for display. `custom_form_data_json` stores data collected *before* the main checkout attendee details step (e.g., if some basic fields were part of product configuration).

### 3.2. Flutter Client-Side Models (`features/booking/data/models/`)
*   **`ClientCartItem`**: Mirrors `user_cart_items` but enriched with resolved names/prices for display.
    *   `id`: `user_cart_items.id` (from DB) or client-generated UUID before sync.
    *   `cartId`: `user_carts.id`.
    *   `baseProductId`, `baseProductName`, `baseProductPriceCents`.
    *   `attendeeName`.
    *   `selectedAddons`: `List<ClientSelectedAddon>`.
    *   `customFormData`: `Map<String (customFieldDefId), dynamic (value)>`.
    *   `quantity`: Always 1.
*   **`ClientSelectedAddon`**:
    *   `productId`, `productName`, `productPriceCents`, `quantity`.
*   **`ClientCart`**:
    *   `id`: `user_carts.id`.
    *   `items`: `List<ClientCartItem>`.
    *   `appliedPromoCodeId`, `appliedPromoCodeString`.
*   **(Other models:** `PaymentIntentRequestModel`, `PaymentIntentResponseModel`, etc.)

### 3.3. Flutter BLoCs (`features/booking/presentation/bloc/`)
*   **`CartBloc`**:
    *   **State:** `CartState(cart: ClientCart?, status: CartStatus, displaySubtotal, displayDiscount, displayTax, displayTotal)`.
    *   **Responsibilities:** Manages `ClientCart`. Fetches product details for display. Handles local `shared_preferences` caching. Triggers server sync via `BookingRepository`. Calculates display totals (client-side estimation before server confirmation).
*   **`CheckoutBloc`**:
    *   **State:** `CheckoutState(currentStepEnum, ClientCart cartToBook, Map<cartItemId, Map<customFieldDefId, value>> collectedFormsData, paymentStatusEnum, orderId, clientSecret, finalAmountsFromServer)`.
    *   **Responsibilities:** Guides user through checkout steps (Attendee Details, Review, Payment). Manages collection and validation of `participant_custom_field_values`. Orchestrates `/create-payment-intent` call and Stripe payment confirmation.

## 4. Product & Add-on Logic in Cart Configuration
*   **Fetching Add-ons:** When configuring a `ClientCartItem` (Sub-Module 2.1, Phase 2 of dev plan):
    *   UI queries `products` table for add-ons where `event_id` matches AND (`parent_product_id` IS NULL OR `parent_product_id` = selected base/tier `product_id`). This uses the database relationships to show contextually relevant add-ons.
*   **`products.requires_event_ticket`**: This boolean on an add-on product ensures it cannot be selected unless a base ticket for the same event is part of the current configuration. Enforced by UI filtering and server-side validation.
*   **Server-Side Validation:** The `/create-payment-intent` Edge Function re-validates all these relationships (parent product, event linkage, requires ticket) using the `product_id`s submitted from the client, ensuring data integrity before creating an order.

## 5. Detailed Development Phases & Tasks

*(This integrates the detailed "Booking, Cart & Checkout Core (Revised v3)" plan provided earlier, ensuring all aspects like the relational cart and stepper for attendee details are covered. For brevity, specific task details from that previous comprehensive plan are assumed to be followed here for each sub-module.)*

**Phase 1: Cart Core & Persistent Relational Cart (Est. 2.5-3.5 Weeks)**
    *   **Sub-Module 1.1: Database Schema for `user_carts` & `user_cart_items`**
        *   Implement DB migration for `user_carts` and `user_cart_items` tables with RLS.
    *   **Sub-Module 1.2: Cart State Management (`CartBloc`) & Flutter Data Structures**
        *   Define Flutter client-side cart models (`ClientCart`, `ClientCartItem`, `ClientSelectedAddon`).
        *   Implement `CartBloc` (state, events, core logic for item management and client-side total estimation).
    *   **Sub-Module 1.3: Cart Persistence & Repository**
        *   Implement Edge Functions: `/sync-user-cart` (upserts cart data) and `/get-user-cart`.
        *   Implement `BookingRepository` methods for server-side cart operations.
        *   Integrate repository calls into `CartBloc` for loading/syncing. Implement `shared_preferences` for local caching and anonymous carts. Implement user prompts for login/merge.

**Phase 2: Product Configuration & Adding to Cart (Est. 1.5-2.5 Weeks)**
    *   **Sub-Module 2.1: UI for Configuring a `ClientCartItem` (Per-Ticket Customization)**
        *   Implement multi-step Product Configuration Flow (Stepper/Tabs UI for each "Attendee X of Y": Attendee Name, Tier Selection, Add-on Selection).
        *   Add-on display logic uses `products.parent_product_id` for contextual filtering.
        *   Local state management for this configuration flow (e.g., `TicketConfigCubit`).
        *   "Add All to Cart" action creates multiple `ClientCartItem`s, dispatches to `CartBloc`.
        *   *Decision:* Full custom form filling deferred to dedicated checkout step.
    *   **Sub-Module 2.2: Cart Screen UI Enhancements (`cart_screen.dart`)**
        *   Display each `ClientCartItem` with details (base product, attendee name, selected add-ons with names/prices fetched on demand).
        *   Implement "Edit Configuration" and "Remove" per item.
        *   Implement "Apply Promo Code" UI and `CartBloc` integration.

**Phase 3: Checkout Flow - Attendee Details & Order Review (Est. 2-2.5 Weeks)**
    *   **Sub-Module 3.1: Attendee Details Screen (`attendee_details_screen.dart`)**
        *   `CheckoutBloc` initialized with `ClientCart`.
        *   `BookingRepository` fetches all relevant `participant_custom_field_definitions` for cart items.
        *   Implement Stepper/Tabbed UI: one step/tab per `ClientCartItem`.
            *   Confirm/edit `attendeeName`.
            *   Dynamically render forms for its `participant_custom_field_definitions`.
            *   Validate and store data in `CheckoutBloc`.
        *   "Continue to Review Order" button.
    *   **Sub-Module 3.2: Review Order Screen (`review_order_screen.dart`)**
        *   UI: Comprehensive summary (items, names, link to view custom data), subtotal, promo, **VAT Breakdown (fixed %, inclusive pricing)**, grand total, billing address.
        *   "Proceed to Payment" button.

**Phase 4: Payment & Confirmation (Est. 1.5-2 Weeks)**
    *   **Sub-Module 4.1: Backend - `/create-payment-intent` Edge Function**
        *   Implement to accept full payload (cart items with configs, custom form data, promo, billing).
        *   Robust server-side validation (availability, pricing, add-on rules, promo).
        *   Server-side tax calculation (fixed VAT %).
        *   DB Transaction: Create `orders` (pending), `order_items` (snapshot prices, names, types, store `attendee_information`), `participant_custom_field_values`, `order_discounts`.
        *   Create Stripe PaymentIntent; return `{ client_secret, order_id, finalCalculatedAmounts }`.
    *   **Sub-Module 4.2: Flutter - Payment Screen (`payment_screen.dart`) & Stripe Integration**
        *   `CheckoutBloc` calls `/create-payment-intent`. Display final confirmed amounts. Integrate `flutter_stripe` Elements. Handle `Stripe.instance.confirmPayment()`.
    *   **Sub-Module 4.3: Backend - `/stripe-webhooks` Edge Function & Ticket Issuance**
        *   Implement webhook handler for `payment_intent.succeeded` (update `orders` status, store Stripe IDs).
        *   Implement **Ticket Issuance Logic**: For each `order_item`, if `products.requires_separate_verification_qr` or base ticket, create `issued_tickets` record(s) with `qr_code_data` and `attendee_name_override`.
        *   Handle `payment_intent.payment_failed`.
    *   **Sub-Module 4.4: Order Confirmation Screen (Flutter)**
        *   UI: Display success message, order ID. Inform about asynchronous ticket generation.

## 6. Directory Structure (Focus on `features/booking/`)

lib/
└── features/
└── booking/
├── data/
│ ├── models/
│ │ ├── client_cart_model.dart # Defines ClientCart
│ │ ├── client_cart_item_model.dart # Defines ClientCartItem, ClientSelectedAddon
│ │ ├── persistent_cart_models.dart # Models for user_carts, user_cart_items DB tables
│ │ ├── order_summary_model.dart # Model for ReviewOrderScreen
│ │ ├── payment_intent_request_model.dart # Payload to /create-payment-intent
│ │ ├── payment_intent_response_model.dart # Response from /create-payment-intent
│ │ └── custom_field_value_model.dart
│ └── repositories/
│ └── booking_repository.dart # Interface & Impl (for simplified model)
├── presentation/
│ ├── bloc/
│ │ ├── cart_bloc/
│ │ │ ├── cart_bloc.dart
│ │ │ ├── cart_event.dart
│ │ │ └── cart_state.dart
│ │ └── checkout_bloc/
│ │ ├── checkout_bloc.dart
│ │ ├── checkout_event.dart
│ │ └── checkout_state.dart
│ ├── product_config_flow/
│ │ ├── bloc/
│ │ │ ├── ticket_config_cubit.dart
│ │ │ └── ticket_config_state.dart
│ │ ├── screens_or_dialogs/
│ │ │ ├── configure_ticket_main_dialog.dart # Hosts stepper/tabs
│ │ │ └── steps/
│ │ │ ├── attendee_name_step_view.dart
│ │ │ ├── tier_selection_step_view.dart
│ │ │ └── addon_selection_step_view.dart
│ │ └── widgets/
│ │ └── configured_item_summary_widget.dart
│ ├── cart_screen/
│ │ ├── cart_screen.dart
│ │ └── widgets/
│ │ ├── cart_item_card_widget.dart
│ │ ├── cart_summary_widget.dart
│ │ └── empty_cart_widget.dart
│ ├── attendee_details_flow/
│ │ ├── attendee_details_main_screen.dart # Hosts stepper/tabs per cart item
│ │ └── widgets/
│ │ ├── attendee_ticket_form_section.dart # One form section per ticket
│ │ └── dynamic_form_field_renderer.dart # Renders based on CustomFieldDefinition
│ ├── review_order_screen/
│ │ └── review_order_screen.dart
│ ├── payment_screen/
│ │ └── payment_screen.dart
│ ├── order_confirmation_screen/
│ │ └── order_confirmation_screen.dart
└── booking.dart # Barrel file


## 7. Success Metrics for this Feature

*   High completion rate of the booking funnel (from adding to cart to successful payment).
*   Low error rates during checkout and payment processing.
*   Positive user feedback on the ease of configuring tickets/add-ons and the clarity of the checkout process.
*   Accurate creation of all related database records (`orders`, `order_items`, `participant_custom_field_values`, `issued_tickets`, `order_discounts`).
