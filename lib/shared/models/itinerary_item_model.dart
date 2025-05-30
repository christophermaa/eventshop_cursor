import 'package:equatable/equatable.dart';
import 'package:html/parser.dart' show parse;
import 'package:eventshop_cursor/shared/models/enum/itinerary_item_type_enum.dart';

/// Model for a single itinerary item.
class ItineraryItemModel extends Equatable {
  final String id;
  final String eventId;
  final int? dayNumber;
  final String? startTime; // Store as string ("HH:mm:ss") from DB
  final String? endTime;   // Store as string ("HH:mm:ss") from DB
  final int? durationMinutes;
  final String title;
  final String? descriptionHtml;
  final String? locationName;
  final String? locationAddress;
  final Map<String, dynamic>? locationCoordinates;
  final ItineraryItemTypeEnum itemType;
  final bool isOptional;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? supplierInfoJson;

  const ItineraryItemModel({
    required this.id,
    required this.eventId,
    this.dayNumber,
    this.startTime,
    this.endTime,
    this.durationMinutes,
    required this.title,
    this.descriptionHtml,
    this.locationName,
    this.locationAddress,
    this.locationCoordinates,
    required this.itemType,
    required this.isOptional,
    required this.displayOrder,
    required this.createdAt,
    required this.updatedAt,
    this.supplierInfoJson,
  });

  /// Helper: Convert HTML description to plain text
  String get descriptionPlainText {
    if (descriptionHtml == null) return '';
    return parse(descriptionHtml!).body?.text ?? '';
  }

  factory ItineraryItemModel.fromJson(Map<String, dynamic> json) {
    return ItineraryItemModel(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      dayNumber: json['day_number'] as int?,
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      durationMinutes: json['duration_minutes'] as int?,
      title: json['title'] ?? '',
      descriptionHtml: json['description_html'],
      locationName: json['location_name'],
      locationAddress: json['location_address'],
      locationCoordinates: json['location_coordinates'] as Map<String, dynamic>?,
      itemType: const ItineraryItemTypeEnumConverter().fromJson(json['item_type'] as String? ?? 'unknown'),
      isOptional: json['is_optional'] ?? false,
      displayOrder: json['display_order'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      supplierInfoJson: json['supplier_info_json'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'event_id': eventId,
    'day_number': dayNumber,
    'start_time': startTime,
    'end_time': endTime,
    'duration_minutes': durationMinutes,
    'title': title,
    'description_html': descriptionHtml,
    'location_name': locationName,
    'location_address': locationAddress,
    'location_coordinates': locationCoordinates,
    'item_type': const ItineraryItemTypeEnumConverter().toJson(itemType),
    'is_optional': isOptional,
    'display_order': displayOrder,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'supplier_info_json': supplierInfoJson,
  };

  @override
  List<Object?> get props => [
    id,
    eventId,
    dayNumber,
    startTime,
    endTime,
    durationMinutes,
    title,
    descriptionHtml,
    locationName,
    locationAddress,
    locationCoordinates,
    itemType,
    isOptional,
    displayOrder,
    createdAt,
    updatedAt,
    supplierInfoJson,
  ];
}
