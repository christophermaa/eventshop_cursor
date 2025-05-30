---
description: Refactor plan for trip_info_tab, event details models, and related architecture
---

# Trip Info Tab & Event Details Refactor Plan

## Overview
This document outlines a comprehensive plan to refactor the `trip_info_tab` and related event details logic to align with our architecture, best practices, and Material 3 (M3) design principles. The goal is to:
- Modularize and clean up the `trip_info_tab`.
- Refactor model usage to avoid duplication and tightly couple to our database schema.
- Simplify and future-proof the `event_detail_screen` and associated repositories/BLoCs.
- Ensure theming and constants are sourced from `app_theme.dart` and `app_constants.dart`.

---

## Current Issues
- `trip_info_tab.dart` is not fully modular or feature-first.
- Event and trip detail models are duplicated or not fully aligned with DB schema.
- Some widgets and logic are not separated by responsibility or not reusable.
- Theming and constants are inconsistently applied.

---

## Refactor Goals
1. **Feature-First Structure**: Organize all trip info tab code under a dedicated directory, separating widgets, BLoC, and data.
2. **Model Alignment**: Use `event_model.dart` and `trip_details_model.dart` exclusively for event/trip data, matching the database schema ([database_schema.md]). Remove `event_detail_models.dart` once migration is complete.
3. **Repository Pattern**: Ensure repositories abstract data fetching and map to the correct models. Inject repositories into BLoCs via constructor.
4. **BLoC State Management**: Implement a dedicated BLoC for the trip info tab, with clear events and immutable states. Use `equatable` for state comparison.
5. **UI Best Practices**: 
    - Use Material 3 widgets and theming (`useMaterial3: true`).
    - Source all colors, typography, and spacing from `app_theme.dart` and `app_constants.dart`.
    - Build responsive layouts (e.g., `LayoutBuilder`, `Flex`, `Wrap`).
    - Prioritize accessibility (semantics, contrast, etc.).
6. **Clean Event Detail Screen**: Refactor `event_detail_screen.dart` to delegate trip info logic to the new tab/widget and BLoC.
7. **Testing & Documentation**: Ensure all new code is testable and well-documented.

---

## Updated Directory Structure (Reflecting Current Project)

```
lib/
├─ core/
│   ├─ theme/
│   │   └─ app_theme.dart
│   └─ config/
│       └─ app_constants.dart
├─ shared/
│   └─ models/
│       ├─ event_model.dart
│       ├─ trip_details_model.dart
│       └─ (event_detail_models.dart)   # To be removed after migration
├─ features/
│   └─ event_details/
│       ├─ data/
│       │   └─ repositories/
│       │       ├─ event_detail_repository.dart
│       │       └─ (other repositories)
│       ├─ presentation/
│       │   ├─ bloc/
│       │   │   ├─ event_detail_bloc.dart
│       │   │   ├─ event_detail_event.dart
│       │   │   ├─ event_detail_state.dart
│       │   │   └─ trip_detail/
│       │   │       ├─ trip_detail_bloc.dart
│       │   │       ├─ trip_detail_event.dart
│       │   │       └─ trip_detail_state.dart
│       │   ├─ screens/
│       │   │   └─ event_detail_screen.dart
│       │   └─ widgets/
│       │       └─ tabs/
│       │           └─ trip_info_tab/
│       │               ├─ trip_info_tab.dart
│       │               ├─ key_information_section.dart
│       │               ├─ accommodation_section.dart
│       │               ├─ transportation_section.dart
│       │               ├─ meeting_ending_points_section.dart
│       │               ├─ organizer_info_section.dart
│       │               ├─ other_trip_details_section.dart
│       │               └─ (other modular widgets)
└─ development_plan/
    ├─ database_schema.md
    └─ trip_info_tab_refactor.md  # (this file)
```

**Notes:**
- Trip-specific BLoC (for trip details) should go in `presentation/bloc/trip_detail/`.
- The main event details BLoC remains in `presentation/bloc/` for overall event info.
- Repositories are in `data/repositories/`.
- All trip info tab widgets go in `widgets/tabs/trip_info_tab/`.
- Use `event_model` for general event/organizer info, and `trip_details_model` for trip-specific info in the tab.

