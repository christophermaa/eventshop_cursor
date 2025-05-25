part of 'event_filter_bloc.dart'; // This will be part of the new search feature's BLoC

// Imports will be handled in the main event_filter_bloc.dart file

@immutable
abstract class EventFilterEvent extends Equatable {
  const EventFilterEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load initial data for filters, such as available categories.
class LoadFilterOptions extends EventFilterEvent {
  const LoadFilterOptions();
}

/// Event to update the selected category filter.
/// [categoryId] is the ID of the category to toggle.
/// [isSelected] determines whether to add or remove the category from the filter.
/// [includeChildren] determines whether to include children categories in the filter.
class UpdateCategoryFilter extends EventFilterEvent {
  final String categoryId;
  final bool isSelected;
  final bool includeChildren;

  const UpdateCategoryFilter({
    required this.categoryId,
    required this.isSelected,
    this.includeChildren = false,
  });

  @override
  List<Object?> get props => [categoryId, isSelected, includeChildren];
}

/// Event to update the selected tour type filter.
/// [tourType] is the [TourTypeEnum] to toggle.
/// [isSelected] determines whether to add or remove the tour type from the filter.
class UpdateTourTypeFilter extends EventFilterEvent {
  final TourTypeEnum tourType;
  final bool isSelected;

  const UpdateTourTypeFilter({required this.tourType, required this.isSelected});

  @override
  List<Object?> get props => [tourType, isSelected];
}

/// Event to update the selected activity level filter.
/// [activityLevel] is the [ActivityLevelEnum] to toggle.
/// [isSelected] determines whether to add or remove the activity level from the filter.
class UpdateActivityLevelFilter extends EventFilterEvent {
  final ActivityLevelEnum activityLevel;
  final bool isSelected;

  const UpdateActivityLevelFilter({required this.activityLevel, required this.isSelected});

  @override
  List<Object?> get props => [activityLevel, isSelected];
}

/// Event to indicate that the current filter selection should be applied.
/// This might be used if filters are not applied live, but via an 'Apply' button.
class ApplyFilters extends EventFilterEvent {
  const ApplyFilters();
}

/// Event to reset all filters to their default/initial state.
class ResetFilters extends EventFilterEvent {
  const ResetFilters();
}

/// Event to update the search term filter.
/// This event might be redundant if the search term is primarily handled by the EventSearchBloc,
/// but keeping it for now as it exists in the original EventFilterBloc structure.
/// It could be used if filter drawer itself has a search input that modifies the EventFilterModel's searchTerm.
class UpdateSearchTermFilter extends EventFilterEvent {
  final String? searchTerm;

  const UpdateSearchTermFilter({this.searchTerm});

  @override
  List<Object?> get props => [searchTerm];
}

/// Event to update the date range filter.
class UpdateDateRangeFilter extends EventFilterEvent {
  final DateTimeRange? dateRange;

  const UpdateDateRangeFilter({this.dateRange});

  @override
  List<Object?> get props => [dateRange];
}

/// Event to update the price range filter.
class UpdatePriceRangeFilter extends EventFilterEvent {
  final PriceRange? priceRange;

  const UpdatePriceRangeFilter({this.priceRange});

  @override
  List<Object?> get props => [priceRange];
} 