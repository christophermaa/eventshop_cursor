Relationship between user_cart_items and order_items:

    They are distinct.

        user_cart_items: Represents the user's current shopping cart contents before an order is placed. It's ephemeral in the sense that it changes frequently.

        order_items: Represents the actual line items of a confirmed order after payment processing is initiated. This is a historical record of what was purchased at what price.

    Workflow: When the user proceeds to create a payment intent (checkout), the contents of user_cart_items (for the current user/cart) are used to populate new order_items records within a new orders record. The user_cart might be cleared after successful order placement or kept for reference.

Handling "Per-Ticket Instance" Data in user_cart_items with Option B:

    If ConfigurableTicketItem was our client-side model, and we're moving to a relational user_cart_items, how do we represent multiple instances of the same base product but with different add-ons/forms if a user buys, say, 2 "Adult Base Tickets" and configures them differently?

        Solution for user_cart_items: Each row in user_cart_items should represent one uniquely configured ticket instance.

            So, if a user buys 2 "Adult Base Tickets" and customizes them differently, there will be two rows in user_cart_items for that profile_id and cart_id, both pointing to the same base_product_id but having different selected_addons_json or custom_form_data_json. The quantity column in user_cart_items for such items would typically be 1.

            The concept of "quantity of a base product" is then derived by counting how many user_cart_items rows exist for that base_product_id within the user's active cart.

        This makes each user_cart_items row directly map to a potential ConfigurableTicketItem on the client.

Clarifying Add-on Handling in Cart & Product Relationships:

    user_cart_items.selected_addons_json storing List<{productId: UUID, quantity: int}>:

        This is the best approach for user_cart_items. It keeps the cart item itself lightweight. The actual details of the add-on (name, price, description) are fetched from the products table when displaying the cart or calculating totals. This ensures that if an add-on's price or name changes before checkout, the cart reflects the most current information. The price is then "snapshotted" into order_items upon actual order creation.

    products.requires_event_ticket (BOOLEAN):

        Purpose: This flag on an add-on product determines if it can only be purchased in conjunction with a base ticket for the same event.

        Logic:

            If TRUE (most common for activity/service add-ons): The UI should only allow adding this product if a base ticket for products.event_id is already in the cart or being configured as part of the same "ticket instance". The backend (/create-payment-intent) MUST validate this rule.

            If FALSE (e.g., for event-specific merchandise that can be bought separately, or org-wide merchandise where event_id is NULL): This product can be added to the cart independently.

    products.parent_product_id (UUID, FK to products.id):

        Purpose: This flag creates a hierarchy, making an add-on available only if a specific parent product (typically a specific ticket tier) is selected.

        Logic:

            If NULL: The add-on is "event-wide" (or org-wide if event_id is also NULL). If requires_event_ticket is true, it can be added with any base ticket for that event.

            If NOT NULL (points to another products.id which is a ticket_tier or ticket_base): This add-on should only be presented/selectable IF the user has selected that specific parent_product_id as their base ticket or tier for the current "ticket instance" they are configuring.

            Example: A "VIP Lounge Access" add-on would have parent_product_id pointing to the "VIP Ticket" product. It wouldn't show up as an option if the user selected a "General Admission Ticket."


Cleanest Approach for Your Needs & Scalability (Integrating with user_cart_items):

