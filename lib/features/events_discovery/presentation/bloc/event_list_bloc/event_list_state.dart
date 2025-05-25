part of 'event_list_bloc.dart';

/// Enum representing the status of the EventListBloc operations.
enum EventListStatus {
  initial,        // Initial state before any loading
  loading,        // Fetching initial list of events
  success,        // Successfully loaded/updated events
  failure,        // An error occurred during fetching
  loadingMore     // Fetching the next page for pagination
}

/// {@template event_list_state}
/// Represents the state of the [EventListBloc].
///
/// It holds the current status of event fetching, the list of events,
/// the filters applied, pagination information, and any error that occurred.
/// {@endtemplate}
@immutable
class EventListState extends Equatable {
  /// The current operational status of the BLoC.
  final EventListStatus status;

  /// The current list of loaded events. Uses the shared [EventModel].
  final List<EventModel> events;

  /// The filter criteria that resulted in the current list of [events].
  final EventFilterModel appliedFilters;

  /// Flag to indicate if all events have been loaded (for pagination).
  final bool hasReachedMax;

  /// The current page number of the loaded events (for pagination).
  /// Starts at 0 for not yet loaded, 1 for the first page, etc.
  final int currentPage;

  /// Holds error information if the status is [EventListStatus.failure].
  final AppException? error;

  /// {@macro event_list_state}
  const EventListState({
    this.status = EventListStatus.initial,
    this.events = const <EventModel>[],
    this.appliedFilters = const EventFilterModel.initial(), // Assumes EventFilterModel has a const initial constructor
    this.hasReachedMax = false,
    this.currentPage = 0,
    this.error,
  });

  /// Creates a copy of this state with the given fields replaced with new values.
  EventListState copyWith({
    EventListStatus? status,
    List<EventModel>? events,
    EventFilterModel? appliedFilters,
    bool? hasReachedMax,
    int? currentPage,
    AppException? error,
    bool clearError = false, // If true, error will be set to null, otherwise keeps existing or updates
  }) {
    return EventListState(
      status: status ?? this.status,
      events: events ?? this.events,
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
        hasReachedMax,
        currentPage,
        error,
      ];
}

// Removed EventListInitial, EventListLoading, EventListSuccess, EventListFailure, EventListLoadingMore subclasses
// The status enum in EventListState handles these cases sufficiently. 