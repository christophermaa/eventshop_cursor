import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/category_model.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/bloc/event_filter_bloc/event_filter_bloc.dart';
import './category_chip_list_widget.dart';

/// {@template filter_bar_widget}
/// A widget that displays a bar with primary filter options, typically category chips,
/// and a button to open a more comprehensive filter drawer.
///
/// Interacts with [EventFilterBloc] to display and update filter states.
/// {@endtemplate}
class FilterBarWidget extends StatelessWidget {
  /// Callback to open the filter drawer.
  final VoidCallback onOpenFilterDrawer;

  /// {@macro filter_bar_widget}
  const FilterBarWidget({
    super.key,
    required this.onOpenFilterDrawer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface, // Or theme.scaffoldBackgroundColor
        border: Border(bottom: BorderSide(color: theme.dividerColor, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: BlocBuilder<EventFilterBloc, EventFilterState>(
              builder: (context, state) {
                if (state.status == EventFilterStatus.loadingOptions || state.status == EventFilterStatus.initial) {
                  // Show a simple loading indicator for categories or empty space
                  return const SizedBox(height: 50); // Match CategoryChipListWidget height
                }
                if (state.availableCategories.isEmpty) {
                  return const SizedBox.shrink(); // No categories to show
                }
                return CategoryChipListWidget(
                  availableCategories: state.availableCategories,
                  selectedCategoryIds: state.currentFilters.categoryIds ?? {},
                  onCategorySelected: (categoryId, isSelected, includeChildren) {
                    context.read<EventFilterBloc>().add(
                          UpdateCategoryFilter(
                            categoryId: categoryId, 
                            isSelected: isSelected,
                            includeChildren: includeChildren,
                          ),
                        );
                    // Optionally, immediately apply filters or wait for an apply button in drawer
                    // For a filter bar, changes often trigger list updates immediately.
                    // This depends on the desired UX and interaction with EventListBloc.
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextButton.icon(
              icon: Icon(Icons.filter_list_rounded, color: colorScheme.primary),
              label: Text(
                'Filters', // TODO: Localize
                style: TextStyle(color: colorScheme.primary),
              ),
              onPressed: onOpenFilterDrawer,
              style: TextButton.styleFrom(
                // side: BorderSide(color: colorScheme.outline.withOpacity(0.5)),
                // padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
} 