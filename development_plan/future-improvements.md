# Future Improvements & Technical Debt Log

**Version:** 1.1
**Date:** [2024-06-01]

This document tracks potential future improvements, refactoring opportunities, and areas of technical debt for the EventShop project.

## General

- **Localization (i18n & l10n):**
    - Thoroughly localize all user-facing strings using `AppLocalizations` and `.arb` files.
    - Refactor ENUM `displayName` getters (e.g., in `TourTypeEnum`, `ActivityLevelEnum`) to use localization keys instead of hardcoded strings. (Related to ENUMs in `events_discovery` feature).
    - Consider localization for content fetched from the database if the platform needs to support multiple languages for event descriptions, etc.

## Event Discovery & Search

- **Advanced Search (`searchTerm` filter):**
    - Implement proper Full-Text Search (FTS) in Supabase for the `events` table (and potentially related tables like `trip_details`).
    - Update `EventDiscoveryRepositoryImpl` to use Supabase `.textSearch()` instead of basic `.ilike()` for the `searchTerm` filter. This will provide more relevant and performant search results.
    - Consider configurable search fields (e.g., search in title, description, tags, location).
- **Filter Enhancements:**
    - **Date Range Filter:** Fully implement UI and repository logic for `dateRange` in `EventFilterModel`.
    - **Price Range Filter:** Define `PriceRange` model/widget and implement filtering logic in `EventFilterModel`, BLoCs, and repository.
    - **Sorting Options:** Define `SortOption` enum/model and implement sorting capabilities in `EventFilterModel`, BLoCs, and repository (e.g., sort by date, price, popularity).
    - **Location-Based Filtering:** If geolocation is added, implement "events near me" or filter by specific city/region more robustly.
- **ENUM to DB Value Mapping:**
    - Continuously ensure that `dbValue` extensions for ENUMs (like `TourTypeEnumDbValue`, `ActivityLevelEnumDbValue`) are kept in sync with database ENUM string representations if any new ENUMs or cases with special string formats are added.

## UI/UX

- **Image Handling:**
    - Implement robust error handling for `CachedNetworkImage` (e.g., display a fallback image if an image fails to load).
- **Responsive Layouts:**
    - Continuously test and refine responsiveness of all screens and widgets across various form factors (mobile, tablet, web).
- **Accessibility (A11y):**
    - Conduct thorough accessibility reviews (semantic labels, contrast ratios, screen reader support) as UI components are built and iterate based on findings.
- **Country Code to Country Name Mapping:**
    - **Current Implementation:** For MVP, the frontend uses the `country_picker` package to map ISO country codes to full country names for display (e.g., "FI" → "Finland"). This is handled in a clean, separated helper and is only for UI purposes.
    - **Reasoning:** This approach is fast, avoids DB changes, and is sufficient for display. However, it does not support filtering/searching by country name at the database level, and does not support localization of country names.
    - **Future Improvement:** Consider storing the full country name (and/or localized names) in the database, either by:
        - Populating the country name on insert/update in the app, or
        - Using a Postgres trigger and a `countries` lookup table to automatically fill the country name based on the code. This would enable DB-side filtering, sorting, and localization in the future.
    - **Localization:** If supporting multiple languages, consider storing/displaying localized country names, or using a package/lookup that supports i18n.

## Backend & Database

- **Supabase Edge Functions:**
    - For complex queries or operations requiring elevated privileges beyond RLS capabilities for specific roles, consider moving logic to Supabase Edge Functions.
- **Database Indexing:**
    - As the database grows, review query performance and add appropriate indexes to tables, especially on columns frequently used in `WHERE` clauses, `JOIN` conditions, and `ORDER BY` clauses (e.g., `events.start_datetime`, `trip_details.tour_type`, `trip_details.activity_level`, foreign keys).
- **Country Code/Name Storage:**
    - See UI/UX section above. For robust filtering, sorting, and localization, consider a DB-side solution for country name population and storage.

## State Management

- **BLoC Optimization:**
    - For highly complex screens with multiple independent sections, evaluate if further BLoC granularity or specialized BLoCs (e.g., `FeaturedEventsBloc`) are needed to optimize state management and build/rebuild performance.

## Testing

- **Increase Test Coverage:**
    - Write more unit tests for BLoCs, repositories, and complex utility functions.
    - Implement widget tests for key UI components and screen interactions.
    - Explore integration tests for critical user flows (e.g., filtering and displaying events).

## Code Quality & Maintainability

- **TODO Reviews:** Regularly review and address `TODO` comments in the codebase.
- **Refactoring:** Periodically review and refactor code sections that become overly complex or difficult to maintain as new features are added.

---
*This log should be updated regularly as new ideas emerge or priorities shift.*
