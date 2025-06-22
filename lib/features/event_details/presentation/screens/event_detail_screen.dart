import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/event_details/data/repositories/event_detail_repository.dart';
import 'package:eventshop_cursor/features/event_details/data/repositories/faq_repository.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/event_detail_bloc.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/faq/faq_bloc.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/booking_initiation_widget.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/sections/event_hero_image.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/sections/event_title_section.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/tabs/activities_tab/activities_tab.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/tabs/faq_tab/faq_tab.dart'; // This imports FaqTabLoader
import 'package:eventshop_cursor/features/event_details/presentation/widgets/tabs/itinerary_tab/itinerary_tab.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/product/product_bloc.dart';
import 'package:eventshop_cursor/features/event_details/data/repositories/product_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/navigation/route_names.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/tabs/overview_tab/overview_tab.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/tabs/tickets_tab/tickets_tab.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/tabs/trip_info_tab/trip_info_tab.dart';
import 'package:eventshop_cursor/shared/models/enum/event_category_enum.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/shared/models/trip_details_model.dart';

/// Screen to display detailed information about a specific event.
///
/// Requires an `eventSlug` to fetch the event details.
class EventDetailScreen extends StatelessWidget {
  final String eventSlug;

  const EventDetailScreen({super.key, required this.eventSlug});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => EventDetailBloc(
            eventDetailRepository: RepositoryProvider.of<EventDetailRepository>(context),
          )..add(LoadEventDetail(eventSlug: eventSlug)),
        ),
        BlocProvider(
          create: (context) {
            // Get EventDetailRepository to access its SupabaseClient
            final eventDetailRepo = RepositoryProvider.of<EventDetailRepository>(context);
            // Create FaqRepositoryImpl with the SupabaseClient
            final faqRepo = FaqRepositoryImpl(supabaseClient: eventDetailRepo.supabaseClient);
            return FaqBloc(
              faqRepository: faqRepo,
            );
          },
        ),
      ],
      child: const _EventDetailScreenView(),
    );
  }
}

class _EventDetailScreenView extends StatefulWidget {
  const _EventDetailScreenView();

  @override
  State<_EventDetailScreenView> createState() => _EventDetailScreenViewState();
}

class _EventDetailScreenViewState extends State<_EventDetailScreenView> with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _navExtras;

  @override
