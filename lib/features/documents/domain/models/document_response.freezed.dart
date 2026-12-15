// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DocumentResponse {

@JsonKey(name: "items") List<Item>? get items;@JsonKey(name: "limit") int? get limit;@JsonKey(name: "offset") int? get offset;
/// Create a copy of DocumentResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentResponseCopyWith<DocumentResponse> get copyWith => _$DocumentResponseCopyWithImpl<DocumentResponse>(this as DocumentResponse, _$identity);

  /// Serializes this DocumentResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DocumentResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentResponse&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DocumentResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.limit,_this.offset);
}

@override
String toString() {
  final _this = this as DocumentResponse;
  return 'DocumentResponse(items: ${_this.items}, limit: ${_this.limit}, offset: ${_this.offset})';
}


}

/// @nodoc
abstract mixin class $DocumentResponseCopyWith<$Res>  {
  factory $DocumentResponseCopyWith(DocumentResponse value, $Res Function(DocumentResponse) _then) = _$DocumentResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "items") List<Item>? items,@JsonKey(name: "limit") int? limit,@JsonKey(name: "offset") int? offset
});




}
/// @nodoc
class _$DocumentResponseCopyWithImpl<$Res>
    implements $DocumentResponseCopyWith<$Res> {
  _$DocumentResponseCopyWithImpl(this._self, this._then);

  final DocumentResponse _self;
  final $Res Function(DocumentResponse) _then;

/// Create a copy of DocumentResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = freezed,Object? limit = freezed,Object? offset = freezed,}) {
  return _then(DocumentResponse(
items: freezed == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Item>?,limit: freezed == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int?,offset: freezed == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentResponse].
extension DocumentResponsePatterns on DocumentResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentResponse value)  $default,){
final _that = this;
switch (_that) {
case _DocumentResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "items")  List<Item>? items, @JsonKey(name: "limit")  int? limit, @JsonKey(name: "offset")  int? offset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentResponse() when $default != null:
return $default(_that.items,_that.limit,_that.offset);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "items")  List<Item>? items, @JsonKey(name: "limit")  int? limit, @JsonKey(name: "offset")  int? offset)  $default,) {final _that = this;
switch (_that) {
case _DocumentResponse():
return $default(_that.items,_that.limit,_that.offset);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "items")  List<Item>? items, @JsonKey(name: "limit")  int? limit, @JsonKey(name: "offset")  int? offset)?  $default,) {final _that = this;
switch (_that) {
case _DocumentResponse() when $default != null:
return $default(_that.items,_that.limit,_that.offset);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DocumentResponse implements DocumentResponse {
  const _DocumentResponse({@JsonKey(name: "items")  List<Item>? items, @JsonKey(name: "limit") this.limit, @JsonKey(name: "offset") this.offset}): _items = items;
  factory _DocumentResponse.fromJson(Map<String, dynamic> json) => _$DocumentResponseFromJson(json);

 final  List<Item>? _items;
@override@JsonKey(name: "items") List<Item>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: "limit") final  int? limit;
@override@JsonKey(name: "offset") final  int? offset;

/// Create a copy of DocumentResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentResponseCopyWith<_DocumentResponse> get copyWith => __$DocumentResponseCopyWithImpl<_DocumentResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentResponse&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),limit,offset);
}

@override
String toString() {
    return 'DocumentResponse(items: $items, limit: $limit, offset: $offset)';
}


}

