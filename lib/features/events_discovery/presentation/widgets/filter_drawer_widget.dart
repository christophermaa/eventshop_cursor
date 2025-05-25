import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/events_discovery/presentation/bloc/event_filter_bloc/event_filter_bloc.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/category_model.dart'; // For CategoryModel type
import 'package:eventshop_cursor/features/events_discovery/data/models/event_filter_model.dart'; // For PriceRange
import 'package:intl/intl.dart'; // For date formatting
import './category_chip_list_widget.dart'; // Re-use if suitable for drawer style

/// {@template filter_drawer_widget}
/// A drawer that provides comprehensive filtering options for events.
///
/// It interacts with [EventFilterBloc] to display current filter values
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
    // final colorScheme = theme.colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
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
                  return ListView(
                    padding: const EdgeInsets.all(16.0),
                    children: [
                      _buildSectionTitle(context, 'Categories'), // TODO: Localize
                      // Option 2: Vertical list of selectable categories (more typical for a drawer)
                      ..._buildHierarchicalCategorySelectionList(context, state.availableCategories, state.currentFilters.categoryIds ?? {}),
                      
                      const SizedBox(height: 24),
                      _buildSectionTitle(context, 'Tour Types'), // TODO: Localize
                      _buildEnumFilterChips<TourTypeEnum>(
                        context,
                        availableValues: state.availableTourTypes,
                        selectedValues: state.currentFilters.tourTypes ?? {},
                        getDisplayName: (type) => type.displayName, // Assuming TourTypeEnum has displayName
                        onSelected: (type, selected) =>
                            context.read<EventFilterBloc>().add(
                                  UpdateTourTypeFilter(tourType: type, isSelected: selected),
                                ),
                      ),
                      const SizedBox(height: 24),
                      _buildSectionTitle(context, 'Activity Levels'), // TODO: Localize
                      _buildEnumFilterChips<ActivityLevelEnum>(
                        context,
                        availableValues: state.availableActivityLevels,
                        selectedValues: state.currentFilters.activityLevels ?? {},
                        getDisplayName: (level) => level.displayName, // Assuming ActivityLevelEnum has displayName
                        onSelected: (level, selected) =>
                            context.read<EventFilterBloc>().add(
                                  UpdateActivityLevelFilter(activityLevel: level, isSelected: selected),
                                ),
                      ),
                      const SizedBox(height: 24),
                      _buildDateRangePicker(context, state.currentFilters.dateRange),
                      const SizedBox(height: 24),
                      _buildPriceRangeSlider(context, state.currentFilters.priceRange),
                      // TODO: Add Sort By section
                    ],
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        context.read<EventFilterBloc>().add(const ResetFilters());
                        // Optionally pop and apply, or let user apply manually
                      },
                      child: const Text('Reset'), // TODO: Localize
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close drawer
                        onApplyFilters(); // Callback to parent to trigger list refresh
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
    // Define a base style for all category titles in the drawer
    final TextStyle? baseTitleStyle = textTheme.titleSmall; // Or choose another appropriate style

    for (final category in categories) {
      final bool isSelected = selectedCategoryIds.contains(category.id);
      final bool hasChildren = category.children.isNotEmpty;

      if (hasChildren) {
        // Determine if the parent should be "tri-state" or if all children are selected
        // For simplicity, we treat parent selection independently for its own checkbox
        // but the BLoC handles the actual logic of including children if parent is ticked.
        widgets.add(
          ExpansionTile(
            tilePadding: EdgeInsets.only(left: depth * 16.0, right: 0.0),
            leading: Checkbox(
              value: isSelected,
              onChanged: (bool? selected) {
                if (selected != null) {
                  bloc.add(
                    UpdateCategoryFilter(
                        categoryId: category.id, 
                        isSelected: selected, 
                        includeChildren: true, // Selecting a parent in drawer also selects its children
                    ),
                  );
                }
              },
              // tristate: true, // Consider if partial selection of children should reflect here
            ),
            title: Text(category.name, style: baseTitleStyle?.copyWith(fontWeight: depth == 0 ? FontWeight.w600 : FontWeight.normal)),
            childrenPadding: EdgeInsets.zero,
            children: _buildHierarchicalCategorySelectionList(
                context, category.children, selectedCategoryIds, depth: depth + 1),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: EdgeInsets.only(left: depth == 0 ? 0.0 : (depth + 1) * 16.0),
            child: CheckboxListTile(
              title: Text(category.name, style: baseTitleStyle?.copyWith(fontWeight: depth == 0 ? FontWeight.w600 : FontWeight.normal)),
              value: isSelected,
              onChanged: (bool? selected) {
                if (selected != null) {
                  bloc.add(
                    UpdateCategoryFilter(
                        categoryId: category.id, 
                        isSelected: selected, 
                        includeChildren: false, // Individual child, no further children to include by default
                    ),
                  );
                }
              },
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          )
        );
      }
    }
    return widgets;
  }

  Widget _buildEnumFilterChips<T extends Enum>(
    BuildContext context,
    {
    required List<T> availableValues,
    required Set<T> selectedValues,
    required String Function(T) getDisplayName,
    required Function(T, bool) onSelected,
  }) {
    if (availableValues.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: availableValues.map((value) {
        final bool isSelected = selectedValues.contains(value);
        return FilterChip(
          label: Text(getDisplayName(value)),
          selected: isSelected,
          onSelected: (bool selected) {
            onSelected(value, selected);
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
      }).toList(),
    );
  }

  Widget _buildDateRangePicker(BuildContext context, DateTimeRange? currentDateRange) {
    final bloc = context.read<EventFilterBloc>();
    final dateFormat = DateFormat('dd.MM.yyyy');
    String buttonText = 'Select Date Range'; // TODO: Localize
    if (currentDateRange != null) {
      buttonText = '${dateFormat.format(currentDateRange.start)} - ${dateFormat.format(currentDateRange.end)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Date Range'), // TODO: Localize
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(buttonText),
          onPressed: () async {
            final now = DateTime.now();
            final pickedRange = await showDateRangePicker(
              context: context,
              firstDate: now.subtract(const Duration(days: 365 * 2)), // Allow 2 years back
              lastDate: now.add(const Duration(days: 365 * 3)), // Allow 3 years forward
              initialDateRange: currentDateRange,
            );
            if (pickedRange != null) {
              bloc.add(UpdateDateRangeFilter(dateRange: pickedRange));
            }
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48), // Make button taller
            alignment: Alignment.centerLeft,
          ),
        ),
        if (currentDateRange != null)
          TextButton(
            child: const Text('Clear date range'), // TODO: Localize
            onPressed: () => bloc.add(const UpdateDateRangeFilter(dateRange: null)),
          )
      ],
    );
  }

  Widget _buildPriceRangeSlider(BuildContext context, PriceRange? currentPriceRange) {
    final bloc = context.read<EventFilterBloc>();
    // In a real app, min/max would come from event data or config
    const double minAvailablePrice = 0;
    const double maxAvailablePrice = 300000; // e.g., 3000.00 EUR (in cents)

    double currentMin = currentPriceRange?.minPriceCents?.toDouble() ?? minAvailablePrice;
    double currentMax = currentPriceRange?.maxPriceCents?.toDouble() ?? maxAvailablePrice;

    // Ensure current values are within the slider's bounds
    currentMin = currentMin.clamp(minAvailablePrice, maxAvailablePrice);
    currentMax = currentMax.clamp(minAvailablePrice, maxAvailablePrice);
    if (currentMin > currentMax) currentMin = currentMax; // Ensure min is not greater than max


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Price Range (EUR)'), // TODO: Localize (and handle currency dynamically)
        const SizedBox(height: 8),
        RangeSlider(
          values: RangeValues(currentMin, currentMax),
          min: minAvailablePrice,
          max: maxAvailablePrice,
          divisions: 300, // Adjusted divisions for a wider range (e.g., 3000 / 10 or 300000 / 1000)
          labels: RangeLabels(
            currentMin == minAvailablePrice && currentMax == maxAvailablePrice ? 'Any' : '€${(currentMin / 100).toStringAsFixed(0)}',
            currentMin == minAvailablePrice && currentMax == maxAvailablePrice ? '' : '€${(currentMax / 100).toStringAsFixed(0)}',
          ),
          onChanged: (RangeValues values) {
            // To avoid spamming BLoC events, consider updating on change end or with debounce
            // For simplicity here, updating on change.
            bloc.add(UpdatePriceRangeFilter(
              priceRange: PriceRange(
                minPriceCents: values.start.round(), 
                maxPriceCents: values.end.round()
              )
            ));
          },
        ),
         Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('€${(currentMin / 100).toStringAsFixed(0)}'), // TODO: Localize and format currency
              Text('€${(currentMax / 100).toStringAsFixed(0)}'), // TODO: Localize and format currency
            ],
          ),
        ),
         if (currentPriceRange != null)
          TextButton(
            child: const Text('Clear price range'), // TODO: Localize
            onPressed: () => bloc.add(const UpdatePriceRangeFilter(priceRange: null)),
          )
      ],
    );
  }
} 