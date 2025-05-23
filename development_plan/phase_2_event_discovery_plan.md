# Phase 2 Development Plan: Event Discovery & Details

**Version:** 1.2 (Enhanced BLoC Strategy & Widget Detailing)
**Date:** [Current Date]
**Parent Document:** `development_plan/project_overview_and_roadmap.md`
**Related Schema:** `development_plan/database_schema.md` (Version 2.3.0)

---

## 1. Overview & Goals

This document outlines the development plan for **Phase 2: Events Discovery & Details** of the EventShop project. Building upon the core authentication and user profile infrastructure established in Phase 1, this phase focuses on enabling users to find and explore events, with a particular emphasis on trips and travel-related experiences, leveraging the enhanced database schema (v2.3.0).

### Key Goals (from Main Development Plan):
1.  **Events Listing & Discovery:**
    *   Implement event browsing with initial filtering capabilities (e.g., by categories, `tour_type`, `activity_level`).
    *   Create responsive event card widgets suitable for various screen sizes, displaying richer trip information.
    *   (Future consideration for this phase or later: Saved/favorited events functionality).
    *   (Future consideration for this phase or later: Basic search functionality).
2.  **Event Details:**
    *   Create detailed event pages displaying comprehensive information, including structured `key_information_sections`, `meeting_point_details`, and full itineraries.
    *   Implement itinerary display for trips, showing day-by-day breakdowns with potential `supplier_info_json`.
    *   Show available product types associated with an event (tickets, add-ons, merchandise).
    *   (Future consideration: Related events recommendations).

### Specific Focus for this Plan:
*   **Primary User Experience:** The discovery page will be a central hub of the application. It must be visually engaging, clean, modern, and highly responsive across web and mobile form factors.
*   **Trip & Travel Emphasis:** While the platform supports various event types, the initial MVP development for discovery will prioritize an excellent experience for finding and understanding trips, utilizing the detailed fields in the `trip_details` table.
*   **Scalability & API Readiness:** Architectural and design decisions should allow for future expansion and prepare for data consumption by external services like MCP servers or AI agents, particularly through well-structured models for ENUMs and JSONB content.
*   **Robust State Management:** Implement a clear and maintainable BLoC structure for managing event lists and filter states, promoting reusability.

---

## 2. Key Architectural & Design Decisions

Before diving into implementation, several key decisions need to be made:

### 2.1. Event Data Modeling Strategy

**Context:** Our database schema (`database_schema.md` v2.3.0) has a central `events` table, with significantly enhanced specific details for trips in the `trip_details` table (including new ENUM-based fields and JSONB fields for structured content). The `events` table includes `primary_category_id` which can act as a discriminator.

**Decision:** A **Single Comprehensive `EventModel`** is adopted.
*   **Structure:** One `EventModel` class in Dart that includes all fields from the `events` table, plus a nullable, richer, `TripDetailsModel? tripDetails`.
    *   `TripDetailsModel` will map new fields like `tourType` (Dart enum), `activityLevel` (Dart enum), `keyDestinationsSummary` (List<String>), `transportOverviewShort` (String), `accommodationOverviewShort` (String), `guideLanguages` (List<String>), and JSONB fields like `keyInformationSections` (e.g., `List<KeyInformationSectionItemModel>`) and `meetingPointDetails` (e.g., `MeetingPointDetailsModel`).
*   **Reasoning:** The benefits of simpler initial fetching and BLoC management outweigh the increased complexity within `TripDetailsModel`. Helper Dart classes for nested JSONB structures within `TripDetailsModel` will maintain type safety and clarity.
    *   Database ENUMs (e.g., `tour_type_enum`, `activity_level_enum` from `database_schema.md`) will be mapped to corresponding Dart ENUMs within the models for type safety and ease of use in business logic and UI.
    *   JSONB fields will be parsed into structured Dart objects (e.g., `List<KeyInformationSectionItem>`, `MeetingPointDetails`) within the `TripDetailsModel.fromJson` constructor. This provides typed access in the app and prepares a clean structure for potential API exposure.
*   **Future Scalability:** This approach doesn't prevent future refactoring if many more distinct, highly complex event types emerge.