/// @nodoc
abstract mixin class _$DocumentResponseCopyWith<$Res> implements $DocumentResponseCopyWith<$Res> {
  factory _$DocumentResponseCopyWith(_DocumentResponse value, $Res Function(_DocumentResponse) _then) = __$DocumentResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "items") List<Item>? items,@JsonKey(name: "limit") int? limit,@JsonKey(name: "offset") int? offset
});




}
/// @nodoc
class __$DocumentResponseCopyWithImpl<$Res>
    implements _$DocumentResponseCopyWith<$Res> {
  __$DocumentResponseCopyWithImpl(this._self, this._then);

  final _DocumentResponse _self;
  final $Res Function(_DocumentResponse) _then;

/// Create a copy of DocumentResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = freezed,Object? limit = freezed,Object? offset = freezed,}) {
  return _then(_DocumentResponse(
items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Item>?,limit: freezed == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int?,offset: freezed == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$Item {

@JsonKey(name: "id") int? get id;@JsonKey(name: "title") String? get title;@JsonKey(name: "originalName") String? get originalName;@JsonKey(name: "type") String? get type;@JsonKey(name: "size") int? get size;@JsonKey(name: "folder") dynamic get folder;@JsonKey(name: "status") String? get status;@JsonKey(name: "error") dynamic get error;@JsonKey(name: "pageCount") int? get pageCount;@JsonKey(name: "createdAt") DateTime? get createdAt;@JsonKey(name: "updatedAt") DateTime? get updatedAt;
/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemCopyWith<Item> get copyWith => _$ItemCopyWithImpl<Item>(this as Item, _$identity);

  /// Serializes this Item to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Item;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Item&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.originalName, _this.originalName) || other.originalName == _this.originalName)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.size, _this.size) || other.size == _this.size)&&const DeepCollectionEquality().equals(other.folder, _this.folder)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.error, _this.error)&&(identical(other.pageCount, _this.pageCount) || other.pageCount == _this.pageCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Item;
  return Object.hash(runtimeType,_this.id,_this.title,_this.originalName,_this.type,_this.size,const DeepCollectionEquality().hash(_this.folder),_this.status,const DeepCollectionEquality().hash(_this.error),_this.pageCount,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Item;
  return 'Item(id: ${_this.id}, title: ${_this.title}, originalName: ${_this.originalName}, type: ${_this.type}, size: ${_this.size}, folder: ${_this.folder}, status: ${_this.status}, error: ${_this.error}, pageCount: ${_this.pageCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ItemCopyWith<$Res>  {
  factory $ItemCopyWith(Item value, $Res Function(Item) _then) = _$ItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "id") int? id,@JsonKey(name: "title") String? title,@JsonKey(name: "originalName") String? originalName,@JsonKey(name: "type") String? type,@JsonKey(name: "size") int? size,@JsonKey(name: "folder") dynamic folder,@JsonKey(name: "status") String? status,@JsonKey(name: "error") dynamic error,@JsonKey(name: "pageCount") int? pageCount,@JsonKey(name: "createdAt") DateTime? createdAt,@JsonKey(name: "updatedAt") DateTime? updatedAt
});




}
/// @nodoc
class _$ItemCopyWithImpl<$Res>
    implements $ItemCopyWith<$Res> {
  _$ItemCopyWithImpl(this._self, this._then);

  final Item _self;
  final $Res Function(Item) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = freezed,Object? originalName = freezed,Object? type = freezed,Object? size = freezed,Object? folder = freezed,Object? status = freezed,Object? error = freezed,Object? pageCount = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(Item(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,originalName: freezed == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int?,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as dynamic,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Item].
extension ItemPatterns on Item {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Item value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Item() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Item value)  $default,){
final _that = this;
switch (_that) {
case _Item():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Item value)?  $default,){
final _that = this;
switch (_that) {
case _Item() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "id")  int? id, @JsonKey(name: "title")  String? title, @JsonKey(name: "originalName")  String? originalName, @JsonKey(name: "type")  String? type, @JsonKey(name: "size")  int? size, @JsonKey(name: "folder")  dynamic folder, @JsonKey(name: "status")  String? status, @JsonKey(name: "error")  dynamic error, @JsonKey(name: "pageCount")  int? pageCount, @JsonKey(name: "createdAt")  DateTime? createdAt, @JsonKey(name: "updatedAt")  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Item() when $default != null:
return $default(_that.id,_that.title,_that.originalName,_that.type,_that.size,_that.folder,_that.status,_that.error,_that.pageCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "id")  int? id, @JsonKey(name: "title")  String? title, @JsonKey(name: "originalName")  String? originalName, @JsonKey(name: "type")  String? type, @JsonKey(name: "size")  int? size, @JsonKey(name: "folder")  dynamic folder, @JsonKey(name: "status")  String? status, @JsonKey(name: "error")  dynamic error, @JsonKey(name: "pageCount")  int? pageCount, @JsonKey(name: "createdAt")  DateTime? createdAt, @JsonKey(name: "updatedAt")  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Item():
return $default(_that.id,_that.title,_that.originalName,_that.type,_that.size,_that.folder,_that.status,_that.error,_that.pageCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "id")  int? id, @JsonKey(name: "title")  String? title, @JsonKey(name: "originalName")  String? originalName, @JsonKey(name: "type")  String? type, @JsonKey(name: "size")  int? size, @JsonKey(name: "folder")  dynamic folder, @JsonKey(name: "status")  String? status, @JsonKey(name: "error")  dynamic error, @JsonKey(name: "pageCount")  int? pageCount, @JsonKey(name: "createdAt")  DateTime? createdAt, @JsonKey(name: "updatedAt")  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Item() when $default != null:
return $default(_that.id,_that.title,_that.originalName,_that.type,_that.size,_that.folder,_that.status,_that.error,_that.pageCount,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Item implements Item {
  const _Item({@JsonKey(name: "id") this.id, @JsonKey(name: "title") this.title, @JsonKey(name: "originalName") this.originalName, @JsonKey(name: "type") this.type, @JsonKey(name: "size") this.size, @JsonKey(name: "folder") this.folder, @JsonKey(name: "status") this.status, @JsonKey(name: "error") this.error, @JsonKey(name: "pageCount") this.pageCount, @JsonKey(name: "createdAt") this.createdAt, @JsonKey(name: "updatedAt") this.updatedAt});
  factory _Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);

@override@JsonKey(name: "id") final  int? id;
@override@JsonKey(name: "title") final  String? title;
@override@JsonKey(name: "originalName") final  String? originalName;
@override@JsonKey(name: "type") final  String? type;
@override@JsonKey(name: "size") final  int? size;
@override@JsonKey(name: "folder") final  dynamic folder;
@override@JsonKey(name: "status") final  String? status;
@override@JsonKey(name: "error") final  dynamic error;
@override@JsonKey(name: "pageCount") final  int? pageCount;
@override@JsonKey(name: "createdAt") final  DateTime? createdAt;
@override@JsonKey(name: "updatedAt") final  DateTime? updatedAt;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemCopyWith<_Item> get copyWith => __$ItemCopyWithImpl<_Item>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Item&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.originalName, originalName) || other.originalName == originalName)&&(identical(other.type, type) || other.type == type)&&(identical(other.size, size) || other.size == size)&&const DeepCollectionEquality().equals(other.folder, folder)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,originalName,type,size,const DeepCollectionEquality().hash(folder),status,const DeepCollectionEquality().hash(error),pageCount,createdAt,updatedAt);
}

