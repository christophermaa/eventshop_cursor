import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/material.dart' show DateTimeRange;

import 'package:eventshop_cursor/features/search/data/models/category_model.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/features/search/data/models/event_filter_model.dart'; // UPDATED IMPORT
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import 'package:eventshop_cursor/features/search/data/repositories/category_repository.dart'; // UPDATED IMPORT

part 'event_filter_event.dart';
part 'event_filter_state.dart';

/// {@template event_filter_bloc}
/// Manages the state of event filters for the search feature, including selected criteria and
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
    on<UpdateSearchTermFilter>(_onUpdateSearchTermFilter);
    on<UpdateDateRangeFilter>(_onUpdateDateRangeFilter);
    on<UpdatePriceRangeFilter>(_onUpdatePriceRangeFilter);
    on<ApplyFilters>(_onApplyFilters); 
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

          final List<CategoryModel> hierarchicalCategories = buildNestedCategories(null);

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
    
    List<String> getAllDescendantIds(CategoryModel category) {
        final List<String> ids = [];
        for (final child in category.children) {
            ids.add(child.id);
            ids.addAll(getAllDescendantIds(child));
        }
        return ids;
    }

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
      if (categoryToUpdate != null && event.includeChildren) { 
        updatedCategoryIds.addAll(getAllDescendantIds(categoryToUpdate));
      }
    } else {
      updatedCategoryIds.remove(event.categoryId);
      if (categoryToUpdate != null && event.includeChildren) { 
         updatedCategoryIds.removeAll(getAllDescendantIds(categoryToUpdate));
      }
    }

    emit(state.copyWith(
      currentFilters: state.currentFilters.copyWith(categoryIds: updatedCategoryIds),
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

  void _onApplyFilters(
    ApplyFilters event,
    Emitter<EventFilterState> emit,
  ) {
    // No state change needed here, UI listens for EventFilterState changes.
  }

  void _onResetFilters(
    ResetFilters event,
    Emitter<EventFilterState> emit,
  ) {
    emit(state.copyWith(
      currentFilters: const EventFilterModel.initial(),
      status: EventFilterStatus.loaded, 
      clearErrorMessage: true,
    ));
  }
} 