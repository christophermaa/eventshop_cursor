import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/event_filter_model.dart';
import 'package:eventshop_cursor/features/events_discovery/data/repositories/category_repository_impl.dart'; // For EventFilterBloc
import 'package:eventshop_cursor/features/events_discovery/data/repositories/event_discovery_repository_impl.dart'; // For EventListBloc
import 'package:eventshop_cursor/features/events_discovery/presentation/bloc/event_filter_bloc/event_filter_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/bloc/event_list_bloc/event_list_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/event_list_widget.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/filter_bar_widget.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/widgets/filter_drawer_widget.dart';
import 'package:eventshop_cursor/shared/widgets/app_bars/custom_app_bar.dart';
import 'package:eventshop_cursor/shared/widgets/navigation/main_scaffold.dart'; // For MainScaffoldAccess to open the main app drawer
import 'package:supabase_flutter/supabase_flutter.dart'; // For Supabase.instance.client

/// {@template discovery_screen}
/// The main screen for discovering events.
///
/// This screen integrates filtering capabilities and a list of events,
/// managed by [EventFilterBloc] and [EventListBloc].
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
    final categoryRepository = CategoryRepositoryImpl(supabaseClient);
    final eventDiscoveryRepository = EventDiscoveryRepositoryImpl(supabaseClient: supabaseClient);

    return MultiBlocProvider(
      providers: [
        BlocProvider<EventFilterBloc>(
          create: (context) => EventFilterBloc(categoryRepository: categoryRepository)
            ..add(const LoadFilterOptions()),
        ),
        BlocProvider<EventListBloc>(
          create: (context) => EventListBloc(eventDiscoveryRepository: eventDiscoveryRepository),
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _initialFiltersApplied = false;

  void _applyFiltersAndRefreshList(BuildContext context, EventFilterModel filters) {
    context.read<EventListBloc>().add(RefreshEvents(filters: filters));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<EventFilterBloc, EventFilterState>(
          listenWhen: (previous, current) => 
              previous.status != current.status || previous.currentFilters != current.currentFilters,
          listener: (context, filterState) {
            // Initial load: once filter options are loaded (or if they start loaded with defaults)
            // and we haven't applied filters yet, trigger the first event fetch.
            if (!_initialFiltersApplied && 
                (filterState.status == EventFilterStatus.loaded || filterState.status == EventFilterStatus.initial)) {
              // Ensure we have a valid (even if empty) filter model to start.
              _applyFiltersAndRefreshList(context, filterState.currentFilters);
              setState(() {
                _initialFiltersApplied = true;
              });
            }
            // Subsequent updates: If filter bar interactions change filters directly
            // (e.g., category chips in FilterBarWidget), refresh the list.
            // This condition helps avoid double-fetching if ApplyFilters event also triggers a state change.
            // We might want to be more specific if FilterBarWidget directly applies filters.
            // For now, any change to currentFilters from a loaded state will trigger a refresh.
            else if (_initialFiltersApplied && 
                     filterState.status == EventFilterStatus.loaded &&
                     ModalRoute.of(context)?.isCurrent == true && // Only if this screen is active
                     _scaffoldKey.currentState?.isDrawerOpen == false // And filter drawer is not open (to avoid conflict with its Apply button)
                    ) {
              // This is a common pattern for live-updating filters from a filter bar.
              // Consider adding a debounce here if filter changes are rapid.
              _applyFiltersAndRefreshList(context, filterState.currentFilters);
            }
          },
        ),
      ],
      child: Scaffold(
        key: _scaffoldKey,
        appBar: CustomAppBar(
          mobileTitleText: 'Discover Events', // TODO: Localize
          // Use the MainScaffoldAccess to open the main app drawer, not the filter drawer
          onMenuPressed: () => MainScaffoldAccess.of(context)?.openDrawer(),
        ),
        // The FilterDrawerWidget is assigned to the Scaffold's 'drawer' property.
        // The FilterBarWidget will have a button to open this.
        drawer: FilterDrawerWidget(
          onApplyFilters: () {
            // This is called when the "Apply" button in the FilterDrawerWidget is pressed.
            // The FilterDrawerWidget itself will have updated the EventFilterBloc's state.
            // We just need to read that state and tell EventListBloc to refresh.
            final currentFilters = context.read<EventFilterBloc>().state.currentFilters;
            _applyFiltersAndRefreshList(context, currentFilters);
            // Navigator.of(context).pop(); // FilterDrawerWidget now handles its own pop on apply.
          },
        ),
        body: Column(
          children: [
            FilterBarWidget(
              onOpenFilterDrawer: () {
                _scaffoldKey.currentState?.openDrawer(); // Opens the FilterDrawerWidget
              },
            ),
            const Expanded(
              child: EventListWidget(),
            ),
          ],
        ),
      ),
    );
  }
} 