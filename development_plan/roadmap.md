# Comprehensive Development Roadmap: Event & Trip Marketplace Platform

**Document Version:** 1.0
**Based on Schema:** v2.2.1 (with RLS, Functions, Triggers)
**Date:** [Current Date]

## 1. Project Vision & Core Objectives

**Vision:** To be the leading platform in the Nordics for discovering, booking, and managing a diverse range of real-life events and trips, empowering organizers with robust tools and providing attendees with seamless, engaging experiences.

**Core Objectives:**
*   **For Users:** Provide an intuitive, secure, and enjoyable platform to discover, book, and manage tickets/participation for various events and trips. Foster a sense of community through reviews and engagement features.
*   **For Organizers:** Offer a powerful, scalable SaaS solution with tiered plans to create, market, sell tickets for (including complex add-ons and merchandise), and manage diverse events (trips with itineraries, concerts, workshops, etc.), including attendee data management and sales analytics. Facilitate direct payouts via Stripe Connect (future).
*   **Platform:** Build a technically sound, secure, scalable, and maintainable application using Flutter (for web and mobile) and Supabase, adhering to best practices in software development, UI/UX, and data security (GDPR).

**MVP Goal:** Launch a feature-rich web application that validates the core value proposition for both users and a foundational set of organizer tools.

## 2. Guiding Principles

*   **User-Centricity:** Prioritize ease of use, clarity, and a positive experience for all user types.
*   **Security by Design:** Integrate security (RLS, API authorization, secure coding) from the outset.
*   **Scalability:** Design architecture and choose technologies that can handle growth in users, data, and feature complexity.
*   **Modularity:** Build features in a decoupled manner where possible for easier maintenance and extension.
*   **Data Integrity:** Ensure accuracy and consistency of data through database constraints, validation, and automated processes.
*   **Iterative Development:** Deliver value incrementally, gather feedback, and adapt.

## 3. Technology Stack (Recap)

*   **Frontend:** Flutter (Web MVP, then iOS/Android)
*   **Backend (BaaS):** Supabase (PostgreSQL, Auth, Storage, Edge Functions - Deno/TypeScript)
*   **State Management (Flutter):** BLoC / `flutter_bloc`
*   **Routing (Flutter):** `go_router`
*   **Payment:** Stripe (Payment Intents API via `flutter_stripe`, Stripe Connect planned)
*   **UI (Flutter):** Material 3 Design System
*   **Deployment (Web MVP):** Vercel / Netlify
*   **Database Schema:** Version 2.2.1 (as fully documented)

## 4. Key Architectural Decisions & Foundations (Assumed Complete or Near Completion)

*   **Comprehensive Database Schema (v2.2.1):** All tables, ENUMs, and relationships defined.
*   **Database Migrations:** Initial schema, ENUMs, onboarding/Connect prep fields applied.
*   **Core DB Functions & Triggers:** Implemented for `updated_at`, user/org setup, event price denormalization.
*   **Row Level Security (RLS):** Policies defined and applied across all tables.
*   **Helper SQL Functions for RLS:** `is_platform_super_admin`, `is_org_member_with_role` are in place.
*   **Project Rules (`.cursorrules.md`):** Established for AI-assisted development.
*   **README.md:** Project overview and setup guide created.

## 5. Phased Development Roadmap

This roadmap is broken into logical phases and sprints/modules. Timelines are estimates and will depend on development velocity and AI assistance efficiency.

---

### **Phase I: Foundational Backend & Core User Flows (Est. 8-14 Weeks)**

*Goal: Establish essential backend services and the primary user journey from discovery to booking.*

**Module 1.1: Advanced Authentication & User Onboarding (Est. 1-2 Weeks)**
    *   **Backend:**
        *   Solidify Supabase Auth Hook (`on-new-user`) -> Edge Function -> `sync_auth_user_to_profile` DB function flow. Ensure `full_name` and `avatar_url` from social providers are correctly populated.
        *   Develop secure API endpoint (Edge Function) for Flutter app to submit onboarding data (full name, phone, consents, preferences) to update `profiles` and `user_settings`. Set `profiles.onboarding_completed = true`.
    *   **Flutter:**
        *   Implement UI for Login, Sign Up (Email/Password), Password Reset.
        *   Develop multi-step onboarding flow UI (post-initial signup/login) to collect:
            *   Essential profile info (`full_name`, `phone_number` - optional OTP verification).
            *   Explicit consent for Terms of Service & Privacy Policy (update `terms_accepted_at`, `privacy_policy_accepted_at`).
            *   Marketing consent (`user_settings.email_newsletter_general`, etc.).
            *   Initial preferences (`preferred_language`, `preferred_timezone`, `home_city`).
        *   Implement logic to enforce onboarding completion before accessing main app features.
        *   Integrate with `AuthBloc` for state management.

