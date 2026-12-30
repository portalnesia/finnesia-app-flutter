// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookingInboxRow _$BookingInboxRowFromJson(Map<String, dynamic> json) =>
    _BookingInboxRow(
      id: json['id'] as String,
      typeId: json['type_id'] as String,
      typeName: json['type_name'] as String,
      branchId: json['branch_id'] as String,
      branchName: json['branch_name'] as String,
      outletId: json['outlet_id'] as String?,
      outletName: json['outlet_name'] as String?,
      status: $enumDecodeNullable(
        _$BookingStatusEnumMap,
        json['status'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      autoConfirmed: json['auto_confirmed'] as bool? ?? false,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      note: json['note'] as String?,
      staffName: json['staff_name'] as String?,
      staffChosen: json['staff_chosen'] as bool? ?? false,
      date: json['date'] as String,
      start: json['start'] as String,
      end: json['end'] as String?,
      timezone: json['timezone'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      overdue: json['overdue'] as bool? ?? false,
      canAnswer: json['can_answer'] as bool? ?? false,
    );

Map<String, dynamic> _$BookingInboxRowToJson(_BookingInboxRow instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type_id': instance.typeId,
      'type_name': instance.typeName,
      'branch_id': instance.branchId,
      'branch_name': instance.branchName,
      'outlet_id': instance.outletId,
      'outlet_name': instance.outletName,
      'status': _$BookingStatusEnumMap[instance.status],
      'auto_confirmed': instance.autoConfirmed,
      'name': instance.name,
      'phone': instance.phone,
      'note': instance.note,
      'staff_name': instance.staffName,
      'staff_chosen': instance.staffChosen,
      'date': instance.date,
      'start': instance.start,
      'end': instance.end,
      'timezone': instance.timezone,
      'created_at': instance.createdAt,
      'overdue': instance.overdue,
      'can_answer': instance.canAnswer,
    };

const _$BookingStatusEnumMap = {
  BookingStatus.requested: 'requested',
  BookingStatus.planned: 'planned',
};

_BookingInbox _$BookingInboxFromJson(Map<String, dynamic> json) =>
    _BookingInbox(
      enabled: json['enabled'] as bool? ?? false,
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => BookingInboxRow.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BookingInboxRow>[],
      waitingCount: (json['waiting_count'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$BookingInboxToJson(_BookingInbox instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'waiting_count': instance.waitingCount,
    };
