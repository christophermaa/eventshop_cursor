import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/event_filter_model.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/features/events_discovery/data/repositories/category_repository_impl.dart'; // For EventFilterBloc
import 'package:eventshop_cursor/features/events_discovery/data/repositories/event_discovery_repository_impl.dart'; // For EventListBloc
import 'package:eventshop_cursor/features/events_discovery/presentation/bloc/event_list_bloc/event_list_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/hero_section_widget.dart'; // Added
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/event_carousel_widget.dart'; // Added
import 'package:eventshop_cursor/shared/widgets/app_bars/custom_app_bar.dart';
import 'package:eventshop_cursor/shared/widgets/navigation/main_scaffold.dart'; // For MainScaffoldAccess to open the main app drawer
import 'package:supabase_flutter/supabase_flutter.dart'; // For Supabase.instance.client
import 'package:eventshop_cursor/shared/widgets/loading/event_list_shimmer.dart'; // UPDATED shared import
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/ranked_event_list_widget.dart'; // Added

/// {@template discovery_screen}
/// The main screen for discovering events.
///
/// This screen integrates filtering capabilities, a hero section, event carousels,
/// and a main list of events, managed by [EventFilterBloc] and [EventListBloc].
/// {@endtemplate}
class DiscoveryScreen extends StatelessWidget {
  /// {@macro discovery_screen}
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Repositories would typically be provided higher up the widget tree (e.g., main.dart)
    // or via a service locator. For simplicity here, we're creating them directly.
    // In a real app, use RepositoryProvider or get_it.
    final supabaseClient = Supabase.instance.client;
    final eventDiscoveryRepository = EventDiscoveryRepositoryImpl(supabaseClient: supabaseClient);

    return MultiBlocProvider(
      providers: [
        BlocProvider<EventListBloc>(
          create: (context) => EventListBloc(eventDiscoveryRepository: eventDiscoveryRepository)
            ..add(const FetchInitialEvents(filters: EventFilterModel.empty())),
        ),
      ],
      child: const _DiscoveryScreenView(),
    );
  }
}

class _DiscoveryScreenView extends StatefulWidget {
  const _DiscoveryScreenView();

  @override
  State<_DiscoveryScreenView> createState() => _DiscoveryScreenViewState();
}

class _DiscoveryScreenViewState extends State<_DiscoveryScreenView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        mobileTitleText: 'Discover', // TODO: Localize
        onMenuPressed: () => MainScaffoldAccess.of(context)?.openDrawer(),
      ),
      body: BlocBuilder<EventListBloc, EventListState>(
        builder: (context, eventListState) {
          EventModel? heroEvent;
          List<EventModel> recommendedEvents = [];
          List<EventModel> popularEvents = [];
          List<EventModel> happeningSoonEvents = [];

          if (eventListState.events.isNotEmpty) {
            heroEvent = eventListState.events.first;
            
            // Recommended: skip hero, take up to 5
            recommendedEvents = eventListState.events
                .where((event) => event.id != heroEvent?.id)
                .take(5)
                .toList(); 

            // Popular: example - take next 5 after recommended, could be different logic
            if (eventListState.events.length > 1 + recommendedEvents.length) {
              popularEvents = eventListState.events
                  .skip(1 + recommendedEvents.length)
                  .take(5)
                  .toList();
            }

            // Happening Soon: example - take last 5, could be different logic (e.g. sort by date)
            if (eventListState.events.length > 1 + recommendedEvents.length + popularEvents.length) {
               happeningSoonEvents = eventListState.events
                  .skip(1 + recommendedEvents.length + popularEvents.length)
                  .take(5)
                  .toList();
            } else if (eventListState.events.length > 1 && eventListState.events.length <= 6) {
              // Fallback for smaller lists to show something
              happeningSoonEvents = eventListState.events.skip(1).toList().reversed.take(5).toList();
            }
          }
          
          // --- Featured events for hero section ---
          // Use up to 5 events (adjust maxFeaturedHeroEvents as needed)
          const int maxFeaturedHeroEvents = 5; // <-- Change this for more/less featured hero events
          final List<EventModel> featuredEvents = [
            if (heroEvent != null) heroEvent,
            ...recommendedEvents
          ].take(maxFeaturedHeroEvents).toList();
          // Only show hero if there are featured events and list is not in initial loading or error.
          bool showHero = featuredEvents.isNotEmpty && 
                          eventListState.status != EventListStatus.loading && 
                          eventListState.status != EventListStatus.initial &&
                          eventListState.status != EventListStatus.failure;

          // Only show recommended carousel if there are recommended events and list is not in initial loading or error.
          bool showRecommendedCarousel = recommendedEvents.isNotEmpty &&
                              eventListState.status != EventListStatus.loading &&
                              eventListState.status != EventListStatus.initial &&
                              eventListState.status != EventListStatus.failure;
          
          // Only show popular carousel if there are popular events and list is not in initial loading or error.
          bool showPopularCarousel = popularEvents.isNotEmpty &&
                              eventListState.status != EventListStatus.loading &&
                              eventListState.status != EventListStatus.initial &&
                              eventListState.status != EventListStatus.failure;

          // Only show happening soon carousel if there are happening soon events and list is not in initial loading or error.
          bool showHappeningSoonCarousel = happeningSoonEvents.isNotEmpty &&
                              eventListState.status != EventListStatus.loading &&
                              eventListState.status != EventListStatus.initial &&
                              eventListState.status != EventListStatus.failure;

          return CustomScrollView(
            slivers: [
              if (showHero)
                SliverToBoxAdapter(
                  child: HeroSectionWidget.multiple(events: featuredEvents),
                ),
              if (showRecommendedCarousel)
                SliverToBoxAdapter(
                  child: EventCarouselWidget(
                    title: 'Recommended Trips', // TODO: Localize
                    events: recommendedEvents,
                    isLoading: eventListState.status == EventListStatus.loadingMore, 
                    onTitleTap: () {/* TODO: Handle tap for recommended */},
                  ),
                ),
              if (showPopularCarousel)
                SliverToBoxAdapter(
                  child: EventCarouselWidget(
                    title: 'Popular Events', // TODO: Localize
                    events: popularEvents,
                    isLoading: false, 
                    onTitleTap: () {/* TODO: Handle tap for popular */},
                  ),
                ),
              if (showHappeningSoonCarousel)
                SliverToBoxAdapter(
                  child: EventCarouselWidget(
                    title: 'Happening Soon', // TODO: Localize
                    events: happeningSoonEvents,
                    isLoading: false, 
                    onTitleTap: () {/* TODO: Handle tap for happening soon */},
                  ),
                ),
              if (eventListState.status == EventListStatus.success)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: RankedEventListWidget(
                      title: 'Top Events',
                      type: null, // Pass null to disable sorting for UI test
                      limit: 10,
                      repository: EventDiscoveryRepositoryImpl(supabaseClient: Supabase.instance.client),
                    ),
                  ),
                ),
                if (eventListState.status == EventListStatus.loading || eventListState.status == EventListStatus.initial) ...[
                  const SliverFillRemaining(
                    child: Center(child: EventListShimmer(itemCount: 3, isGridView: false)),
                  ),
                ] else if (!showHero && !showRecommendedCarousel && !showPopularCarousel && !showHappeningSoonCarousel && eventListState.status == EventListStatus.success) ...[
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'No events to display at the moment. Check back later!', // TODO: Localize
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ] else if (eventListState.status == EventListStatus.failure) ...[
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          eventListState.error?.message ?? 'Could not load events.', // TODO: Localize
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ]
            ],
          );
        },
      ),
    );
  }
} 