### 2.2. Widget Strategy for Event Display

**Decision:** Start with a **versatile `EventCardWidget`**.
*   **Responsibility:** This widget will be responsible for displaying a summary of an event. It will take an `EventModel` as input.
*   **Adaptability:** It should be designed to conditionally display common event information (title, date, location, image) and richer trip-specific details if `event.tripDetails != null` (e.g., `key_destinations_summary`, icons for `tour_type`/`activity_level`, `transport_overview_short`).
*   **Reusability:** Designed for use in various contexts like the main discovery list, carousels, search results, and potentially "related events" sections.
*   **Layout:** Internally, it might use `Column`, `Row`, `Stack`, and `AspectRatio` widgets to achieve a visually appealing and informative layout. Text styling should be consistent with the app's theme.

### 2.3. Discovery Page Layout (Events vs. Travel Focus)

**Decision:** A **Combined View with Visual Differentiation and Thematic Sections** will be implemented.
*   **Rationale:** A unified discovery page allows users to see all types of offerings. Trips and significant events can be given prominence through:
    *   **Hero Sections:** Large, visually striking banners for featured trips or major events at the top of the discovery screen.
    *   **Thematic Carousels:** Horizontal scrolling lists for specific categories like "Upcoming Guided Tours," "Adventure Trips," "Local Workshops," "Popular Concerts."
    *   **Main List/Grid:** The primary area for browsing all events, employing responsive layout (ListView/GridView).
*   **UX Principle:** This approach caters to both focused browsing (users looking for trips) and general discovery. Visual cues (e.g., distinct iconography or slightly different card treatments if necessary) can help users quickly identify different types of events within mixed lists.

### 2.4. UI/UX Principles for Discovery Page

*   **Visual Appeal:**
    *   **High-Quality Imagery:** Prioritize the display of `event.main_image_url`. Use `CachedNetworkImage` for efficient loading and caching. Implement placeholder images or shimmer effects while loading.
    *   **Clean & Modern Design:** Adhere to Material 3 guidelines. Ample whitespace, clear typography (from `AppTheme`), and a consistent color palette.
    *   **Iconography:** Utilize meaningful icons (e.g., from `Icons` class or custom SVG icons) to represent event types, trip features (like `tour_type`, `activity_level`), or calls to action.
*   **Responsiveness & Adaptability:**
    *   The main event list will use a `LayoutBuilder` to switch between a `ListView` (single column, suitable for mobile) and a `GridView` (multi-column, suitable for web/tablet) based on screen width breakpoints.
    *   Ensure all components (cards, carousels, hero sections) adapt gracefully to different screen sizes.
*   **User Interaction & Feedback:**
    *   **Loading States:** Implement shimmer effects (e.g., `Shimmer` package) for `EventCardWidget` and list skeletons to provide smooth loading feedback. A central `CircularProgressIndicator` can be used for initial page loads or when applying filters.
    *   **Empty States:** Provide clear and friendly messages if no events match the filter criteria or if there's an error fetching events (e.g., "No trips found for your selection. Try adjusting the filters!").
    *   **CTAs:** `EventCardWidget` should have a clear Call to Action (e.g., "View Details," "Explore Trip") that navigates to the event details screen.
*   **Performance:**
    *   **Pagination/Infinite Scroll:** The main event list (`EventListWidget`) will implement infinite scrolling to load events incrementally, improving initial load time and performance.
    *   **Lazy Loading:** Images will be lazy-loaded.
    *   **Efficient Data Fetching:** BLoCs will manage data fetching efficiently, requesting only necessary data.

### 2.5. BLoC Strategy for Event Discovery and Filtering

**Decision:** Employ a **two-BLoC approach** for managing event discovery and filtering logic to enhance separation of concerns and reusability.
1.  **`EventFilterBloc`:** Responsible for managing the state of available filters and the user's selected filter criteria. This BLoC can be reused in other parts of the application where event filtering is needed (e.g., a dedicated Search screen).
2.  **`EventListBloc`:** Responsible for fetching and managing the list of events based on the currently applied filters (obtained from `EventFilterBloc` or passed directly).

