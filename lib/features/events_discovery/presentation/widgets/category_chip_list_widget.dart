import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/category_model.dart';

/// {@template category_chip_list_widget}
/// A widget that displays a horizontal list of filter chips for top-level categories.
///
/// It takes a list of available hierarchical categories, the set of currently selected
/// category IDs, and a callback for when a chip's selection changes.
/// When a top-level category chip is selected, it implies selection of itself and its children.
/// {@endtemplate}
class CategoryChipListWidget extends StatelessWidget {
  /// The list of all available categories, structured hierarchically.
  /// Only top-level categories (those with no parentCategoryId or explicitly identified as such)
  /// will be rendered as primary chips.
  final List<CategoryModel> availableCategories; // These are now top-level categories with populated children

  /// The set of IDs of the categories that are currently selected.
  /// This set includes IDs of both parent and children categories if a parent was selected.
  final Set<String> selectedCategoryIds;

  /// Callback function invoked when a category chip is selected or deselected.
  /// Passes the category ID and its new selection state (true if selected, false if deselected).
  /// It is expected that the bloc will handle including/excluding children based on this action.
  final Function(String categoryId, bool isSelected, bool includeChildren) onCategorySelected;

  /// {@macro category_chip_list_widget}
  const CategoryChipListWidget({
    super.key,
    required this.availableCategories, // This list should contain only top-level categories from the BLoC state
    required this.selectedCategoryIds,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    // availableCategories are assumed to be top-level ones from the BLoC state
    final List<CategoryModel> topLevelCategories = availableCategories;

    if (topLevelCategories.isEmpty) {
      return const SizedBox.shrink(); 
    }

    return SizedBox(
      height: 50, 
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
        scrollDirection: Axis.horizontal,
        itemCount: topLevelCategories.length,
        itemBuilder: (context, index) {
          final category = topLevelCategories[index];
          // A parent chip is considered selected if its ID is in selectedCategoryIds.
          // More complex logic (e.g., selected if ALL children are selected) could be added
          // but simple direct selection is often sufficient for the chip's visual state.
          final bool isSelected = selectedCategoryIds.contains(category.id);

          return FilterChip(
            label: Text(category.name),
            selected: isSelected,
            onSelected: (bool selected) {
              // When a top-level chip is toggled, always pass includeChildren: true
              // The BLoC will handle adding/removing the parent and all its descendants.
              onCategorySelected(category.id, selected, true);
            },
            checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer, 
            selectedColor: Theme.of(context).colorScheme.primaryContainer,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
            labelStyle: TextStyle(
              color: isSelected 
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          );
        },
        separatorBuilder: (context, index) => const SizedBox(width: 8),
      ),
    );
  }
} 