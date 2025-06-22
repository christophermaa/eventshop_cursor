import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/bloc/ranked_event_list_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/data/repositories/event_discovery_repository.dart';
import 'package:eventshop_cursor/shared/widgets/events/event_bar_widget.dart';
import 'package:eventshop_cursor/shared/widgets/loading/event_list_shimmer.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/navigation/route_names.dart';

/// {@template ranked_event_list_widget}
/// A widget that displays a ranked/sorted list of events (e.g., most popular, upcoming, on sale).
/// Shows a vertical list with ranking indicators and handles loading/error states.
/// Responsive: shows two columns if there is enough screen width.
/// {@endtemplate}
class RankedEventListWidget extends StatelessWidget {
  final String title;
  final RankedEventListType? type;
  final int limit;
  final EventDiscoveryRepository repository;

  /// {@macro ranked_event_list_widget}
  const RankedEventListWidget({
    super.key,
    required this.title,
    required this.type,
    this.limit = 10,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RankedEventListBloc>(
      create: (_) => RankedEventListBloc(repository: repository)
        ..add(FetchRankedEvents(type: type, limit: limit)),
      child: BlocBuilder<RankedEventListBloc, RankedEventListState>(
        builder: (context, state) {
          if (state is RankedEventListLoading) {
            return const EventListShimmer(itemCount: 5, isGridView: false);
          } else if (state is RankedEventListFailure) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  'Failed to load events: ${state.error.message}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          } else if (state is RankedEventListSuccess) {
            final events = state.events;
            if (events.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Text('No events found.', style: Theme.of(context).textTheme.bodyLarge),
                ),
              );
            }
            // --- Max number of events to show in the ranked list ---
            const int maxRankedEvents = 5; // <-- Change this for different ranked list lengths
            return LayoutBuilder(
              builder: (context, constraints) {
                final double screenWidth = constraints.maxWidth;
                final double horizontalPadding = Theme.of(context).extension<AppSpacing>()?.edge ?? 16.0; // Use app spacing
                // --- Minimum width and fixed height for event bars in grid ---
                const double minCardWidth = 400.0; // <-- Change this for minimum event bar width
                const double rowHeight = 84.0; // <-- Change this for event bar row height
                final double cardSpacing = 16.0;
                final bool showTwoColumns = screenWidth >= (minCardWidth * 2 + horizontalPadding * 2 + cardSpacing);
                final int displayCount = showTwoColumns ? maxRankedEvents * 2 : maxRankedEvents;
                final displayEvents = events.take(displayCount).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8.0),
                      child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    if (showTwoColumns)
                      SizedBox(
                        height: ((displayEvents.length / 2).ceil()) * (rowHeight + 12) - 12, // rows * (rowHeight + spacing) - last spacing
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: displayEvents.length,
                          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 16,
                            mainAxisExtent: rowHeight, // <-- Fix row height regardless of width
                          ),
                          itemBuilder: (context, index) {
                            final event = displayEvents[index];
                            return EventBarWidget(
                              event: event,
                              onTap: () => context.go(
                                RouteNames.eventDetailsPath(event.slug),
                                extra: {'source': 'discovery'},
                              ),
                              height: rowHeight - 8, // Slightly less to fit avatar
                              rankedView: true,
                              rankNumber: index + 1,
                            );
                          },
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: displayEvents.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final event = displayEvents[index];
                          return EventBarWidget(
  event: event,
  onTap: () => context.go(
    RouteNames.eventDetailsPath(event.slug),
    extra: {'source': 'discovery'},
  ),
                            // onTap omitted: uses EventBarWidget default context.go navigation
                            height: rowHeight - 8,
                            rankedView: true,
                            rankNumber: index + 1,
                          );
                        },
                      ),
                  ],
                );
              },
            );
          }
          // Initial state fallback
          return const SizedBox.shrink();
        },
      ),
    );
  }
} 