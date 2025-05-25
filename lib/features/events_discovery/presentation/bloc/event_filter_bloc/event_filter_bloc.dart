import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/material.dart' show DateTimeRange; // For EventFilterEvent if it uses it

import 'package:eventshop_cursor/features/events_discovery/data/models/category_model.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/event_filter_model.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import 'package:eventshop_cursor/features/events_discovery/data/repositories/category_repository.dart';

part 'event_filter_event.dart';
part 'event_filter_state.dart';

/// {@template event_filter_bloc}
/// Manages the state of event filters, including selected criteria and
/// available filter options (like categories fetched from a repository).
///
/// This BLoC interacts with [CategoryRepository] to fetch filter options
/// and updates its state based on user interactions with filter UI elements.
/// {@endtemplate}
class EventFilterBloc extends Bloc<EventFilterEvent, EventFilterState> {
  final CategoryRepository _categoryRepository;

  /// {@macro event_filter_bloc}
  EventFilterBloc({required CategoryRepository categoryRepository}) 
    : _categoryRepository = categoryRepository,
      super(const EventFilterState()) {
    on<LoadFilterOptions>(_onLoadFilterOptions);
    on<UpdateCategoryFilter>(_onUpdateCategoryFilter);
    on<UpdateTourTypeFilter>(_onUpdateTourTypeFilter);
    on<UpdateActivityLevelFilter>(_onUpdateActivityLevelFilter);
    on<UpdateSearchTermFilter>(_onUpdateSearchTermFilter);
    on<UpdateDateRangeFilter>(_onUpdateDateRangeFilter);
    on<UpdatePriceRangeFilter>(_onUpdatePriceRangeFilter);
    on<ApplyFilters>(_onApplyFilters); // May not change state, just for notification
    on<ResetFilters>(_onResetFilters);
  }

  Future<void> _onLoadFilterOptions(
    LoadFilterOptions event,
    Emitter<EventFilterState> emit,
  ) async {
    emit(state.copyWith(status: EventFilterStatus.loadingOptions));
    try {
      final result = await _categoryRepository.getCategories();
      result.fold(
        (failure) => emit(state.copyWith(
          status: EventFilterStatus.error,
          errorMessage: failure.toString(),
        )),
        (flatCategories) {
          final Map<String?, List<CategoryModel>> categoriesByParentId = {};
          for (final category in flatCategories) {
            categoriesByParentId.putIfAbsent(category.parentCategoryId, () => []).add(category);
          }

          List<CategoryModel> buildNestedCategories(String? parentId) {
            final children = categoriesByParentId[parentId] ?? [];
            return children.map((child) {
              return child.copyWith(children: buildNestedCategories(child.id));
            }).toList();
          }

          final List<CategoryModel> hierarchicalCategories = buildNestedCategories(null); // Start with null parentId for top-level

          emit(state.copyWith(
            status: EventFilterStatus.loaded,
            availableCategories: hierarchicalCategories,
          ));
        },
      );
    } catch (e) {
      emit(state.copyWith(
        status: EventFilterStatus.error,
        errorMessage: 'Failed to load filter options: ${e.toString()}',
      ));
    }
  }

