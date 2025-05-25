part of 'event_list_bloc.dart';

// Imports will be in event_list_bloc.dart

abstract class EventListEvent extends Equatable {
  const EventListEvent();

  @override
  List<Object?> get props => [];
}

/// Event to fetch the initial list of events, typically the first page.
/// Uses the provided [filters] to query the repository.
class FetchInitialEvents extends EventListEvent {
  final EventFilterModel filters;

  const FetchInitialEvents({required this.filters});

  @override
  List<Object?> get props => [filters];
}

/// Event to fetch more events for pagination (infinite scroll).
/// Uses the provided [filters] and the current page state from the BLoC.
class FetchMoreEvents extends EventListEvent {
  final EventFilterModel filters;

  const FetchMoreEvents({required this.filters});

  @override
  List<Object?> get props => [filters];
}

/// Event to refresh the list of events.
/// Clears the current list and fetches events from the first page again
/// using the provided [filters]. Useful for pull-to-refresh actions or
/// when filter criteria have significantly changed and a fresh list is needed.
class RefreshEvents extends EventListEvent {
  final EventFilterModel filters;

  const RefreshEvents({required this.filters});

  @override
  List<Object?> get props => [filters];
} 