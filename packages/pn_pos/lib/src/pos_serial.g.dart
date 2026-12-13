// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_serial.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CartSerial _$CartSerialFromJson(Map<String, dynamic> json) => _CartSerial(
      number: json['number'] as String,
      quantity: json['quantity'] as num? ?? 1,
      expiryDate: json['expiryDate'] as String?,
      serialNumberId: json['serialNumberId'] as String?,
      unseen: json['unseen'] as bool?,
    );

Map<String, dynamic> _$CartSerialToJson(_CartSerial instance) =>
    <String, dynamic>{
      'number': instance.number,
      'quantity': instance.quantity,
      'expiryDate': instance.expiryDate,
      'serialNumberId': instance.serialNumberId,
      'unseen': instance.unseen,
    };

_SerialGateLine _$SerialGateLineFromJson(Map<String, dynamic> json) =>
    _SerialGateLine(
      lineId: json['lineId'] as String,
      productName: json['productName'] as String,
      filled: json['filled'] as num,
      quantity: json['quantity'] as num,
    );

Map<String, dynamic> _$SerialGateLineToJson(_SerialGateLine instance) =>
    <String, dynamic>{
      'lineId': instance.lineId,
      'productName': instance.productName,
      'filled': instance.filled,
      'quantity': instance.quantity,
    };
