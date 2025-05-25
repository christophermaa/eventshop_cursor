import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/search/data/models/category_model.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

/// {@template category_chip_list_widget}
/// A widget that displays a horizontal list of filter chips for categories.
///
/// It takes a list of available categories, the set of currently selected
/// category IDs, and a callback for when a chip's selection changes.
/// {@endtemplate}
class CategoryChipListWidget extends StatelessWidget {
  final List<CategoryModel> availableCategories;
  final Set<String> selectedCategoryIds;
  final Function(String categoryId, bool isSelected, bool includeChildren) onCategorySelected;
  final bool allowIncludeChildrenToggle; // New parameter
  final bool isScrollable; // New parameter
  final double chipHeight; // New parameter

  /// {@macro category_chip_list_widget}
  const CategoryChipListWidget({
    super.key,
    required this.availableCategories,
    required this.selectedCategoryIds,
    required this.onCategorySelected,
    this.allowIncludeChildrenToggle = false, // Default to false, as used in FilterBar
    this.isScrollable = true, // Default to true
    this.chipHeight = 36.0, // Default height
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final spacing = theme.extension<AppSpacing>()!;

    if (availableCategories.isEmpty) {
      return const SizedBox.shrink(); 
    }

    final chipList = ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: spacing.edge, vertical: (chipHeight - 32)/2 + spacing.xs ), // Adjusted padding for centering with specific height
      scrollDirection: Axis.horizontal,
      itemCount: availableCategories.length,
      itemBuilder: (context, index) {
        final category = availableCategories[index];
        final bool isSelected = selectedCategoryIds.contains(category.id);

        return FilterChip(
          label: Text(category.name),
          selected: isSelected,
          onSelected: (bool selected) {
            // If allowIncludeChildrenToggle is false (like in FilterBar), always include children on select.
            // Otherwise, this widget assumes it's in a context (like FilterDrawer) where `includeChildren` is managed by the UI.
            onCategorySelected(category.id, selected, !allowIncludeChildrenToggle || selected);
          },
          checkmarkColor: colorScheme.onPrimaryContainer, 
          selectedColor: colorScheme.primaryContainer,
          backgroundColor: colorScheme.surfaceContainerHighest,
          labelStyle: textTheme.labelMedium?.copyWith(
            color: isSelected 
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          ),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: EdgeInsets.symmetric(horizontal: spacing.s, vertical: spacing.xs-1), // Fine-tune padding
          side: isSelected ? BorderSide.none : BorderSide(color: colorScheme.outline.withOpacity(0.5)),
        );
      },
      separatorBuilder: (context, index) => SizedBox(width: spacing.s),
    );

    if (isScrollable) {
      return SizedBox(
        height: chipHeight + spacing.xs, // Ensure height accommodates chips and some padding
        child: chipList,
      );
    } else {
      // If not scrollable, wrap with SingleChildScrollView to handle potential overflow
      // This might be useful if used in a non-scrollable row but still might exceed width.
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: spacing.edge, vertical: (chipHeight - 32)/2 + spacing.xs ),
        child: Row(
           children: availableCategories.map((category) {
            final bool isSelected = selectedCategoryIds.contains(category.id);
            return Padding(
              padding: EdgeInsets.only(right: spacing.s), // Add spacing between chips
              child: FilterChip(
                label: Text(category.name),
                selected: isSelected,
                onSelected: (bool selected) {
                  onCategorySelected(category.id, selected, !allowIncludeChildrenToggle || selected);
                },
                checkmarkColor: colorScheme.onPrimaryContainer, 
                selectedColor: colorScheme.primaryContainer,
                backgroundColor: colorScheme.surfaceContainerHighest,
                labelStyle: textTheme.labelMedium?.copyWith(
                  color: isSelected 
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                ),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.symmetric(horizontal: spacing.s, vertical: spacing.xs-1), 
                side: isSelected ? BorderSide.none : BorderSide(color: colorScheme.outline.withOpacity(0.5)),
              ),
            );
           }).toList(),
        ),
      );
    }
  }
} 