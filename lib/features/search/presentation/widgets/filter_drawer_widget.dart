import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/search/presentation/bloc/event_filter_bloc/event_filter_bloc.dart'; // UPDATED
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/features/search/data/models/category_model.dart'; // UPDATED
import 'package:eventshop_cursor/features/search/data/models/event_filter_model.dart'; // UPDATED
import 'package:intl/intl.dart'; 

// Removed AppSpacing import, will use default padding or manual values.
// import 'package:eventshop_cursor/core/theme/app_theme.dart'; 


/// {@template filter_drawer_widget}
/// A drawer that provides comprehensive filtering options for events within the search feature.
///
/// It interacts with [EventFilterBloc] (from the search feature) to display current filter values
/// and to dispatch filter update events.
/// {@endtemplate}
class FilterDrawerWidget extends StatelessWidget {
  /// Callback typically used by the parent screen to trigger fetching events
  /// with the newly applied filters from the BLoC state.
  final VoidCallback onApplyFilters;

  /// {@macro filter_drawer_widget}
  const FilterDrawerWidget({super.key, required this.onApplyFilters});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    // Define some spacing values that were previously from AppSpacing
    const double sPadding = 8.0;
    const double mPadding = 16.0;
    const double drawerWidthFraction = 0.85; // Example: Drawer takes 85% of screen width