**Module 1.2: Event & Product Discovery (Est. 2-3 Weeks)**
    *   **Backend (Edge Functions / DB Views):**
        *   API endpoint to list public, published `events` with pagination, basic filtering (by `primary_category_id`, `tags`), and sorting.
        *   API endpoint to fetch full details for a single `event` (ID or slug):
            *   Includes base event data.
            *   Conditionally joins and includes specific details (e.g., `trip_details`, `concert_details` based on `events.primary_category_id`).
            *   Includes associated `itinerary_items` (if any).
            *   Includes `event_images`.
            *   Includes associated active `products` (tickets, add-ons) with pricing, availability.
        *   API endpoints to list `categories` and popular `tags`.
    *   **Flutter:**
        *   Develop UI for Event Listing Page (cards, grid/list view, filters, search bar placeholder).
        *   Develop UI for Event Detail Page:
            *   Display all event information dynamically based on category and available data.
            *   Show itinerary, image gallery.
            *   Clearly list available `products` (ticket tiers, event-wide add-ons) with pricing.
            *   Allow selection of ticket quantities.
        *   Implement `EventsBloc` / `EventDetailsBloc`.

**Module 1.3: Cart & Checkout Core (Est. 3-5 Weeks)**
    *   **Backend (Edge Functions):**
        *   `/create-payment-intent`:
            *   Accepts cart items (`[{ productId: string, quantity: number }]`).
            *   Validates product availability and pricing *server-side*.
            *   Applies eligible `promo_codes` (basic validation for MVP).
            *   Calculates final total (subtotal, discounts, taxes - basic tax logic for MVP).
            *   Creates `orders` record (status `pending_payment`) and `order_items`.
            *   Creates Stripe PaymentIntent using platform's Stripe account, includes `orders.id` in metadata.
            *   Returns `client_secret` to frontend.
        *   `/stripe-webhooks`:
            *   Securely verifies Stripe webhook signatures.
            *   Handles `payment_intent.succeeded`: Updates `orders.status` to `paid`, stores Stripe IDs (`payment_intent_id`, `charge_id`, `receipt_url`), triggers `issued_tickets` creation.
            *   Handles `payment_intent.payment_failed`: Updates `orders.status` to `failed`.
    *   **Flutter:**
        *   Implement Cart state management (`CartBloc`).
        *   UI for selecting product quantities, viewing cart summary, applying promo codes (basic UI).
        *   Checkout Page UI: Order summary, Stripe Elements for payment details (via `flutter_stripe`).
        *   Call `/create-payment-intent` to get `client_secret`.
        *   Use `flutter_stripe` to confirm payment with Stripe.
        *   Handle payment success/failure UI feedback (redirect to Order Confirmation page or error message).
        *   Order Confirmation Page UI.
    *   **Database:**
        *   Logic/Trigger for creating `issued_tickets` based on `order_items` where `products.requires_separate_verification_qr` is true, upon successful order payment (likely called from webhook handler).

**Module 1.4: User Account - "My Tickets" & "My Orders" (Est. 2-4 Weeks)**
    *   **Backend (Edge Functions):**
        *   API endpoint for authenticated user to fetch their `orders` history (with `order_items` and `product` details).
        *   API endpoint for authenticated user to fetch their `issued_tickets` (with details of the associated `event` and `product`, and the `qr_code_data`).
    *   **Flutter:**
        *   UI for "My Orders" list and Order Detail view.
        *   UI for "My Tickets" list. For each ticket:
            *   Display event name, date, product name (e.g., "VIP Ticket", "Ski Rental Add-on").
            *   Display the scannable QR code (using `qr_flutter`).
            *   Clearly differentiate if multiple QR codes exist for a single booking (main ticket + scannable add-ons).
        *   Implement `UserOrdersBloc` / `UserTicketsBloc`.

---

### **Phase II: Core Organizer (Admin Panel) MVP & User Profile Management (Est. 8-12 Weeks)**

*Goal: Provide essential tools for organizations to manage their offerings and for users to manage their profiles and settings.*

