// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookingInboxRow {

 String get id;@JsonKey(name: 'type_id') String get typeId;@JsonKey(name: 'type_name') String get typeName;@JsonKey(name: 'branch_id') String get branchId;@JsonKey(name: 'branch_name') String get branchName;/// Null when the booking is not tied to one outlet of the branch.
@JsonKey(name: 'outlet_id') String? get outletId;@JsonKey(name: 'outlet_name') String? get outletName;/// A status this build does not know reads as `null`.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) BookingStatus? get status;@JsonKey(name: 'auto_confirmed') bool get autoConfirmed;/// As the visitor typed them.
 String get name; String get phone; String? get note;@JsonKey(name: 'staff_name') String? get staffName;/// False: the visitor did not pick, the server assigned the staff.
@JsonKey(name: 'staff_chosen') bool get staffChosen;/// `YYYY-MM-DD`, and `HH:MM` below, all in [timezone].
 String get date; String get start; String? get end;/// The zone in effect for the branch.
 String get timezone;@JsonKey(name: 'created_at') String get createdAt;/// The waiting booking's start has passed.
 bool get overdue;/// The cashier signed in may confirm or reject it.
@JsonKey(name: 'can_answer') bool get canAnswer;
/// Create a copy of BookingInboxRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingInboxRowCopyWith<BookingInboxRow> get copyWith => _$BookingInboxRowCopyWithImpl<BookingInboxRow>(this as BookingInboxRow, _$identity);

  /// Serializes this BookingInboxRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookingInboxRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingInboxRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.typeId, _this.typeId) || other.typeId == _this.typeId)&&(identical(other.typeName, _this.typeName) || other.typeName == _this.typeName)&&(identical(other.branchId, _this.branchId) || other.branchId == _this.branchId)&&(identical(other.branchName, _this.branchName) || other.branchName == _this.branchName)&&(identical(other.outletId, _this.outletId) || other.outletId == _this.outletId)&&(identical(other.outletName, _this.outletName) || other.outletName == _this.outletName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.autoConfirmed, _this.autoConfirmed) || other.autoConfirmed == _this.autoConfirmed)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.staffName, _this.staffName) || other.staffName == _this.staffName)&&(identical(other.staffChosen, _this.staffChosen) || other.staffChosen == _this.staffChosen)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.overdue, _this.overdue) || other.overdue == _this.overdue)&&(identical(other.canAnswer, _this.canAnswer) || other.canAnswer == _this.canAnswer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookingInboxRow;
  return Object.hashAll([runtimeType,_this.id,_this.typeId,_this.typeName,_this.branchId,_this.branchName,_this.outletId,_this.outletName,_this.status,_this.autoConfirmed,_this.name,_this.phone,_this.note,_this.staffName,_this.staffChosen,_this.date,_this.start,_this.end,_this.timezone,_this.createdAt,_this.overdue,_this.canAnswer]);
}

@override
String toString() {
  final _this = this as BookingInboxRow;
  return 'BookingInboxRow(id: ${_this.id}, typeId: ${_this.typeId}, typeName: ${_this.typeName}, branchId: ${_this.branchId}, branchName: ${_this.branchName}, outletId: ${_this.outletId}, outletName: ${_this.outletName}, status: ${_this.status}, autoConfirmed: ${_this.autoConfirmed}, name: ${_this.name}, phone: ${_this.phone}, note: ${_this.note}, staffName: ${_this.staffName}, staffChosen: ${_this.staffChosen}, date: ${_this.date}, start: ${_this.start}, end: ${_this.end}, timezone: ${_this.timezone}, createdAt: ${_this.createdAt}, overdue: ${_this.overdue}, canAnswer: ${_this.canAnswer})';
}


}