    return Drawer(
      width: MediaQuery.of(context).size.width * drawerWidthFraction,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(mPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter Events', style: textTheme.titleLarge), // TODO: Localize
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(), // Close the drawer
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: BlocBuilder<EventFilterBloc, EventFilterState>(
                builder: (context, state) {
                  if (state.status == EventFilterStatus.loadingOptions || state.status == EventFilterStatus.initial && state.availableCategories.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                   if (state.status == EventFilterStatus.error) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(mPadding),
                        child: Text(
                          'Error loading filter options: ${state.errorMessage}',
                          style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(mPadding),
                    children: [
                      _buildSectionTitle(context, 'Categories'), // TODO: Localize
                      if (state.availableCategories.isEmpty) 
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: sPadding),
                          child: Text('No categories available.', style: textTheme.bodyMedium), // TODO: Localize
                        )
                      else
                         ..._buildHierarchicalCategorySelectionList(context, state.availableCategories, state.currentFilters.categoryIds ?? {}),
                      
                      const SizedBox(height: mPadding + sPadding),
                      _buildDateRangePicker(context, state.currentFilters.dateRange),
                      const SizedBox(height: mPadding + sPadding),
                      _buildPriceRangeSlider(context, state.currentFilters.priceRange),
                    ],
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: mPadding, vertical: sPadding + 4.0), // 12.0
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        context.read<EventFilterBloc>().add(const ResetFilters());
                      },
                      child: const Text('Reset'), // TODO: Localize
                    ),
                  ),
                  const SizedBox(width: sPadding + 4.0), // 12.0
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); 
                        onApplyFilters(); 
                      },
                      child: const Text('Apply'), // TODO: Localize
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }

  List<Widget> _buildHierarchicalCategorySelectionList(
    BuildContext context, 
    List<CategoryModel> categories, 
    Set<String> selectedCategoryIds, 
    {int depth = 0}
  ) {
    final List<Widget> widgets = [];
    final bloc = context.read<EventFilterBloc>();
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextStyle? baseTitleStyle = textTheme.bodyLarge; // Adjusted style
    // Padding for deeper levels
    final double leftPaddingUnit = 16.0;

    for (final category in categories) {
      final bool isSelected = selectedCategoryIds.contains(category.id);
      final bool hasChildren = category.children.isNotEmpty;

      Widget titleWidget = Text(
        category.name, 
        style: baseTitleStyle?.copyWith(
          fontWeight: depth == 0 ? FontWeight.w600 : FontWeight.normal,
          color: isSelected ? colorScheme.primary : colorScheme.onSurface,
        )
      );

      if (hasChildren) {
        widgets.add(
          ExpansionTile(
            tilePadding: EdgeInsets.only(left: depth * leftPaddingUnit, right: 0.0),
            leading: Checkbox(
              value: isSelected,
              // tristate: true, // TODO: Implement tristate if partial child selection needs visual indication
              onChanged: (bool? selected) {
                if (selected != null) {
                  bloc.add(
                    UpdateCategoryFilter(
                        categoryId: category.id, 
                        isSelected: selected, 
                        includeChildren: true, 
                    ),
                  );
                }
              },
            ),
            title: titleWidget,
            childrenPadding: EdgeInsets.zero,
            initiallyExpanded: selectedCategoryIds.any((id) => category.children.map((c) => c.id).contains(id)) || isSelected,
            children: _buildHierarchicalCategorySelectionList(
                context, category.children, selectedCategoryIds, depth: depth + 1),
          ),
        );
      } else {
         // For non-expandable items, adjust padding based on depth
        double effectiveLeftPadding = depth == 0 ? 0.0 : (depth * leftPaddingUnit);
        if (depth > 0) effectiveLeftPadding += leftPaddingUnit; // Extra indent for children of non-expandable parents

        widgets.add(
          Material( // Added Material for InkWell splash effect
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                 bloc.add(
                    UpdateCategoryFilter(
                        categoryId: category.id, 
                        isSelected: !isSelected, 
                        includeChildren: false,
                    ),
                  );
              },
              child: Row(
                children: [
                  SizedBox(width: effectiveLeftPadding), // Horizontal spacing for indentation
                  Checkbox(
                    value: isSelected,
                    onChanged: (bool? selected) {
                      if (selected != null) {
                        bloc.add(
                          UpdateCategoryFilter(
                              categoryId: category.id, 
                              isSelected: selected, 
                              includeChildren: false,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 8.0), // Spacing between checkbox and text
                  Expanded(child: titleWidget),
                ],
              ),
            ),
          )
        );
      }
    }
    return widgets;
  }

  Widget _buildEnumFilterChips<T extends Enum>(
    BuildContext context, {
    required List<T> availableValues,
    required Set<T> selectedValues,
    required String Function(T) getDisplayName,
    required Function(T, bool) onSelected,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    const double chipVPadding = 0; 
    const double chipHPadding = 8.0;


    if (availableValues.isEmpty) {
      return Text('No options available.', style: textTheme.bodyMedium); // TODO: Localize
    }

    return Wrap(
      spacing: 8.0, 
      runSpacing: 8.0, 
      children: availableValues.map((value) {
        final bool isSelected = selectedValues.contains(value);
        return FilterChip(
          label: Text(getDisplayName(value)),
          selected: isSelected,
          onSelected: (bool sel) => onSelected(value, sel),
          checkmarkColor: isSelected ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
          selectedColor: colorScheme.primaryContainer,
          backgroundColor: colorScheme.surfaceContainerHighest,
          labelStyle: textTheme.labelLarge?.copyWith(
            color: isSelected ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
          padding: const EdgeInsets.symmetric(horizontal: chipHPadding, vertical: chipVPadding),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          side: isSelected ? BorderSide.none : BorderSide(color: colorScheme.outline.withOpacity(0.5)),
        );
      }).toList(),
    );
  }

  Widget _buildDateRangePicker(BuildContext context, DateTimeRange? currentRange) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final localizations = MaterialLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Date Range'), // TODO: Localize
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_today_outlined),
          title: Text(
            currentRange == null
                ? 'Any Date' // TODO: Localize
                : '${dateFormat.format(currentRange.start)} - ${dateFormat.format(currentRange.end)}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          trailing: currentRange != null 
            ? IconButton(
                icon: const Icon(Icons.clear_rounded),
                tooltip: 'Clear date range', // TODO: Localize
                onPressed: () {
                    context.read<EventFilterBloc>().add(const UpdateDateRangeFilter(dateRange: null));
                }
              )
            : null,
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDateRangePicker(
              context: context,
              initialDateRange: currentRange,
              firstDate: now.subtract(const Duration(days: 365)), // Can select past year
              lastDate: now.add(const Duration(days: 365 * 2)), // Can select up to 2 years in future
              helpText: localizations.dateRangePickerHelpText,
              cancelText: localizations.cancelButtonLabel.toUpperCase(),
              confirmText: localizations.okButtonLabel.toUpperCase(),
              // builder: (context, child) { // Optional: Theming the picker
              //   return Theme(
              //     data: Theme.of(context).copyWith(
              //       // Customize picker theme
              //     ),
              //     child: child!,
              //   );
              // },
            );
            if (picked != null) {
              context.read<EventFilterBloc>().add(UpdateDateRangeFilter(dateRange: picked));
            }
          },
        ),
      ],
    );
  }

  Widget _buildPriceRangeSlider(BuildContext context, PriceRange? currentPriceRange) {
    final NumberFormat currencyFormat = NumberFormat.currency(locale: 'en_US', symbol: '€', decimalDigits: 0);
    final double maxAvailablePriceEuros = 3000; // Max value on the slider in whole euros
    
    final RangeValues currentValues = RangeValues(
      currentPriceRange?.minPriceCents?.toDouble() ?? 0,
      // If currentPriceRange.maxPriceCents is null (no upper limit set), slider visually goes to max.
      // Otherwise, use the set value, clamped to maxAvailablePriceEuros * 100 for safety.
      currentPriceRange?.maxPriceCents?.toDouble() ?? (maxAvailablePriceEuros * 100),
    );

    // Ensure visual slider values are within 0 and (max slider value in cents)
    final double sliderMaxCents = maxAvailablePriceEuros * 100;
    final RangeValues displayValues = RangeValues(
      currentValues.start.clamp(0, sliderMaxCents),
      currentValues.end.clamp(0, sliderMaxCents),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Price Range'), // TODO: Localize
        RangeSlider(
          values: displayValues, // Use clamped displayValues for the slider UI
          min: 0,
          max: sliderMaxCents, // Max is in cents
          divisions: sliderMaxCents > 0 ? (sliderMaxCents / (50*100)).round().clamp(1,200) : 1, // e.g., 50 EUR steps
          labels: RangeLabels(
            // Display labels in Euros
            currencyFormat.format(displayValues.start / 100),
            // If slider is at max, show something like "€3000+" or just "Any"
            displayValues.end == sliderMaxCents 
                ? '${currencyFormat.format(displayValues.end / 100)}+' 
                : currencyFormat.format(displayValues.end / 100),
          ),
          onChanged: (RangeValues values) {
            int? minCents = values.start.round();
            int? maxCents = values.end.round();

            // If the lower thumb is at 0, it means no minimum price filter (include free)
            // The SQL already handles p_min_price_cents = 0 correctly.
            // No special handling needed for minCents = 0 to become null.

            // If the upper thumb is at the max of the slider, interpret as no upper limit.
            if (maxCents == sliderMaxCents.round()) {
              maxCents = null; 
            }

            context.read<EventFilterBloc>().add(
                  UpdatePriceRangeFilter(
                    priceRange: PriceRange(
                      minPriceCents: minCents,
                      maxPriceCents: maxCents,
                    ),
                  ),
                );
          },
        ),
         Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(currencyFormat.format(displayValues.start / 100), style: Theme.of(context).textTheme.bodySmall),
              Text(
                displayValues.end == sliderMaxCents 
                    ? '${currencyFormat.format(displayValues.end / 100)}+' 
                    : currencyFormat.format(displayValues.end / 100),
                style: Theme.of(context).textTheme.bodySmall
              ),
            ],
          ),
        ),
      ],
    );
  }
} 