**Module 2.1: User Profile & Settings Management (Est. 2-3 Weeks)**
    *   **Backend (Edge Functions):**
        *   API endpoint for user to fetch their `profiles` and `user_settings` data.
        *   API endpoint for user to update their `profiles` (name, bio, phone, address, etc.) and `user_settings` (language, timezone, color mode, notification preferences).
    *   **Flutter:**
        *   UI for Profile Page: Display and edit profile information. Avatar upload to Supabase Storage.
        *   UI for Settings Page: Manage `preferred_language`, `preferred_timezone`, `preferred_color_mode`. Granular UI for all `email_...` and `push_...` notification preferences in `user_settings`.
        *   Implement `UserProfileBloc` / `UserSettingsBloc`.

**Module 2.2: Organization Account & Member Management (Basic MVP) (Est. 1-2 Weeks)**
    *   **Backend (Edge Functions):**
        *   API endpoint for authenticated user to "apply" to create an `organizations` record (sets `is_verified = false`).
        *   (Platform Admin internal tool will set `is_verified = true` manually for MVP).
        *   API endpoint for org owner/admin to view their `organization_members`.
        *   API endpoint for org owner/admin to invite new members (creates `organization_members` with `status='pending_invitation'`, sends invite email via Supabase Auth or other service).
        *   API endpoint for invited user to accept/decline invitation (updates `organization_members.status`).
    *   **Flutter (Org Admin Panel stub):**
        *   Basic UI for org owner to see their org details and member list.
        *   Invite member form.
        *   (User-side) UI to see and accept/decline organization invitations.

**Module 2.3: Organizer - Event & Product CRUD (MVP) (Est. 3-4 Weeks)**
    *   **Backend (Edge Functions):** Secure API endpoints for authenticated org admins/editors to:
        *   Create, Read, Update, Delete (CRUD) `events` for their organization (respecting `plan_features` limits like `max_active_events`). Includes managing `primary_category_id`, `status`, `visibility`, and content.
        *   CRUD for event-specific details (e.g., `trip_details` if event `category` is 'trip').
        *   CRUD for `itinerary_items` linked to an event.
        *   CRUD for `event_images` (upload to Supabase Storage).
        *   CRUD for `products` (tickets, add-ons, event merchandise) linked to their events or organization. Includes managing price, quantity, sale dates, `type`, `requires_separate_verification_qr`, etc.
    *   **Flutter (Org Admin Panel):**
        *   Dashboard to select active organization (if member of multiple).
        *   UI forms and lists for managing events.
        *   UI forms and lists for managing products associated with an event.
        *   Image uploader.

**Module 2.4: Organizer - Sales & Attendee Viewing (MVP) (Est. 2-3 Weeks)**
    *   **Backend (Edge Functions):** Secure API endpoints for org admins/viewers to:
        *   Fetch `orders` and `order_items` for their organization's events.
        *   Fetch `issued_tickets` and associated `participant_custom_field_values` for their events (attendee list with details).
    *   **Flutter (Org Admin Panel):**
        *   UI to display list of orders for an event.
        *   UI to display attendee list for an event, showing ticket type, add-ons purchased, and custom field data.
        *   Basic sales summary (total revenue, tickets sold for an event).

---

### **Phase III: Enhancing User & Organizer Experience (Est. 6-10 Weeks)**

*Goal: Add features that improve discovery, engagement, and administrative capabilities.*

**Module 3.1: Advanced Event Discovery & Community Features (Est. 2-3 Weeks)**
    *   **Backend & Flutter:**
        *   Implement `categories` and `tags` browsing/filtering on event list page.
        *   Implement `saved_items` (wishlist) functionality for users (save events/products).
        *   Implement `followed_organizations` functionality.
        *   Implement `reviews` and ratings system (users review past events/orgs, orgs see reviews, platform admins moderate).

**Module 3.2: Organizer - Participant Custom Fields & Promo Codes (Est. 2-3 Weeks)**
    *   **Backend & Flutter (Org Admin Panel):**
        *   UI for organizers to define `participant_custom_field_definitions` for their events/products.
        *   Flutter checkout flow to dynamically render and collect these custom fields.
        *   UI for organizers to create and manage `promo_codes` for their organization.
    *   **Flutter (User Checkout):** UI to apply promo codes. Backend to validate and apply them.

**Module 3.3: Organizer - Ticket Verification (QR Scan) (Est. 1-2 Weeks)**
    *   **Backend (Edge Function):** Secure API endpoint to:
        *   Accept `qr_code_data`.
        *   Look up `issued_tickets`.
        *   If valid and not yet checked_in: update `status` to `checked_in`, set `checked_in_at`, `checked_in_by_profile_id`.
        *   Return ticket details, attendee info, and all items in the original order for context.
    *   **Flutter (Org Admin "Scanner" App/View):**
        *   UI using `mobile_scanner` (or web equivalent) to scan QR codes.
        *   Display verification result and attendee/order details.

