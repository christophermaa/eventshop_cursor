import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/search/presentation/bloc/event_search_bloc/event_search_bloc.dart';
import 'package:eventshop_cursor/shared/widgets/events/event_card_widget.dart';
import 'package:eventshop_cursor/shared/widgets/loading/event_card_shimmer.dart';
import 'package:eventshop_cursor/shared/widgets/loading/event_list_shimmer.dart';
import 'package:go_router/go_router.dart'; 
import 'package:eventshop_cursor/shared/widgets/events/event_bar_widget.dart';
import 'package:eventshop_cursor/shared/widgets/loading/event_bar_shimmer.dart';
import 'package:eventshop_cursor/core/navigation/route_names.dart';

// Define an enum for the type of empty state at the top level
enum _EmptyStateType { promptToSearch, noResultsForFilter, noEventsAtAll }

/// {@template event_list_widget}
/// A widget that displays a list or grid of events from search results, managed by [EventSearchBloc].
///
/// Handles different states like loading, success, empty, and error.
/// Implements infinite scrolling and responsive layout (list/grid).
/// {@endtemplate}
class EventListWidget extends StatefulWidget {
  /// {@macro event_list_widget}
  final void Function(EventModel event, int index)? onEventTap;
  const EventListWidget({super.key, this.onEventTap});

  @override
  State<EventListWidget> createState() => _EventListWidgetState();
}

