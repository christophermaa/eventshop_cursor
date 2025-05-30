# Development Plan: Event Details - Activities & Add-ons Tab

**Version:** 1.0
**Date:** 2025-05-30
**Associated Feature:** Event Details Screen (Activities Tab)
**Project Phase:** 2.2 (Event Detail View Implementation)

## 1. Overview

This plan outlines the development steps for implementing the "Activities & Add-ons" tab within the `EventDetailScreen`. The primary goal is to display various products associated with an event, categorized for clarity. This includes setting up the necessary BLoC for state management, a repository for data fetching, and creating distinct UI components for different product types.

This initial implementation focuses on *displaying* available products. Product selection, cart, and booking functionalities are planned for Phase 3.

## 2. Alignment

-   **Database Schema:** Aligns with `database_schema.md` (v2.3.0), particularly the `products` table and `product_type_enum`.
-   **Project Roadmap:** Aligns with `project_overview_and_roadmap.md` (Phase 2.2).
-   **Architecture:** Follows the established feature-first BLoC architecture.

## 3. Core Tasks

### 3.1. Data Layer & Model

#### 3.1.1. `ProductModel` Enhancement (`lib/shared/models/product_model.dart`)

-   **Action:** Define/update the `ProductModel` to reflect the fields available in the `products` database table (see below).
-   **Schema Alignment:**
    -   All fields should match the latest `products` table schema exactly for robust type-safety and future-proofing.
    -   Use `@JsonKey` for mapping JSON fields, and document any differences between backend and frontend naming.
-   **Fields:**
    -   `id` (String/UUID)
    -   `eventId` (String/UUID, nullable)
    -   `organizationId` (String/UUID)
    -   `name` (String)
    -   `descriptionHtml` (String, nullable)
    -   `type` (`ProductTypeEnum`)
    -   `parentProductId` (String/UUID, nullable)
    -   `unitPriceCents` (int)
    -   `currency` (String)
    -   `totalQuantityAvailable` (int, nullable)
    -   `remainingQuantity` (int, nullable)
    -   `maxPerOrder` (int, nullable)
    -   `minPerOrder` (int, nullable)
    -   `saleStartDatetime` (DateTime, nullable)
    -   `saleEndDatetime` (DateTime, nullable)
    -   `isTaxable` (bool)
    -   `taxCodeId` (String, nullable)
    -   `requiresEventTicket` (bool)
    -   `requiresSeparateVerificationQr` (bool)
    -   `isStandalone` (bool)
    -   `isActive` (bool)
    -   `displayOrder` (int)
    -   `metadata` (Map<String, dynamic>, nullable)
    -   `createdAt` (DateTime)
    -   `updatedAt` (DateTime)
-   **Best Practices:**
    -   Use `final` for all fields for immutability.
    -   Use `Equatable` for value comparison in BLoC states/events.
    -   Add thorough Dart doc comments for all fields and the class itself.
    -   Use sound null safety; nullable fields should be correctly typed.
    -   Use code generation (`json_serializable`, `build_runner`) for serialization.
    -   Use constructor injection and `copyWith` for easy updates and testing.
    -   If images or additional media are needed, consider referencing via the `metadata` field for now (future-proof for extensibility).
-   **Comments:**
    -   The `parentProductId` enables product variations or bundles (e.g., merchandise sizes, ticket tiers).
    -   `metadata` allows for flexible, type-specific extensions (e.g., dietary info for food, size charts for merch).
    -   `isActive`, `isStandalone`, and `requiresEventTicket` support advanced business logic and UI filtering.
    -   All monetary values should be handled in cents for currency safety (no floats).
-   **UX/Scalability:**
    -   Always display product availability and enforce order limits in the UI using `remainingQuantity`, `maxPerOrder`, `minPerOrder`.
    -   Use `displayOrder` for custom sorting in the UI.
    -   For scalability, keep the model extensible (especially `metadata`) and avoid hardcoding product logic in the UI layer.
    -   For multi-organization or org-wide products (e.g., org merch), handle `eventId` as nullable and filter accordingly in the UI.
