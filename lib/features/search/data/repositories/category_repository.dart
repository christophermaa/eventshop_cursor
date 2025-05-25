import 'package:dartz/dartz.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/features/search/data/models/category_model.dart';

/// {@template category_repository}
/// Repository interface for managing category data within the search feature.
///
/// This abstracts the data source for categories, allowing for different
/// implementations (e.g., Supabase, mock data for testing).
/// {@endtemplate}
abstract class CategoryRepository {
  /// Fetches a list of all available categories.
  ///
  /// Returns a [Future] that completes with either an [AppException]
  /// if an error occurs, or a list of [CategoryModel] on success.
  Future<Either<AppException, List<CategoryModel>>> getCategories();
} 