The user_cart_items structure with base_product_id and selected_addons_json (containing productId and quantity for add-ons) is excellent. Here's how it all ties together:

    Adding to Cart (Product Configuration Flow):

        User selects a base_product_id (e.g., "Lapland Winter Trip - Standard Ticket").

        The UI then fetches and displays potential add-on products by querying products where:

            products.event_id matches the event of the base_product_id.

            products.type indicates it's an add-on.

            products.is_active is true.

            AND (products.parent_product_id IS NULL OR products.parent_product_id = selected base_product_id (or selected tier's product ID)).

        User selects desired add-ons from this filtered list.

        A single user_cart_items row is created (or ClientCartItem in Flutter state) with:

            base_product_id: The ID of the main ticket.

            selected_addons_json: [{ "productId": "addon1_uuid", "quantity": 1 }, { "productId": "addon2_uuid", "quantity": 2 }]

    Cart Display & Totals:

        When displaying the cart, for each user_cart_items row:

            Fetch the products record for base_product_id.

            Iterate through selected_addons_json. For each entry, fetch the products record for addon_product_id.

            Sum up prices to calculate totals.

    Checkout (/create-payment-intent):

        The backend receives the cart structure.

        For each cart item:

            It re-fetches the base_product_id from the database.

            It re-fetches each addon_product_id from selected_addons_json.

            It re-validates all rules:

                is_active, sale dates.

                requires_event_ticket (is there a base ticket for the event?).

                parent_product_id (if add-on has a parent, is that parent the base_product_id of this cart item?).

                Availability/quantity.

            This server-side validation is crucial.

This approach is:

    Clean: user_cart_items clearly separates the main purchased item from its associated add-ons, while selected_addons_json keeps the add-on list itself concise within the cart item.

    Robust: Server-side re-validation ensures all product relationship rules are enforced.

    Scalable: Handles complex scenarios where different base tickets/tiers unlock different sets of add-ons. Fetching product details on demand keeps cart data relatively light and current.

Now, let's update the full development plan MD file.
Comprehensive Development Plan: Booking, Cart & Checkout Core (Revised v3)

Module Name: booking (within features/)
Overall Estimated Time: 6-8 Weeks

Guiding Principles for this Module:

    Per-Ticket Customization: Users can configure add-ons and (eventually) custom forms for each individual ticket within a single order, catering to group travel needs.

    Persistent Cart: User cart state will be persisted on the backend for logged-in users (user_carts & user_cart_items tables) and locally for anonymous users, with mechanisms to sync/merge.

    Clear UX Flow: A multi-step process for checkout (Attendee Details -> Review Order -> Payment -> Confirmation) optimized for mobile.

    Server-Side Authority: All pricing, availability, promo code validation, and rule enforcement (like add-on dependencies) are definitively handled server-side in Edge Functions.

    EU VAT Compliance: Prices are generally inclusive of VAT. A VAT breakdown (based on a fixed percentage for MVP) will be shown before final payment.

Phase 1: Cart Core & Persistent Relational Cart (Est. 2.5-3.5 Weeks)

    Sub-Module 1.1: Database Schema for user_carts (New)

        Task 1 (DB Migration): Implement new tables for persistent cart storage:

            user_carts:

                id (UUID, PK, default: uuid_generate_v4())

                profile_id (UUID, FK to profiles.id, nullable)

                session_id (TEXT, nullable, indexed) - For future anonymous cart persistence. For MVP, focus on profile_id.

                status (TEXT, default: 'active', not null, e.g., 'active', 'merged', 'abandoned')

                applied_promo_code_id (UUID, nullable, FK to promo_codes.id)

                created_at (TIMESTAMPTZ, default: now(), not null)

                updated_at (TIMESTAMPTZ, default: now(), not null)

                RLS: User can CRUD their own active cart (profile_id = auth.uid() AND status = 'active').

            user_cart_items:

                id (UUID, PK, default: uuid_generate_v4()) - Unique ID for this cart item instance.

                cart_id (UUID, FK to user_carts.id ON DELETE CASCADE, not null)

                base_product_id (UUID, FK to products.id, not null) - The main ticket/product being configured.

                quantity (INTEGER, default: 1, not null) - This will always be 1 for ConfigurableTicketItem logic, as each row represents one unique configuration.

                attendee_name (TEXT, nullable) - Name assigned by the booker to this specific ticket instance.

                selected_addons_json (JSONB, nullable)

                    Structure: List<{"productId": "addon_uuid", "quantity": 1}>. Stores only IDs and quantities. Full add-on details (name, price) are fetched from the products table for display.

                custom_form_data_json (JSONB, nullable)

                    Structure: Map<String (customFieldDefId), dynamic (value)>. Initially empty, populated during checkout.

                unit_price_at_add_cents (INTEGER, nullable) - Snapshot of base_product_id price when added.

                added_at (TIMESTAMPTZ, default: now(), not null)

                RLS: User can CRUD items belonging to their own active cart.

        Reasoning for Relational Cart: This structure (Option B from previous discussion) is chosen for better server-side queryability (e.g., analytics on popular add-ons in carts), easier data management if individual cart items need to be updated server-side, and aligns well with the order_items structure for a smoother transition during checkout. Storing only IDs for add-ons in selected_addons_json keeps the cart data light and ensures displayed add-on details are current until checkout.

    Sub-Module 1.2: Cart State Management (CartBloc) & Data Structures (Flutter)

        Task 1 (Flutter Models):

            ClientCartItem { id (cart_item_id from DB), cartId, baseProductId, baseProductName, baseProductPriceCents, attendeeName, List<ClientSelectedAddon> selectedAddons, Map<String, dynamic> customFormData, int quantity (always 1) }

            ClientSelectedAddon { productId: String, productName: String, productPriceCents: int, quantity: int } (productName & price populated after fetching product details).

            ClientCart { id (cart_id from DB), List<ClientCartItem> items, String? appliedPromoCodeId, String? appliedPromoCodeString }.

        Task 2 (BLoC): CartState to hold ClientCart? currentCart, calculated subtotal, displayDiscountAmount (based on applied code, actual discount confirmed by server), displayTaxAmount, displayGrandTotal.

            States: CartInitial, CartLoading, CartLoaded(ClientCart cart), CartSyncing, CartError.

        Task 3 (BLoC): CartEvents: LoadCart(), AddConfiguredItemToCart(ClientCartItem item), UpdateConfiguredItemInCart(ClientCartItem item), RemoveItemFromCart(String cartItemId), ApplyPromoCode(String promoCodeString), RemovePromoCode(), ClearCart().

        Task 4 (BLoC): CartBloc implementation:

            Manages currentCart state.

            For display, fetches full product details for baseProductId and each addonProductId to populate ClientCartItem and ClientSelectedAddon with names/prices.

            Calculates display totals (client-side estimation).

        Task 5 (Repository): BookingRepository methods:

            Future<ClientCart?> getActiveUserCartFromServer()

            Future<ClientCartItem> addItemToUserCartOnServer( baseProductId, attendeeName, List<{productId, quantity}> selectedAddons) (returns the created user_cart_items record mapped to ClientCartItem).

            Future<void> updateItemOnServer(ClientCartItem item)

            Future<void> removeItemFromUserCartOnServer(String cartItemId)

            Future<ClientCart?> applyPromoCodeToUserCartOnServer(String cartId, String promoCodeString) (server validates code minimally, returns updated cart with appliedPromoCodeId).

            Future<void> clearUserCartOnServer(String cartId).

        Task 6 (BLoC Integration & Local Cache):

            LoadCart: Fetch from server if logged in. Update shared_preferences as a quick local cache.

            Cart modification events: Optimistically update BLoC state, call repository to sync with backend, then update local cache on success.

        Task 7 (UI Prompt): "Login to save your cart across devices."

Phase 2: Product Configuration & Adding to Cart (Est. 1.5-2.5 Weeks)

    Sub-Module 2.1: UI for Configuring a ClientCartItem (Per-Ticket Customization)

        Task 1 (UI/BLoC - Event Detail Screen): When user intends to book a base product and specifies number of travelers (e.g., 2):

            Initiate a configuration flow for each traveler.

            UI Flow (Mobile Stepper/Tabs for each "Attendee X of Y"):

                Step 1: Assign Attendee Name: Input for "Attendee Name" (e.g., "John Doe", defaults to "Attendee 1"). Stored with the ClientCartItem being configured.

                Step 2: Select Ticket Tier (if applicable): If the chosen base_product_id has ticket_tier options, allow selection. The selected tier's product_id effectively becomes the base_product_id for this specific ClientCartItem.

                Step 3: Select Add-ons:

                    Fetch and display available products (type addon_..., active, within sale dates) where:

                        event_id matches the current event.

                        AND (parent_product_id IS NULL OR parent_product_id = selected base/tier product_id). This ensures only relevant add-ons for the chosen ticket are shown.

                        Respect products.requires_event_ticket.

                    Allow selection and quantity for each add-on. These form the List<ClientSelectedAddon> (initially just with IDs and quantities) for the ClientCartItem being configured.

        Task 2 (State): Manage the state of this multi-traveler, multi-step configuration flow (e.g., using a dedicated TicketConfigBloc or local widget state).

        Task 3 (Action): "Confirm Configuration for Attendee X" saves one ClientCartItem. After all attendees are configured, an "Add All [X] Tickets to Cart" button dispatches multiple AddItemToCart events to CartBloc.

        Decision Point: Custom form filling (participant_custom_field_definitions) is deferred to the dedicated "Attendee Details Screen" in the checkout phase to keep this initial configuration focused and faster.

    Sub-Module 2.2: Cart Screen UI Enhancements (cart_screen.dart)

        Task 1 (UI): Display each ClientCartItem: base product/tier name & price, assigned attendee name, list of selected add-ons with their names, quantities & prices.

        Task 2 (UI): "Edit Configuration" button per item: Re-opens the configuration UI (Sub-Module 2.1) pre-filled for that ClientCartItem.

        Task 3 (UI): Promo code input uses CartBloc.ApplyPromoCode.

Phase 3: Checkout Flow - Attendee Details & Order Review (Est. 2-2.5 Weeks)

    Context: User proceeds from Cart Screen. Requires authentication.

    Sub-Module 3.1: Attendee Details Screen (attendee_details_screen.dart)

        Task 1 (BLoC): CheckoutBloc initialized with ClientCart from CartBloc.

            CheckoutState holds cart items and Map<String cartItemId, Map<String customFieldDefId, dynamic> collectedCustomFormData>.

        Task 2 (Data Fetching): BookingRepository method to fetch all participant_custom_field_definitions relevant to all base_product_id and selected addon_product_ids present in the ClientCartItems.

        Task 3 (UI - Stepper/Tabbed Flow per Cart Item "Ticket"):

            Navigation: "Attendee Details (Ticket X of Y)". User navigates through each ticket instance.

            For each ClientCartItem:

                Display/Confirm attendeeName.

                Dynamically render forms based on its specific participant_custom_field_definitions (for its base product and selected add-ons).

                Validate inputs; store in CheckoutBloc.state.collectedCustomFormData keyed by ClientCartItem.id.

        Task 4 (Navigation): "Continue to Review Order" button (enabled when all required fields for all tickets are valid).

    Sub-Module 3.2: Review Order Screen (review_order_screen.dart)

        Task 1 (UI): Comprehensive summary:

            Each ClientCartItem: base product, add-ons, attendee name. Quick link to view/edit its custom field data (navigates back to the relevant step in Attendee Details).

            Subtotal. Applied Promo Code (name/string).

            VAT Breakdown: Display "Prices include VAT ([Fixed X]%)". Line item "VAT ([Fixed X]%): €Y.YY" (calculated based on items marked is_taxable with the platform's fixed EU VAT rate for MVP).

            Grand Total.

        Task 2 (UI): Billing address section.

        Task 3 (Navigation): "Proceed to Payment".

Phase 4: Payment & Confirmation (Est. 1.5-2 Weeks)

    Sub-Module 4.1: Backend - /create-payment-intent Edge Function

        Task 1 (Edge Function):

            Input: List<ClientCartItemPayload> (derived from CheckoutBloc state - includes baseProductId, attendeeName, List<{productId, quantity}> selectedAddons, Map<customFieldDefId, value> customFormData), promoCodeIdIfApplied, billingAddress.

            Server-Side Validation & Calculation:

                Re-validate product availability, active status, sale dates, prices.

                Re-validate add-on eligibility (parent product, requires ticket).

                If promoCodeIdIfApplied, fetch promo_codes record, validate applicability (org, event, products, usage limits, dates, min order), calculate actual discount amount.

                Calculate tax for each taxable item based on fixed VAT rate.

                Calculate final total.

            Database Writes (Transaction):

                Create orders record (status = 'pending_payment', link order_group_id, store calculated amounts: subtotal, discount, tax, total).

                If promo code applied, create order_discounts record.

                For each ClientCartItemPayload:

                    Create order_items for base product (snapshotting price, name, type). Store attendeeName in attendee_information.

                    Create order_items for each selected add-on (snapshotting price, name, type).

                    Create participant_custom_field_values records from customFormData, linking to the new order_items.id and profile_id of the buyer (or specific attendee if applicable).

            Create Stripe PaymentIntent: amount (final total), currency, metadata: { order_id: newOrderId, user_id: auth.uid() }.

            Return { client_secret, order_id, calculatedTotal, calculatedTax, calculatedDiscount } (so frontend can display final confirmed amounts).

    Sub-Module 4.2: Flutter - Payment Screen (payment_screen.dart) & Stripe Integration

        Task 1 (UI): Display final confirmed amounts from /create-payment-intent response.

        Task 2 (UI): Upon receiving client_secret and order_id:

            Display final amount again.

            Integrate flutter_stripe's CardField or PaymentSheet.

        Task 3 (Stripe Payment): Use Stripe.instance.confirmPayment(...).

        Task 4 (UI Feedback): On success, navigate to Order Confirmation. On failure, show error.

    Sub-Module 4.3: Backend - /stripe-webhooks Edge Function & Ticket Issuance

        Task 1 (Edge Function - payment_intent.succeeded):

            Update orders record: status = 'paid', paid_at, store Stripe IDs (payment_intent_id, charge_id, receipt_url, payment_method_details_json).

            Ticket Issuance: For each order_item in the paid order:

                Fetch its product to check product.requires_separate_verification_qr.

                If true OR product.type is ticket_base or ticket_tier:

                    For order_item.quantity (usually 1 for these configured items): Generate unique qr_code_data. Create issued_tickets record, linking to order_item_id, buyer's user_id (or specific attendee if possible to link), event_id, product_id. Use attendee_name_override from order_items.attendee_information.

        payment_intent.payment_failed: Update orders.status.

    Sub-Module 4.4: Order Confirmation Screen (Flutter) (order_confirmation_screen.dart)

            Task 1 (Screen): Display "Order Confirmed!", order ID, summary. Link to "My Orders".

            Task 2 (Info): Inform about ticket availability in "My Tickets" (asynchronous webhook processing).

