// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DocumentResponse _$DocumentResponseFromJson(Map<String, dynamic> json) =>
    _DocumentResponse(
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => Item.fromJson(e as Map<String, dynamic>))
          .toList(),
      limit: (json['limit'] as num?)?.toInt(),
      offset: (json['offset'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DocumentResponseToJson(_DocumentResponse instance) =>
    <String, dynamic>{
      'items': instance.items,
      'limit': instance.limit,
      'offset': instance.offset,
    };

_Item _$ItemFromJson(Map<String, dynamic> json) => _Item(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String?,
  originalName: json['originalName'] as String?,
  type: json['type'] as String?,
  size: (json['size'] as num?)?.toInt(),
  folder: json['folder'],
  status: json['status'] as String?,
  error: json['error'],
  pageCount: (json['pageCount'] as num?)?.toInt(),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ItemToJson(_Item instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'originalName': instance.originalName,
  'type': instance.type,
  'size': instance.size,
  'folder': instance.folder,
  'status': instance.status,
  'error': instance.error,
  'pageCount': instance.pageCount,
  'createdAt': instance.createdAt?.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
};
