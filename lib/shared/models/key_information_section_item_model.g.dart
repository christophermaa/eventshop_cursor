// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'key_information_section_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

KeyInformationSectionItemModel _$KeyInformationSectionItemModelFromJson(
  Map<String, dynamic> json,
) => KeyInformationSectionItemModel(
  title: json['title'] as String?,
  contentHtml: json['content_html'] as String?,
  iconIdentifier: json['icon_identifier'] as String?,
);

Map<String, dynamic> _$KeyInformationSectionItemModelToJson(
  KeyInformationSectionItemModel instance,
) => <String, dynamic>{
  'title': instance.title,
  'content_html': instance.contentHtml,
  'icon_identifier': instance.iconIdentifier,
};
