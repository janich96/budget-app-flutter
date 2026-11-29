import 'package:freezed_annotation/freezed_annotation.dart';

part 'accumulation_operation.freezed.dart';

/// Ручная операция с копилкой: пополнение (amount > 0) или списание (amount < 0).
/// Каждая операция хранится отдельной записью, поэтому параллельные операции
/// с разных устройств не перезаписывают друг друга, а любую из них можно отменить.
@freezed
abstract class AccumulationOperation with _$AccumulationOperation {
  const factory AccumulationOperation({
    required String id,
    required String accumulationId,
    required double amount,
    required DateTime date,
    String? comment,
  }) = _AccumulationOperation;
}
