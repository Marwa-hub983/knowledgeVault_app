// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_document_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PostDocumentResponse _$PostDocumentResponseFromJson(
  Map<String, dynamic> json,
) => _PostDocumentResponse(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String?,
  originalName: json['originalName'] as String?,
  type: json['type'] as String?,
  size: (json['size'] as num?)?.toInt(),
  folder: json['folder'] as String?,
  status: json['status'] as String?,
  error: json['error'],
  pageCount: json['pageCount'],
  chunkCount: (json['chunkCount'] as num?)?.toInt(),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$PostDocumentResponseToJson(
  _PostDocumentResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'originalName': instance.originalName,
  'type': instance.type,
  'size': instance.size,
  'folder': instance.folder,
  'status': instance.status,
  'error': instance.error,
  'pageCount': instance.pageCount,
  'chunkCount': instance.chunkCount,
  'createdAt': instance.createdAt?.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
};
