import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../../shared/models/event_detail_models.dart';
import '../../../bloc/itinerary_bloc.dart';
import '../../../bloc/itinerary_event.dart';
import '../../../bloc/itinerary_state.dart';
import 'itinerary_day_section.dart';

/// The main Itinerary Tab for event details.
///
/// Uses BLoC for state management and displays the event itinerary grouped by days and time-of-day sections.
/// This widget is the entry point for the itinerary tab and composes all sub-widgets for day, time group, and item display.
class ItineraryTab extends StatelessWidget {
  final FullEventDetailModel eventDetail;
  const ItineraryTab({Key? key, required this.eventDetail}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final itineraryItems = eventDetail.itineraryItems ?? [];
    return BlocProvider(
      create: (_) => ItineraryBloc()..add(LoadItinerary(itineraryItems)),
      child: BlocBuilder<ItineraryBloc, ItineraryState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Example Itinerary', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8.0),
                Text(
                  '(Please note: This is a sample itinerary and may be subject to change. Refer to communications from the organizer for the most up-to-date information.)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 16.0),
                if (state is ItineraryLoading)
                  const Center(child: CircularProgressIndicator()),
                if (state is ItineraryLoaded)
                  ...state.groupedDays.map((day) => ItineraryDaySection(day: day)).toList(),
                if (state is ItineraryError)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32.0),
                    child: Center(child: Text(state.message)),
                  ),
                if (state is ItineraryInitial && itineraryItems.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30.0),
                      child: Column(
                        children: [
                          Icon(Icons.map_outlined, size: 48, color: Theme.of(context).disabledColor),
                          const SizedBox(height: 12),
                          const Text('No detailed itinerary available for this event yet.'),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}