@override
String toString() {
    return 'Item(id: $id, title: $title, originalName: $originalName, type: $type, size: $size, folder: $folder, status: $status, error: $error, pageCount: $pageCount, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ItemCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory _$ItemCopyWith(_Item value, $Res Function(_Item) _then) = __$ItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "id") int? id,@JsonKey(name: "title") String? title,@JsonKey(name: "originalName") String? originalName,@JsonKey(name: "type") String? type,@JsonKey(name: "size") int? size,@JsonKey(name: "folder") dynamic folder,@JsonKey(name: "status") String? status,@JsonKey(name: "error") dynamic error,@JsonKey(name: "pageCount") int? pageCount,@JsonKey(name: "createdAt") DateTime? createdAt,@JsonKey(name: "updatedAt") DateTime? updatedAt
});




}
/// @nodoc
class __$ItemCopyWithImpl<$Res>
    implements _$ItemCopyWith<$Res> {
  __$ItemCopyWithImpl(this._self, this._then);

  final _Item _self;
  final $Res Function(_Item) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = freezed,Object? originalName = freezed,Object? type = freezed,Object? size = freezed,Object? folder = freezed,Object? status = freezed,Object? error = freezed,Object? pageCount = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_Item(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,originalName: freezed == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int?,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as dynamic,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
