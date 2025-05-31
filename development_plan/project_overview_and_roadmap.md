# EventShop Project Overview & Development Roadmap

**Version:** 1.2
**Date:** May 2025
**Author:** [Your Development Team]

---

## 1. Executive Summary

EventShop is a comprehensive event and trip marketplace platform built with Flutter and Supabase, targeting the Nordic market initially. The platform connects event organizers with attendees through a flexible system that supports diverse event types from multi-day international trips to local concerts and workshops. The platform serves two primary user groups:

1. **Organizers (SaaS Clients)** - Event/trip organizations that create and manage events, sell various product types (tickets, add-ons, merchandise), manage attendees, and engage with customers.
2. **Attendees (End Users)** - Users who discover, book, and manage their participation in events.

The project follows a feature-first architecture using BLoC pattern for state management, with a PostgreSQL database managed via Supabase. The initial MVP will focus on a web application with future plans for native mobile apps (iOS/Android).

---

## 2. Current Project Status

The project has progressed beyond initial setup, with significant foundational work and feature development underway. Completed components include:

- **Database & Backend:**
    - Comprehensive database schema design (refer to `database_schema.md`).
    - Supabase backend initialized, including Auth.
    - (RLS policies, database functions, and triggers are assumed to be in progress or designed as per original documentation).
- **Core Application Infrastructure:**
    - Robust project structure following a feature-first architecture within the `lib` directory.
    - Dependency management via `pubspec.yaml` with key packages for state management, routing, UI, and backend integration.
    - Environment configuration using `assets/.env` files, loaded via `flutter_dotenv`.
    - Main application entry point (`main.dart`) configured with:
        - Global BLoC observer (`SimpleBlocObserver`).
        - Dependency injection using `MultiProvider` for repositories (e.g., `AuthRepositoryImpl`, `UserProfileRepositoryImpl`) and BLoCs.
        - Initialization of core BLoCs: `AuthBloc`, `ProfileBloc`, and `SettingsBloc`.
    - Navigation implemented using `go_router` (`AppRouter`), including auth-aware routing logic.
    - Application-wide theming (`AppTheme` for Material 3) and localization setup (`AppLocalizations`).
    - Global error handling using `runZonedGuarded`.
- **Feature Development (Initial Stages):**
    - Scaffolding and initial logic for multiple feature modules within `lib/features/`, including:
        - `authentication`: Contains BLoCs, repositories, models, and UI screens for login/signup (approx. 41 files/dirs).
        - `user_profile`: Manages user data and settings, with `ProfileBloc`, `SettingsBloc`, repositories, and models (approx. 18 files/dirs).
        - `events_discovery` (approx. 17 files/dirs), `event_details` (approx. 46 files/dirs), `booking` (approx. 5 files/dirs), `user_tickets` (approx. 6 files/dirs), `search` (approx. 17 files/dirs): Core user-facing features under development.
        - `organization_admin` (approx. 5 files/dirs), `platform_admin` (approx. 1 file/dir): For administrative functionalities.
        - `splash` (approx. 2 files/dirs), `messages` (approx. 1 file/dir), `user_orders` (directory exists): Supporting features.
    - Shared components in `lib/shared/` including numerous models (approx. 26) and widgets (approx. 19).

Next steps involve implementing the core functionality following the roadmap outlined in this document.

---

## 3. Technology Stack

### Core Technologies
- **Frontend Framework:** Flutter (Web for MVP, iOS/Android planned)
- **Programming Language:** Dart with sound null safety
- **Backend:** Supabase (PostgreSQL, Auth, Storage, Edge Functions)
- **State Management:** BLoC / `flutter_bloc` package
- **Routing:** `go_router` package
- **Payment Gateway:** Stripe (Payment Intents API, `flutter_stripe`)
- **UI Framework:** Material 3 Design System

### Key Dependencies
- **Backend & Database:**
    - `supabase_flutter`: For Supabase integration (Auth, Database, Storage).
    - `http`: For direct HTTP calls, potentially to Edge Functions.
