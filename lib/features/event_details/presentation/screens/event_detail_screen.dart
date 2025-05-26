import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/core/config/app_constants.dart';

import 'package:eventshop_cursor/features/event_details/presentation/bloc/event_detail_bloc.dart';
import 'package:eventshop_cursor/features/event_details/data/event_detail_repository.dart'; // Assuming repository is needed for BlocProvider
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';

/// Screen that displays the detailed information about a specific event.
class EventDetailScreen extends StatelessWidget {
  /// The ID of the event to display.
  final String eventId;

  /// Creates an [EventDetailScreen] for the given [eventId].
  const EventDetailScreen({Key? key, required this.eventId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Obtain Supabase client instance (assuming it's provided higher up in the widget tree)
    // final supabaseClient = Supabase.instance.client;
    // Note: Injecting repository via BlocProvider is the preferred way as per rules.
    // Ensure SupabaseClient is provided via RepositoryProvider or similar above this screen.

    return Scaffold(
      // AppBar is handled by ShellRoute or specific screen, adding simple one for now.
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Use go_router to pop the current screen
            context.pop();
          },
        ),
        title: Text('Event Details'), // Placeholder title
        // Add share icon if needed
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Implement share functionality
            },
          ),
        ],
      ),
      body: BlocProvider<EventDetailBloc>(
        create: (context) => EventDetailBloc(
          // Provide the repository. Ensure EventDetailRepository
          // is provided in the widget tree above this point, e.g., using RepositoryProvider.
          eventDetailRepository: RepositoryProvider.of<EventDetailRepository>(context),
        )..add(LoadEventDetail(eventId: eventId)),
        child: BlocBuilder<EventDetailBloc, EventDetailState>(
          builder: (context, state) {
            final spacing = Theme.of(context).extension<AppSpacing>()!;

            if (state is EventDetailLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is EventDetailLoaded) {
              final event = state.eventDetail;
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Image
                    if (event.mainImageUrl != null)
                      Image.network(
                        event.mainImageUrl!,
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.cover,
                        // Add error handling/placeholder
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 250,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),

                    Padding(
                      padding: EdgeInsets.all(spacing.l), // Use spacing constant
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            event.title ?? 'Event Title',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          SizedBox(height: spacing.m), // Use spacing constant

                          // Description
                          if (event.descriptionHtml != null)
                            Text(
                              // TODO: Render HTML content if needed, otherwise use plain text
                              event.descriptionHtml!,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          SizedBox(height: spacing.l), // Use spacing constant

                          // Itinerary Section (if available)
                          if (event.itineraryItems != null && event.itineraryItems!.isNotEmpty)
                            _buildItinerarySection(context, event.itineraryItems!),
                          SizedBox(height: spacing.l), // Use spacing constant

                          // Dates
                          Text(
                            'Dates',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          SizedBox(height: spacing.m), // Use spacing constant
                          // Handle potentially null dates gracefully
                          Text(
                            event.startDatetime != null && event.endDatetime != null
                                ? '${event.startDatetime!.toLocal().toString().split(' ')[0]} - ${event.endDatetime!.toLocal().toString().split(' ')[0]}'
                                : 'Dates not available',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          SizedBox(height: spacing.l), // Use spacing constant

                          // Location
                          Text(
                            'Location',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          SizedBox(height: spacing.m), // Use spacing constant
                          Text(
                            event.locationName ?? 'Online Event', // Already handles null locationName
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          SizedBox(height: spacing.l), // Use spacing constant

                          // Organizer
                          Text(
                            'Organizer',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          SizedBox(height: spacing.m), // Use spacing constant
                          // TODO: Fetch and display organizer details (name, logo etc.)
                           // Handle potentially null organizationId gracefully
                           Text(
                            event.organizationId ?? 'Organizer information not available', // Placeholder
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          SizedBox(height: spacing.xxl), // Use larger spacing before button

                          // Book Now Button
                          Center(
                            child: ElevatedButton(
                              onPressed: () {
                                // TODO: Navigate to booking/checkout screen
                              },
                              child: const Text('Book Now'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            } else if (state is EventDetailError) {
              return Center(
                child: Text('Error: ${state.message}'),
              );
            }
            // Initial state or unhandled state
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  /// Helper method to build the itinerary section.
  Widget _buildItinerarySection(BuildContext context, List<ItineraryItemModel> itineraryItems) {
     final spacing = Theme.of(context).extension<AppSpacing>()!;
     // Sort items by displayOrder and dayNumber
     itineraryItems.sort((a, b) {
       // Prioritize sorting by day number if available
       if (a.dayNumber != null && b.dayNumber != null) {
         final dayComparison = a.dayNumber!.compareTo(b.dayNumber!);
         if (dayComparison != 0) return dayComparison;
       }
       // If dayNumber is same or null, sort by display order (handle nulls by placing them last)
       if (a.displayOrder == null && b.displayOrder == null) return 0;
       if (a.displayOrder == null) return 1;
       if (b.displayOrder == null) return -1;
       return a.displayOrder!.compareTo(b.displayOrder!); // Now safe to use ! after null checks
     });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Itinerary',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: spacing.m), // Use spacing constant
        // TODO: Implement a proper timeline or list view for itinerary items
         Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: itineraryItems.map((item) => Padding(
             padding: EdgeInsets.symmetric(vertical: spacing.xs),
             child: Text(
               'Day ${item.dayNumber ?? '-'}: ${item.title ?? 'Untitled Itinerary Item'}',
               style: Theme.of(context).textTheme.bodyMedium,
             ),
           )).toList(),
         ),
      ],
    );
  }
} 