void didChangeDependencies() {
  super.didChangeDependencies();
  // Always use GoRouterState.of(context).extra for navigation extras
  final goRouterExtra = GoRouterState.of(context).extra;
  if (goRouterExtra != null && goRouterExtra is Map<String, dynamic>) {
    _navExtras = goRouterExtra;
  }
}

  Widget _buildBackButton(BuildContext context) {
  final canPop = Navigator.of(context).canPop();
  final source = _navExtras != null ? _navExtras!['source'] as String? : null;
  // Show back button if we can pop, or if we arrived via a known navigation source
  if (canPop || source != null) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () {
        if (source == 'search') {
          final searchState = _navExtras?['searchState'] as Map<String, dynamic>?;
          context.go(RouteNames.search, extra: {'restoreState': searchState ?? {}});
        } else if (source == 'discovery' || source == 'discovery-hero') {
          context.go(RouteNames.discovery);
        } else if (canPop) {
          Navigator.of(context).pop();
        }
      },
    );
  }
  // Always return a widget to preserve AppBar alignment
  return const SizedBox.shrink();
}
  late ScrollController _scrollController;
  bool _isAppBarSolid = false;
  bool _showAppBarTitle = false;

  // Thresholds for AppBar changes
  // expandedHeight (250.0) - kToolbarHeight (standard AppBar height, typically 56.0)
  static const double _appBarSolidThresholdOffset = 250.0 - kToolbarHeight - 30.0; // Becomes solid a bit earlier
  static const double _appBarTitleThresholdOffset = 250.0 - kToolbarHeight; // Title appears when fully collapsed or close

  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    final offset = _scrollController.offset;
    final bool shouldBeSolid = offset >= _appBarSolidThresholdOffset;
    final bool shouldShowTitle = offset >= _appBarTitleThresholdOffset;

    if (mounted && (_isAppBarSolid != shouldBeSolid || _showAppBarTitle != shouldShowTitle)) {
      setState(() {
        _isAppBarSolid = shouldBeSolid;
        _showAppBarTitle = shouldShowTitle;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  List<Widget> _buildTabs(EventModel event) {
    print('[EventDetailScreen] _buildTabs: event.eventType raw value: "${event.eventType}"');
    final EventCategoryEnum? category = eventCategoryEnumFromString(event.eventType);
    print('[EventDetailScreen] _buildTabs: EventCategoryEnum.fromString result: $category');
    final bool isTrip = category == EventCategoryEnum.trip;
    print('[EventDetailScreen] _buildTabs: isTrip comparison result: $isTrip');
    if (eventCategoryEnumFromString(event.eventType) == EventCategoryEnum.trip) {
      return const [
        Tab(text: 'Info'),
        Tab(text: 'Activities'),
        Tab(text: 'Itinerary'),
        Tab(text: 'FAQ'),
      ];
    } else {
      return const [
        Tab(text: 'Overview'),
        Tab(text: 'Tickets'),
      ];
    }
  }

  List<Widget> _buildTabViews(EventModel event, TripDetailsModel? tripDetails) {
    if (eventCategoryEnumFromString(event.eventType) == EventCategoryEnum.trip) {
      return [
        TripInfoTab(event: event, tripDetails: tripDetails),
        BlocProvider<ProductBloc>(
                  create: (context) => ProductBloc(productRepository: ProductRepository(supabaseClient: Supabase.instance.client)),
                  child: ActivitiesTab(event: event),
                ),
        ItineraryTab(event: event), // Assuming ItineraryTab takes EventModel
        FaqTabLoader(eventId: event.id), // Corrected to FaqTabLoader
      ];
    } else {
      return [
        OverviewTab(eventDetail: event), // Corrected parameter name
        TicketsTab(eventDetail: event),  // Corrected parameter name
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EventDetailBloc, EventDetailState>(
      listener: (context, state) {
        if (state is EventDetailLoaded) {
          // Dispatch FaqRequested when event details are loaded
          BlocProvider.of<FaqBloc>(context).add(FaqRequested(state.eventDetail.id));

          final tabs = _buildTabs(state.eventDetail);
          // Initialize or update TabController only when tabs change or first loaded
          if (_tabController == null || _tabController!.length != tabs.length) {
            _tabController?.dispose(); // Dispose old controller if length changes
            _tabController = TabController(length: tabs.length, vsync: this);
          }
        }
      },
      builder: (context, state) {
        if (state is EventDetailLoading || state is EventDetailInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is EventDetailError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(child: Text(state.message)),
          );
        }

        if (state is EventDetailLoaded) {
          final event = state.eventDetail;
          final tripDetails = state.tripDetails;
          final tabs = _buildTabs(event);
          final tabViews = _buildTabViews(event, tripDetails);

          // Ensure TabController is initialized if it hasn't been by the listener yet
          // This can happen if the state is already EventDetailLoaded on first build.
          if (_tabController == null || _tabController!.length != tabs.length) {
             _tabController?.dispose();
            _tabController = TabController(length: tabs.length, vsync: this);
          }
          
          return Scaffold(
            body: DefaultTabController(
              length: tabs.length,
              child: NestedScrollView(
                controller: _scrollController, // Assign the scroll controller
                headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) { // innerBoxIsScrolled is no longer directly used for AppBar styling here
                  return <Widget>[
                    SliverAppBar(
  leading: _buildBackButton(context),
                      title: _showAppBarTitle ? Text(event.title) : null, // Show title based on scroll
                      pinned: true,
                      floating: false, // Set to true if you want it to appear as soon as you scroll up
                      backgroundColor: _isAppBarSolid 
                          ? (Theme.of(context).appBarTheme.backgroundColor ?? Theme.of(context).colorScheme.surface) 
                          : Colors.transparent,
                      elevation: _isAppBarSolid 
                          ? (Theme.of(context).appBarTheme.scrolledUnderElevation ?? 0.5) 
                          : 0.0,
                      expandedHeight: 250.0, // Height of the hero image
                      flexibleSpace: FlexibleSpaceBar(
                        // title: _showAppBarTitle ? Text(event.title) : null, // Alternative: title in FlexibleSpaceBar
                        // titlePadding: EdgeInsetsDirectional.only(start: 72, bottom: 16),
                        // centerTitle: false, // Adjust as needed
                        background: EventHeroImage(imageUrl: event.mainImageUrl),
                      ),
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.share),
                          onPressed: () {
                            // TODO: Implement share functionality
                          },
                        ),
                      ],
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: EventTitleSection(title: event.title),
                      ),
                    ),
                    SliverPersistentHeader(
                      delegate: _SliverTabBarDelegate(
                        TabBar(
                          controller: _tabController,
                          tabs: tabs,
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
                  controller: _tabController,
                  children: tabViews,
                ),
              ),
            ),
            floatingActionButton: BookingInitiationWidget(event: event),
            floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          );
        }
        return const Scaffold(body: Center(child: Text('Unknown state')));
      },
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverTabBarDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor, // Or another appropriate background color
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return tabBar != oldDelegate.tabBar;
  }
}
