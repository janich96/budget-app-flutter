import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense_record.freezed.dart';
part 'expense_record.g.dart';

/// Отдельная трата, записанная в момент покупки.
/// Хранится внутри записи периода ([WeekEntry.records]); сумма по категории
/// в [WeekEntry.expenses] уже включает все траты из этого списка.
@freezed
abstract class ExpenseRecord with _$ExpenseRecord {
  const factory ExpenseRecord({
    required String id,
    required String categoryId,
    required double amount,
    required DateTime date,
    String? comment,
  }) = _ExpenseRecord;

  factory ExpenseRecord.fromJson(Map<String, dynamic> json) => _$ExpenseRecordFromJson(json);
}
