import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/event_detail_bloc.dart';
import 'package:eventshop_cursor/features/event_details/data/event_detail_repository.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';

// Import widgets
import '../widgets/event_hero_image.dart';
import '../widgets/event_title_section.dart';
import '../widgets/event_book_now_button.dart';
import '../widgets/tabs/tickets_tab.dart';
import '../widgets/tabs/trip_info_tab.dart';
import '../widgets/tabs/activities_tab.dart';
import '../widgets/tabs/faq_tab.dart';
import '../widgets/tabs/generic_details_tab.dart';
import '../widgets/tabs/artist_tab.dart'; // New for Concert
import '../widgets/tabs/itinerary_tab.dart'; // New for Trip

// Removed: import '../widgets/tabs/addons_tab.dart';

/// Screen that displays the detailed information about a specific event.
class EventDetailScreen extends StatefulWidget {
  /// The slug of the event to display.
  final String eventSlug;

  /// Creates an [EventDetailScreen] for the given [eventSlug].
  const EventDetailScreen({Key? key, required this.eventSlug}) : super(key: key);

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  List<Tab> _activeTabs = [];
  List<Widget> _activeTabViews = [];
  String? _currentTabConfigKey;

  void _initializeOrUpdateTabs(FullEventDetailModel event) {
    String newTabConfigKey;

    // Log details for debugging concert tab condition
    print('EventDetailScreen: _initializeOrUpdateTabs - event.id: ${event.id}');
    print('EventDetailScreen: _initializeOrUpdateTabs - event.eventType: ${event.eventType}');
    print('EventDetailScreen: _initializeOrUpdateTabs - event.concertDetails: ${event.concertDetails?.toJson()}'); // Assuming toJson exists
    print('EventDetailScreen: _initializeOrUpdateTabs - event.concertDetails?.artistNames: ${event.concertDetails?.artistNames}');

    // Determine tab configuration based on event type
    if (event.tripDetails != null) {
      newTabConfigKey = 'trip';
    } else if (event.eventType == 'CONCERT' && 
               event.concertDetails?.artistNames != null && 
               event.concertDetails!.artistNames!.isNotEmpty) {
      newTabConfigKey = 'concert';
    } else {
      newTabConfigKey = 'other';
    }

    if (_tabController == null || _currentTabConfigKey != newTabConfigKey) {
      print('EventDetailScreen: _initializeOrUpdateTabs - Tab configuration changing from $_currentTabConfigKey to $newTabConfigKey');
      _currentTabConfigKey = newTabConfigKey;
      _tabController?.dispose(); // Dispose old controller if exists

      _activeTabs.clear();
      _activeTabViews.clear();

      switch (newTabConfigKey) {
        case 'trip':
          _activeTabs = [
            const Tab(text: 'Info'),
            const Tab(text: 'Activities'),
            const Tab(text: 'Itinerary'),
            const Tab(text: 'FAQ'),
          ];
          _activeTabViews = [
            TripInfoTab(eventDetail: event),
            ActivitiesTab(eventDetail: event),
            ItineraryTab(eventDetail: event),
            FaqTab(eventDetail: event),
          ];
          break;
        case 'concert':
          _activeTabs = [
            const Tab(text: 'Details'),
            const Tab(text: 'Artist'),
            const Tab(text: 'Tickets'),
          ];
          _activeTabViews = [
            GenericDetailsTab(eventDetail: event),
            ArtistTab(eventDetail: event),
            TicketsTab(eventDetail: event),
          ];
          break;
        case 'other':
        default:
          _activeTabs = [
            const Tab(text: 'Info'),
            const Tab(text: 'Tickets'),
          ];
          _activeTabViews = [
            GenericDetailsTab(eventDetail: event),
            TicketsTab(eventDetail: event),
          ];
          break;
      }
      _tabController = TabController(length: _activeTabs.length, vsync: this);
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EventDetailBloc>(
      create: (context) => EventDetailBloc(
        eventDetailRepository: RepositoryProvider.of<EventDetailRepository>(context),
      )..add(LoadEventDetail(eventSlug: widget.eventSlug)),
      child: BlocBuilder<EventDetailBloc, EventDetailState>(
        builder: (context, state) {
          String appBarTitle = 'Event Details'; // Default title
          Widget bodyContent;

          if (state is EventDetailLoaded) {
            final event = state.eventDetail;
            appBarTitle = event.title ?? 'Event Details';
            // Log tripDetails and itineraryItems for debugging
            print('EventDetailScreen: Event Loaded - ID: ${event.id}');
            print('EventDetailScreen: Trip Details: ${event.tripDetails?.toJson()}'); // Assuming toJson exists and is helpful
            print('EventDetailScreen: Itinerary Items Count: ${event.itineraryItems?.length}');
            event.itineraryItems?.forEach((item) => print('EventDetailScreen: Itinerary Item: ${item.toJson()}')); // Assuming toJson exists
            _initializeOrUpdateTabs(event); // Initialize or update tabs based on loaded event

            if (_tabController == null) {
              // This case should ideally not be hit if _initializeOrUpdateTabs works correctly
              bodyContent = const Center(child: Text('Initializing event details...'));
            } else {
              bodyContent = NestedScrollView(
                headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                  return <Widget>[
                    SliverToBoxAdapter(
                      child: EventHeroImage(imageUrl: event.mainImageUrl),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: EventTitleSection(title: event.title), // This is the title in the body
                      ),
                    ),
                    SliverPersistentHeader(
                      delegate: _SliverAppBarDelegate(
                        TabBar(
                          controller: _tabController!,
                          tabs: _activeTabs, // Use _activeTabs
                          labelColor: Theme.of(context).colorScheme.primary,
                          unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
                          indicatorColor: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      pinned: true,
                    ),
                  ];
                },
                body: TabBarView(
                  controller: _tabController!,
                  children: _activeTabViews, // Use _activeTabViews
                ),
              );
            }
          } else if (state is EventDetailLoading) {
            appBarTitle = 'Loading...';
            bodyContent = const Center(child: CircularProgressIndicator());
          } else if (state is EventDetailError) {
            appBarTitle = 'Error';
            bodyContent = Center(child: Text('Error: ${state.message}'));
          } else {
            // Initial, or other unhandled states
            bodyContent = const Center(child: CircularProgressIndicator()); // Show loading for initial state too
          }

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  context.pop();
                },
              ),
              title: Text(appBarTitle),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () {
                    // TODO: Implement share functionality
                  },
                ),
              ],
            ),
            body: Stack(
              children: [
                bodyContent,
                if (state is EventDetailLoaded) // Only show button if event is loaded
                  Positioned(
                    bottom: 16.0,
                    left: 16.0,
                    right: 16.0,
                    child: EventBookNowButton(onPressed: () {
                      // TODO: Navigate to booking/checkout screen
                    }),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Helper class for SliverPersistentHeader to make TabBar sticky
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor, // Ensures tab bar background matches theme
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return _tabBar != oldDelegate._tabBar; // Rebuild if tab bar instance changes
  }
}