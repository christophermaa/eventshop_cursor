import 'package:equatable/equatable.dart';

/// {@template category_model}
/// Represents an event category.
///
/// Categories help in classifying and discovering events.
/// They can be hierarchical, with a category having a [parentCategoryId]
/// and a list of [children] categories.
/// {@endtemplate}
class CategoryModel extends Equatable {
  /// {@macro category_model}
  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    this.parentCategoryId,
    this.children = const [],
  });

  /// The unique identifier of the category.
  final String id;

  /// The display name of the category.
  final String name;

  /// The URL-friendly slug for the category.
  final String slug;

  /// An optional URL to an image representing the category.
  final String? imageUrl;

  /// The ID of the parent category, if this is a sub-category.
  final String? parentCategoryId;

  /// A list of child categories, if this is a parent category.
  /// This is typically populated by the repository or BLoC after fetching.
  final List<CategoryModel> children;

  /// Creates a [CategoryModel] from a JSON object.
  ///
  /// Useful for parsing data received from Supabase or other APIs.
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      imageUrl: json['image_url'] as String?,
      parentCategoryId: json['parent_category_id'] as String?,
    );
  }

  /// Creates a copy of this [CategoryModel] but with the given fields
  /// replaced with the new values.
  CategoryModel copyWith({
    String? id,
    String? name,
    String? slug,
    String? imageUrl,
    String? parentCategoryId,
    List<CategoryModel>? children,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      imageUrl: imageUrl ?? this.imageUrl,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      children: children ?? this.children,
    );
  }

  @override
  List<Object?> get props => [id, name, slug, imageUrl, parentCategoryId, children];
} 