-   **Testing:**
    -   Ensure all model conversions are covered by unit tests.
    -   Validate that new DB fields are surfaced in the model and UI as the schema evolves.
-   **Future-proofing:**
    -   As new product types or requirements emerge, prefer extending `metadata` and updating enums, rather than breaking changes to the model structure.
    -   Consider internationalization/localization for `name` and `descriptionHtml` in later phases.
-   **Reference:**
    
    > #### `products` Table Schema (as of 2025-05-30)
    > *All sellable items: tickets, tiers, add-ons, merchandise.*
    > -   `id` (uuid, pk, default: `uuid_generate_v4()`)
    > -   `event_id` (uuid, nullable)
    >     *References `events(id)` ON DELETE CASCADE. Null if org-wide merchandise.*
    > -   `organization_id` (uuid, not null)
    >     *References `organizations(id)` ON DELETE CASCADE.*
    > -   `name` (text, not null)
    > -   `description_html` (text, nullable)
    > -   `type` (product_type_enum, not null)
    >     *Uses `product_type_enum` (`ticket_base`, `ticket_tier`, `addon_activity`, etc.).*
    > -   `parent_product_id` (uuid, nullable)
    >     *References `products(id)` ON DELETE SET NULL.*
    > -   `unit_price_cents` (integer, default: 0, not null)
    > -   `currency` (text, not null)
    > -   `total_quantity_available` (integer, nullable)
    > -   `remaining_quantity` (integer, nullable)
    > -   `max_per_order` (integer, nullable)
    > -   `min_per_order` (integer, default: 1, nullable)
    > -   `sale_start_datetime` (timestamptz, nullable)
    > -   `sale_end_datetime` (timestamptz, nullable)
    > -   `is_taxable` (boolean, default: `true`, not null)
    > -   `tax_code_id` (text, nullable)
    > -   `requires_event_ticket` (boolean, default: `false`, not null)
    > -   `requires_separate_verification_qr` (boolean, default: `false`, not null)
    > -   `is_standalone` (boolean, default: `false`, not null)
    > -   `is_active` (boolean, default: `true`, not null)
    > -   `display_order` (integer, default: 0, not null)
    > -   `metadata` (jsonb, nullable)
    > -   `created_at` (timestamptz, default: `now()`, not null)
    > -   `updated_at` (timestamptz, default: `now()`, not null)

#### 3.1.2. `ProductRepository` (`lib/features/event_details/data/repositories/product_repository.dart`)

-   **Action:** Create a new `ProductRepository`.
-   **Responsibilities:**
    -   Fetch a list of `ProductModel`s for a given `eventId` from the Supabase `products` table.
    -   Handle potential errors during data fetching (network issues, database errors).
-   **Methods:**
    -   `Future<List<ProductModel>> getProductsForEvent(String eventId);`

### 3.2. State Management (BLoC)

**Location:** `lib/features/event_details/presentation/bloc/product/`

#### 3.2.1. `ProductEvent` (`product_event.dart`)

-   **Action:** Create `ProductEvent`.
-   **Events:**
    -   `LoadProductsRequested(String eventId)`: Triggered to fetch products for a specific event.

#### 3.2.2. `ProductState` (`product_state.dart`)

-   **Action:** Create `ProductState`.
-   **States (all extend `Equatable`):**
    -   `ProductInitial()`: Initial state.
    -   `ProductLoadInProgress()`: State while products are being fetched.
    -   `ProductLoadSuccess(List<ProductModel> allProducts, Map<ProductTypeEnum, List<ProductModel>> categorizedProducts)`: State when products are successfully fetched and categorized.
        -   `allProducts`: The complete list of products.
        -   `categorizedProducts`: Products grouped by their `ProductTypeEnum` for easy consumption by the UI.
    -   `ProductLoadFailure(String errorMessage)`: State when an error occurs during fetching.