- **State Management:**
    - `flutter_bloc`: Core BLoC library.
    - `provider`: For dependency injection, used with `MultiProvider` in `main.dart`.
    - `equatable`: For value comparison in BLoC states/events.
- **Routing & Navigation:**
    - `go_router`: Declarative routing.
- **UI & UX:**
    - `google_fonts`: For custom fonts.
    - `intl`: For internationalization and localization.
    - `flutter_localizations` (SDK): For framework localization.
    - `country_code_picker`, `country_picker`: For country selection UI.
    - `phone_form_field`: For formatted phone number input.
    - `pinput`: For PIN input fields (e.g., OTP).
    - `cached_network_image`: For displaying and caching network images.
    - `flutter_svg`: For rendering SVG images.
    - `shimmer`: For loading placeholder UIs.
    - `flutter_html`: For rendering HTML content.
- **Payments:**
    - `flutter_stripe`: For Stripe integration. (`flutter_stripe_web` is noted in `pubspec.yaml` but commented out; can be enabled if web-specific Stripe features are needed).
- **Utilities:**
    - `flutter_dotenv`: For managing environment variables.
    - `logger`: For application logging.
    - `shared_preferences`: For simple key-value local storage.
    - `dartz`: For functional programming constructs (e.g., `Either`).
    - `uuid`: For generating unique identifiers.
    - `path_provider`: For accessing file system paths.
    - `url_launcher`: For launching URLs.
- **Media & Scanning:**
    - `qr_flutter`: For generating QR codes.
    - `mobile_scanner`: For scanning QR codes/barcodes.
    - `image_picker`, `image_cropper`: For selecting and cropping images.
- **Development & Code Generation:**
    - `json_annotation`: Annotations for `json_serializable`.
    - Dev Dependencies: `json_serializable`, `build_runner` (for model/asset code generation), `flutter_lints`.

---

## 4. Architecture Overview

### Feature-First Organization
The project follows a feature-first architecture with the following directory structure:

