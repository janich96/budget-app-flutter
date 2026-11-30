import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/presentation/widgets/ui.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../cubit/finance_cubit.dart';
import '../cubit/finance_state.dart';
import '../cubit/finance_state_x.dart';

/// Показывает загрузку и ошибку одинаково на всех экранах,
/// а загруженные данные передаёт в [builder].
class FinanceStateView extends StatelessWidget {
  final Widget Function(BuildContext context, FinanceSnapshot data) builder;

  const FinanceStateView({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, state) {
        final data = state.data;
        if (data != null) return builder(context, data);
        return state.maybeWhen(
          error: (message) => Center(
            child: EmptyState(icon: Icons.cloud_off_rounded, message: l10n.error(message)),
          ),
          orElse: () => const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
