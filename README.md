# Event & Trip Marketplace Platform (Project [Your Project Name Here])

**Version:** Based on Design & Schema v2.2.1
**Status:** In Development (Flutter Web MVP Focus)

## 1. Overview

Welcome to the Event & Trip Marketplace Platform! This project is building a comprehensive web and mobile application designed to connect event/trip organizers with attendees, initially focusing on the Finnish and Nordic markets. Our platform empowers organizers to create, market, and manage diverse events—from multi-day international trips with complex itineraries and add-ons to local concerts and workshops—while providing users with a seamless experience for discovery, booking, and engagement.

The platform emphasizes user-friendliness, robust security, scalability, and a rich feature set for both organizers (as SaaS clients with tiered plans) and end-users. Development is Flutter-first, targeting a web application for the MVP, with a clear path to native mobile apps (iOS/Android).

**Core Mission:** To simplify the organization of and participation in real-life experiences, fostering connections and making event management efficient and accessible.

---

## 2. Table of Contents

1.  [Overview](#1-overview)
2.  [Table of Contents](#2-table-of-contents)
3.  [Key Features (Targeted & MVP)](#3-key-features-targeted--mvp)
4.  [Technology Stack](#4-technology-stack)
5.  [Architecture Highlights](#5-architecture-highlights)
    *   [Frontend (Flutter)](#frontend-flutter)
    *   [Backend (Supabase)](#backend-supabase)
    *   [Database Schema Overview](#database-schema-overview)
6.  [User Roles & Access Control](#6-user-roles--access-control)
7.  [Development Plan & Roadmap (Conceptual)](#7-development-plan--roadmap-conceptual)
8.  [Security & GDPR Compliance](#8-security--gdpr-compliance)
9.  [AI Collaboration & Project Rules](#9-ai-collaboration--project-rules)
10. [Getting Started (Development Setup)](#10-getting-started-development-setup)
11. [Future Development Goals](#11-future-development-goals)
12. [License](#12-license)

---

## 3. Key Features (Targeted & MVP)

The platform aims to provide a rich set of features. The MVP will focus on core functionalities delivered via a web application.

**For End Users (Attendees):**
*   **Discovery:** Browse diverse events, trips, concerts, workshops via categories, tags, and search.
*   **Detailed Event Pages:** View comprehensive event information, itineraries, schedules, pricing, organizer details.
*   **Booking & Ticketing:**
    *   Select various ticket types/tiers and quantities.
    *   Choose optional add-ons (activities, rentals, merchandise).
    *   Secure checkout process via Stripe (Payment Intents).
*   **Account Management:**
    *   User profiles with personal details, address, preferences.
    *   Onboarding flow for new users (consent, essential info).
    *   Manage `user_settings` (notifications, language, theme).
*   **My Tickets/Orders:** View past and upcoming bookings, access scannable QR codes for `issued_tickets` (including specific add-ons if configured for QR verification).
*   **Community & Engagement (Included in broader plan, some in MVP):**
    *   Save/wishlist events and products (`saved_items`).
    *   Follow organizers (`followed_organizations`).
    *   Submit reviews and ratings (`reviews`).
    *   Join `waitlist_entries` for sold-out items.

**For Organizers (SaaS Clients with Tiered Plans):**
*   **Organization Accounts:** Multi-user access with roles (`organization_members`: owner, admin, editor, etc.).
*   **Subscription Plans:** Tiered access to features and limits (`plans`, `plan_features`). Manual verification for new organizations.
*   **Event Creation & Management:**
    *   Create diverse event types (trips, concerts, workshops) with specific details (e.g., `trip_details`, `concert_details`).
    *   Build detailed `itinerary_items` for trips and scheduled events.
    *   Manage event content (descriptions, images, videos).
*   **Product & Ticketing Management:**
    *   Define `products`: multiple ticket tiers, add-ons (event-wide or ticket-specific), event merchandise.
    *   Set pricing, availability, sales windows.
    *   Configure `participant_custom_field_definitions` for collecting specific attendee data.
*   **Order & Attendee Management:**
    *   View `orders` and `order_items` for their events.
    *   Access attendee lists and submitted participant custom data.
    *   QR code ticket verification tools (admin UI).
*   **Group Bookings:** Manage `order_groups` and lead bookers.
*   **Marketing & Sales:**
    *   Manage `promo_codes`.
    *   Basic analytics (dashboard).
*   **Stripe Connect (Future):** Onboard to Stripe Connect to receive payouts directly.

**MVP Focus (Web Application):**
Core user flows (discovery, booking, my tickets), core organizer flows (event/product creation, basic sales/attendee view, QR verification), single platform Stripe account for payments, and user/organization account management with a generous free tier for organizers.

---

## 4. Technology Stack

*   **Frontend Framework:** **Flutter** (Web for MVP, iOS/Android planned)
*   **Backend (BaaS):** **Supabase** (PostgreSQL, Auth, Storage, Edge Functions)
*   **Database:** PostgreSQL (Comprehensive schema v2.2.1)
*   **State Management (Flutter):** BLoC / `flutter_bloc`
*   **Routing (Flutter):** `go_router`
*   **Payment Gateway:** **Stripe** (Payment Intents API, `flutter_stripe` SDK, Stripe Connect planned)
*   **Serverless Logic:** Supabase Edge Functions (Deno/TypeScript) for Stripe integration, auth hooks, secure operations.
*   **Styling (Flutter):** Material 3 Design System
*   **Deployment (Web MVP):** Vercel / Netlify
*   **Deployment (Supabase):** Supabase Cloud (EU Region for GDPR)

---

## 5. Architecture Highlights

### Frontend (Flutter)
*   **BLoC Pattern:** For robust state management, separating UI, business logic, and data layers.
*   **Repository Pattern:** Abstracting data sources (Supabase client, Edge Function calls).
*   **Feature-First Structure:** Organizing code by application features for better maintainability.
*   **Responsive UI:** Designed for web MVP and easily adaptable to mobile screen factors.

### Backend (Supabase)
*   **Authentication:** Supabase Auth, with profile creation in `public.profiles` automated via Auth Hooks & DB Triggers.
*   **Database:** Leverages PostgreSQL features, ENUMs for controlled vocabularies, JSONB for flexible metadata, and PostGIS for geo-queries.
*   **Row Level Security (RLS):** Enabled on all tables, forming the primary database security layer. Policies are granular, based on user roles and ownership.
*   **Database Functions & Triggers:** Automate tasks like `updated_at` timestamps, default record creation (e.g., `user_settings`, initial org owner/subscription), and some denormalization.
*   **Edge Functions:** Handle security-sensitive operations, Stripe API interactions, and auth event processing.

### Database Schema Overview
The schema (v2.2.1) is designed for flexibility and includes tables for:
*   `profiles`, `user_settings`, `platform_admins` (Users & Platform Admin)
*   `organizations`, `organization_members`, `plans`, `plan_features`, `organization_subscriptions`, `followed_organizations` (Organizations & SaaS Tiers)
*   `events`, `trip_details`, `concert_details`, `itinerary_items`, `event_images`, `categories`, `tags`, `event_categories`, `event_tags` (Events & Rich Content)
*   `products`, `waitlist_entries` (Sellable Items: Tickets, Add-ons, Merchandise)
*   `orders`, `order_groups`, `order_items` (Transactions & Group Bookings)
*   `issued_tickets`, `participant_custom_field_definitions`, `participant_custom_field_values` (Entitlements & Attendee Data)
*   `reviews`, `saved_items`, `promo_codes`, `order_discounts` (Community & Marketing)

*(Refer to the full database schema documentation for detailed table definitions.)*

---

## 6. User Roles & Access Control

*   **Anonymous Users:** Can browse public events and content.
*   **Authenticated Users (Basic):** Can book tickets, manage their profile & settings, view their orders/tickets, save items, follow orgs, write reviews.
*   **Organization Members:** Have role-based access (`owner`, `admin`, `editor`, `viewer`, `finance` via `organization_members.role`) to manage their specific organization's events, products, sales, attendees, and settings. Access is further gated by the organization's subscription plan features.
*   **Platform Super Administrators:** Internal team members with overarching access (managed via a secure, separate `platform_admins` table and backend checks) to manage plans, verify organizations, and oversee the platform.

Access control is enforced through a combination of **Database RLS Policies**, **Backend API Authorization Logic** (in Edge Functions/application server), and **Conditional UI Rendering** in the Flutter app.

---

## 7. Development Plan & Roadmap (Conceptual)

1.  **Phase 0: Foundation (Complete)** - ENUMs, Core Table Schema (v2.2.1).
2.  **Phase 1: Core Automation (Complete)** - Database Functions & Triggers for user/org setup, `updated_at`, etc.
3.  **Phase 2: Security Layer (Complete)** - Row Level Security (RLS) policies across all tables.
4.  **Phase 3: MVP Backend APIs (Ongoing)** - Develop Supabase Edge Functions for:
    *   Auth Hook: `on-new-user` -> `sync_auth_user_to_profile`.
    *   Stripe: `/create-payment-intent`, `/stripe-webhooks`.
    *   Core data fetching and mutations for Flutter app (respecting RLS and performing business logic validation).
5.  **Phase 4: Flutter Web MVP Development (Primary Focus Now)**
    *   User Authentication & Onboarding Flow.
    *   Event Discovery & Detail Pages.
    *   Product Selection (Tickets, Add-ons) & Cart.
    *   Stripe Checkout Flow (using Payment Intents & `flutter_stripe`).
    *   User Account: My Tickets (QR display), My Orders, Profile & Settings Management.
    *   Basic Organization Admin Panel (Web): Event/Product CRUD, View Sales/Attendees, QR Verification Tool.
6.  **Phase 5: Testing, Refinement & MVP Launch.**
7.  **Phase 6: Post-MVP Enhancements & Mobile App Development.**

---

## 8. Security & GDPR Compliance

*   **RLS:** Primary database security.
*   **API Authorization:** Backend validates all requests.
*   **Secrets Management:** Strict handling of API keys and service roles (Supabase & Vercel/Netlify environment variables).
*   **Input Validation:** Client-side and server-side.
*   **GDPR:** Explicit consents (`terms_accepted_at`, `privacy_policy_accepted_at`, marketing choices in `user_settings`), data minimization, right to access/rectification/erasure mechanisms planned, EU data hosting (Supabase region).

---

## 9. AI Collaboration & Project Rules

This project utilizes AI coding assistants (e.g., Cursor). A detailed `.cursorrules.md` file is present in the project root, outlining:
*   Technology stack and architectural patterns (Flutter BLoC, Repositories, Supabase interactions).
*   Database schema context.
*   UI/UX principles (Material 3, Nordic-inspired).
*   Security and GDPR guidelines.
*   Code style and quality standards.

**Adherence to these rules by the AI assistant is crucial for consistency and quality.**

---

## 10. Getting Started (Development Setup)

1.  **Prerequisites:**
    *   Flutter SDK installed.
    *   Supabase CLI installed and logged in.
    *   Node.js/npm (for Supabase Edge Functions if developing locally).
    *   Git.
2.  **Clone the repository:**
    ```bash
    git clone [Your Repository URL]
    cd [your-project-directory]
    ```
3.  **Flutter Setup:**
    ```bash
    flutter pub get
    ```
4.  **Supabase Setup:**
    *   Link project: `supabase link --project-ref <your-project-ref>`
    *   Ensure local environment variables (`.env` file for Flutter, `supabase/.env` for Edge Functions) are configured with Supabase URL, anon key, service role key, and Stripe keys. **DO NOT COMMIT `.env` files.**
    *   Apply database migrations if starting fresh or pulling updates: `supabase db reset` (for clean local dev) or `supabase migration up`.
5.  **Run Flutter Web App:**
    ```bash
    flutter run -d chrome
    ```
6.  **Run Supabase Services Locally (Optional but Recommended for Edge Function Dev):**
    ```bash
    supabase start
    supabase functions serve --env-file ./supabase/.env
    ```

*(Refer to specific setup guides for Flutter, Supabase CLI, and Stripe for more details.)*

---

## 11. Future Development Goals

Beyond the MVP, planned enhancements include:
*   Native Mobile Apps (iOS/Android) from the Flutter codebase.
*   Stripe Connect integration for direct organizer payouts.
*   Advanced analytics for organizers.
*   Deeper community features (messaging, user-generated content).
*   Expanded marketing tools (affiliate system, advanced promotions).
*   Advanced search and discovery (e.g., MeiliSearch/Algolia).
*   Full CMS integration.
*   *(Refer to `FUTURE_FEATURES.md` for a more detailed list).*

---

## 12. License

[Specify Your License Here - e.g., MIT, Apache 2.0, or Proprietary]

---

This README should provide a solid overview for your project. Remember to fill in placeholders like `[Your Project Name Here]` and the repository URL.