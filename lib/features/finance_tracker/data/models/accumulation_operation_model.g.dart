// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accumulation_operation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AccumulationOperationModel _$AccumulationOperationModelFromJson(
        Map<String, dynamic> json) =>
    _AccumulationOperationModel(
      id: json['id'] as String,
      accumulationId: json['accumulationId'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      comment: json['comment'] as String?,
    );

Map<String, dynamic> _$AccumulationOperationModelToJson(
        _AccumulationOperationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'accumulationId': instance.accumulationId,
      'amount': instance.amount,
      'date': instance.date.toIso8601String(),
      'comment': instance.comment,
    };