**Rationale for Separation:**
*   **Reusability:** `EventFilterBloc` can be independently used with different list-displaying BLoCs or widgets.
*   **Single Responsibility Principle (SRP):** Each BLoC has a more focused responsibility. `EventFilterBloc` handles *what* to filter by; `EventListBloc` handles *fetching and displaying* the filtered data.
*   **Testability:** Smaller, focused BLoCs are generally easier to test in isolation.
*   **Scalability:** As filter options become more complex (e.g., date ranges, price ranges, location-based filters), managing this logic in a dedicated BLoC prevents `EventListBloc` from becoming overly complex.

**Interaction Model:**
*   The UI (e.g., `DiscoveryScreen`) will listen to state changes from `EventFilterBloc`.
*   When filters are confirmed or updated in `EventFilterBloc` (e.g., user applies new filter settings), the UI will trigger an event in `EventListBloc` (e.g., `FetchEventsEvent` with the new `EventFilterModel`) to refresh the event list.
*   `EventFilterBloc` might also fetch initial data for filters (like a list of all available categories) from a repository.

---

## 3. Events Discovery Feature: Detailed Plan

### 3.1. Proposed Directory Structure (`lib/features/events_discovery/`)

```
lib/
└── features/
    └── events_discovery/
        ├── data/
        │   ├── models/
        │   │   ├── event_model.dart              # Main model for event display (incl. enhanced trip_details_model)
        │   │   ├── trip_details_model.dart     # Richer model for trip-specific data from trip_details table
        │   │   ├── key_information_section_item_model.dart # For items in trip_details.key_information_sections JSONB
        │   │   ├── meeting_point_details_model.dart    # For trip_details.meeting_point_details JSONB
        │   │   ├── event_filter_model.dart       # Model for holding filter criteria (categories, tour_type, activity_level, etc.)
        │   │   └── (category_model.dart)       # Model for categories, if fetched for filtering
        │   └── repositories/
        │       ├── event_discovery_repository.dart      # Interface
        │       └── event_discovery_repository_impl.dart # Supabase implementation
        │       ├── (category_repository.dart)         # Interface for category fetching (if dynamic)
        │       └── (category_repository_impl.dart)    # Supabase impl for category fetching
        ├── presentation/
        │   ├── bloc/
        │   │   ├── event_list_bloc/
        │   │   │   ├── event_list_bloc.dart
        │   │   │   ├── event_list_event.dart
        │   │   │   └── event_list_state.dart
        │   │   └── event_filter_bloc/              # BLoC for managing filter state
        │   │       ├── event_filter_bloc.dart
        │   │       ├── event_filter_event.dart
        │   │       └── event_filter_state.dart
        │   ├── screens/
        │   │   └── discovery_screen.dart         # Main screen, coordinates FilterBar and EventList
        │   └── widgets/                          # Reusable widgets for this feature
        │       ├── event_card_widget.dart        # Displays a single event/trip summary
        │       ├── event_list_widget.dart        # Displays a scrollable list/grid of event_card_widgets, handles pagination
        │       ├── hero_section_widget.dart      # For featured trips/events
        │       ├── event_carousel_widget.dart    # Horizontal list of event cards (e.g., for "Recommended Trips")
        │       ├── filter_bar_widget.dart        # UI for selecting filters, interacts with EventFilterBloc
        │       ├── filter_drawer_widget.dart     # (Alternative/Mobile) A drawer for more extensive filter options
        │       ├── category_chip_list_widget.dart # For category-based filtering, part of FilterBar/Drawer
        │       └── loading/                      # Widgets for loading states
        │           ├── event_card_shimmer.dart
        │           └── event_list_shimmer.dart
        └── events_discovery.dart                 # Barrel file (optional)

```

### 3.2. Step-by-Step Implementation Plan

**Part 1: Data Layer & Core Logic (Models and Repositories)**

