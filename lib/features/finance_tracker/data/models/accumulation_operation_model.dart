import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/accumulation_operation.dart';

part 'accumulation_operation_model.freezed.dart';
part 'accumulation_operation_model.g.dart';

@freezed
abstract class AccumulationOperationModel with _$AccumulationOperationModel {
  const AccumulationOperationModel._();

  const factory AccumulationOperationModel({
    required String id,
    required String accumulationId,
    required double amount,
    required DateTime date,
    String? comment,
  }) = _AccumulationOperationModel;

  factory AccumulationOperationModel.fromJson(Map<String, dynamic> json) =>
      _$AccumulationOperationModelFromJson(json);

  factory AccumulationOperationModel.fromEntity(AccumulationOperation entity) {
    return AccumulationOperationModel(
      id: entity.id,
      accumulationId: entity.accumulationId,
      amount: entity.amount,
      date: entity.date,
      comment: entity.comment,
    );
  }

  AccumulationOperation toEntity() {
    return AccumulationOperation(
      id: id,
      accumulationId: accumulationId,
      amount: amount,
      date: date,
      comment: comment,
    );
  }
}
