import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'key_information_section_item_model.g.dart';

/// {@template key_information_section_item_model}
/// Represents a single item within the 'key_information_sections' JSONB array
/// in the `trip_details` table.
///
/// This model is used to structure data like "What's Included", "What to Bring",
/// "Safety Guidelines", etc., for a trip.
/// {@endtemplate}
@immutable
@JsonSerializable()
/// {@template key_information_section_item_model}
/// Represents a single item within the 'key_information_sections' JSONB array
/// in the `trip_details` table.
///
/// This model is used to structure data like "What's Included", "What to Bring",
/// "Safety Guidelines", etc., for a trip.
/// {@endtemplate}
@immutable
@JsonSerializable()
class KeyInformationSectionItemModel extends Equatable {
  /// The title of the information section (e.g., "What's Included").
  @JsonKey(name: 'title')
  final String? title;

  /// The main content of the section, potentially containing HTML for formatting.
  @JsonKey(name: 'content_html')
  final String? contentHtml;

  /// An optional identifier for an icon to be displayed alongside the title.
  /// This could be a Material Icon name, an SVG asset key, etc.
  @JsonKey(name: 'icon_identifier')
  final String? iconIdentifier;

  /// {@macro key_information_section_item_model}
  const KeyInformationSectionItemModel({
    required this.title,
    required this.contentHtml,
    this.iconIdentifier,
  });

  factory KeyInformationSectionItemModel.fromJson(Map<String, dynamic> json) => _$KeyInformationSectionItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$KeyInformationSectionItemModelToJson(this);

  /// Creates a copy of this [KeyInformationSectionItemModel] but with the given fields
  /// replaced with the new values.
  KeyInformationSectionItemModel copyWith({
    String? title,
    String? contentHtml,
    String? iconIdentifier,
    bool allowNullIconIdentifier = false,
  }) {
    return KeyInformationSectionItemModel(
      title: title ?? this.title,
      contentHtml: contentHtml ?? this.contentHtml,
      iconIdentifier: allowNullIconIdentifier 
          ? iconIdentifier 
          : iconIdentifier ?? this.iconIdentifier,
    );
  }
  
  @override
  List<Object?> get props => [title, contentHtml, iconIdentifier];

  @override
  String toString() {
    return 'KeyInformationSectionItemModel(title: $title, contentHtml: $contentHtml, iconIdentifier: $iconIdentifier)';
  }
} 