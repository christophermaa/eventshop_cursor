part of 'event_search_bloc.dart';

// Imports will be in event_search_bloc.dart

@immutable
abstract class EventSearchEvent extends Equatable {
  const EventSearchEvent();

  @override
  List<Object?> get props => [];
}

/// Event to fetch the initial list of events based on search and filters.
class SearchInitialEvents extends EventSearchEvent {
  final String? searchTerm;
  final EventFilterModel filters;

  const SearchInitialEvents({this.searchTerm, required this.filters});

  @override
  List<Object?> get props => [searchTerm, filters];
}

/// Event to fetch more events for pagination (infinite scroll) based on search and filters.
class SearchMoreEvents extends EventSearchEvent {
  // Parameters like searchTerm and filters are taken from the current state in the BLoC
  // to ensure consistency during pagination.
  const SearchMoreEvents();
}

/// Event to refresh the list of events based on search and filters.
class RefreshSearchedEvents extends EventSearchEvent {
  final String? searchTerm;
  final EventFilterModel filters;

  const RefreshSearchedEvents({this.searchTerm, required this.filters});

  @override
  List<Object?> get props => [searchTerm, filters];
}

class ClearSearch extends EventSearchEvent {
  const ClearSearch();
} 