class _EventListWidgetState extends State<EventListWidget> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final bloc = context.read<EventSearchBloc>();
      if (bloc.state.status != EventSearchStatus.loadingMore && !bloc.state.hasReachedMax) {
         // Use the currently applied search term and filters from the state for subsequent fetches
         bloc.add(const SearchMoreEvents());
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventSearchBloc, EventSearchState>(
      builder: (context, state) {
        switch (state.status) {
          case EventSearchStatus.initial:
            // Only show shimmer during initial state, never the empty state UI
            return const EventBarShimmerList(itemCount: 5);

          case EventSearchStatus.loading:
            return const EventBarShimmerList(itemCount: 8);

          case EventSearchStatus.failure:
            return _buildErrorState(context, state.error?.message ?? 'An unknown error occurred while searching.');

          case EventSearchStatus.success:
          case EventSearchStatus.loadingMore: 
            if (state.events.isEmpty) {
              final bool hasActualSearchTerm = state.appliedSearchTerm != null && state.appliedSearchTerm!.isNotEmpty;
              // Check if filters are non-default. EventFilterModel.initial() has empty sets and nulls.
              final bool filtersAreDefault = 
                  (state.appliedFilters.categoryIds == null || state.appliedFilters.categoryIds!.isEmpty) &&
                  //(state.appliedFilters.tourTypes == null || state.appliedFilters.tourTypes!.isEmpty) &&
                  //(state.appliedFilters.activityLevels == null || state.appliedFilters.activityLevels!.isEmpty) &&
                  (state.appliedFilters.searchTerm == null || state.appliedFilters.searchTerm!.isEmpty) && // from filter model itself
                  state.appliedFilters.dateRange == null &&
                  state.appliedFilters.priceRange == null;

              if (hasActualSearchTerm || !filtersAreDefault) {
                // Actual search/filter criteria were applied, but no results
                return _buildEmptyState(context, emptyStateType: _EmptyStateType.noResultsForFilter);
              } else {
                // No actual search term, default filters, but still no events (e.g., DB is empty or initial load found nothing)
                // Only show empty state if the DB is truly empty after loading
                return _buildEmptyState(context, emptyStateType: _EmptyStateType.noEventsAtAll);
              }
            }
            return _buildEventList(context, state);
        }
      },
    );
  }

  Widget _buildEventList(BuildContext context, EventSearchState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double preferredCardWidth = 325.0; 
        const double desiredChildAspectRatio = 0.95; 
        const double desiredColumnSpacing = 2.0; 
        const double desiredRowSpacing = 2.0;    
        const double gridVerticalPadding = 2.0; 
        const double listBreakpoint = 700; 

        final bool useGridView = constraints.maxWidth > listBreakpoint;

        final int numColumns = useGridView 
            ? ((constraints.maxWidth + desiredColumnSpacing) / (preferredCardWidth + desiredColumnSpacing)).floor().clamp(1, 5) 
            : 1;

        final double occupiedWidthByCardsAndColumnSpacing = 
            (numColumns * preferredCardWidth) + ((numColumns - 1) * desiredColumnSpacing);

        final double horizontalPadding = (constraints.maxWidth - occupiedWidthByCardsAndColumnSpacing) / 2.0;

        final int shimmerItemsWhileLoadingMore = useGridView 
            ? numColumns.clamp(1, 3) 
            : 1;

        final itemCount = state.status == EventSearchStatus.loadingMore
            ? state.events.length + shimmerItemsWhileLoadingMore
            : state.events.length;

        if (useGridView) {
          // --- Web/Desktop: Grid of Event Cards ---
          return GridView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding > 0 ? horizontalPadding : 0, 
              vertical: gridVerticalPadding,
            ),
            itemCount: itemCount,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: numColumns,
              childAspectRatio: desiredChildAspectRatio, 
              crossAxisSpacing: desiredColumnSpacing, 
              mainAxisSpacing: desiredRowSpacing,    
            ),
            itemBuilder: (context, index) {
              if (index >= state.events.length) {
                return Center(
                  child: SizedBox(
                    width: preferredCardWidth,
                    child: const EventCardShimmer(isInCarousel: false),
                  ),
                );
              }
              final event = state.events[index];
              return Center(
                child: SizedBox(
                  width: preferredCardWidth,
                  child: EventCardWidget(
                    event: event,
                    onTap: widget.onEventTap != null
                        ? () => widget.onEventTap!(event, index)
                        : null,
                    isListView: false, 
                    // Show summary only in wide web grid view
                    showSummary: true,
                  ),
                ),
              );
            },
          );
        } else {
          // --- Mobile: List of Event Bars ---
          return ListView.builder(
            controller: _scrollController,
            itemCount: itemCount,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            itemBuilder: (context, index) {
              if (index >= state.events.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.0),
                  child: EventBarShimmer(),
                );
              }
              final event = state.events[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: EventBarWidget(
                  event: event,
                  onTap: widget.onEventTap != null
                      ? () => widget.onEventTap!(event, index)
                      : null,
                  height: 68, // Compact height for search list
                  searchListView: true, // Custom style for search screen
                ),
              );
            },
          );
        }
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, {required _EmptyStateType emptyStateType}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    String title;
    String message;
    IconData iconData;

    switch (emptyStateType) {
      case _EmptyStateType.promptToSearch:
        title = 'Find Your Next Event'; // TODO: Localize
        message = 'Use the search bar and filters above to discover events.'; // TODO: Localize
        iconData = Icons.search_outlined;
        break;
      case _EmptyStateType.noResultsForFilter:
        title = 'No Results Found'; // TODO: Localize
        message = 'Try adjusting your search or filter criteria.'; // TODO: Localize
        iconData = Icons.search_off_outlined;
        break;
      case _EmptyStateType.noEventsAtAll:
        title = 'No Events Available'; // TODO: Localize
        message = 'There are currently no events to display. Please check back later.'; // TODO: Localize
        iconData = Icons.event_busy_outlined;
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(iconData, size: 80, color: colorScheme.secondary.withOpacity(0.7)),
            const SizedBox(height: 20),
            Text(
              title,
              style: textTheme.headlineSmall?.copyWith(color: colorScheme.secondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String errorMessage) {
     final textTheme = Theme.of(context).textTheme;
     final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 80, color: colorScheme.error),
            const SizedBox(height: 24),
             Text(
              'Oops! Something Went Wrong',
              style: textTheme.headlineSmall?.copyWith(color: colorScheme.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'), // TODO: Localize
              onPressed: () {
                final bloc = context.read<EventSearchBloc>();
                bloc.add(RefreshSearchedEvents(filters: bloc.state.appliedFilters, searchTerm: bloc.state.appliedSearchTerm));
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer list for event bars (search list view)
class EventBarShimmerList extends StatelessWidget {
  final int itemCount;
  const EventBarShimmerList({Key? key, this.itemCount = 5}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      itemCount: itemCount,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 6.0),
        child: EventBarShimmer(),
      ),
      physics: const NeverScrollableScrollPhysics(),
    );
  }
} 