---

## Key Steps & Tasks

### 1. **Directory & File Setup**
- Ensure all trip info tab widgets are in `widgets/tabs/trip_info_tab/`.
- Trip-specific BLoC, event, and state files go in `presentation/bloc/trip_detail/`.
- Repositories remain in `data/repositories/`.
- Modularize widgets based on trip details sections (see below).

### 2. **Model Refactoring**
- Use `event_model.dart` for general event and organizer info (e.g., organizer, description, title).
- Use `trip_details_model.dart` for trip-specific info (e.g., itinerary, accommodations, transport).
- Remove dependencies on `event_detail_models.dart`.
- Ensure models match the schema in `database_schema.md`.

### 3. **Repository Refactor**
- Repositories fetch and map data to the updated models only.
- No direct DB/model access in UI/BLoC; always use repository pattern.

### 4. **BLoC Implementation**
- Implement a dedicated BLoC for trip details in `bloc/trip_detail/`.
- Define clear events (e.g., `LoadTripDetail`, `RefreshTripDetail`).
- Define immutable states (e.g., `TripDetailInitial`, `TripDetailLoading`, `TripDetailLoaded`, `TripDetailError`).
- Use `equatable` for all states/events.

### 5. **UI Refactor & Main Sections**
- Refactor `trip_info_tab.dart` to:
  - Accept both `EventModel` and `TripDetailsModel`.
  - Use modular widgets for each main section (see below).
  - Apply Material 3 theming from `app_theme.dart` and constants from `app_constants.dart`.
  - Ensure responsive and accessible design.

#### Main Sections for Trip Info Tab (customer-facing sales view):
- **Trip Overview**: Title, short summary, main image(s), destination(s), date(s), primary highlights.
- **Organizer Info**: Organizer name, logo, trust badges, and contact (from `event_model`).
- **Key Information**: What’s included, what to bring, safety, FAQs (from `keyInformationSections`).
- **Itinerary Summary**: Day-by-day or summary HTML (from `itinerarySummaryHtml`).
- **Meeting & Ending Points**: Locations, times, maps (from `meetingPointDetails`, `endingPointDetails`).
- **Accommodation**: Overview, type, included/not included.
- **Transportation**: Overview, included/not included.
- **Other Trip Details**: Group size, age requirements, languages, tour type, activity level, private booking.
- *(Optional sections: customer reviews, call-to-action/book button, etc.)*

### 6. **Event Detail Screen Cleanup**
- Refactor `event_detail_screen.dart` to use the new trip info tab and trip detail BLoC.
- Pass both event and trip detail models to the tab as needed.
- Remove any direct model/data logic from the screen.

### 7. **Testing & Documentation**
- Add widget and BLoC tests for the trip info tab and trip detail BLoC.
- Add documentation comments for all public classes, methods, and BLoCs/events/states.

### 8. **Remove Deprecated Models**
- Once migration is complete, remove `event_detail_models.dart`.

---

## Design & Implementation Considerations
- **Material 3**: Use M3 widgets, color schemes, and motion. Reference [app_theme.dart].
- **Constants**: Use values from [app_constants.dart] for consistency.
- **Accessibility**: Use semantic labels, proper contrast, and support for screen readers.
- **Responsiveness**: Use `LayoutBuilder`, `MediaQuery`, and adaptive widgets.
- **State Management**: Use BLoC with repository injection, immutable states, and error handling.
- **Testing**: Structure code for easy unit and widget testing.

---

## References
- [app_theme.dart](../lib/core/theme/app_theme.dart)
- [app_constants.dart](../lib/core/config/app_constants.dart)
- [event_model.dart](../lib/shared/models/event_model.dart)
- [trip_details_model.dart](../lib/shared/models/trip_details_model.dart)
- [database_schema.md](database_schema.md)
- [event_detail_screen.dart](../lib/features/event_details/presentation/screens/event_detail_screen.dart)

---

## Next Steps
1. Review and approve this plan.
2. Begin with directory/file setup and model refactoring.
3. Proceed through steps in order, ensuring tests and documentation are included at each stage.
