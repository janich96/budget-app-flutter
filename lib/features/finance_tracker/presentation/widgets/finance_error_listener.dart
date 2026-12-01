import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../cubit/finance_cubit.dart';
import '../../../../core/presentation/widgets/app_notice.dart';

/// Показывает ошибки сохранения данных во всплывающем сообщении,
/// не заменяя экран с уже загруженными данными.
class FinanceErrorListener extends StatefulWidget {
  final Widget child;
  const FinanceErrorListener({super.key, required this.child});

  @override
  State<FinanceErrorListener> createState() => _FinanceErrorListenerState();
}

class _FinanceErrorListenerState extends State<FinanceErrorListener> {
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = context.read<FinanceCubit>().errors.listen(_showError);
  }

  void _showError(String message) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    showAppNotice(context, l10n.error(message), kind: NoticeKind.error);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