1.  **Define Helper Models for JSONB Structures (within `trip_details_model.dart` or separate files):**
    *   **File:** `lib/features/events_discovery/data/models/key_information_section_item_model.dart`
        *   **Fields:** `String title`, `String contentHtml`, `String? iconIdentifier`.
        *   **Methods:** `fromJson`, `copyWith`, `Equatable`.
    *   **File:** `lib/features/events_discovery/data/models/meeting_point_details_model.dart`
        *   **Fields:** `String description`, `String? address`, `Map<String, double>? coordinates`, `String? time`, `String? instructionsHtml`.
        *   **Methods:** `fromJson`, `copyWith`, `Equatable`.

2.  **Define Enhanced `TripDetailsModel`:**
    *   **File:** `lib/features/events_discovery/data/models/trip_details_model.dart`
    *   **Fields:** (Reflecting `database_schema.md` v2.3.0 for `trip_details` table, including ENUMs and JSONB helper models).
    *   **Methods:** `fromJson` (handling new fields, ENUM mapping, parsing JSONB into helper models), `copyWith`, `Equatable`.

3.  **Define Core `EventModel`:**
    *   **File:** `lib/features/events_discovery/data/models/event_model.dart`
    *   **Fields:** (Including the enhanced `TripDetailsModel? tripDetails`, organization details, category details).
    *   **Methods:** `fromJson` (correctly instantiating `TripDetailsModel`), `copyWith`, `Equatable`.

4.  **Implement `EventDiscoveryRepository`:**
    *   **File:** `lib/features/events_discovery/data/repositories/event_discovery_repository.dart` (Interface)
        *   Methods like: `Future<Either<AppException, List<EventModel>>> fetchEvents({required EventFilterModel filters, required int page, required int limit});`
    *   **File:** `lib/features/events_discovery/data/repositories/event_discovery_repository_impl.dart` (Supabase Implementation)
        *   **`fetchEvents` Logic:** Construct Supabase query with `LEFT JOIN` to `trip_details`, `organizations`, `categories`. Apply filters from `EventFilterModel` (e.g., `eq` for category, `in_` for tour types if multiple selected). Implement pagination using `.range()`. Handle ENUM and JSONB parsing.

5.  **Define `EventFilterModel`:**
    *   **File:** `lib/features/events_discovery/data/models/event_filter_model.dart`
    *   **Fields:**
        *   `Set<String>? categoryIds` (using Set for unique IDs)
        *   `Set<TourTypeEnum>? tourTypes`
        *   `Set<ActivityLevelEnum>? activityLevels`
        *   `String? searchTerm` (for future basic search integration)
        *   `DateTimeRange? dateRange`
        *   `PriceRange? priceRange`
        *   `SortOption? sortBy`
    *   **Methods:** `copyWith`, `Equatable`, initial/default state constructor.
    *   **Comment:** This model will hold all active filter criteria. It's designed to be extensible for future filter additions.

6.  **Define `CategoryModel` (if categories are dynamic):**
    *   **File:** `lib/features/events_discovery/data/models/category_model.dart`
    *   **Fields:** `String id`, `String name`, `String slug`, `String? imageUrl`.
    *   **Methods:** `fromJson`, `Equatable`.
    *   **Repository:** `CategoryRepository` and `CategoryRepositoryImpl` to fetch categories from Supabase. This will be used by `EventFilterBloc` to populate filter options.

**Part 1.5: BLoC Implementation**

