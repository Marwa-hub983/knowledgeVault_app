import 'package:freezed_annotation/freezed_annotation.dart';


part 'document_response.freezed.dart';
part 'document_response.g.dart';

@freezed
abstract class DocumentResponse with _$DocumentResponse {
    const factory DocumentResponse({
        @JsonKey(name: "items")
        List<Item>? items,
        @JsonKey(name: "limit")
        int? limit,
        @JsonKey(name: "offset")
        int? offset,
    }) = _DocumentResponse;

    factory DocumentResponse.fromJson(Map<String, dynamic> json) => _$DocumentResponseFromJson(json);
}

@freezed
abstract class Item with _$Item {
    const factory Item({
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
        dynamic folder,
        @JsonKey(name: "status")
        String? status,
        @JsonKey(name: "error")
        dynamic error,
        @JsonKey(name: "pageCount")
        int? pageCount,
        @JsonKey(name: "createdAt")
        DateTime? createdAt,
        @JsonKey(name: "updatedAt")
        DateTime? updatedAt,
    }) = _Item;

    factory Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);
}