/// @nodoc
abstract mixin class $BookingInboxRowCopyWith<$Res>  {
  factory $BookingInboxRowCopyWith(BookingInboxRow value, $Res Function(BookingInboxRow) _then) = _$BookingInboxRowCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'type_id') String typeId,@JsonKey(name: 'type_name') String typeName,@JsonKey(name: 'branch_id') String branchId,@JsonKey(name: 'branch_name') String branchName,@JsonKey(name: 'outlet_id') String? outletId,@JsonKey(name: 'outlet_name') String? outletName,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) BookingStatus? status,@JsonKey(name: 'auto_confirmed') bool autoConfirmed, String name, String phone, String? note,@JsonKey(name: 'staff_name') String? staffName,@JsonKey(name: 'staff_chosen') bool staffChosen, String date, String start, String? end, String timezone,@JsonKey(name: 'created_at') String createdAt, bool overdue,@JsonKey(name: 'can_answer') bool canAnswer
});




}
/// @nodoc
class _$BookingInboxRowCopyWithImpl<$Res>
    implements $BookingInboxRowCopyWith<$Res> {
  _$BookingInboxRowCopyWithImpl(this._self, this._then);

  final BookingInboxRow _self;
  final $Res Function(BookingInboxRow) _then;

/// Create a copy of BookingInboxRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? typeId = null,Object? typeName = null,Object? branchId = null,Object? branchName = null,Object? outletId = freezed,Object? outletName = freezed,Object? status = freezed,Object? autoConfirmed = null,Object? name = null,Object? phone = null,Object? note = freezed,Object? staffName = freezed,Object? staffChosen = null,Object? date = null,Object? start = null,Object? end = freezed,Object? timezone = null,Object? createdAt = null,Object? overdue = null,Object? canAnswer = null,}) {
  return _then(BookingInboxRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,typeId: null == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as String,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,branchId: null == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String,branchName: null == branchName ? _self.branchName : branchName // ignore: cast_nullable_to_non_nullable
as String,outletId: freezed == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String?,outletName: freezed == outletName ? _self.outletName : outletName // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus?,autoConfirmed: null == autoConfirmed ? _self.autoConfirmed : autoConfirmed // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,staffName: freezed == staffName ? _self.staffName : staffName // ignore: cast_nullable_to_non_nullable
as String?,staffChosen: null == staffChosen ? _self.staffChosen : staffChosen // ignore: cast_nullable_to_non_nullable
as bool,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as bool,canAnswer: null == canAnswer ? _self.canAnswer : canAnswer // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingInboxRow].
extension BookingInboxRowPatterns on BookingInboxRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingInboxRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingInboxRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingInboxRow value)  $default,){
final _that = this;
switch (_that) {
case _BookingInboxRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingInboxRow value)?  $default,){
final _that = this;
switch (_that) {
case _BookingInboxRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'type_id')  String typeId, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'branch_name')  String branchName, @JsonKey(name: 'outlet_id')  String? outletId, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  BookingStatus? status, @JsonKey(name: 'auto_confirmed')  bool autoConfirmed,  String name,  String phone,  String? note, @JsonKey(name: 'staff_name')  String? staffName, @JsonKey(name: 'staff_chosen')  bool staffChosen,  String date,  String start,  String? end,  String timezone, @JsonKey(name: 'created_at')  String createdAt,  bool overdue, @JsonKey(name: 'can_answer')  bool canAnswer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingInboxRow() when $default != null:
return $default(_that.id,_that.typeId,_that.typeName,_that.branchId,_that.branchName,_that.outletId,_that.outletName,_that.status,_that.autoConfirmed,_that.name,_that.phone,_that.note,_that.staffName,_that.staffChosen,_that.date,_that.start,_that.end,_that.timezone,_that.createdAt,_that.overdue,_that.canAnswer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'type_id')  String typeId, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'branch_name')  String branchName, @JsonKey(name: 'outlet_id')  String? outletId, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  BookingStatus? status, @JsonKey(name: 'auto_confirmed')  bool autoConfirmed,  String name,  String phone,  String? note, @JsonKey(name: 'staff_name')  String? staffName, @JsonKey(name: 'staff_chosen')  bool staffChosen,  String date,  String start,  String? end,  String timezone, @JsonKey(name: 'created_at')  String createdAt,  bool overdue, @JsonKey(name: 'can_answer')  bool canAnswer)  $default,) {final _that = this;
switch (_that) {
case _BookingInboxRow():
return $default(_that.id,_that.typeId,_that.typeName,_that.branchId,_that.branchName,_that.outletId,_that.outletName,_that.status,_that.autoConfirmed,_that.name,_that.phone,_that.note,_that.staffName,_that.staffChosen,_that.date,_that.start,_that.end,_that.timezone,_that.createdAt,_that.overdue,_that.canAnswer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'type_id')  String typeId, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'branch_name')  String branchName, @JsonKey(name: 'outlet_id')  String? outletId, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  BookingStatus? status, @JsonKey(name: 'auto_confirmed')  bool autoConfirmed,  String name,  String phone,  String? note, @JsonKey(name: 'staff_name')  String? staffName, @JsonKey(name: 'staff_chosen')  bool staffChosen,  String date,  String start,  String? end,  String timezone, @JsonKey(name: 'created_at')  String createdAt,  bool overdue, @JsonKey(name: 'can_answer')  bool canAnswer)?  $default,) {final _that = this;
switch (_that) {
case _BookingInboxRow() when $default != null:
return $default(_that.id,_that.typeId,_that.typeName,_that.branchId,_that.branchName,_that.outletId,_that.outletName,_that.status,_that.autoConfirmed,_that.name,_that.phone,_that.note,_that.staffName,_that.staffChosen,_that.date,_that.start,_that.end,_that.timezone,_that.createdAt,_that.overdue,_that.canAnswer);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookingInboxRow extends BookingInboxRow {
  const _BookingInboxRow({required this.id, @JsonKey(name: 'type_id') required this.typeId, @JsonKey(name: 'type_name') required this.typeName, @JsonKey(name: 'branch_id') required this.branchId, @JsonKey(name: 'branch_name') required this.branchName, @JsonKey(name: 'outlet_id') this.outletId, @JsonKey(name: 'outlet_name') this.outletName, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.status, @JsonKey(name: 'auto_confirmed') this.autoConfirmed = false, this.name = '', this.phone = '', this.note, @JsonKey(name: 'staff_name') this.staffName, @JsonKey(name: 'staff_chosen') this.staffChosen = false, required this.date, required this.start, this.end, this.timezone = '', @JsonKey(name: 'created_at') this.createdAt = '', this.overdue = false, @JsonKey(name: 'can_answer') this.canAnswer = false}): super._();
  factory _BookingInboxRow.fromJson(Map<String, dynamic> json) => _$BookingInboxRowFromJson(json);

@override final  String id;
@override@JsonKey(name: 'type_id') final  String typeId;
@override@JsonKey(name: 'type_name') final  String typeName;
@override@JsonKey(name: 'branch_id') final  String branchId;
@override@JsonKey(name: 'branch_name') final  String branchName;
/// Null when the booking is not tied to one outlet of the branch.
@override@JsonKey(name: 'outlet_id') final  String? outletId;
@override@JsonKey(name: 'outlet_name') final  String? outletName;
/// A status this build does not know reads as `null`.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  BookingStatus? status;
@override@JsonKey(name: 'auto_confirmed') final  bool autoConfirmed;
/// As the visitor typed them.
@override@JsonKey() final  String name;
@override@JsonKey() final  String phone;
@override final  String? note;
@override@JsonKey(name: 'staff_name') final  String? staffName;
/// False: the visitor did not pick, the server assigned the staff.
@override@JsonKey(name: 'staff_chosen') final  bool staffChosen;
/// `YYYY-MM-DD`, and `HH:MM` below, all in [timezone].
@override final  String date;
@override final  String start;
@override final  String? end;
/// The zone in effect for the branch.
@override@JsonKey() final  String timezone;
@override@JsonKey(name: 'created_at') final  String createdAt;
/// The waiting booking's start has passed.
@override@JsonKey() final  bool overdue;
/// The cashier signed in may confirm or reject it.
@override@JsonKey(name: 'can_answer') final  bool canAnswer;

/// Create a copy of BookingInboxRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingInboxRowCopyWith<_BookingInboxRow> get copyWith => __$BookingInboxRowCopyWithImpl<_BookingInboxRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingInboxRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingInboxRow&&(identical(other.id, id) || other.id == id)&&(identical(other.typeId, typeId) || other.typeId == typeId)&&(identical(other.typeName, typeName) || other.typeName == typeName)&&(identical(other.branchId, branchId) || other.branchId == branchId)&&(identical(other.branchName, branchName) || other.branchName == branchName)&&(identical(other.outletId, outletId) || other.outletId == outletId)&&(identical(other.outletName, outletName) || other.outletName == outletName)&&(identical(other.status, status) || other.status == status)&&(identical(other.autoConfirmed, autoConfirmed) || other.autoConfirmed == autoConfirmed)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.note, note) || other.note == note)&&(identical(other.staffName, staffName) || other.staffName == staffName)&&(identical(other.staffChosen, staffChosen) || other.staffChosen == staffChosen)&&(identical(other.date, date) || other.date == date)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.overdue, overdue) || other.overdue == overdue)&&(identical(other.canAnswer, canAnswer) || other.canAnswer == canAnswer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,typeId,typeName,branchId,branchName,outletId,outletName,status,autoConfirmed,name,phone,note,staffName,staffChosen,date,start,end,timezone,createdAt,overdue,canAnswer]);
}

@override
String toString() {
    return 'BookingInboxRow(id: $id, typeId: $typeId, typeName: $typeName, branchId: $branchId, branchName: $branchName, outletId: $outletId, outletName: $outletName, status: $status, autoConfirmed: $autoConfirmed, name: $name, phone: $phone, note: $note, staffName: $staffName, staffChosen: $staffChosen, date: $date, start: $start, end: $end, timezone: $timezone, createdAt: $createdAt, overdue: $overdue, canAnswer: $canAnswer)';
}


}

/// @nodoc
abstract mixin class _$BookingInboxRowCopyWith<$Res> implements $BookingInboxRowCopyWith<$Res> {
  factory _$BookingInboxRowCopyWith(_BookingInboxRow value, $Res Function(_BookingInboxRow) _then) = __$BookingInboxRowCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'type_id') String typeId,@JsonKey(name: 'type_name') String typeName,@JsonKey(name: 'branch_id') String branchId,@JsonKey(name: 'branch_name') String branchName,@JsonKey(name: 'outlet_id') String? outletId,@JsonKey(name: 'outlet_name') String? outletName,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) BookingStatus? status,@JsonKey(name: 'auto_confirmed') bool autoConfirmed, String name, String phone, String? note,@JsonKey(name: 'staff_name') String? staffName,@JsonKey(name: 'staff_chosen') bool staffChosen, String date, String start, String? end, String timezone,@JsonKey(name: 'created_at') String createdAt, bool overdue,@JsonKey(name: 'can_answer') bool canAnswer
});




}
/// @nodoc
class __$BookingInboxRowCopyWithImpl<$Res>
    implements _$BookingInboxRowCopyWith<$Res> {
  __$BookingInboxRowCopyWithImpl(this._self, this._then);

  final _BookingInboxRow _self;
  final $Res Function(_BookingInboxRow) _then;

/// Create a copy of BookingInboxRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? typeId = null,Object? typeName = null,Object? branchId = null,Object? branchName = null,Object? outletId = freezed,Object? outletName = freezed,Object? status = freezed,Object? autoConfirmed = null,Object? name = null,Object? phone = null,Object? note = freezed,Object? staffName = freezed,Object? staffChosen = null,Object? date = null,Object? start = null,Object? end = freezed,Object? timezone = null,Object? createdAt = null,Object? overdue = null,Object? canAnswer = null,}) {
  return _then(_BookingInboxRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,typeId: null == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as String,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,branchId: null == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String,branchName: null == branchName ? _self.branchName : branchName // ignore: cast_nullable_to_non_nullable
as String,outletId: freezed == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String?,outletName: freezed == outletName ? _self.outletName : outletName // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus?,autoConfirmed: null == autoConfirmed ? _self.autoConfirmed : autoConfirmed // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,staffName: freezed == staffName ? _self.staffName : staffName // ignore: cast_nullable_to_non_nullable
as String?,staffChosen: null == staffChosen ? _self.staffChosen : staffChosen // ignore: cast_nullable_to_non_nullable
as bool,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as bool,canAnswer: null == canAnswer ? _self.canAnswer : canAnswer // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$BookingInbox {

/// False: the company takes no online bookings or the add-on is off, and nothing is waiting.
 bool get enabled;/// At most 100, waiting ones first.
 List<BookingInboxRow> get items;/// Right even when more are waiting than [items] holds.
@JsonKey(name: 'waiting_count') int get waitingCount;
/// Create a copy of BookingInbox
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingInboxCopyWith<BookingInbox> get copyWith => _$BookingInboxCopyWithImpl<BookingInbox>(this as BookingInbox, _$identity);

  /// Serializes this BookingInbox to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookingInbox;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingInbox&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.waitingCount, _this.waitingCount) || other.waitingCount == _this.waitingCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookingInbox;
  return Object.hash(runtimeType,_this.enabled,const DeepCollectionEquality().hash(_this.items),_this.waitingCount);
}

@override
String toString() {
  final _this = this as BookingInbox;
  return 'BookingInbox(enabled: ${_this.enabled}, items: ${_this.items}, waitingCount: ${_this.waitingCount})';
}


}

