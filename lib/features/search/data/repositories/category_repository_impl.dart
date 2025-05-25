import 'package:dartz/dartz.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/features/search/data/models/category_model.dart';
import 'package:eventshop_cursor/features/search/data/repositories/category_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// {@template category_repository_impl}
/// Supabase implementation of the [CategoryRepository] for the search feature.
///
/// Fetches category data from the Supabase 'categories' table.
/// {@endtemplate}
class CategoryRepositoryImpl implements CategoryRepository {
  /// {@macro category_repository_impl}
  const CategoryRepositoryImpl(this._supabaseClient);

  final SupabaseClient _supabaseClient;

  @override
  Future<Either<AppException, List<CategoryModel>>> getCategories() async {
    try {
      final List<dynamic> response = await _supabaseClient
          .from('categories')
          .select('id, name, slug, image_url, parent_category_id')
          .order('display_order', ascending: true)
          .order('name', ascending: true);

      // If the query executes without throwing PostgrestException but returns an unexpected type,
      // though this is less common with .select() which should return List<Map<String, dynamic>> or throw.
      // The type cast `as List<dynamic>` above or a more specific List<Map<String, dynamic>> would also fail earlier if types mismatch.

      if (response.isEmpty) {
        return const Right([]);
      }

      // Ensure all items in the list are of the expected Map type before parsing
      final categories = response
          .whereType<Map<String, dynamic>>() // Filter out any non-map items, if any
          .map((categoryJson) => CategoryModel.fromJson(categoryJson))
          .toList();

      return Right(categories);
    } on PostgrestException catch (e, stackTrace) {
      return Left(
        DatabaseException(
          'Failed to fetch categories: ${e.message} (Code: ${e.code})',
          stackTrace,
        ),
      );
    } catch (e, stackTrace) {
      return Left(
        AppException(
          'An unexpected error occurred while fetching categories: ${e.toString()}',
          null, // No specific prefix for this generic catch
          stackTrace,
        ),
      );
    }
  }
} 