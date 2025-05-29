---
description: Itinerary Tab - UX/UI Enhancements for Multi-Day Trips (Phase 2.2.2)
---

# Phase 2.2.2: Itinerary Tab UX/UI Enhancements

## Objective

- Redesign the Itinerary tab for the Event Details screen to provide a clean, modern, and sales-focused overview of multi-day trip itineraries.
- Follow Material 3 (M3) and app theme guidelines.
- Prioritize clarity, visual hierarchy, and engagement to encourage bookings.
- Prepare for future extensibility (detailed itinerary for confirmed customers).

---

## 1. Research & Best Practices

### 1.1. Industry References
- Review top travel/event apps (e.g., Airbnb Experiences, GetYourGuide, Klook, TourRadar, Google Trips) for itinerary presentation.
- Key patterns:
  - **Day grouping**: Each day clearly separated, with a single header per day.
  - **Time grouping**: Activities grouped by time-of-day (Morning, Afternoon, Evening, Night).
  - **Iconography**: Use contextually relevant icons for activity types.
  - **Minimalism**: Only essential info shown; details/notes hidden or collapsed.
  - **Visual flow**: Vertical timeline or cards, subtle connectors, and clear separation between activities and transfers.
  - **24-hour clock**: Standard for international audiences.
  - **No duration in sales view**: Focus on "what" and "when", not "how long".

### 1.2. Material 3 & Accessibility
- Use M3 surfaces, cards, and typography.
- Respect color scheme and theme.
- Ensure semantic grouping and screen reader accessibility.
- Tap targets and visual cues for interactive elements (if any).

---

## 2. Information Architecture

### 2.1. Data Grouping
- **Day Header**: "Day X: [Short Title]" (e.g., "Day 2: Golden Circle Tour")
- **Time-of-Day Subsections**: "Morning", "Afternoon", "Evening", "Night" (only shown if activities present in that group)
- **Itinerary Items**: List under each time group, showing:
  - Icon (based on `itinerary_item_type_enum`)
  - Title/Short Description
  - Location (if available)
  - Start time (24hr format, e.g., "07:30")
  - [Optional] Subtle note if item is a transfer or special type (e.g., "Airport Transfer")

### 2.2. Visual Hierarchy
- Use larger, bold font for day headers.
- Subtle divider or background for each day.
- Time-of-day labels in smaller, muted font.
- Activity cards or list tiles with clear separation.
- Use icons and color accents for quick scanning.

---

## 3. UI/UX Design Plan

### 3.1. Layout

- **Scrollable Column**: Each day as a section.
- **Sticky Day Header** (optional, for long itineraries).
- **Within Day**:
  - Time-of-day group label
  - List of activities (vertical, with icons)
- **No duplicate day headers**: Only one per day, regardless of number of activities.

### 3.2. Item Display

- **Activity Types**:
  - Use icons for: activity, meal, transfer, accommodation, flight, etc.
  - Transfers as secondary (less visual weight), or optionally collapsed unless important for sales context.
- **Text**:
  - `[HH:mm] Title`
  - `Location` (if present)
  - [Optional] Short subtitle or tag (e.g., "Guided Tour", "Check-in")

### 3.3. Separators & Grouping

- **Simple dividers** between time-of-day groups.
- **No timeline connectors** unless visually clean and not cluttered.
- **Cards** or **list tiles** for activities; avoid excessive nesting.

### 3.4. Responsiveness & Accessibility

- Responsive padding, font sizes, and tap targets.
- Semantic labels for accessibility.
- Test with screen reader and high-contrast mode.

---

## 4. Implementation Steps

### 4.1. Data Layer

- [ ] Ensure itinerary data is grouped by day and time-of-day in the model (consider utility methods).
- [ ] If needed, introduce an `ItineraryBloc` (with events/states) to manage itinerary data and UI state.

### 4.2. UI Layer

- [ ] Refactor `itinerary_details.dart` and `itinerary_tab.dart`:
  - Use M3 widgets (e.g., `Card`, `ListTile`, `Divider`, `Text` with theme).
  - Implement day and time-of-day grouping.
  - Render only one day header per day.
  - Use 24-hour time format.
  - Only display essential info (hide durations, detailed notes, etc.).
  - Use icons based on `itinerary_item_type_enum`.
- [ ] Update theming to match app style and M3.
- [ ] Ensure accessibility (labels, contrast, semantics).

### 4.3. Code Quality

- [ ] Keep widgets small and focused.
- [ ] Extract reusable widgets for itinerary items, day headers, etc.
- [ ] Add comments and documentation for public classes/methods.

### 4.4. Testing

- [ ] Manual QA for visual polish and UX.
- [ ] Widget tests for grouping and rendering logic.

---

## 5. Future-proofing

- Structure code to allow for a more detailed itinerary view (for confirmed customers) in a separate section/screen.
- Consider extensibility for interactive features (e.g., expand/collapse, map links, etc.).

---

## 6. References

- [Material 3 Guidelines: Lists & Cards](https://m3.material.io/components/lists/overview)
- [Material 3 Guidelines: Navigation & Hierarchy](https://m3.material.io/foundations/layout/applying-layout/window-size-classes)
- [Airbnb Experiences](https://www.airbnb.com/s/experiences)
- [GetYourGuide](https://www.getyourguide.com/)
- [TourRadar](https://www.tourradar.com/)

---