  void _onUpdateCategoryFilter(
    UpdateCategoryFilter event,
    Emitter<EventFilterState> emit,
  ) {
    final Set<String> updatedCategoryIds = Set.from(state.currentFilters.categoryIds ?? {});
    
    // Helper to find all descendant IDs of a category
    List<String> getAllDescendantIds(CategoryModel category) {
        final List<String> ids = [];
        for (final child in category.children) {
            ids.add(child.id);
            ids.addAll(getAllDescendantIds(child)); // Recursive call
        }
        return ids;
    }

    // Find the category being updated in the hierarchical list
    CategoryModel? findCategory(String categoryId, List<CategoryModel> categories) {
        for (final category in categories) {
            if (category.id == categoryId) return category;
            final foundInChildren = findCategory(categoryId, category.children);
            if (foundInChildren != null) return foundInChildren;
        }
        return null;
    }

    final categoryToUpdate = findCategory(event.categoryId, state.availableCategories);

    if (event.isSelected) {
      updatedCategoryIds.add(event.categoryId);
      if (categoryToUpdate != null && event.includeChildren) { // Assuming an 'includeChildren' flag in event
        updatedCategoryIds.addAll(getAllDescendantIds(categoryToUpdate));
      }
    } else {
      updatedCategoryIds.remove(event.categoryId);
      if (categoryToUpdate != null && event.includeChildren) { // Assuming an 'includeChildren' flag in event
         updatedCategoryIds.removeAll(getAllDescendantIds(categoryToUpdate));
      }
    }

    // Optional: Logic to check if parent should be selected/deselected based on children
    // This can get complex and might be better handled in the UI or with a more specific event

    emit(state.copyWith(
      currentFilters: state.currentFilters.copyWith(categoryIds: updatedCategoryIds),
      status: EventFilterStatus.loaded, 
    ));
  }

  void _onUpdateTourTypeFilter(
    UpdateTourTypeFilter event,
    Emitter<EventFilterState> emit,
  ) {
    final Set<TourTypeEnum> updatedTourTypes = Set.from(state.currentFilters.tourTypes ?? {});
    if (event.isSelected) {
      updatedTourTypes.add(event.tourType);
    } else {
      updatedTourTypes.remove(event.tourType);
    }
    emit(state.copyWith(
      currentFilters: state.currentFilters.copyWith(tourTypes: updatedTourTypes),
      status: EventFilterStatus.loaded,
    ));
  }

  void _onUpdateActivityLevelFilter(
    UpdateActivityLevelFilter event,
    Emitter<EventFilterState> emit,
  ) {
    final Set<ActivityLevelEnum> updatedActivityLevels = Set.from(state.currentFilters.activityLevels ?? {});
    if (event.isSelected) {
      updatedActivityLevels.add(event.activityLevel);
    } else {
      updatedActivityLevels.remove(event.activityLevel);
    }
    emit(state.copyWith(
      currentFilters: state.currentFilters.copyWith(activityLevels: updatedActivityLevels),
      status: EventFilterStatus.loaded,
    ));
  }

  void _onUpdateSearchTermFilter(
    UpdateSearchTermFilter event,
    Emitter<EventFilterState> emit,
  ) {
    emit(state.copyWith(
      currentFilters: state.currentFilters.copyWith(searchTerm: event.searchTerm),
      status: EventFilterStatus.loaded,
    ));
  }

 void _onUpdateDateRangeFilter(
    UpdateDateRangeFilter event,
    Emitter<EventFilterState> emit,
  ) {
    emit(state.copyWith(
      currentFilters: state.currentFilters.copyWith(dateRange: event.dateRange),
      status: EventFilterStatus.loaded,
    ));
  }

  void _onUpdatePriceRangeFilter(
    UpdatePriceRangeFilter event,
    Emitter<EventFilterState> emit,
  ) {
    emit(state.copyWith(
      currentFilters: state.currentFilters.copyWith(priceRange: event.priceRange),
      status: EventFilterStatus.loaded,
    ));
  }

  // The ApplyFilters event might not change the EventFilterBloc's state directly.
  // It could be used by the UI to know when to trigger an action in another BLoC
  // (like EventListBloc) using the current state.currentFilters.
  // If it needs to signify something within this BLoC, an appropriate state change can be made.
  void _onApplyFilters(
    ApplyFilters event,
    Emitter<EventFilterState> emit,
  ) {
    // Example: If you want to signify that filters are explicitly applied
    // emit(state.copyWith(status: EventFilterStatus.applied));
    // For now, no state change, UI will listen and react.
  }

  void _onResetFilters(
    ResetFilters event,
    Emitter<EventFilterState> emit,
  ) {
    emit(state.copyWith(
      currentFilters: const EventFilterModel.initial(),
      status: EventFilterStatus.loaded, // Or .initial if you want to reload options
      clearErrorMessage: true, // Clear any previous errors
    ));
  }
} 