```
lib/
├── main.dart                   # Main entry point of the application. Handles:
│                               #   - Initialization of critical services (Supabase, DotEnv).
│                               #   - Setup of global BLoC observer (`SimpleBlocObserver`).
│                               #   - Dependency injection using `MultiProvider` for BLoCs and Repositories.
│                               #   - Running the root widget `EventShopApp`.
├── app.dart                    # Contains an `App` widget (also a `StatelessWidget` with `MaterialApp.router`).
│                               # `EventShopApp` in `main.dart` is the current effective root. This file might be an
│                               # alternative setup or legacy code. (Consider for refactoring/cleanup).
│
├── core/                       # App-wide, non-feature-specific infrastructure & utilities
│   ├── config/                 # App configuration
│   │   ├── app_config.dart
│   │   └── app_constants.dart
│   ├── navigation/             # Routing setup
│   │   ├── app_router.dart
│   │   └── route_names.dart
│   ├── network/                # API client setup
│   │   ├── supabase_client.dart
│   │   └── http_client.dart    # For Edge Functions
│   ├── theme/                  # Global UI styling
│   │   ├── app_theme.dart
│   │   └── ...
│   ├── utils/                  # Generic utility functions
│   │   ├── date_formatter.dart
│   │   └── ...
│   └── error_handling/         # Global error management
│       ├── app_exception.dart
│       └── failure.dart        # Simplified error/failure representation for BLoCs
│
├── shared/                     # Code shared across MULTIPLE features
│   ├── models/                 # Commonly used data models (with fromJson/toJson)
│   │   ├── user_model.dart     # Now might be directly used by features if simple
│   │   ├── event_model.dart    # Base event structure if widely used
│   │   ├── product_model.dart  # Base product structure
│   │   └── ...
│   ├── widgets/                # Common UI widgets used across many features
│   │   ├── custom_app_bar.dart
│   │   ├── loading_indicator.dart
│   │   └── ...
│   └── localization/           # Internationalization
│
└── features/                   # Feature-specific modules
    ├── authentication/
    │   ├── data/
    │   │   ├── models/         # Auth-specific request/response models (LoginCredentials)
    │   │   └── auth_repository.dart # Now contains data fetching logic (interacts with Supabase/network)
    │   ├── presentation/
    │   │   ├── bloc/
    │   │   │   ├── auth_bloc.dart  # BLoC directly calls AuthRepository methods
    │   │   │   ├── auth_event.dart
    │   │   │   └── auth_state.dart
    │   │   ├── screens/
    │   │   │   ├── login_screen.dart
    │   │   │   └── onboarding_flow_screen.dart
    │   │   └── widgets/
    │   └── authentication.dart
    │
    ├── user_profile/
    │   ├── data/
    │   │   ├── models/         # (e.g., UserSettingsModel)
    │   │   └── user_profile_repository.dart # Fetches/updates profile & settings
    │   ├── presentation/
    │   │   ├── bloc/           # (ProfileBloc - calls UserProfileRepository)
    │   │   ├── screens/
    │   │   │   ├── profile_screen.dart
    │   │   │   └── user_settings_screen.dart
    │   │   └── widgets/
    │   └── user_profile.dart
    │
    ├── events_discovery/
    │   ├── data/
    │   │   ├── models/         # (e.g., EventCardModel - can reuse shared.event_model or extend)
    │   │   └── event_discovery_repository.dart
    │   ├── presentation/
    │   │   ├── bloc/           # (EventListBloc - calls EventDiscoveryRepository)
    │   │   ├── screens/
    │   │   └── widgets/
    │   └── events_discovery.dart
    │
    ├── event_details/
    │   ├── data/
    │   │   ├── models/         # (FullEventDetailModel - might compose shared models)
    │   │   └── event_detail_repository.dart
    │   ├── presentation/
    │   │   ├── bloc/           # (EventDetailBloc - calls EventDetailRepository)
    │   │   ├── screens/
    │   │   └── widgets/
    │   └── event_details.dart
    │
    ├── booking/                # Cart, checkout, payment
    │   ├── data/
    │   │   ├── models/         # (CartItemModel, OrderModel - may reuse shared.order_model)
    │   │   └── booking_repository.dart # Handles creating payment intents, confirming orders
    │   ├── presentation/
    │   │   ├── bloc/           # (CartBloc, CheckoutBloc)
    │   │   ├── screens/
    │   │   └── widgets/
    │   └── booking.dart
    │
    ├── user_tickets/
    │   ├── data/
    │   │   ├── models/         # (UserTicketDisplayModel)
    │   │   └── user_tickets_repository.dart
    │   ├── presentation/
    │   │   ├── bloc/           # (MyTicketsBloc)
    │   │   ├── screens/
    │   │   └── widgets/
    │   └── user_tickets.dart
    │
    ├── organization_admin/     # Top-level feature for organizer tools
    │   ├── core/               # Shared elements within org_admin (e.g., OrgAdminScaffold)
    │   ├── data/               # Repositories specific to org admin tasks
    │   │   └── org_admin_main_repository.dart # Example
    │   ├── presentation/
    │   │   ├── bloc/           # (OrgDashboardBloc)
    │   │   ├── screens/        # (OrgDashboardScreen)
    │   │   └── widgets/
    │   ├── sub_features/       # Each sub-feature follows the simplified data/presentation structure
    │   │   ├── event_management/
    │   │   │   ├── data/
    │   │   │   │   └── event_crud_repository.dart
    │   │   │   ├── presentation/
    │   │   │   │   ├── bloc/
    │   │   │   │   └── screens/
    │   │   │   └── ...
    │   │   ├── product_management/
    │   │   └── ...
    │   └── organization_admin.dart
    │
    └── platform_admin/         # Top-level feature for super admin tools
        ├── ...                 # (Follows similar simplified data/presentation structure)
        └── platform_admin.dart
```