7.  **Develop `EventFilterBloc`:**
    *   **File:** `lib/features/events_discovery/presentation/bloc/event_filter_bloc/`
    *   **`EventFilterEvent.dart`:**
        *   `LoadFilterOptions`: Fetches initial data for filters (e.g., all categories).
        *   `UpdateCategoryFilter(String categoryId, bool isSelected)`
        *   `UpdateTourTypeFilter(TourTypeEnum tourType, bool isSelected)`
        *   `UpdateActivityLevelFilter(ActivityLevelEnum activityLevel, bool isSelected)`
        *   `ApplyFilters`: Signals that the current filter selection should be applied.
        *   `ResetFilters`: Resets all filters to their default state.
    *   **`EventFilterState.dart`:**
        *   `EventFilterModel currentFilters`: The currently selected/active filters.
        *   `List<CategoryModel> availableCategories`: Loaded from repository.
        *   `List<TourTypeEnum> availableTourTypes`: Could be static from the Dart ENUM `values`.
        *   `List<ActivityLevelEnum> availableActivityLevels`: Static from Dart ENUM `values`.
        *   `EventFilterStatus status`: (e.g., `initial`, `loadingOptions`, `loaded`, `error`).
        *   `Equatable` for state comparison.
    *   **`EventFilterBloc.dart`:**
        *   **Dependencies:** `CategoryRepository` (if categories are dynamic).
        *   **Logic:**
            *   Handles `LoadFilterOptions` to fetch categories.
            *   Manages updates to `currentFilters` based on `Update...Filter` events.
            *   The `ApplyFilters` event might simply confirm the state, or the BLoC could emit a distinct state indicating filters are ready to be consumed. Often, the UI will listen to any change in `currentFilters` and trigger the `EventListBloc` accordingly after a user explicitly hits an "Apply" button or after a debounce period if filters are applied live.
            *   Handles `ResetFilters` to revert `currentFilters` to an initial state.

8.  **Develop `EventListBloc`:**
    *   **File:** `lib/features/events_discovery/presentation/bloc/event_list_bloc/`
    *   **`EventListEvent.dart`:**
        *   `FetchInitialEvents(EventFilterModel filters)`: Loads the first page of events.
        *   `FetchMoreEvents(EventFilterModel filters)`: Loads the next page for infinite scroll.
        *   `RefreshEvents(EventFilterModel filters)`: Clears current list and fetches from page 1 (e.g., for pull-to-refresh or when filters drastically change).
    *   **`EventListState.dart`:**
        *   `List<EventModel> events`: The current list of loaded events.
        *   `EventFilterModel appliedFilters`: The filters that resulted in the current list.
        *   `bool hasReachedMax`: Flag for infinite scroll to indicate if all events are loaded.
        *   `int currentPage`: Current page number.
        *   `EventListStatus status`: (e.g., `initial`, `loading`, `success`, `failure`, `loadingMore`).
        *   `AppException? error`: To hold error information on failure.
        *   `Equatable` for state comparison.
    *   **`EventListBloc.dart`:**
        *   **Dependencies:** `EventDiscoveryRepository`.
        *   **Page Size:** Define a constant for `limit` (e.g., 20 items per page).
        *   **Logic:**
            *   On `FetchInitialEvents`: Sets status to `loading`, calls repository's `fetchEvents` with `page: 1` and the provided filters. Emits `success` with events or `failure` with error. Updates `hasReachedMax` and `currentPage`.
            *   On `FetchMoreEvents`: If `hasReachedMax` is true or status is `loadingMore`, do nothing. Otherwise, set status to `loadingMore`, increment `currentPage`, call repository. Emits `success` by appending new events to the existing list. Updates `hasReachedMax`.
            *   On `RefreshEvents`: Similar to `FetchInitialEvents` but intended for user-initiated refresh actions.
            *   Handles API exceptions from the repository and maps them to `failure` state with an `AppException`.

**Part 2: UI Implementation (Widgets and Screens)**

9.  **Implement `EventCardWidget`:**
    *   **File:** `lib/features/events_discovery/presentation/widgets/event_card_widget.dart`
    *   **Input:** `EventModel event`.
    *   **Display Elements:** Title, date, main image (using `CachedNetworkImage`), short summary. Conditionally display trip-specific info: `keyDestinationsSummary`, `tourType` icon/text, `activityLevel` icon/text.
    *   **Interaction:** `onTap` to navigate to event details screen (e.g., `context.push('/event-details/${event.id}')`).
    *   **Styling:** Consistent with app theme. Consider adding a subtle shadow or border.

10. **Implement Loading Shimmers:**
    *   **File:** `lib/features/events_discovery/presentation/widgets/loading/event_card_shimmer.dart`
        *   A visual skeleton of `EventCardWidget` using the `shimmer` package.
    *   **File:** `lib/features/events_discovery/presentation/widgets/loading/event_list_shimmer.dart`
        *   Displays multiple `EventCardShimmer` widgets in the target layout (list or grid) for a pleasant loading experience.

