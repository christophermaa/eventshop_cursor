import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/bloc/event_list_bloc/event_list_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/event_card_widget.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/loading/event_card_shimmer.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/loading/event_list_shimmer.dart';
import 'package:go_router/go_router.dart'; // For navigation

/// {@template event_list_widget}
/// A widget that displays a list or grid of events, managed by [EventListBloc].
///
/// Handles different states like loading, success, empty, and error.
/// Implements infinite scrolling and responsive layout (list/grid).
/// {@endtemplate}
class EventListWidget extends StatefulWidget {
  /// {@macro event_list_widget}
  const EventListWidget({super.key});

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
      final bloc = context.read<EventListBloc>();
      // Ensure we don't repeatedly fetch if already loading or max reached
      if (bloc.state.status != EventListStatus.loadingMore && !bloc.state.hasReachedMax) {
         bloc.add(FetchMoreEvents(filters: bloc.state.appliedFilters));
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    // Trigger fetch a bit before reaching the absolute bottom for smoother UX
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventListBloc, EventListState>(
      builder: (context, state) {
        switch (state.status) {
          case EventListStatus.initial:
            // Typically, an initial event should be dispatched to move out of this state.
            // If EventListBloc is initialized without immediately fetching,
            // this could be a place for a very basic placeholder or an explicit
            // instruction to the user/developer that filters need to be applied first.
            // For now, showing shimmer as it's likely followed by loading.
            return const EventListShimmer(itemCount: 5, isGridView: false); 

          case EventListStatus.loading:
            return const EventListShimmer(itemCount: 8); // Show more items for initial load shimmer

          case EventListStatus.failure:
            return _buildErrorState(context, state.error?.message ?? 'An unknown error occurred.');

          case EventListStatus.success:
          case EventListStatus.loadingMore: // Continue to show list while loading more
            if (state.events.isEmpty) {
              return _buildEmptyState(context);
            }
            return _buildEventList(context, state);
        }
      },
    );
  }

  Widget _buildEventList(BuildContext context, EventListState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // --- RESPONSIVE GRID PARAMETERS ---
        const double preferredCardWidth = 325.0; 
        // const double cardHeight = 480.0; // REMOVED - Aspect ratio will now primarily define height
        const double desiredChildAspectRatio = 0.95; //  width / height - results in height ~411px for 350px width
        const double desiredColumnSpacing = 2.0; // Horizontal space between cards
        const double desiredRowSpacing = 2.0;    // Vertical space between cards (rows) - Tighter
        const double gridVerticalPadding = 2.0; // Padding at the top and bottom of the grid
        const double listBreakpoint = 700; // Screen width to switch from list to grid

        final bool useGridView = constraints.maxWidth > listBreakpoint;

        // Calculate number of columns for the grid
        final int numColumns = useGridView 
            ? ((constraints.maxWidth + desiredColumnSpacing) / (preferredCardWidth + desiredColumnSpacing)).floor().clamp(1, 5) 
            : 1;

        // Calculate the actual width occupied by the cards and their internal column spacing
        final double occupiedWidthByCardsAndColumnSpacing = 
            (numColumns * preferredCardWidth) + ((numColumns - 1) * desiredColumnSpacing);

        // Calculate horizontal padding to center the block of cards
        final double horizontalPadding = (constraints.maxWidth - occupiedWidthByCardsAndColumnSpacing) / 2.0;

        // final double calculatedChildAspectRatio = preferredCardWidth / cardHeight; // REMOVED

        final int shimmerItemsWhileLoadingMore = useGridView 
            ? numColumns.clamp(1, 3) 
            : 1;

        final itemCount = state.status == EventListStatus.loadingMore
            ? state.events.length + shimmerItemsWhileLoadingMore
            : state.events.length;

        if (useGridView) {
          return GridView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding > 0 ? horizontalPadding : 0, // Ensure non-negative padding
              vertical: gridVerticalPadding,
            ),
            itemCount: itemCount,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: numColumns,
              childAspectRatio: desiredChildAspectRatio, // Use direct aspect ratio
              crossAxisSpacing: desiredColumnSpacing, // Horizontal spacing
              mainAxisSpacing: desiredRowSpacing,    // Vertical spacing
            ),
            itemBuilder: (context, index) {
              if (index >= state.events.length) {
                // Ensure shimmer also respects preferred width for visual consistency
                return Center(
                  child: SizedBox(
                    width: preferredCardWidth,
                    child: const EventCardShimmer(),
                  ),
                );
              }
              final event = state.events[index];
              // Center the card and give it a fixed width if numColumns > 1
              return Center(
                child: SizedBox(
                  width: preferredCardWidth,
                  child: EventCardWidget(
                    event: event,
                    onTap: () => context.push('/event-details/${event.id}'),
                    isListView: false, // Explicitly false for grid view
                  ),
                ),
              );
            },
          );
        } else {
          // ListView remains largely the same, but ensure cards have some horizontal padding
          return ListView.builder(
            controller: _scrollController,
            itemCount: itemCount,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            itemBuilder: (context, index) {
              if (index >= state.events.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.0),
                  child: EventCardShimmer(),
                );
              }
              final event = state.events[index];
              return Padding(
                 padding: const EdgeInsets.symmetric(vertical: 6.0),
                 child: EventCardWidget(
                  event: event,
                  onTap: () => context.push('/event-details/${event.id}'),
                  isListView: true, // Pass true for list view
                ),
              );
            },
          );
        }
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.explore_off_outlined, size: 80, color: colorScheme.secondary.withOpacity(0.7)),
            const SizedBox(height: 2),
            Text(
              'No Events Found',
              style: textTheme.headlineSmall?.copyWith(color: colorScheme.secondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 1),
            Text(
              'Try adjusting your search or filter criteria, or check back later for new events!',
              style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            // Optionally, add a button to clear filters if applicable
            // const SizedBox(height: 24),
            // ElevatedButton(
            //   onPressed: () {
            // context.read<EventFilterBloc>().add(const ResetFilters());
            //   },
            //   child: const Text('Clear Filters'),
            // ),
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
        padding: const EdgeInsets.all(2.0),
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
              label: const Text('Try Again'),
              onPressed: () {
                // Refetch with the last applied filters
                final bloc = context.read<EventListBloc>();
                bloc.add(FetchInitialEvents(filters: bloc.state.appliedFilters));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.errorContainer,
                foregroundColor: colorScheme.onErrorContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 