// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'post_document_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PostDocumentResponse {

@JsonKey(name: "id") int? get id;@JsonKey(name: "title") String? get title;@JsonKey(name: "originalName") String? get originalName;@JsonKey(name: "type") String? get type;@JsonKey(name: "size") int? get size;@JsonKey(name: "folder") String? get folder;@JsonKey(name: "status") String? get status;@JsonKey(name: "error") dynamic get error;@JsonKey(name: "pageCount") dynamic get pageCount;@JsonKey(name: "chunkCount") int? get chunkCount;@JsonKey(name: "createdAt") DateTime? get createdAt;@JsonKey(name: "updatedAt") DateTime? get updatedAt;
/// Create a copy of PostDocumentResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PostDocumentResponseCopyWith<PostDocumentResponse> get copyWith => _$PostDocumentResponseCopyWithImpl<PostDocumentResponse>(this as PostDocumentResponse, _$identity);

  /// Serializes this PostDocumentResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PostDocumentResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PostDocumentResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.originalName, _this.originalName) || other.originalName == _this.originalName)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.folder, _this.folder) || other.folder == _this.folder)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.error, _this.error)&&const DeepCollectionEquality().equals(other.pageCount, _this.pageCount)&&(identical(other.chunkCount, _this.chunkCount) || other.chunkCount == _this.chunkCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PostDocumentResponse;
  return Object.hash(runtimeType,_this.id,_this.title,_this.originalName,_this.type,_this.size,_this.folder,_this.status,const DeepCollectionEquality().hash(_this.error),const DeepCollectionEquality().hash(_this.pageCount),_this.chunkCount,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as PostDocumentResponse;
  return 'PostDocumentResponse(id: ${_this.id}, title: ${_this.title}, originalName: ${_this.originalName}, type: ${_this.type}, size: ${_this.size}, folder: ${_this.folder}, status: ${_this.status}, error: ${_this.error}, pageCount: ${_this.pageCount}, chunkCount: ${_this.chunkCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PostDocumentResponseCopyWith<$Res>  {
  factory $PostDocumentResponseCopyWith(PostDocumentResponse value, $Res Function(PostDocumentResponse) _then) = _$PostDocumentResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "id") int? id,@JsonKey(name: "title") String? title,@JsonKey(name: "originalName") String? originalName,@JsonKey(name: "type") String? type,@JsonKey(name: "size") int? size,@JsonKey(name: "folder") String? folder,@JsonKey(name: "status") String? status,@JsonKey(name: "error") dynamic error,@JsonKey(name: "pageCount") dynamic pageCount,@JsonKey(name: "chunkCount") int? chunkCount,@JsonKey(name: "createdAt") DateTime? createdAt,@JsonKey(name: "updatedAt") DateTime? updatedAt
});




}
/// @nodoc
class _$PostDocumentResponseCopyWithImpl<$Res>
    implements $PostDocumentResponseCopyWith<$Res> {
  _$PostDocumentResponseCopyWithImpl(this._self, this._then);

  final PostDocumentResponse _self;
  final $Res Function(PostDocumentResponse) _then;

/// Create a copy of PostDocumentResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = freezed,Object? originalName = freezed,Object? type = freezed,Object? size = freezed,Object? folder = freezed,Object? status = freezed,Object? error = freezed,Object? pageCount = freezed,Object? chunkCount = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(PostDocumentResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,originalName: freezed == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int?,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as dynamic,chunkCount: freezed == chunkCount ? _self.chunkCount : chunkCount // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PostDocumentResponse].
extension PostDocumentResponsePatterns on PostDocumentResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PostDocumentResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PostDocumentResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PostDocumentResponse value)  $default,){
final _that = this;
switch (_that) {
case _PostDocumentResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PostDocumentResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PostDocumentResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "id")  int? id, @JsonKey(name: "title")  String? title, @JsonKey(name: "originalName")  String? originalName, @JsonKey(name: "type")  String? type, @JsonKey(name: "size")  int? size, @JsonKey(name: "folder")  String? folder, @JsonKey(name: "status")  String? status, @JsonKey(name: "error")  dynamic error, @JsonKey(name: "pageCount")  dynamic pageCount, @JsonKey(name: "chunkCount")  int? chunkCount, @JsonKey(name: "createdAt")  DateTime? createdAt, @JsonKey(name: "updatedAt")  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PostDocumentResponse() when $default != null:
return $default(_that.id,_that.title,_that.originalName,_that.type,_that.size,_that.folder,_that.status,_that.error,_that.pageCount,_that.chunkCount,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "id")  int? id, @JsonKey(name: "title")  String? title, @JsonKey(name: "originalName")  String? originalName, @JsonKey(name: "type")  String? type, @JsonKey(name: "size")  int? size, @JsonKey(name: "folder")  String? folder, @JsonKey(name: "status")  String? status, @JsonKey(name: "error")  dynamic error, @JsonKey(name: "pageCount")  dynamic pageCount, @JsonKey(name: "chunkCount")  int? chunkCount, @JsonKey(name: "createdAt")  DateTime? createdAt, @JsonKey(name: "updatedAt")  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PostDocumentResponse():
return $default(_that.id,_that.title,_that.originalName,_that.type,_that.size,_that.folder,_that.status,_that.error,_that.pageCount,_that.chunkCount,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "id")  int? id, @JsonKey(name: "title")  String? title, @JsonKey(name: "originalName")  String? originalName, @JsonKey(name: "type")  String? type, @JsonKey(name: "size")  int? size, @JsonKey(name: "folder")  String? folder, @JsonKey(name: "status")  String? status, @JsonKey(name: "error")  dynamic error, @JsonKey(name: "pageCount")  dynamic pageCount, @JsonKey(name: "chunkCount")  int? chunkCount, @JsonKey(name: "createdAt")  DateTime? createdAt, @JsonKey(name: "updatedAt")  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PostDocumentResponse() when $default != null:
return $default(_that.id,_that.title,_that.originalName,_that.type,_that.size,_that.folder,_that.status,_that.error,_that.pageCount,_that.chunkCount,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PostDocumentResponse implements PostDocumentResponse {
  const _PostDocumentResponse({@JsonKey(name: "id") this.id, @JsonKey(name: "title") this.title, @JsonKey(name: "originalName") this.originalName, @JsonKey(name: "type") this.type, @JsonKey(name: "size") this.size, @JsonKey(name: "folder") this.folder, @JsonKey(name: "status") this.status, @JsonKey(name: "error") this.error, @JsonKey(name: "pageCount") this.pageCount, @JsonKey(name: "chunkCount") this.chunkCount, @JsonKey(name: "createdAt") this.createdAt, @JsonKey(name: "updatedAt") this.updatedAt});
  factory _PostDocumentResponse.fromJson(Map<String, dynamic> json) => _$PostDocumentResponseFromJson(json);

@override@JsonKey(name: "id") final  int? id;
@override@JsonKey(name: "title") final  String? title;
@override@JsonKey(name: "originalName") final  String? originalName;
@override@JsonKey(name: "type") final  String? type;
@override@JsonKey(name: "size") final  int? size;
@override@JsonKey(name: "folder") final  String? folder;
@override@JsonKey(name: "status") final  String? status;
@override@JsonKey(name: "error") final  dynamic error;
@override@JsonKey(name: "pageCount") final  dynamic pageCount;
@override@JsonKey(name: "chunkCount") final  int? chunkCount;
@override@JsonKey(name: "createdAt") final  DateTime? createdAt;
@override@JsonKey(name: "updatedAt") final  DateTime? updatedAt;

/// Create a copy of PostDocumentResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PostDocumentResponseCopyWith<_PostDocumentResponse> get copyWith => __$PostDocumentResponseCopyWithImpl<_PostDocumentResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PostDocumentResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PostDocumentResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.originalName, originalName) || other.originalName == originalName)&&(identical(other.type, type) || other.type == type)&&(identical(other.size, size) || other.size == size)&&(identical(other.folder, folder) || other.folder == folder)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.error, error)&&const DeepCollectionEquality().equals(other.pageCount, pageCount)&&(identical(other.chunkCount, chunkCount) || other.chunkCount == chunkCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,originalName,type,size,folder,status,const DeepCollectionEquality().hash(error),const DeepCollectionEquality().hash(pageCount),chunkCount,createdAt,updatedAt);
}

@override
String toString() {
    return 'PostDocumentResponse(id: $id, title: $title, originalName: $originalName, type: $type, size: $size, folder: $folder, status: $status, error: $error, pageCount: $pageCount, chunkCount: $chunkCount, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PostDocumentResponseCopyWith<$Res> implements $PostDocumentResponseCopyWith<$Res> {
  factory _$PostDocumentResponseCopyWith(_PostDocumentResponse value, $Res Function(_PostDocumentResponse) _then) = __$PostDocumentResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "id") int? id,@JsonKey(name: "title") String? title,@JsonKey(name: "originalName") String? originalName,@JsonKey(name: "type") String? type,@JsonKey(name: "size") int? size,@JsonKey(name: "folder") String? folder,@JsonKey(name: "status") String? status,@JsonKey(name: "error") dynamic error,@JsonKey(name: "pageCount") dynamic pageCount,@JsonKey(name: "chunkCount") int? chunkCount,@JsonKey(name: "createdAt") DateTime? createdAt,@JsonKey(name: "updatedAt") DateTime? updatedAt
});




}
/// @nodoc
class __$PostDocumentResponseCopyWithImpl<$Res>
    implements _$PostDocumentResponseCopyWith<$Res> {
  __$PostDocumentResponseCopyWithImpl(this._self, this._then);

  final _PostDocumentResponse _self;
  final $Res Function(_PostDocumentResponse) _then;

/// Create a copy of PostDocumentResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = freezed,Object? originalName = freezed,Object? type = freezed,Object? size = freezed,Object? folder = freezed,Object? status = freezed,Object? error = freezed,Object? pageCount = freezed,Object? chunkCount = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_PostDocumentResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,originalName: freezed == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int?,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as dynamic,chunkCount: freezed == chunkCount ? _self.chunkCount : chunkCount // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