#### 3.2.3. `ProductBloc` (`product_bloc.dart`)

-   **Action:** Create `ProductBloc`.
-   **Dependencies:** `ProductRepository` (injected).
-   **Logic:**
    -   On `LoadProductsRequested` event:
        1.  Emit `ProductLoadInProgress`.
        2.  Call `productRepository.getProductsForEvent(eventId)`.
        3.  On success:
            -   Categorize the fetched products based on `ProductTypeEnum`.
            -   Emit `ProductLoadSuccess` with both the full list and the categorized map.
        4.  On failure:
            -   Emit `ProductLoadFailure` with an appropriate error message.

### 3.3. UI Layer (`ActivitiesTab` and Shared Widgets)

#### 3.3.1. `ActivitiesTab` (`lib/features/event_details/presentation/widgets/tabs/activities_tab/activities_tab.dart`)

-   **Action:** Refactor the existing placeholder `ActivitiesTab`.
-   **Responsibilities:**
    -   Integrate with `ProductBloc` using `BlocProvider` (likely provided higher up in `EventDetailScreen`) and `BlocBuilder`.
    -   Display a loading indicator when `ProductBloc` state is `ProductLoadInProgress`.
    -   Display an error message when state is `ProductLoadFailure`.
    -   When state is `ProductLoadSuccess`, render products in categorized sections.
-   **Structure:**
    -   Use `ListView` or `Column` with `SingleChildScrollView` for overall layout.
    -   Create distinct sections for each product category group.
    -   Each section will have a title (e.g., "Activities & Rentals", "Food & Beverage").
    -   If a category has no products, either hide the section or display a "No items available" message for that section.

#### 3.3.2. Product Category Sections & Filtering Logic

The `ActivitiesTab` will display products grouped as follows, using the `categorizedProducts` map from `ProductLoadSuccess` state. **Activities** and **Rentals** are now distinct sections:

1.  **Activities:**
    -   **Product Types:** `ProductTypeEnum.addonActivity`
    -   **Widget:** `ActivityListItemWidget`
2.  **Rentals:**
    -   **Product Types:** `ProductTypeEnum.addonRental`
    -   **Widget:** `RentalListItemWidget`
3.  **Services:**
    -   **Product Types:** `ProductTypeEnum.addonService`
    -   **Widget:** `ServiceListItemWidget`
4.  **Food & Beverage:**
    -   **Product Types:** `ProductTypeEnum.addonFoodBev`
    -   **Widget:** `FoodBevListItemWidget`
5.  **Merchandise:**
    -   **Product Types:** `ProductTypeEnum.merchandiseEvent`, `ProductTypeEnum.merchandiseOrg`
    -   **Widget:** `MerchandiseListItemWidget`
6.  **Tickets & Passes:**
    -   **Product Types:** `ProductTypeEnum.ticketBase`, `ProductTypeEnum.ticketTier`
    -   **Widget:** `TicketListItemWidget`

- Each section should have a clear, modern M3-compliant header and use spacing, color, and typography from `app_theme.dart` and constants from `app_constants.dart`.
- If a category has no products, either hide the section or display a "No items available" message for that section. Preferably hide the section.
- Widgets should be visually distinct but consistent in layout, padding, and accessibility.

#### 3.3.3. Shared Product Item Widgets

**Location:** `lib/shared/widgets/products/` (new directory)

Create reusable stateless widgets for displaying individual product items. Each widget will take a `ProductModel` as a parameter. This makes them available for use in ActivitiesTab, Cart, Booking, and any other feature that needs to display products.

-   **`ActivityListItemWidget(product: ProductModel)`:**
    -   Displays: Name, image (if available), price, short description.
    -   Layout: Card-based or list tile. Use M3 Card/ListTile, theme colors, and spacing from `app_theme.dart`.