### State Management (BLoC Pattern)
The application uses a strict BLoC pattern for state management:
- **Events:** Represent user actions or lifecycle events
- **States:** Represent immutable UI states (using Equatable for efficient comparisons)
- **BLoCs:** Process events, interact with repositories, emit new states
- **Repositories:** Abstract data sources (Supabase client, Edge Functions)

### Database Schema Highlights
The schema has been carefully designed for flexibility and security:

#### Product & Ticketing System
- **`products` table:** Central repository for all sellable items with a flexible `type` field:
  - Ticket base products (`ticket_base`) - Standard event tickets
  - Ticket tier products (`ticket_tier`) - Different ticket levels (GA, VIP, etc.)
  - Add-on products (activities, rentals, food/beverage) - Optional extras
  - Merchandise - Physical items for purchase

- **`issued_tickets` table:** Generated after payment confirmation, containing:
  - Unique QR code data for verification
  - Links to associated order_item, event, and product
  - Status tracking (active, checked-in, voided)
  - Check-in data and history

This approach allows for:
- Flexible product configurations (parent-child relationships for add-ons)
- Separation between products (what's for sale) and issued tickets (the actual entitlements)
- QR code-based verification at events
- Supporting free or paid add-ons that may require their own verification

### Security Architecture
- **Row Level Security (RLS):** Primary database-level security with policies per table
- **Helper Functions:** SQL functions like `is_platform_super_admin()` and `is_org_member_with_role()` for policy evaluation
- **API Authorization:** Backend validation for auth, roles, and plan feature limits
- **Edge Functions:** Secure server-side operations (payment processing, webhook handling)
- **GDPR Compliance:** Explicit consent tracking, data access/deletion mechanisms

---

## 5. Development Roadmap

### Phase 1: Core Infrastructure (4 weeks)
1. **Project Setup & Initial Configuration** (1 week)
   - Complete Flutter project structure setup following the feature-first architecture
   - Configure Supabase client with proper error handling
   - Implement Material 3 theme with brand colors
   - Set up navigation structure with `go_router` and proper route guards

2. **Authentication & User Profile** (2 weeks)
   - Implement Supabase Auth with email/password
   - Create login/signup screens with proper validation
   - Implement post-authentication onboarding flow with required GDPR consents
   - Create user profile management screens
   - Implement user settings management (notification preferences, accessibility settings)

3. **Core Models & Repositories** (1 week)
   - Implement model classes based on database schema
   - Create repository layer with proper error handling
   - Set up BLoC patterns for key features

### Phase 2: Events Discovery & Details (4 weeks)
1. **Events Listing & Discovery** (2 weeks)
   - Implement event browsing with filtering by categories and tags
   - Create responsive event card widgets for various screen sizes
   - Implement saved/favorited events functionality
   - Build search functionality with filters

2. **Event Details** (2 weeks)
   - Create detailed event pages with tabbed information sections
   - Implement itinerary display for trips with day-by-day breakdown
   - Show available product types (tickets, add-ons, merchandise)
   - Add related events recommendations (not implemented yet)

### Phase 3: Product Selection & Checkout (4 weeks)
1. **Product Selection** (2 weeks)
   - Implement product selection UI with ticket tiers and add-ons
   - Create shopping cart functionality with persistent state
   - Build participant custom fields collection forms
   - Implement quantity selectors with inventory validation

2. **Checkout & Payment** (2 weeks)
   - Implement Stripe integration with Payment Intents API
   - Create secure checkout flow with Edge Functions
   - Implement order confirmation and status polling for ticket generation
   - Set up ticket generation via webhook (following the strict security model)

### Phase 4: Ticket Management & Verification (2 weeks)
1. **My Tickets Section** (1 week)
   - Create tickets listing screen with filtering options
   - Implement QR code display for issued tickets
   - Add ticket details view with all relevant information
   - Implement ticket sharing/transfer functionality (if in scope)

2. **Ticket Verification** (1 week)
   - Build QR code scanning functionality for organizers
   - Implement check-in process with status updates
   - Create offline mode for verification (if in scope)

### Phase 5: Organization Admin Panel (5 weeks)
1. **Organization Profile & Members** (1 week)
   - Create organization profile setup/editing
   - Implement organization member management with role-based access
   - Add organization settings and branding options

2. **Event Creation & Management** (2 weeks)
   - Build comprehensive event creation/editing forms
   - Create itinerary builder with reorderable items
   - Implement image upload and management
   - Add event publishing workflow

3. **Product & Inventory Management** (1 week)
   - Create product management interface (tickets, add-ons, merchandise)
   - Implement inventory tracking and remaining quantity updates
   - Build pricing and availability settings

4. **Sales & Attendees Management** (1 week)
   - Implement orders and sales dashboard with analytics
   - Create attendee management tools with filtering and export
   - Build QR code ticket verification tools
   - Implement check-in analytics

### Phase 6: Platform Admin Features (2 weeks)
1. **Admin Dashboard** (1 week)
   - Create secure platform admin authentication
   - Build organization verification tools
   - Implement user management for admins

2. **Platform Settings** (1 week)
   - Create categories and tags management
   - Implement subscription plans and features management
   - Add system-wide settings

### Phase 7: Testing & Optimization (3 weeks)
1. **Testing** (2 weeks)
   - Conduct comprehensive testing across all features
   - Focus on payment and ticket flows (most critical)
   - Test edge cases like offline behavior, network failures
   - Implement automated tests for core functionality

2. **Optimization & Polishing** (1 week)
   - Optimize performance (especially list rendering)
   - Improve UI/UX details and animations
   - Polish visual consistency and responsiveness
   - Implement analytics and monitoring

### Phase 8: Deployment & Documentation (2 weeks)
1. **Deployment** (1 week)
   - Deploy web application (Vercel/Netlify)
   - Configure production environment and secrets
   - Set up monitoring and analytics
   - Implement error tracking

2. **Documentation** (1 week)
   - Complete user documentation and help guides
   - Finalize developer documentation
   - Create onboarding guides for organizers
   - Document API endpoints and data flows

---

## 6. Feature Priorities & MVP Scope

### MVP Core Features
- **User Authentication & Profiles**
  - Email/password authentication
  - Profile management with GDPR consents
  - Basic notification preferences

- **Event Discovery & Details**
  - Browsing events by category
  - Detailed event information
  - Event image galleries
  - For trips: itinerary display

- **Product Selection & Checkout**
  - Display available products (tickets, add-ons)
  - Shopping cart functionality
  - Secure checkout with Stripe
  - Order confirmation

- **Ticket Management**
  - View purchased tickets with QR codes
  - Basic ticket details
  - Order history

- **Organization Admin**
  - Event creation and management
  - Product management (ticket types, add-ons)
  - Basic sales dashboard
  - Ticket verification via QR scanning

### Post-MVP Features
- Social login options (Google, Apple)
- Waitlist functionality for sold-out products
- Group bookings via order_groups
- Reviews and ratings system
- Advanced search with more filtering options
- Promo codes and discount system
- Custom participant data collection forms
- Stripe Connect for direct organizer payouts
- Advanced analytics dashboards
- Mobile apps (iOS/Android)
- Offline mode for ticket verification
- Multi-language support

---

## 7. Technical Challenges & Solutions

### Challenge 1: Product & Ticket Model Implementation
**Challenge:** Creating a flexible system that handles different product types and generated tickets.

**Solution:**
- Implement the product hierarchy as defined in the schema, with proper parent-child relationships
- Create clear distinction between products (what can be purchased) and issued_tickets (what grants access)
- Use BLoC pattern to manage the complex relationship between products in cart
- Implement repository methods to fetch appropriate add-ons based on selected ticket products

### Challenge 2: Secure Payment & Ticket Generation
**Challenge:** Ensuring tickets are securely generated only after confirmed payment.

**Solution:**
- Implement a strictly webhook-based ticket generation flow
- Create Edge Functions for payment intent creation and webhook handling
- Keep payment confirmation and ticket generation entirely server-side
- Implement client-side polling to check order/ticket status
- Follow best practices for webhook signature verification

### Challenge 3: Row Level Security Implementation
**Challenge:** Creating proper RLS policies that secure data while allowing appropriate access.

**Solution:**
- Use helper SQL functions for complex authorization checks
- Implement proper role-based access in organization_members
- Test RLS policies thoroughly with various user types
- Create comprehensive documentation for all policies
- Implement application-level checks to complement RLS

### Challenge 4: Complex Form Management in Flutter
**Challenge:** Building and validating multi-step, dynamic forms for event creation and product management.

**Solution:**
- Create reusable form components with built-in validation
- Use Form and GlobalKey<FormState> for validation
- Implement step-based forms with partial saving
- Create a FormBLoC pattern for complex form state management
- Use repository pattern to persist form data at appropriate steps

### Challenge 5: Responsive UI for Web and Mobile
**Challenge:** Creating a UI that works well on various screen sizes while maintaining consistency.

**Solution:**
- Create responsive layouts using LayoutBuilder, MediaQuery, and Flex widgets
- Implement adaptive widgets that change behavior based on screen size
- Use Material 3 components with responsive design principles
- Create reusable responsive patterns (responsive grid, adaptive navigation, etc.)
- Test on multiple screen sizes throughout development

---

## 8. Development Best Practices

### Flutter/Dart Best Practices
- Follow effective Dart guidelines and style
- Use proper null safety throughout the codebase
- Implement proper error handling at all levels
- Keep widgets small and focused on single responsibilities
- Use const constructors where possible for performance
- Follow proper naming conventions for readability

### BLoC Pattern Implementation
- Strictly separate UI, business logic, and data layers
- Create distinct Event classes for user actions
- Design immutable State classes with Equatable
- Use proper BLoC event handling techniques
- Implement BlocProvider at appropriate widget levels
- Use BlocBuilder, BlocListener, and BlocConsumer appropriately

### Repository & Data Layer
- Create clear abstraction between data sources and BLoCs
- Implement proper error handling and mapping
- Use Data Transfer Objects (DTOs) for API responses
- Cache data when appropriate to minimize network calls
- Implement pagination for large datasets
- Validate data at appropriate levels (client and server)

### Testing Strategy
- Write unit tests for repositories and BLoCs
- Create widget tests for complex UI components
- Implement integration tests for key flows
- Test edge cases and error conditions
- Mock external dependencies for reliable testing

### Security Best Practices
- Never store API keys in client code
- Implement proper input validation on client and server
- Use environment variables for configuration
- Follow proper Stripe security guidelines
- Implement proper authentication guards in routes
- Follow GDPR best practices for data handling

---

## 9. Resources & References

### Documentation
- [Flutter Documentation](https://docs.flutter.dev/)
- [Supabase Documentation](https://supabase.com/docs)
- [Stripe API Documentation](https://stripe.com/docs/api)
- [Flutter Bloc Documentation](https://bloclibrary.dev/)
- [Go Router Documentation](https://pub.dev/packages/go_router)

### Development Tools
- [Flutter SDK](https://flutter.dev/docs/get-started/install)
- [Supabase CLI](https://supabase.com/docs/guides/cli)
- [Stripe CLI](https://stripe.com/docs/stripe-cli) (for webhook testing)

### Project Resources
- [Database Schema](/development_plan/database_schema.md)
- [RLS Policies Documentation](/development_plan/rls_policies.md)
- [Stripe Payment Flow](/development_plan/stripe_payment_ticket_flow.md)

---

## 10. Conclusion

The EventShop project leverages modern technologies and best practices to create a robust event marketplace platform. By following a clear architectural approach with BLoC pattern, repository abstractions, and secure payment handling, we can deliver a scalable and maintainable application.

The product and ticket model design provides significant flexibility to handle various event types and ticketing scenarios, while the security model ensures proper data protection and compliance with GDPR.

Regular reviews of this document are recommended as the project evolves, with updates to the roadmap and priorities based on feedback and changing requirements. 