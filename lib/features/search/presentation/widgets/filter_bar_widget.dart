import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/search/data/models/category_model.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/features/search/presentation/bloc/event_filter_bloc/event_filter_bloc.dart'; // UPDATED IMPORT
import './category_chip_list_widget.dart'; // TO BE CREATED
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

/// {@template filter_bar_widget}
/// A widget that displays a search input field, primary filter options (categories),
/// and a button to open a more comprehensive filter drawer for the search feature.
///
/// Interacts with [EventFilterBloc] and provides search term updates.
/// {@endtemplate}
class FilterBarWidget extends StatefulWidget {
  final VoidCallback onOpenFilterDrawer;
  final ValueChanged<String> onSearchTermChanged;
  final VoidCallback onApplySearchAndFilters; // Callback to trigger search explicitly

  const FilterBarWidget({
    super.key,
    required this.onOpenFilterDrawer,
    required this.onSearchTermChanged,
    required this.onApplySearchAndFilters,
  });

  @override
  State<FilterBarWidget> createState() => _FilterBarWidgetState();
}

class _FilterBarWidgetState extends State<FilterBarWidget> {
  final TextEditingController _searchController = TextEditingController();
  // TODO: Implement debounce for search term changes if live search is desired.

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    return Container(
      padding: EdgeInsets.symmetric(vertical: spacing.s, horizontal: spacing.edge), 
      decoration: BoxDecoration(
        color: theme.colorScheme.surface, 
        border: Border(bottom: BorderSide(color: theme.dividerColor, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search Input Row
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search events...', // TODO: Localize
                    prefixIcon: Icon(Icons.search, color: colorScheme.onSurfaceVariant),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
                      borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.5)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
                      borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.5)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
                      borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
                    ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    contentPadding: EdgeInsets.symmetric(vertical: spacing.s, horizontal: spacing.m)
                  ),
                  onChanged: widget.onSearchTermChanged,
                  onFieldSubmitted: (term) => widget.onApplySearchAndFilters(), // Trigger search on submit
                ),
              ),
              SizedBox(width: spacing.s),
              TextButton.icon(
                icon: Icon(Icons.filter_list_rounded, color: colorScheme.primary),
                label: Text(
                  'Filters', // TODO: Localize
                  style: TextStyle(color: colorScheme.primary),
                ),
                onPressed: widget.onOpenFilterDrawer,
                 style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: spacing.m, vertical: spacing.s + 2), // Adjust padding
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.s), 
          // Category Chips Row (optional, can be inside the drawer primarily)
          BlocBuilder<EventFilterBloc, EventFilterState>(
            builder: (context, state) {
              if (state.status == EventFilterStatus.loadingOptions || state.status == EventFilterStatus.initial) {
                return SizedBox(height: 36); // Placeholder height for chips loading
              }
              if (state.availableCategories.isEmpty) {
                return const SizedBox.shrink();
              }
              // Only show top-level categories in the filter bar for brevity
              final topLevelCategories = state.availableCategories.where((c) => c.parentCategoryId == null).toList();
              if (topLevelCategories.isEmpty && state.availableCategories.isNotEmpty) {
                // if no top-level, show all as flat list for now in bar.
                // This case might mean all categories are sub-categories.
                // This logic might need to be refined depending on data structure.
              }

              return CategoryChipListWidget(
                availableCategories: topLevelCategories.isNotEmpty ? topLevelCategories : state.availableCategories, // Show top-level or all if no top-level
                selectedCategoryIds: state.currentFilters.categoryIds ?? {},
                onCategorySelected: (categoryId, isSelected, includeChildren) {
                  context.read<EventFilterBloc>().add(
                        UpdateCategoryFilter(
                          categoryId: categoryId, 
                          isSelected: isSelected,
                          includeChildren: includeChildren, // Pass this through
                        ),
                      );
                  widget.onApplySearchAndFilters(); // Apply search and filters when a category chip is tapped
                },
                allowIncludeChildrenToggle: false, // Usually, bar chips don't show this complex option
                isScrollable: true, // Ensure it's scrollable
                chipHeight: 36,
              );
            },
          ),
        ],
      ),
    );
  }
} 