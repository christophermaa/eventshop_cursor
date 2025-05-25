part of 'event_search_bloc.dart';

/// Enum representing the status of the EventSearchBloc operations.
enum EventSearchStatus {
  initial,
  loading,        // Fetching initial list
  success,        // Successfully loaded/updated events
  failure,        // An error occurred
  loadingMore,    // Fetching next page for pagination
}

@immutable
class EventSearchState extends Equatable {
  const EventSearchState({
    this.status = EventSearchStatus.initial,
    this.events = const <EventModel>[],
    this.appliedSearchTerm,
    this.appliedFilters = const EventFilterModel.initial(), 
    this.hasReachedMax = false,
    this.currentPage = 0, 
    this.error,
  });

  /// The current operational status of the BLoC.
  final EventSearchStatus status;

  /// The current list of loaded events.
  final List<EventModel> events;
  
  /// The search term that resulted in the current list of [events].
  final String? appliedSearchTerm;

  /// The filter criteria that resulted in the current list of [events].
  final EventFilterModel appliedFilters;

  /// Flag to indicate if all events have been loaded (for pagination).
  final bool hasReachedMax;

  /// The current page number of the loaded events (for pagination).
  final int currentPage;

  /// Holds error information if the status is [EventSearchStatus.failure].
  final AppException? error;

  EventSearchState copyWith({
    EventSearchStatus? status,
    List<EventModel>? events,
    String? appliedSearchTerm,
    EventFilterModel? appliedFilters,
    bool? hasReachedMax,
    int? currentPage,
    AppException? error,
    bool clearError = false,
    bool clearSearchTerm = false, 
  }) {
    return EventSearchState(
      status: status ?? this.status,
      events: events ?? this.events,
      appliedSearchTerm: clearSearchTerm ? null : (appliedSearchTerm ?? this.appliedSearchTerm),
      appliedFilters: appliedFilters ?? this.appliedFilters,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
        status,
        events,
        appliedFilters,
        appliedSearchTerm,
        hasReachedMax,
        currentPage,
        error,
      ];
} 