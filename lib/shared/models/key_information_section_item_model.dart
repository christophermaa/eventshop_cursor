import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// {@template key_information_section_item_model}
/// Represents a single item within the 'key_information_sections' JSONB array
/// in the `trip_details` table.
///
/// This model is used to structure data like "What's Included", "What to Bring",
/// "Safety Guidelines", etc., for a trip.
/// {@endtemplate}
@immutable
class KeyInformationSectionItemModel extends Equatable {
  /// The title of the information section (e.g., "What's Included").
  final String title;

  /// The main content of the section, potentially containing HTML for formatting.
  final String contentHtml;

  /// An optional identifier for an icon to be displayed alongside the title.
  /// This could be a Material Icon name, an SVG asset key, etc.
  final String? iconIdentifier;

  /// {@macro key_information_section_item_model}
  const KeyInformationSectionItemModel({
    required this.title,
    required this.contentHtml,
    this.iconIdentifier,
  });

  /// Creates a [KeyInformationSectionItemModel] from a JSON map.
  factory KeyInformationSectionItemModel.fromJson(Map<String, dynamic> json) {
    return KeyInformationSectionItemModel(
      title: json['title'] as String? ?? '',
      contentHtml: json['content_html'] as String? ?? '',
      iconIdentifier: json['icon_identifier'] as String?,
    );
  }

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