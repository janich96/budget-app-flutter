/// Денежные суммы хранятся как double, но вся арифметика идёт в целых копейках:
/// так сумма 0.1 + 0.2 даёт ровно 0.3, а ошибки округления не накапливаются
/// при суммировании сотен недельных записей.
library;

int toCents(double value) => (value * 100).round();

/// На вебе целые — это числа JS, и «−0» там существует; приводим его к обычному нулю.
double fromCents(int cents) => cents == 0 ? 0.0 : cents / 100;

/// Округляет сумму до копеек.
double roundMoney(double value) => fromCents(toCents(value));

/// Разбирает сумму, введённую пользователем: принимает и точку, и запятую
/// ("12,5"), игнорирует пробелы ("12 500"). Возвращает null, если ввод некорректен.
double? parseMoney(String? text) {
  if (text == null) return null;
  final normalized = text.replaceAll(RegExp(r'[\s ]'), '').replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  final value = double.tryParse(normalized);
  if (value == null || value.isNaN || value.isInfinite) return null;
  return roundMoney(value);
}
