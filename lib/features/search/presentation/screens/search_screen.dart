import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/search/data/models/event_filter_model.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/features/search/data/repositories/category_repository_impl.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/features/search/data/repositories/event_search_repository_impl.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/features/search/presentation/bloc/event_filter_bloc/event_filter_bloc.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/features/search/presentation/bloc/event_search_bloc/event_search_bloc.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/features/search/presentation/widgets/event_list_widget.dart'; // TO BE CREATED
import 'package:eventshop_cursor/features/search/presentation/widgets/filter_bar_widget.dart'; // TO BE CREATED
import 'package:eventshop_cursor/features/search/presentation/widgets/filter_drawer_widget.dart'; // TO BE CREATED
import 'package:eventshop_cursor/shared/widgets/app_bars/custom_app_bar.dart';
import 'package:eventshop_cursor/shared/widgets/navigation/main_scaffold.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/core/navigation/route_names.dart';
import 'package:go_router/go_router.dart';

/// {@template search_screen}
/// The main screen for searching events.
///
/// This screen integrates search input, filtering capabilities, and a list of events,
/// managed by [EventFilterBloc] and [EventSearchBloc].
/// {@endtemplate}
class SearchScreen extends StatelessWidget { // RENAMED CLASS
  /// {@macro search_screen}
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supabaseClient = Supabase.instance.client;
    // Use repositories from the 'search' feature
    final categoryRepository = CategoryRepositoryImpl(supabaseClient);
    final eventSearchRepository = EventSearchRepositoryImpl(supabaseClient: supabaseClient);

    return MultiBlocProvider(
      providers: [
        BlocProvider<EventFilterBloc>(
          create: (context) => EventFilterBloc(categoryRepository: categoryRepository)
            ..add(const LoadFilterOptions()),
        ),
        BlocProvider<EventSearchBloc>(
          create: (context) => EventSearchBloc(eventSearchRepository: eventSearchRepository),
        ),
      ],
      child: const _SearchScreenView(), // RENAMED VIEW
    );
  }
}

class _SearchScreenView extends StatefulWidget { // RENAMED CLASS
  const _SearchScreenView();

  @override
  State<_SearchScreenView> createState() => _SearchScreenViewState(); // RENAMED STATE
}

class _SearchScreenViewState extends State<_SearchScreenView> { // RENAMED CLASS
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _initialSearchAndFiltersApplied = false;
  String _currentSearchTerm = ''; // To hold the search term from FilterBarWidget

  void _applySearchAndFilters(BuildContext context, EventFilterModel filters, String? searchTerm) {
    context.read<EventSearchBloc>().add(RefreshSearchedEvents(filters: filters, searchTerm: searchTerm));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<EventFilterBloc, EventFilterState>(
          listenWhen: (previous, current) {
            // Trigger initial load when filters become loaded or are already initial (and we haven't loaded yet)
            if (!_initialSearchAndFiltersApplied && 
                (current.status == EventFilterStatus.loaded || current.status == EventFilterStatus.initial)) {
              return true;
            }
            // After initial load, only trigger if currentFilters have changed AND status is loaded
            if (_initialSearchAndFiltersApplied && 
                previous.currentFilters != current.currentFilters && 
                current.status == EventFilterStatus.loaded) {
              return true;
            }
            return false; // Otherwise, don't re-trigger listener for other status changes
          },
          listener: (context, filterState) {
            if (!_initialSearchAndFiltersApplied && 
                (filterState.status == EventFilterStatus.loaded || filterState.status == EventFilterStatus.initial)) {
              _applySearchAndFilters(context, filterState.currentFilters, ''); 
              if (mounted) {
                 setState(() { _initialSearchAndFiltersApplied = true; });
              }
            }
            else if (_initialSearchAndFiltersApplied && 
                     // currentFilters already checked by listenWhen, ensure status is loaded
                     filterState.status == EventFilterStatus.loaded && 
                     ModalRoute.of(context)?.isCurrent == true && 
                     _scaffoldKey.currentState?.isDrawerOpen == false 
                    ) {
              _applySearchAndFilters(context, filterState.currentFilters, _currentSearchTerm);
            }
          },
        ),
      ],
      child: Scaffold(
        key: _scaffoldKey,
        appBar: CustomAppBar(
          mobileTitleText: 'Search Events', // UPDATED TITLE & TODO: Localize
          onMenuPressed: () => MainScaffoldAccess.of(context)?.openDrawer(),
        ),
        drawer: FilterDrawerWidget( // This will be the search feature's FilterDrawerWidget
          onApplyFilters: () {
            final currentFilters = context.read<EventFilterBloc>().state.currentFilters;
            _applySearchAndFilters(context, currentFilters, _currentSearchTerm);
          },
        ),
        body: Column(
          children: [
            FilterBarWidget( // This will be the search feature's FilterBarWidget
              onOpenFilterDrawer: () {
                _scaffoldKey.currentState?.openDrawer();
              },
              // ADDED: Callback for search term changes from FilterBarWidget
              onSearchTermChanged: (searchTerm) {
                if (mounted) {
                  setState(() {
                    _currentSearchTerm = searchTerm;
                  });
                }
                // Optionally, trigger search immediately or after debounce
                // For now, search is triggered when filters change or drawer is applied
                // To trigger immediately (might be too frequent):
                // final currentFilters = context.read<EventFilterBloc>().state.currentFilters;
                // _applySearchAndFilters(context, currentFilters, searchTerm);
              },
              onApplySearchAndFilters: () { // ADDED: Explicit trigger from FilterBar (e.g. search button)
                final currentFilters = context.read<EventFilterBloc>().state.currentFilters;
                _applySearchAndFilters(context, currentFilters, _currentSearchTerm);
              },
            ),
            Expanded(
              child: EventListWidget(
                onEventTap: (event, index) {
                  final filters = context.read<EventFilterBloc>().state.currentFilters;
                  final searchTerm = _currentSearchTerm;
                  final scrollOffset = 0.0; // Optionally: _scrollController.offset if you want to restore scroll position
                  context.go(
                    RouteNames.eventDetailsPath(event.slug),
                    extra: {
                      'source': 'search',
                      'searchState': {
                        'filters': filters,
                        'searchTerm': searchTerm,
                        'scrollOffset': scrollOffset,
                      },
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
} 