import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Represents a single item within the `key_information_sections` JSONB array
/// stored in the `trip_details` table.
///
/// This model provides a structured way to handle flexible content sections
/// for trip details, such as "What's Included", "What to Bring", etc.
/// For API, AI, MCP Server, and A2A compatibility, the structure of this model
/// (and its corresponding JSON representation) should be clearly documented.
/// Any consumer of an API exposing this data should expect objects with
/// `title` (String, required), `content_html` (String, required), and
/// `icon_identifier` (String, optional).
@immutable
class KeyInformationSectionItemModel extends Equatable {
  /// The title of the information section (e.g., "What's Included").
  final String title;

  /// The detailed content of the section, potentially containing HTML for formatting.
  /// Consumers should be prepared to sanitize or render this HTML appropriately.
  final String contentHtml;

  /// An optional string identifier for an icon associated with this section.
  /// This can be used by the UI to display a relevant icon (e.g., 'check_circle_outline').
  final String? iconIdentifier;

  /// Creates an instance of [KeyInformationSectionItemModel].
  const KeyInformationSectionItemModel({
    required this.title,
    required this.contentHtml,
    this.iconIdentifier,
  });

  /// Creates an instance of [KeyInformationSectionItemModel] from a JSON map.
  ///
  /// This factory constructor is crucial for parsing data retrieved from the
  /// database (Supabase) or other JSON sources.
  /// It ensures that the JSONB array items are correctly mapped to typed objects.
  ///
  /// [json]: A map, typically from `Map<String, dynamic>`, representing an item
  ///         from the `key_information_sections` JSONB array.
  factory KeyInformationSectionItemModel.fromJson(Map<String, dynamic> json) {
    return KeyInformationSectionItemModel(
      title: json['title'] as String? ?? '',
      contentHtml: json['content_html'] as String? ?? '',
      iconIdentifier: json['icon_identifier'] as String?,
    );
  }

  /// Converts this [KeyInformationSectionItemModel] instance to a JSON map.
  ///
  /// This is useful for serialization, especially if these objects need to be sent
  /// back to an API or stored locally.
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content_html': contentHtml,
      if (iconIdentifier != null) 'icon_identifier': iconIdentifier,
    };
  }

  /// Creates a copy of this [KeyInformationSectionItemModel] but with the given fields
  /// replaced with the new values.
  KeyInformationSectionItemModel copyWith({
    String? title,
    String? contentHtml,
    String? iconIdentifier,
  }) {
    return KeyInformationSectionItemModel(
      title: title ?? this.title,
      contentHtml: contentHtml ?? this.contentHtml,
      iconIdentifier: iconIdentifier ?? this.iconIdentifier,
    );
  }

  @override
  List<Object?> get props => [title, contentHtml, iconIdentifier];
} 