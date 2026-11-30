import 'package:shared_preferences/shared_preferences.dart';

import '../../core/di/injection.dart';
import '../auth/presentation/cubit/auth_state.dart';

/// Флаги обучения на этом устройстве: показан ли тур, скрыт ли чек-лист и т. п.
/// Хранятся отдельно для демо-режима и для каждого аккаунта.
class OnboardingStore {
  final SharedPreferences _prefs;

  OnboardingStore(this._prefs);

  factory OnboardingStore.instance() => OnboardingStore(getIt<SharedPreferences>());

  static const welcomeSeen = 'welcome_seen';
  static const checklistHidden = 'checklist_hidden';
  static const periodConfirmed = 'period_confirmed';
  static const incomeSkipped = 'income_skipped';

  String _key(String scope, String flag) => 'onboarding_${scope}_$flag';

  bool get(String scope, String flag) => _prefs.getBool(_key(scope, flag)) ?? false;

  Future<void> set(String scope, String flag, bool value) => _prefs.setBool(_key(scope, flag), value);
}

/// Демо-режим и каждый аккаунт проходят обучение отдельно.
String onboardingScope(AuthState state) =>
    state.maybeWhen(authenticated: (user) => 'user_${user.id}', orElse: () => 'demo');

bool isDemo(AuthState state) => state.maybeWhen(authenticated: (_) => false, orElse: () => true);