11. **Implement `EventListWidget`:**
    *   **File:** `lib/features/events_discovery/presentation/widgets/event_list_widget.dart`
    *   **Functionality:**
        *   Consumes `EventListState` from `EventListBloc`.
        *   Uses `LayoutBuilder` to switch between `ListView.builder` (mobile) and `GridView.builder` (web/tablet).
        *   Implements infinite scrolling: Attaches a `ScrollController` to detect when the user nears the end of the list, then dispatches `FetchMoreEvents` to `EventListBloc`.
        *   Displays `EventCardWidget` for each event.
        *   Shows a loading indicator at the bottom when `status == EventListStatus.loadingMore`.
        *   Handles empty state (no events found) and error state from the BLoC.

12. **Implement `FilterBarWidget` (or `FilterDrawerWidget` for mobile):**
    *   **File:** `lib/features/events_discovery/presentation/widgets/filter_bar_widget.dart` (and potentially `filter_drawer_widget.dart`)
    *   **Functionality:**
        *   Consumes `EventFilterState` from `EventFilterBloc`.
        *   Provides UI elements (chips, dropdowns, dialogs) for users to select/deselect filters (categories, tour types, activity levels).
        *   Dispatches events like `UpdateCategoryFilter`, `UpdateTourTypeFilter` to `EventFilterBloc` as user interacts.
        *   May have an "Apply Filters" button that signals the selection is complete, or filters might apply automatically (with debounce).
    *   **`CategoryChipListWidget`:**
        *   **File:** `lib/features/events_discovery/presentation/widgets/category_chip_list_widget.dart`
        *   A sub-widget used within `FilterBarWidget` or `FilterDrawerWidget`.
        *   Takes `List<CategoryModel> availableCategories` and `Set<String> selectedCategoryIds`.
        *   Renders `FilterChip` widgets for each category.
        *   Calls callbacks when chips are selected/deselected, which in turn dispatch events to `EventFilterBloc`.

13. **Implement `DiscoveryScreen`:**
    *   **File:** `lib/features/events_discovery/presentation/screens/discovery_screen.dart`
    *   **Structure:**
        *   Provides `EventListBloc` and `EventFilterBloc` to its widget tree (likely at a higher level if filters are shared across tabs/screens, or directly here if scoped to discovery).
        *   Uses `Scaffold` with an `AppBar`.
        *   Layout includes:
            *   `FilterBarWidget` (or an icon to open `FilterDrawerWidget`).
            *   Potentially `HeroSectionWidget` and `EventCarouselWidget` (these might have their own BLoCs or consume data from a general "featured content" BLoC in a more complex app).
            *   `EventListWidget` as the main content area.
    *   **Logic:**
        *   Initiates loading of filter options by dispatching `LoadFilterOptions` to `EventFilterBloc` in `initState` or via a `BlocProvider`.
        *   Listens to `EventFilterBloc` state. When filters are considered "applied" (e.g., user presses an apply button, or after a state change in `EventFilterBloc` indicating a filter update is ready), it dispatches `FetchInitialEvents` or `RefreshEvents` to `EventListBloc` with the `currentFilters` from `EventFilterState`.

**Part 3: Enhancing Discovery & UI Polish (Can be iterative)**

14. **Implement `HeroSectionWidget`:**
    *   **File:** `lib/features/events_discovery/presentation/widgets/hero_section_widget.dart`
    *   **Purpose:** Displays one or a few high-impact featured events/trips.
    *   **Data:** Could receive a specific `EventModel` or a list of them.
    *   **Design:** Large background image, prominent title, short description, clear CTA.

15. **Implement `EventCarouselWidget`:**
    *   **File:** `lib/features/events_discovery/presentation/widgets/event_carousel_widget.dart`
    *   **Purpose:** Displays a horizontal, scrollable list of `EventCardWidget`s.
    *   **Usage:** For thematic sections like "Recommended for You," "Popular Trips," etc.
    *   **Data:** Takes a `List<EventModel>` and a title for the carousel section.

