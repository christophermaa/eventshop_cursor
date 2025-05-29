// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meeting_point_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeetingPointDetailsModel _$MeetingPointDetailsModelFromJson(
  Map<String, dynamic> json,
) => MeetingPointDetailsModel(
  description: json['description'] as String,
  address: json['address'] as String?,
  coordinates: (json['coordinates'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toDouble()),
  ),
  time: json['time'] as String?,
  instructionsHtml: json['instructionsHtml'] as String?,
);

Map<String, dynamic> _$MeetingPointDetailsModelToJson(
  MeetingPointDetailsModel instance,
) => <String, dynamic>{
  'description': instance.description,
  'address': instance.address,
  'coordinates': instance.coordinates,
  'time': instance.time,
  'instructionsHtml': instance.instructionsHtml,
};