/// @nodoc
abstract mixin class $BookingInboxCopyWith<$Res>  {
  factory $BookingInboxCopyWith(BookingInbox value, $Res Function(BookingInbox) _then) = _$BookingInboxCopyWithImpl;
@useResult
$Res call({
 bool enabled, List<BookingInboxRow> items,@JsonKey(name: 'waiting_count') int waitingCount
});




}
/// @nodoc
class _$BookingInboxCopyWithImpl<$Res>
    implements $BookingInboxCopyWith<$Res> {
  _$BookingInboxCopyWithImpl(this._self, this._then);

  final BookingInbox _self;
  final $Res Function(BookingInbox) _then;

/// Create a copy of BookingInbox
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? items = null,Object? waitingCount = null,}) {
  return _then(BookingInbox(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<BookingInboxRow>,waitingCount: null == waitingCount ? _self.waitingCount : waitingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingInbox].
extension BookingInboxPatterns on BookingInbox {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingInbox value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingInbox() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingInbox value)  $default,){
final _that = this;
switch (_that) {
case _BookingInbox():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingInbox value)?  $default,){
final _that = this;
switch (_that) {
case _BookingInbox() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  List<BookingInboxRow> items, @JsonKey(name: 'waiting_count')  int waitingCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingInbox() when $default != null:
return $default(_that.enabled,_that.items,_that.waitingCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  List<BookingInboxRow> items, @JsonKey(name: 'waiting_count')  int waitingCount)  $default,) {final _that = this;
switch (_that) {
case _BookingInbox():
return $default(_that.enabled,_that.items,_that.waitingCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  List<BookingInboxRow> items, @JsonKey(name: 'waiting_count')  int waitingCount)?  $default,) {final _that = this;
switch (_that) {
case _BookingInbox() when $default != null:
return $default(_that.enabled,_that.items,_that.waitingCount);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _BookingInbox implements BookingInbox {
  const _BookingInbox({this.enabled = false,  List<BookingInboxRow> items = const <BookingInboxRow>[], @JsonKey(name: 'waiting_count') this.waitingCount = 0}): _items = items;
  factory _BookingInbox.fromJson(Map<String, dynamic> json) => _$BookingInboxFromJson(json);

/// False: the company takes no online bookings or the add-on is off, and nothing is waiting.
@override@JsonKey() final  bool enabled;
/// At most 100, waiting ones first.
 final  List<BookingInboxRow> _items;
/// At most 100, waiting ones first.
@override@JsonKey() List<BookingInboxRow> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Right even when more are waiting than [items] holds.
@override@JsonKey(name: 'waiting_count') final  int waitingCount;

/// Create a copy of BookingInbox
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingInboxCopyWith<_BookingInbox> get copyWith => __$BookingInboxCopyWithImpl<_BookingInbox>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingInboxToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingInbox&&(identical(other.enabled, enabled) || other.enabled == enabled)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.waitingCount, waitingCount) || other.waitingCount == waitingCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,const DeepCollectionEquality().hash(_items),waitingCount);
}

@override
String toString() {
    return 'BookingInbox(enabled: $enabled, items: $items, waitingCount: $waitingCount)';
}


}

/// @nodoc
abstract mixin class _$BookingInboxCopyWith<$Res> implements $BookingInboxCopyWith<$Res> {
  factory _$BookingInboxCopyWith(_BookingInbox value, $Res Function(_BookingInbox) _then) = __$BookingInboxCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, List<BookingInboxRow> items,@JsonKey(name: 'waiting_count') int waitingCount
});




}
/// @nodoc
class __$BookingInboxCopyWithImpl<$Res>
    implements _$BookingInboxCopyWith<$Res> {
  __$BookingInboxCopyWithImpl(this._self, this._then);

  final _BookingInbox _self;
  final $Res Function(_BookingInbox) _then;

/// Create a copy of BookingInbox
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? items = null,Object? waitingCount = null,}) {
  return _then(_BookingInbox(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<BookingInboxRow>,waitingCount: null == waitingCount ? _self.waitingCount : waitingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