-   **`RentalListItemWidget(product: ProductModel)`:**
    -   Displays: Name, image (if available), price, rental period/notes if available.
    -   Layout: Card-based or list tile, visually distinct from activities but consistent in style.
-   **`ServiceListItemWidget(product: ProductModel)`:**
    -   Displays: Name, price, short description.
    -   Layout: Simpler list tile, may not always have an image.
-   **`FoodBevListItemWidget(product: ProductModel)`:**
    -   Displays: Name, image (if available), price, dietary icons (if applicable, future enhancement).
    -   Layout: Card-based, potentially with options if the product has variations (future).
-   **`MerchandiseListItemWidget(product: ProductModel)`:**
    -   Displays: Name, image, price, sizes/variants (if applicable, display basic info for now).
    -   Layout: Card-based.
-   **`TicketListItemWidget(product: ProductModel)`:**
    -   Displays: Name (e.g., "Early Bird Tier"), price, benefits/description, availability status.
    -   Layout: Card or distinct list item, clearly differentiating it as a ticket/pass.

- All widgets must:
    - Use theme colors, typography, and spacing from `app_theme.dart` and `app_constants.dart`.
    - Be accessible (semantic labels, tap targets, contrast).
    - Be visually consistent and modern (Material 3, elevation, rounded corners, etc).

### 3.4. Integration

-   **`EventDetailScreen` (`lib/features/event_details/presentation/screens/event_detail_screen.dart`):**
    -   Ensure `ProductBloc` is provided to the widget tree, likely via a `MultiBlocProvider` if other BLoCs are also used for this screen.
    -   The `ProductBloc` should be initialized by dispatching `LoadProductsRequested(eventId)` when the `EventDetailScreen` loads or when the event ID becomes available.

## 4. File Structure (New/Modified)

```
lib/
├── shared/
│   ├── models/
│   │   └── product_model.dart (Modified/Defined)
│   └── widgets/
│       └── products/                  (New Directory)
│           ├── activity_list_item_widget.dart         (New)
│           ├── rental_list_item_widget.dart         (New)
│           ├── service_list_item_widget.dart         (New)
│           ├── food_bev_list_item_widget.dart        (New)
│           ├── merchandise_list_item_widget.dart     (New)
│           └── ticket_list_item_widget.dart          (New)
└── features/
    └── event_details/
        ├── data/
        │   └── repositories/
        │       └── product_repository.dart (New)
        └── presentation/
            ├── bloc/
            │   └── product/                (New Directory)
            │       ├── product_bloc.dart   (New)
            │       ├── product_event.dart  (New)
            │       └── product_state.dart  (New)
            ├── screens/
            │   └── event_detail_screen.dart (Modified - BLoC provision)
            └── widgets/
                └── tabs/
                    └── activities_tab/
                        └── activities_tab.dart (Modified)
```

> **Note:** All reusable product widgets are now located in `lib/shared/widgets/products/` for easy reuse across features (e.g., cart, booking, event details, etc.).


## 5. Future Considerations (Post Phase 2.2)

-   **Product Variations:** Handling products with multiple options (e.g., sizes, colors for merchandise; dietary options for food).
-   **Detailed Product View:** Clicking on a product item might navigate to a more detailed product screen (if necessary beyond what's shown in the list item).
-   **Interactivity:** Adding selection mechanisms (checkboxes, quantity steppers) for Phase 3 (Booking/Cart).
-   **Real-time Availability:** More sophisticated handling of `availability_json` for real-time stock updates (if required).

## 6. Testing Considerations

-   Unit tests for `ProductBloc` (mocking `ProductRepository`).
-   Unit tests for `ProductRepository` (mocking Supabase client calls).
-   Widget tests for individual product item widgets and the `ActivitiesTab` (mocking `ProductBloc` states).

This plan provides a structured approach to implementing the Activities & Add-ons tab. Adjustments can be made as development progresses and more insights are gained.
