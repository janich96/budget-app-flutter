import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/expense_record.dart';
import '../../domain/entities/week_entry.dart';

part 'week_entry_model.freezed.dart';
part 'week_entry_model.g.dart';

@freezed
abstract class WeekEntryModel with _$WeekEntryModel {
  const WeekEntryModel._();

  // explicitToJson: траты сохраняются вложенными объектами (Firestore не принимает Dart-объекты).
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory WeekEntryModel({
    required String id,
    required DateTime startDate,
    required DateTime endDate,
    @Default({}) Map<String, double> expenses,
    @Default({}) Map<String, double> limitsSnapshot,
    @Default({}) Map<String, String> linksSnapshot,
    @Default(0.0) double incomeSnapshot,
    String? remainderLinkSnapshot,
    @Default([]) List<ExpenseRecord> records,
  }) = _WeekEntryModel;

  factory WeekEntryModel.fromJson(Map<String, dynamic> json) => _$WeekEntryModelFromJson(json);

  factory WeekEntryModel.fromEntity(WeekEntry entity) {
    return WeekEntryModel(
      id: entity.id,
      startDate: entity.startDate,
      endDate: entity.endDate,
      expenses: entity.expenses,
      limitsSnapshot: entity.limitsSnapshot,
      linksSnapshot: entity.linksSnapshot,
      incomeSnapshot: entity.incomeSnapshot,
      remainderLinkSnapshot: entity.remainderLinkSnapshot,
      records: entity.records,
    );
  }

  WeekEntry toEntity() {
    return WeekEntry(
      id: id,
      startDate: startDate,
      endDate: endDate,
      expenses: expenses,
      limitsSnapshot: limitsSnapshot,
      linksSnapshot: linksSnapshot,
      incomeSnapshot: incomeSnapshot,
      remainderLinkSnapshot: remainderLinkSnapshot,
      records: records,
    );
  }
}