**Module 3.4: Waitlists & Group Booking Stubs (Est. 1-2 Weeks)**
    *   **Backend & Flutter:**
        *   Implement `waitlist_entries` creation when a product is sold out.
        *   Basic UI for users to see their waitlisted items.
        *   (Manual waitlist processing by org admins for MVP; automated notifications are future).
        *   Implement `order_groups` creation for lead bookers.
        *   Basic UI for lead booker to see their group and associated orders.
        *   (Detailed group management tools are future).

---

### **Phase IV: Platform Admin Tools & Subscription Management (Est. 4-6 Weeks)**

*Goal: Build internal tools for platform management and enable paid plans for organizations.*

**Module 4.1: Platform Super Admin Dashboard (Basic) (Est. 2-3 Weeks)**
    *   **Backend (Edge Functions with `is_platform_super_admin` check) & Flutter (Dedicated Admin Section):**
        *   UI to view/manage `organizations` (verify, view subscriptions).
        *   UI to view/manage `plans` and `plan_features`.
        *   UI to manage `categories` and `tags`.
        *   User lookup and basic management (e.g., view profile, ban user).
        *   Review moderation queue.

**Module 4.2: Organization Subscription Management (Est. 2-3 Weeks)**
    *   **Backend (Edge Functions):**
        *   Integrate Stripe Customer creation for `organizations`.
        *   Endpoints for organizations to select/upgrade/downgrade `plans` (initiates Stripe Checkout for subscriptions or API calls to modify Stripe subscriptions).
        *   Stripe Webhooks for `customer.subscription.created/updated/deleted`, `invoice.paid`, etc., to update `organization_subscriptions` table.
    *   **Flutter (Org Admin Panel):**
        *   Pricing page displaying available `plans` and `plan_features`.
        *   UI for organization admin to manage their current subscription, view billing history (links to Stripe customer portal).

---

### **Phase V: Pre-Launch Polish, Testing, Deployment (Est. 3-5 Weeks)**

*   **Comprehensive Testing:**
    *   Unit, Widget, Integration tests for Flutter.
    *   End-to-end testing of all user flows and admin functionalities.
    *   Security testing (penetration testing basics, RLS policy review).
    *   Performance testing under simulated load.
*   **UI/UX Refinement:** Address inconsistencies, improve usability based on internal feedback.
*   **Content Population:** Seed initial categories, help documentation.
*   **Legal & Compliance:** Final review of Privacy Policy, Terms of Service, GDPR checklist.
*   **Deployment:**
    *   Set up production Supabase project.
    *   Configure production environment variables (Supabase, Stripe Live Keys, Vercel/Netlify).
    *   Deploy Flutter Web App to Vercel/Netlify with CI/CD.
    *   Deploy Supabase Edge Functions, DB schema, RLS, Triggers to production.
*   **Monitoring & Logging:** Set up basic monitoring and error logging (e.g., Supabase logs, Sentry for Flutter).

---

### **Phase VI: Post-Launch, Mobile App Development & Advanced Features (Ongoing)**

*   **Gather User Feedback & Iterate:** Monitor usage, collect feedback, prioritize bug fixes and enhancements.
*   **Mobile App Development (Flutter):** Adapt existing Flutter web codebase for native iOS and Android. Implement mobile-specific features (push notifications, offline capabilities).
*   **Stripe Connect Integration:** Onboard organizations to Stripe Connected Accounts for direct payouts. Update PaymentIntent creation to route funds.
*   **Advanced Organizer Features:** Analytics dashboards, marketing tools, deeper group booking management.
*   **Advanced Platform Features:** Affiliate system, enhanced search, CMS, API for partners, etc. (as per `FUTURE_FEATURES.md`).
*   **Performance Optimization & Scaling.**

## 7. Cross-Cutting Concerns (Throughout All Phases)

*   **Security:** Continuous review of RLS, API authorization, input validation, dependency security.
*   **Performance:** Monitor database query times, app load times, API response times. Optimize as needed.
*   **Testing:** Maintain and expand test suites.
*   **Documentation:** Keep database schema, API docs, RLS policies, and project README up-to-date.
*   **Code Quality:** Regular code reviews, adherence to linting and formatting standards.
*   **AI Collaboration:** Leverage AI (Cursor) for code generation, debugging, and documentation, guided by `.cursorrules.md`.

This roadmap provides a comprehensive, albeit ambitious, plan. It's designed to be broken down into manageable sprints. Flexibility will be key, allowing for adjustments based on feedback, development speed, and shifting priorities.