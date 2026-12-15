import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:convert';

part 'post_document_response.freezed.dart';
part 'post_document_response.g.dart';

@freezed
abstract class PostDocumentResponse with _$PostDocumentResponse {
    const factory PostDocumentResponse({
        @JsonKey(name: "id")
        int? id,
        @JsonKey(name: "title")
        String? title,
        @JsonKey(name: "originalName")
        String? originalName,
        @JsonKey(name: "type")
        String? type,
        @JsonKey(name: "size")
        int? size,
        @JsonKey(name: "folder")
        String? folder,
        @JsonKey(name: "status")
        String? status,
        @JsonKey(name: "error")
        dynamic error,
        @JsonKey(name: "pageCount")
        dynamic pageCount,
        @JsonKey(name: "chunkCount")
        int? chunkCount,
        @JsonKey(name: "createdAt")
        DateTime? createdAt,
        @JsonKey(name: "updatedAt")
        DateTime? updatedAt,
    }) = _PostDocumentResponse;

    factory PostDocumentResponse.fromJson(Map<String, dynamic> json) => _$PostDocumentResponseFromJson(json);
}