16. **UI/UX Polish and Responsiveness:**
    *   Thoroughly test responsiveness across various screen sizes (web and simulated mobile).
    *   Ensure smooth transitions and animations.
    *   Refine error messages and empty states to be user-friendly.
    *   Review accessibility (semantic labels, contrast ratios).

---

## 4. Event Details Feature: Brief Outline (Updated with DB Changes)

*   **Goal:** Display full event details, especially for trips using the enhanced `trip_details` schema.
*   **Key Components (`lib/features/event_details/`):**
    *   `EventDetailBloc`: Manages fetching and state for a single event's details.
        *   Event: `FetchEventDetails(String eventId)`
        *   State: `EventDetailLoading`, `EventDetailLoaded(EventModel event)`, `EventDetailError(AppException error)`
    *   `EventDetailRepository`: Fetch full event data by ID, ensuring it correctly queries and parses all fields from `events` and the enhanced `trip_details` (including all JSONB fields and ENUMs) and `itinerary_items` (including `supplier_info_json`).
    *   `EventDetailScreen`: Consumes `EventDetailBloc` and displays event information using various specialized widgets.
    *   **Specialized Widgets for Details Display:**
        *   `KeyInformationSectionWidget`: Displays items from `trip_details.key_information_sections`.
        *   `MeetingPointWidget`: Displays formatted `meeting_point_details` and `ending_point_details`.
        *   `ItineraryDisplayWidget`: Renders `itinerary_items` in a user-friendly way (e.g., day-by-day expansion panels).
        *   `EventHeaderWidget`: Shows title, dates, location, main image.
        *   `EventDescriptionWidget`: Displays `descriptionHtml`.
        *   `ProductListWidget` (for event details): Shows available tickets/products for the event (this might be part of a later booking phase but stubbed here).

---

## 5. Considerations & Future Scalability

*   **Event Modeling Evolution:** The single `EventModel` is a good starting point. If vastly different event types emerge with unique data and UI needs, future refactoring towards a base class and specialized subclasses (or more compositional patterns) could be considered.
*   **Advanced Filtering & Sorting:** The `EventFilterModel` and `EventFilterBloc` are designed to be extensible. Future additions could include:
    *   Date range pickers.
    *   Price range sliders.
    *   Location-based filtering (e.g., "events near me" if geolocation is added).
    *   Sorting options (by date, price, popularity).
    The `EventDiscoveryRepository` would need to be updated to support these new filter parameters in its Supabase queries.
*   **Search Implementation:** The `EventFilterBloc` (or a new, dedicated `SearchBloc` that potentially reuses `EventFilterModel`) can form the basis for a global search feature. The `searchTerm` field in `EventFilterModel` is a placeholder for this. Search would likely involve more complex querying in the repository (e.g., using Supabase full-text search or `ilike` on multiple fields).
*   **Localization:** All user-facing strings, including display names for ENUMs (e.g., in filter options or event cards), must be handled via `AppLocalizations`. Dart ENUMs can have extension methods to provide localized display names.
*   **State Management for Carousels/Sections:** Carousels or hero sections displaying specific subsets of events (e.g., "Featured Trips") might eventually warrant their own BLoCs if their data fetching logic becomes complex (e.g., `FeaturedEventsBloc`). For MVP, they might receive data passed down from `DiscoveryScreen` or a higher-level BLoC.
*   **Data Validation for JSONB:** (Remains crucial for admin interfaces or future APIs as stated in v1.1).
*   **API Design for MCP/AI Agents & External Services:** (The principles outlined in v1.1 regarding structured data via ENUMs, JSONB exposure strategies, and API documentation remain highly relevant and are supported by the proposed model and BLoC structure).
*   **Widget Reusability Beyond Discovery:**
    *   `EventCardWidget` is highly reusable (search results, user's saved events, organization's event list).
    *   Filter components (like `CategoryChipListWidget`) might be reused if category filtering is needed elsewhere.
*   **Testing:** The separation into `EventListBloc` and `EventFilterBloc`, along with repositories, facilitates unit testing. Widgets should be designed for testability using `flutter_test`.

---

This detailed plan should provide a clear path for developing the Event Discovery features. Each numbered step in section 3.2 can be a focus for a development session or prompt. 