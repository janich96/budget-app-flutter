// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExpenseRecord _$ExpenseRecordFromJson(Map<String, dynamic> json) => _ExpenseRecord(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      comment: json['comment'] as String?,
    );

Map<String, dynamic> _$ExpenseRecordToJson(_ExpenseRecord instance) => <String, dynamic>{
      'id': instance.id,
      'categoryId': instance.categoryId,
      'amount': instance.amount,
      'date': instance.date.toIso8601String(),
      'comment': instance.comment,
    };
