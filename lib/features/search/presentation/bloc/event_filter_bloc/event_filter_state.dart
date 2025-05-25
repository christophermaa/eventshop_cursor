part of 'event_filter_bloc.dart'; // This will be part of the new search feature's BLoC

// Imports will be in event_filter_bloc.dart in the search feature

/// Enum representing the status of the EventFilterBloc for the search feature.
enum EventFilterStatus {
  initial,
  loadingOptions, // When fetching initial data for filters like categories
  loaded,         // When filter options and current filters are ready
  error,
}

@immutable
class EventFilterState extends Equatable {
  const EventFilterState({
    this.status = EventFilterStatus.initial,
    this.currentFilters = const EventFilterModel.initial(),
    this.availableCategories = const [],
    this.availableTourTypes = TourTypeEnum.values, // Static from ENUM
    this.availableActivityLevels = ActivityLevelEnum.values, // Static from ENUM
    this.errorMessage,
  });

  /// The current status of the filter loading and state.
  final EventFilterStatus status;

  /// The currently selected/active filter criteria.
  final EventFilterModel currentFilters;

  /// List of categories available for filtering, loaded from a repository.
  final List<CategoryModel> availableCategories;

  /// List of all possible tour types, typically static from [TourTypeEnum.values].
  final List<TourTypeEnum> availableTourTypes;

  /// List of all possible activity levels, typically static from [ActivityLevelEnum.values].
  final List<ActivityLevelEnum> availableActivityLevels;

  /// An optional error message if something went wrong (e.g., loading categories).
  final String? errorMessage;

  /// Creates a copy of the current state with updated values.
  EventFilterState copyWith({
    EventFilterStatus? status,
    EventFilterModel? currentFilters,
    List<CategoryModel>? availableCategories,
    List<TourTypeEnum>? availableTourTypes, // Though usually static
    List<ActivityLevelEnum>? availableActivityLevels, // Though usually static
    String? errorMessage,
    bool? clearErrorMessage, // Helper to explicitly clear the error message
  }) {
    return EventFilterState(
      status: status ?? this.status,
      currentFilters: currentFilters ?? this.currentFilters,
      availableCategories: availableCategories ?? this.availableCategories,
      availableTourTypes: availableTourTypes ?? this.availableTourTypes,
      availableActivityLevels: availableActivityLevels ?? this.availableActivityLevels,
      errorMessage: clearErrorMessage == true ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        currentFilters,
        availableCategories,
        availableTourTypes,
        availableActivityLevels,
        errorMessage,
      ];
} 