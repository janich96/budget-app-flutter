import 'package:material_ui/material_ui.dart';

import '../../features/auth/domain/auth_failure.dart';
import '../../features/update/domain/app_update.dart' show UpdateError;
import '../currency/app_currency.dart';

enum AppLanguage { ru, en }

class AppLocalizations {
  final AppLanguage language;

  const AppLocalizations(this.language);

  static const supportedLanguages = [AppLanguage.ru, AppLanguage.en];

  static AppLocalizations of(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return AppLocalizations.fromLocale(locale);
  }

  static AppLocalizations fromLocale(Locale locale) {
    return switch (locale.languageCode) {
      'en' => const AppLocalizations(AppLanguage.en),
      _ => const AppLocalizations(AppLanguage.ru),
    };
  }

  Locale get locale => switch (language) {
        AppLanguage.ru => const Locale('ru'),
        AppLanguage.en => const Locale('en'),
      };

  String get appName => switch (language) {
        AppLanguage.ru => 'Budget Tracker',
        AppLanguage.en => 'Budget Tracker',
      };

  String get signInWithGoogle => switch (language) {
        AppLanguage.ru => 'Войти через Google',
        AppLanguage.en => 'Sign in with Google',
      };

  String get tryDemoMode => switch (language) {
        AppLanguage.ru => 'Попробовать демо-режим',
        AppLanguage.en => 'Try demo mode',
      };

  // Вход по почте и паролю.
  String get orSignInWithEmail => switch (language) {
        AppLanguage.ru => 'или по почте',
        AppLanguage.en => 'or with email',
      };
  String get emailLabel => switch (language) {
        AppLanguage.ru => 'Почта',
        AppLanguage.en => 'Email',
      };
  String get passwordLabel => switch (language) {
        AppLanguage.ru => 'Пароль',
        AppLanguage.en => 'Password',
      };
  String get signInAction => switch (language) {
        AppLanguage.ru => 'Войти',
        AppLanguage.en => 'Sign in',
      };
  String get createAccount => switch (language) {
        AppLanguage.ru => 'Создать аккаунт',
        AppLanguage.en => 'Create account',
      };
  String get noAccountYet => switch (language) {
        AppLanguage.ru => 'Нет аккаунта? Создать',
        AppLanguage.en => 'No account? Create one',
      };
  String get haveAccountAlready => switch (language) {
        AppLanguage.ru => 'Уже есть аккаунт? Войти',
        AppLanguage.en => 'Have an account? Sign in',
      };
  String get forgotPassword => switch (language) {
        AppLanguage.ru => 'Забыли пароль?',
        AppLanguage.en => 'Forgot password?',
      };
  String get showPassword => switch (language) {
        AppLanguage.ru => 'Показать пароль',
        AppLanguage.en => 'Show password',
      };
  String get hidePassword => switch (language) {
        AppLanguage.ru => 'Скрыть пароль',
        AppLanguage.en => 'Hide password',
      };
  String get newPasswordHint => switch (language) {
        AppLanguage.ru => 'Не короче 6 символов',
        AppLanguage.en => 'At least 6 characters',
      };
  String get enterValidEmail => switch (language) {
        AppLanguage.ru => 'Введите адрес почты',
        AppLanguage.en => 'Enter your email address',
      };
  String get enterEmailForReset => switch (language) {
        AppLanguage.ru => 'Введите почту — пришлём на неё ссылку для сброса пароля',
        AppLanguage.en => 'Enter your email and we will send a password reset link',
      };
  String get enterPassword => switch (language) {
        AppLanguage.ru => 'Введите пароль',
        AppLanguage.en => 'Enter your password',
      };
  String get passwordTooShort => switch (language) {
        AppLanguage.ru => 'Пароль должен быть не короче 6 символов',
        AppLanguage.en => 'The password must be at least 6 characters',
      };
  String passwordResetSent(String email) => switch (language) {
        AppLanguage.ru =>
          'Если аккаунт с адресом $email существует, на него придёт письмо со ссылкой для сброса пароля',
        AppLanguage.en => 'If an account with $email exists, a password reset link is on its way',
      };

  /// Понятное объяснение ошибки входа.
  String authError(AuthErrorCode code) => switch (code) {
        AuthErrorCode.invalidEmail => switch (language) {
            AppLanguage.ru => 'Неверный адрес почты',
            AppLanguage.en => 'The email address is not valid',
          },
        AuthErrorCode.invalidCredentials => switch (language) {
            AppLanguage.ru => 'Неверная почта или пароль',
            AppLanguage.en => 'Wrong email or password',
          },
        AuthErrorCode.emailInUse => switch (language) {
            AppLanguage.ru =>
              'Аккаунт с этой почтой уже есть. Войдите в него — или через Google, если создавали его так',
            AppLanguage.en =>
              'An account with this email already exists. Sign in to it, or use Google if you created it that way',
          },
        AuthErrorCode.weakPassword => passwordTooShort,
        AuthErrorCode.userDisabled => switch (language) {
            AppLanguage.ru => 'Этот аккаунт отключён',
            AppLanguage.en => 'This account has been disabled',
          },
        AuthErrorCode.tooManyRequests => switch (language) {
            AppLanguage.ru => 'Слишком много попыток. Попробуйте чуть позже',
            AppLanguage.en => 'Too many attempts. Try again a bit later',
          },
        AuthErrorCode.network => switch (language) {
            AppLanguage.ru => 'Нет соединения с интернетом',
            AppLanguage.en => 'No internet connection',
          },
        AuthErrorCode.emailSignInDisabled => switch (language) {
            AppLanguage.ru => 'Вход по почте пока недоступен',
            AppLanguage.en => 'Email sign-in is not available yet',
          },
      };

  String get russian => 'Русский';
  String get english => 'English';

  String get chooseLanguage => switch (language) {
        AppLanguage.ru => 'Язык',
        AppLanguage.en => 'Language',
      };

  String get dashboard => switch (language) {
        AppLanguage.ru => 'Сводка',
        AppLanguage.en => 'Dashboard',
      };
  String get expense => switch (language) {
        AppLanguage.ru => 'Расход',
        AppLanguage.en => 'Expense',
      };
  String get categories => switch (language) {
        AppLanguage.ru => 'Категории',
        AppLanguage.en => 'Categories',
      };
  String get history => switch (language) {
        AppLanguage.ru => 'История',
        AppLanguage.en => 'History',
      };
  String get settings => switch (language) {
        AppLanguage.ru => 'Настройки',
        AppLanguage.en => 'Settings',
      };

  String get loading => switch (language) {
        AppLanguage.ru => 'Инициализация...',
        AppLanguage.en => 'Loading...',
      };

  String error(String message) => switch (language) {
        AppLanguage.ru => 'Ошибка: $message',
        AppLanguage.en => 'Error: $message',
      };

  String get noAccumulationCategories => switch (language) {
        AppLanguage.ru => 'Нет категорий накоплений.\nДобавьте их во вкладке "Категории".',
        AppLanguage.en => 'No accumulation categories yet.\nAdd them in the "Categories" tab.',
      };

  String get lastPeriod => switch (language) {
        AppLanguage.ru => 'Последний период',
        AppLanguage.en => 'Last period',
      };

  String get mySavings => switch (language) {
        AppLanguage.ru => 'Мои накопления',
        AppLanguage.en => 'My savings',
      };

  String get subtract => switch (language) {
        AppLanguage.ru => 'Вычесть',
        AppLanguage.en => 'Subtract',
      };

  String get cancel => switch (language) {
        AppLanguage.ru => 'Отмена',
        AppLanguage.en => 'Cancel',
      };

  String get amount => switch (language) {
        AppLanguage.ru => 'Сумма',
        AppLanguage.en => 'Amount',
      };

  String get delete => switch (language) {
        AppLanguage.ru => 'Удалить',
        AppLanguage.en => 'Delete',
      };

  String get generalBalance => switch (language) {
        AppLanguage.ru => 'Общий баланс',
        AppLanguage.en => 'Total balance',
      };

  String get weekProgress => switch (language) {
        AppLanguage.ru => 'Потрачено за неделю',
        AppLanguage.en => 'Spent this week',
      };

  String get noWeeklyExpenses => switch (language) {
        AppLanguage.ru => 'За этот период ещё нет трат',
        AppLanguage.en => 'No expenses for this period yet',
      };

  String get deductFrom => switch (language) {
        AppLanguage.ru => 'Вычесть из',
        AppLanguage.en => 'Subtract from',
      };

  String get topUp => switch (language) {
        AppLanguage.ru => 'Пополнить',
        AppLanguage.en => 'Top up',
      };

  String get commentOptional => switch (language) {
        AppLanguage.ru => 'Комментарий (необязательно)',
        AppLanguage.en => 'Comment (optional)',
      };

  String get enterPositiveAmount => switch (language) {
        AppLanguage.ru => 'Введите сумму больше нуля',
        AppLanguage.en => 'Enter an amount greater than zero',
      };

  String get invalidAmount => switch (language) {
        AppLanguage.ru => 'Некорректная сумма',
        AppLanguage.en => 'Invalid amount',
      };

  String get operationsHistory => switch (language) {
        AppLanguage.ru => 'История операций',
        AppLanguage.en => 'Operations history',
      };

  String get noOperations => switch (language) {
        AppLanguage.ru => 'Ручных пополнений и списаний пока не было',
        AppLanguage.en => 'No manual top-ups or withdrawals yet',
      };

  String get cancelOperation => switch (language) {
        AppLanguage.ru => 'Отменить операцию',
        AppLanguage.en => 'Undo operation',
      };

  String get unlinkedOverspend => switch (language) {
        AppLanguage.ru => 'Перерасход без копилки',
        AppLanguage.en => 'Overspend without savings',
      };

  String get takenFromSavings => switch (language) {
        AppLanguage.ru => 'Списано из',
        AppLanguage.en => 'Taken from',
      };

  String get theme => switch (language) {
        AppLanguage.ru => 'Тема приложения',
        AppLanguage.en => 'App theme',
      };

  String get user => switch (language) {
        AppLanguage.ru => 'Пользователь',
        AppLanguage.en => 'User',
      };

  String get loggedIn => switch (language) {
        AppLanguage.ru => 'Вы вошли в систему',
        AppLanguage.en => 'You are signed in',
      };

  String get version => switch (language) {
        AppLanguage.ru => 'Версия',
        AppLanguage.en => 'Version',
      };

  String get madeWithLove => switch (language) {
        AppLanguage.ru => 'Сделано с любовью к бюджету',
        AppLanguage.en => 'Made with love for budgeting',
      };

  String get signOut => switch (language) {
        AppLanguage.ru => 'Выйти из аккаунта',
        AppLanguage.en => 'Sign out',
      };

  String get chooseTheme => switch (language) {
        AppLanguage.ru => 'Выберите тему',
        AppLanguage.en => 'Choose a theme',
      };

  String get currency => switch (language) {
        AppLanguage.ru => 'Валюта',
        AppLanguage.en => 'Currency',
      };

  String get chooseCurrency => switch (language) {
        AppLanguage.ru => 'Выберите валюту',
        AppLanguage.en => 'Choose a currency',
      };

  String currencyName(AppCurrency currency) => language == AppLanguage.ru ? currency.nameRu : currency.nameEn;

  String get searchCurrency => switch (language) {
        AppLanguage.ru => 'Поиск: название или код',
        AppLanguage.en => 'Search: name or code',
      };

  String get systemTheme => switch (language) {
        AppLanguage.ru => 'Системная',
        AppLanguage.en => 'System',
      };

  String get lightTheme => switch (language) {
        AppLanguage.ru => 'Светлая',
        AppLanguage.en => 'Light',
      };

  String get darkTheme => switch (language) {
        AppLanguage.ru => 'Тёмная',
        AppLanguage.en => 'Dark',
      };

  String get currentThemeName => switch (language) {
        AppLanguage.ru => 'Текущая тема',
        AppLanguage.en => 'Current theme',
      };

  String get expenseCategories => switch (language) {
        AppLanguage.ru => 'Категории трат',
        AppLanguage.en => 'Expense categories',
      };

  String get accumulationCategories => switch (language) {
        AppLanguage.ru => 'Категории накоплений',
        AppLanguage.en => 'Savings categories',
      };

  String get expensesTab => switch (language) {
        AppLanguage.ru => 'Траты',
        AppLanguage.en => 'Expenses',
      };

  String get savingsTab => switch (language) {
        AppLanguage.ru => 'Накопления',
        AppLanguage.en => 'Savings',
      };

  String get addExpenseCategory => switch (language) {
        AppLanguage.ru => 'Добавить категорию трат',
        AppLanguage.en => 'Add expense category',
      };

  String get addAccumulation => switch (language) {
        AppLanguage.ru => 'Добавить накопление',
        AppLanguage.en => 'Add savings category',
      };

  String get linkedAccumulation => switch (language) {
        AppLanguage.ru => 'Привязать к накоплению',
        AppLanguage.en => 'Link to savings',
      };

  String get noLink => switch (language) {
        AppLanguage.ru => 'Не выбран',
        AppLanguage.en => 'None',
      };

  String get noExpenseCategories => switch (language) {
        AppLanguage.ru => 'Нет категорий трат. Добавьте их в Категориях.',
        AppLanguage.en => 'No expense categories yet. Add them in Categories.',
      };

  String get noSavingsCategories => switch (language) {
        AppLanguage.ru => 'Нет копилок. Создайте первую, чтобы откладывать остатки.',
        AppLanguage.en => 'No savings yet. Create one to put leftovers aside.',
      };

  String get color => switch (language) {
        AppLanguage.ru => 'Выберите цвет:',
        AppLanguage.en => 'Choose color:',
      };

  String get howLinkWorks => switch (language) {
        AppLanguage.ru => 'Как работает привязка',
        AppLanguage.en => 'How linking works',
      };

  String get linkInfo => switch (language) {
        AppLanguage.ru =>
          'Если выбрать накопление, то все деньги, которые останутся после фактических трат по этой категории, будут автоматически уходить в указанное накопление.',
        AppLanguage.en =>
          'If you choose a savings category, all remaining money after actual expenses in this category will automatically go to that savings category.',
      };

  String get gotIt => switch (language) {
        AppLanguage.ru => 'Понятно',
        AppLanguage.en => 'Got it',
      };

  String get linkedToSavings => switch (language) {
        AppLanguage.ru => 'Привязать к накоплению',
        AppLanguage.en => 'Link to savings category',
      };

  String get save => switch (language) {
        AppLanguage.ru => 'Сохранить',
        AppLanguage.en => 'Save',
      };

  String get editCategory => switch (language) {
        AppLanguage.ru => 'Редактировать категорию',
        AppLanguage.en => 'Edit category',
      };

  String get addCategory => switch (language) {
        AppLanguage.ru => 'Добавить категорию',
        AppLanguage.en => 'Add category',
      };

  String get editSavings => switch (language) {
        AppLanguage.ru => 'Редактировать накопление',
        AppLanguage.en => 'Edit savings',
      };

  String get addSavings => switch (language) {
        AppLanguage.ru => 'Добавить накопление',
        AppLanguage.en => 'Add savings',
      };

  String get editExpense => switch (language) {
        AppLanguage.ru => 'Редактировать категорию',
        AppLanguage.en => 'Edit expense category',
      };

  String get editSavingsCategory => switch (language) {
        AppLanguage.ru => 'Редактировать накопление',
        AppLanguage.en => 'Edit savings category',
      };

  String get name => switch (language) {
        AppLanguage.ru => 'Название',
        AppLanguage.en => 'Name',
      };

  String get weeklyLimit => switch (language) {
        AppLanguage.ru => 'Недельный лимит',
        AppLanguage.en => 'Weekly limit',
      };

  String get currentBalance => switch (language) {
        AppLanguage.ru => 'Текущий баланс',
        AppLanguage.en => 'Current balance',
      };

  String get initialBalance => switch (language) {
        AppLanguage.ru => 'Базовый баланс',
        AppLanguage.en => 'Base balance',
      };

  String get spendingLimit => switch (language) {
        AppLanguage.ru => 'Лимит на период',
        AppLanguage.en => 'Limit per period',
      };

  String get limit => switch (language) {
        AppLanguage.ru => 'Лимит',
        AppLanguage.en => 'Limit',
      };

  String get weekExpenses => switch (language) {
        AppLanguage.ru => 'Фактические траты по категориям:',
        AppLanguage.en => 'Actual expenses by category:',
      };

  String get addExpense => switch (language) {
        AppLanguage.ru => 'Добавить расход',
        AppLanguage.en => 'Add expense',
      };

  String get periodExpenses => switch (language) {
        AppLanguage.ru => 'Период трат',
        AppLanguage.en => 'Expense period',
      };

  String get weekStart => switch (language) {
        AppLanguage.ru => 'Начало периода',
        AppLanguage.en => 'Period start',
      };

  String get weekEnd => switch (language) {
        AppLanguage.ru => 'Конец периода',
        AppLanguage.en => 'Period end',
      };

  String get chooseDateRange => switch (language) {
        AppLanguage.ru => 'Выбрать период',
        AppLanguage.en => 'Choose date range',
      };

  String get enterValidNumber => switch (language) {
        AppLanguage.ru => 'Введите корректное число',
        AppLanguage.en => 'Enter a valid number',
      };

  String get noExpensesYet => switch (language) {
        AppLanguage.ru => 'За этот период ещё нет трат',
        AppLanguage.en => 'No expenses for this period yet',
      };

  String get noHistoryYet => switch (language) {
        AppLanguage.ru => 'История пуста.\nЗапишите первую трату — период появится здесь.',
        AppLanguage.en => 'History is empty.\nRecord your first expense and the period shows up here.',
      };

  String get historyTitle => switch (language) {
        AppLanguage.ru => 'История',
        AppLanguage.en => 'History',
      };

  String get exportCsv => switch (language) {
        AppLanguage.ru => 'Экспорт CSV',
        AppLanguage.en => 'Export CSV',
      };

  String get deleteRecord => switch (language) {
        AppLanguage.ru => 'Удалить запись?',
        AppLanguage.en => 'Delete record?',
      };

  String get confirmDeleteRecord => switch (language) {
        AppLanguage.ru => 'Вы уверены, что хотите удалить запись за период',
        AppLanguage.en => 'Are you sure you want to delete the record for the period',
      };

  String get recordDeleted => switch (language) {
        AppLanguage.ru => 'Запись удалена',
        AppLanguage.en => 'Record deleted',
      };

  String get entryAdded => switch (language) {
        AppLanguage.ru => 'Запись успешно добавлена!',
        AppLanguage.en => 'Entry added successfully!',
      };

  String get entryUpdated => switch (language) {
        AppLanguage.ru => 'Запись успешно обновлена!',
        AppLanguage.en => 'Entry updated successfully!',
      };

  String get emptySavings => switch (language) {
        AppLanguage.ru => 'Нет категорий накоплений.\nДобавьте их во вкладке "Категории".',
        AppLanguage.en => 'No savings categories yet.\nAdd them in the "Categories" tab.',
      };

  String get targetAmount => switch (language) {
        AppLanguage.ru => 'Целевая сумма',
        AppLanguage.en => 'Target amount',
      };

  String get noTarget => switch (language) {
        AppLanguage.ru => '0 - без цели',
        AppLanguage.en => '0 - no target',
      };

  String get removed => switch (language) {
        AppLanguage.ru => 'Удалено',
        AppLanguage.en => 'Removed',
      };

  String get baseBalance => switch (language) {
        AppLanguage.ru => 'Базовый баланс',
        AppLanguage.en => 'Base balance',
      };

  String get spent => switch (language) {
        AppLanguage.ru => 'Потрачено',
        AppLanguage.en => 'Spent',
      };

  String get remaining => switch (language) {
        AppLanguage.ru => 'Остаток',
        AppLanguage.en => 'Remaining',
      };

  String get changedCategory => switch (language) {
        AppLanguage.ru => 'Категория была удалена',
        AppLanguage.en => 'Category was deleted',
      };

  String get redirectedToSavings => switch (language) {
        AppLanguage.ru => 'Направлено в',
        AppLanguage.en => 'Transferred to',
      };

  String get edit => switch (language) {
        AppLanguage.ru => 'Редактировать',
        AppLanguage.en => 'Edit',
      };

  String get deleteEntryTitle => switch (language) {
        AppLanguage.ru => 'Удалить запись?',
        AppLanguage.en => 'Delete entry?',
      };

  String get entryDeleted => switch (language) {
        AppLanguage.ru => 'Запись удалена',
        AppLanguage.en => 'Entry deleted',
      };

  String get userInSystem => switch (language) {
        AppLanguage.ru => 'Вы вошли в систему',
        AppLanguage.en => 'You are signed in',
      };

  String get expenseType => switch (language) {
        AppLanguage.ru => 'Траты',
        AppLanguage.en => 'Expenses',
      };

  String get savingsType => switch (language) {
        AppLanguage.ru => 'Накопления',
        AppLanguage.en => 'Savings',
      };

  // ---------- Бюджетный период и доход ----------

  String get budget => switch (language) {
        AppLanguage.ru => 'Бюджет',
        AppLanguage.en => 'Budget',
      };

  String get budgetPeriod => switch (language) {
        AppLanguage.ru => 'Период бюджета',
        AppLanguage.en => 'Budget period',
      };

  String get periodWeek => switch (language) {
        AppLanguage.ru => 'Неделя',
        AppLanguage.en => 'Week',
      };

  String get periodTwoWeeks => switch (language) {
        AppLanguage.ru => '2 недели',
        AppLanguage.en => '2 weeks',
      };

  String get periodMonth => switch (language) {
        AppLanguage.ru => 'Месяц',
        AppLanguage.en => 'Month',
      };

  String get periodCustom => switch (language) {
        AppLanguage.ru => 'Свой',
        AppLanguage.en => 'Custom',
      };

  String daysCount(int n) => switch (language) {
        AppLanguage.ru => '$n ${_ruPlural(n, 'день', 'дня', 'дней')}',
        AppLanguage.en => n == 1 ? '1 day' : '$n days',
      };

  String get periodLength => switch (language) {
        AppLanguage.ru => 'Длина периода',
        AppLanguage.en => 'Period length',
      };

  String get weekStartsOn => switch (language) {
        AppLanguage.ru => 'Неделя начинается',
        AppLanguage.en => 'Week starts on',
      };

  String get monthStartsOn => switch (language) {
        AppLanguage.ru => 'Месяц начинается',
        AppLanguage.en => 'Month starts on',
      };

  String dayOfMonth(int day) => switch (language) {
        AppLanguage.ru => '$day-го числа',
        AppLanguage.en => 'day $day',
      };

  String get monthStartHint => switch (language) {
        AppLanguage.ru => 'Например, в день зарплаты',
        AppLanguage.en => 'For example, on payday',
      };

  String get periodStartsFrom => switch (language) {
        AppLanguage.ru => 'Отсчёт периодов с',
        AppLanguage.en => 'Periods count from',
      };

  String get incomePerPeriod => switch (language) {
        AppLanguage.ru => 'Доход за период',
        AppLanguage.en => 'Income per period',
      };

  String get income => switch (language) {
        AppLanguage.ru => 'Доход',
        AppLanguage.en => 'Income',
      };

  String get incomeNotSet => switch (language) {
        AppLanguage.ru => 'Не указан',
        AppLanguage.en => 'Not set',
      };

  String get incomeHint => switch (language) {
        AppLanguage.ru => 'Зарплата и другие регулярные поступления. 0 — не учитывать.',
        AppLanguage.en => "Salary and other regular income. 0 — don't track.",
      };

  String get remainderSavings => switch (language) {
        AppLanguage.ru => 'Свободный остаток дохода',
        AppLanguage.en => 'Unallocated income',
      };

  String get remainderSavingsHint => switch (language) {
        AppLanguage.ru => 'Копилка, куда уходит доход, не распределённый по лимитам',
        AppLanguage.en => 'Savings that receive income not assigned to limits',
      };

  String get notSelected => switch (language) {
        AppLanguage.ru => 'Не выбрано',
        AppLanguage.en => 'Not selected',
      };

  String get incomeAllocation => switch (language) {
        AppLanguage.ru => 'Распределение дохода',
        AppLanguage.en => 'Income allocation',
      };

  String get allocated => switch (language) {
        AppLanguage.ru => 'Распределено',
        AppLanguage.en => 'Allocated',
      };

  String get unallocated => switch (language) {
        AppLanguage.ru => 'Свободно',
        AppLanguage.en => 'Unallocated',
      };

  String overAllocatedBy(String amount) => switch (language) {
        AppLanguage.ru => 'Лимиты больше дохода на $amount. Разница будет списана с копилки для остатка.',
        AppLanguage.en => 'Limits exceed income by $amount. The difference comes out of your leftover savings.',
      };

  String unallocatedGoesTo(String amount, String savings) => switch (language) {
        AppLanguage.ru => '$amount не распределено и уйдёт в «$savings»',
        AppLanguage.en => '$amount is unallocated and goes to “$savings”',
      };

  String unallocatedNoTarget(String amount) => switch (language) {
        AppLanguage.ru => '$amount не распределено. Выберите копилку для остатка в настройках.',
        AppLanguage.en => '$amount is unallocated. Pick savings for it in settings.',
      };

  String get setIncomePrompt => switch (language) {
        AppLanguage.ru => 'Укажите доход за период, чтобы видеть, сколько осталось распределить',
        AppLanguage.en => 'Set your income per period to see how much is left to allocate',
      };

  String get setIncome => switch (language) {
        AppLanguage.ru => 'Указать доход',
        AppLanguage.en => 'Set income',
      };

  String get rescaleTitle => switch (language) {
        AppLanguage.ru => 'Пересчитать лимиты?',
        AppLanguage.en => 'Rescale limits?',
      };

  String rescaleBody(String from, String to) => switch (language) {
        AppLanguage.ru =>
          'Лимиты и доход сейчас заданы на период «$from». Пересчитать их пропорционально на «$to»? Прошлые записи не изменятся.',
        AppLanguage.en =>
          "Limits and income are set per “$from”. Rescale them proportionally to “$to”? Past entries won't change.",
      };

  String get rescale => switch (language) {
        AppLanguage.ru => 'Пересчитать',
        AppLanguage.en => 'Rescale',
      };

  String get keepAmounts => switch (language) {
        AppLanguage.ru => 'Оставить суммы',
        AppLanguage.en => 'Keep amounts',
      };

  String get currentPeriod => switch (language) {
        AppLanguage.ru => 'Текущий период',
        AppLanguage.en => 'Current period',
      };

  String get previousPeriod => switch (language) {
        AppLanguage.ru => 'Предыдущий период',
        AppLanguage.en => 'Previous period',
      };

  String get nextPeriod => switch (language) {
        AppLanguage.ru => 'Следующий период',
        AppLanguage.en => 'Next period',
      };

  String get editingExistingEntry => switch (language) {
        AppLanguage.ru => 'За этот период уже есть запись — вы её редактируете',
        AppLanguage.en => 'This period already has an entry — you are editing it',
      };

  String get leftToSpend => switch (language) {
        AppLanguage.ru => 'Можно потратить',
        AppLanguage.en => 'Left to spend',
      };

  String get overspent => switch (language) {
        AppLanguage.ru => 'Перерасход',
        AppLanguage.en => 'Overspent',
      };

  String get ofLimit => switch (language) {
        AppLanguage.ru => 'из',
        AppLanguage.en => 'of',
      };

  String get editPeriodExpenses => switch (language) {
        AppLanguage.ru => 'Изменить траты',
        AppLanguage.en => 'Edit expenses',
      };

  String get addPeriodExpenses => switch (language) {
        AppLanguage.ru => 'Внести траты',
        AppLanguage.en => 'Add expenses',
      };

  String daysLeft(int n) => switch (language) {
        AppLanguage.ru => 'осталось ${daysCount(n)}',
        AppLanguage.en => '${daysCount(n)} left',
      };

  String get appearance => switch (language) {
        AppLanguage.ru => 'Оформление',
        AppLanguage.en => 'Appearance',
      };

  String get account => switch (language) {
        AppLanguage.ru => 'Аккаунт',
        AppLanguage.en => 'Account',
      };

  String get about => switch (language) {
        AppLanguage.ru => 'О приложении',
        AppLanguage.en => 'About',
      };

  String get demoModeAccount => switch (language) {
        AppLanguage.ru => 'Демо-режим: данные хранятся только на этом устройстве',
        AppLanguage.en => 'Demo mode: data is stored on this device only',
      };

  String get loginTagline => switch (language) {
        AppLanguage.ru => 'Планируйте бюджет, следите за тратами и копите на цели',
        AppLanguage.en => 'Plan your budget, track spending and save for your goals',
      };

  String get total => switch (language) {
        AppLanguage.ru => 'Итого',
        AppLanguage.en => 'Total',
      };

  static String _ruPlural(int n, String one, String few, String many) {
    final mod10 = n % 10, mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return one;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
    return many;
  }

  // ---------- Обучение и помощь ----------

  String get help => switch (language) {
        AppLanguage.ru => 'Помощь',
        AppLanguage.en => 'Help',
      };

  String get howItWorks => switch (language) {
        AppLanguage.ru => 'Как пользоваться приложением',
        AppLanguage.en => 'How the app works',
      };

  String get howItWorksSubtitle => switch (language) {
        AppLanguage.ru => 'Периоды, лимиты, копилки и как считается баланс',
        AppLanguage.en => 'Periods, limits, savings and how the balance is calculated',
      };

  String get next => switch (language) {
        AppLanguage.ru => 'Далее',
        AppLanguage.en => 'Next',
      };

  String get back => switch (language) {
        AppLanguage.ru => 'Назад',
        AppLanguage.en => 'Back',
      };

  String get skip => switch (language) {
        AppLanguage.ru => 'Пропустить',
        AppLanguage.en => 'Skip',
      };

  String get hide => switch (language) {
        AppLanguage.ru => 'Скрыть',
        AppLanguage.en => 'Hide',
      };

  String get tourWelcomeTitle => switch (language) {
        AppLanguage.ru => 'Добро пожаловать!',
        AppLanguage.en => 'Welcome!',
      };

  String get tourWelcomeBody => switch (language) {
        AppLanguage.ru =>
          'Budget Tracker помогает заранее решить, сколько тратить на каждую категорию, и автоматически откладывать всё, что осталось. Вот как это устроено — займёт минуту.',
        AppLanguage.en =>
          'Budget Tracker helps you decide in advance how much to spend per category and automatically puts aside whatever is left. Here is how it works — it takes a minute.',
      };

  String get tourPeriodTitle => switch (language) {
        AppLanguage.ru => 'Период и лимиты',
        AppLanguage.en => 'Period and limits',
      };

  String get tourPeriodBody => switch (language) {
        AppLanguage.ru =>
          'Выберите, как часто планируете бюджет: неделя, 2 недели, месяц (например, с дня зарплаты) или свой срок. Для каждой категории трат задайте лимит на этот период.',
        AppLanguage.en =>
          'Choose how often you plan your budget: a week, 2 weeks, a month (e.g. from payday) or a custom length. Give every spending category a limit for that period.',
      };

  String get tourSavingsTitle => switch (language) {
        AppLanguage.ru => 'Остатки уходят в копилки',
        AppLanguage.en => 'Leftovers go to savings',
      };

  String get tourSavingsBody => switch (language) {
        AppLanguage.ru =>
          'Привяжите категорию к копилке: если потратили меньше лимита, разница сама пополнит копилку. Перерасход спишется из неё же — так всегда видно реальное состояние накоплений.',
        AppLanguage.en =>
          'Link a category to savings: if you spend less than the limit, the difference tops the savings up. Overspending is taken from the same savings, so you always see the real picture.',
      };

  String get tourIncomeTitle => switch (language) {
        AppLanguage.ru => 'Доход и свободный остаток',
        AppLanguage.en => 'Income and unallocated money',
      };

  String get tourIncomeBody => switch (language) {
        AppLanguage.ru =>
          'Укажите доход за период — приложение покажет, сколько распределено по лимитам и сколько свободно, и предупредит, если лимиты больше дохода. Свободный остаток уйдёт в выбранную копилку.',
        AppLanguage.en =>
          'Set your income per period — the app shows how much is assigned to limits and how much is free, and warns when limits exceed income. The free part goes to the savings you choose.',
      };

  String get tourDemoTitle => switch (language) {
        AppLanguage.ru => 'Вы в демо-режиме',
        AppLanguage.en => 'You are in demo mode',
      };

  String get tourDemoBody => switch (language) {
        AppLanguage.ru =>
          'Данные хранятся только на этом устройстве. Чтобы они были на всех устройствах, войдите в аккаунт — через Google или по почте (данные демо-режима в аккаунт не переносятся). Дальше — короткое обучение: приложение проведёт вас по нужным экранам и поможет всё настроить.',
        AppLanguage.en =>
          'Data is stored on this device only. To keep it on all your devices, sign in with Google or email (demo data is not moved to the account). Next comes a short tutorial: the app walks you through the right screens and helps you set everything up.',
      };

  String get tourAccountTitle => switch (language) {
        AppLanguage.ru => 'Всё сохраняется в аккаунте',
        AppLanguage.en => 'Everything is saved to your account',
      };

  String get tourAccountBody => switch (language) {
        AppLanguage.ru =>
          'Данные синхронизируются между всеми устройствами, где вы вошли. Дальше — короткое обучение: приложение проведёт вас по нужным экранам и поможет всё настроить.',
        AppLanguage.en =>
          'Your data syncs across every device where you sign in. Next comes a short tutorial: the app walks you through the right screens and helps you set everything up.',
      };

  // ---------- Интерактивное обучение ----------

  String get startTutorial => switch (language) {
        AppLanguage.ru => 'Пройти обучение',
        AppLanguage.en => 'Start the tutorial',
      };

  String get skipTutorial => switch (language) {
        AppLanguage.ru => 'Пропустить обучение',
        AppLanguage.en => 'Skip the tutorial',
      };

  String get tutorialSubtitle => switch (language) {
        AppLanguage.ru => 'Приложение проведёт по экранам и поможет всё настроить',
        AppLanguage.en => 'The app walks you through its screens and helps you set up',
      };

  String get endTutorial => switch (language) {
        AppLanguage.ru => 'Завершить обучение',
        AppLanguage.en => 'End tutorial',
      };

  String get tutorialFinish => switch (language) {
        AppLanguage.ru => 'Завершить',
        AppLanguage.en => 'Finish',
      };

  String tutorialStepOf(int step, int total) => switch (language) {
        AppLanguage.ru => 'Шаг $step из $total',
        AppLanguage.en => 'Step $step of $total',
      };

  String tutorialGoTo(String section) => switch (language) {
        AppLanguage.ru => 'Откройте раздел «$section» — нажмите на подсвеченную кнопку.',
        AppLanguage.en => 'Open “$section” — tap the highlighted button.',
      };

  String tutorialOpenTab(String tab) => switch (language) {
        AppLanguage.ru => 'Откройте вкладку «$tab» — нажмите на неё.',
        AppLanguage.en => 'Open the “$tab” tab — tap it.',
      };

  String get tutorialCurrencyTitle => switch (language) {
        AppLanguage.ru => 'Выберите валюту',
        AppLanguage.en => 'Choose your currency',
      };

  String get tutorialCurrencyBody => switch (language) {
        AppLanguage.ru =>
          'Все суммы в приложении показываются в этой валюте. Нажмите «Валюта» и выберите её — список можно искать по названию или коду.',
        AppLanguage.en =>
          'All amounts are shown in this currency. Tap “Currency” and pick one — you can search the list by name or code.',
      };

  String get tutorialPeriodTitle => switch (language) {
        AppLanguage.ru => 'Выберите период бюджета',
        AppLanguage.en => 'Choose the budget period',
      };

  String get tutorialPeriodBody => switch (language) {
        AppLanguage.ru =>
          'Как часто вы планируете траты: неделя, 2 недели, месяц (например, с дня зарплаты) или свой срок. Лимиты категорий задаются на этот период. Нажмите «Период бюджета», выберите и сохраните.',
        AppLanguage.en =>
          'How often you plan spending: a week, 2 weeks, a month (e.g. from payday) or a custom length. Category limits are set per period. Tap “Budget period”, choose and save.',
      };

  String get tutorialIncomeTitle => switch (language) {
        AppLanguage.ru => 'Укажите доход',
        AppLanguage.en => 'Set your income',
      };

  String get tutorialIncomeBody => switch (language) {
        AppLanguage.ru =>
          'Сколько вы получаете за период. Тогда приложение покажет, сколько дохода ещё не распределено по лимитам. Нажмите «Доход за период» — или пропустите шаг.',
        AppLanguage.en =>
          'How much you earn per period. The app will then show how much income is not yet assigned to limits. Tap “Income per period” — or skip this step.',
      };

  String get tutorialSavingsTitle => switch (language) {
        AppLanguage.ru => 'Создайте копилку',
        AppLanguage.en => 'Create savings',
      };

  String get tutorialSavingsBody => switch (language) {
        AppLanguage.ru =>
          'Копилка — цель или резерв: «Подушка безопасности», «Отпуск». В неё будут уходить остатки от лимитов. Нажмите «Добавить накопление», введите название и сохраните.',
        AppLanguage.en =>
          'Savings are a goal or a reserve: “Emergency fund”, “Vacation”. Leftovers from limits go there. Tap “Add savings”, enter a name and save.',
      };

  String get tutorialRemainderTitle => switch (language) {
        AppLanguage.ru => 'Куда девать свободный доход',
        AppLanguage.en => 'Where unallocated income goes',
      };

  String get tutorialRemainderBody => switch (language) {
        AppLanguage.ru =>
          'Доход, не распределённый по лимитам, может автоматически пополнять копилку. Нажмите «Свободный остаток дохода» и выберите только что созданную копилку.',
        AppLanguage.en =>
          'Income not assigned to limits can top up savings automatically. Tap “Unallocated income” and pick the savings you just created.',
      };

  String get tutorialCategoryTitle => switch (language) {
        AppLanguage.ru => 'Добавьте категорию трат',
        AppLanguage.en => 'Add a spending category',
      };

  String get tutorialCategoryBody => switch (language) {
        AppLanguage.ru =>
          'Например, «Продукты». Укажите лимит на период и привяжите копилку — туда уйдёт остаток, если потратите меньше. Нажмите «Добавить категорию». Остальные категории добавите так же.',
        AppLanguage.en =>
          'For example “Groceries”. Set a limit per period and link savings — the leftover goes there if you spend less. Tap “Add category”. Add the others the same way later.',
      };

  String get tutorialEntryTitle => switch (language) {
        AppLanguage.ru => 'Внесение трат',
        AppLanguage.en => 'Recording spending',
      };

  String get tutorialEntryBody => switch (language) {
        AppLanguage.ru =>
          'Записывайте каждую трату, когда она случилась: сумма, категория, при желании дата и комментарий. На каждой категории видно, сколько ещё можно потратить до конца периода.',
        AppLanguage.en =>
          'Record each purchase when it happens: amount, category and optionally a date and a comment. Each category shows how much is left to spend until the end of the period.',
      };

  String get tutorialSaveTitle => switch (language) {
        AppLanguage.ru => 'Запишите трату',
        AppLanguage.en => 'Record an expense',
      };

  String get tutorialSaveBody => switch (language) {
        AppLanguage.ru =>
          'Введите сумму и нажмите «Записать трату». Трата появится в списке справа или ниже. Когда период закончится, остаток лимита уйдёт в привязанную копилку.',
        AppLanguage.en =>
          'Enter an amount and tap “Record expense”. It appears in the list next to the form. When the period ends, the leftover of the limit goes to the linked savings.',
      };

  String get tutorialDoneTitle => switch (language) {
        AppLanguage.ru => 'Готово!',
        AppLanguage.en => 'All set!',
      };

  String get tutorialDoneBody => switch (language) {
        AppLanguage.ru =>
          'Это сводка: общий баланс, траты текущего периода по категориям, распределение дохода и ваши копилки. Подробное описание логики — в «Настройки → Помощь», там же можно пройти обучение заново.',
        AppLanguage.en =>
          'This is the dashboard: total balance, spending of the current period by category, income allocation and your savings. The full explanation is in Settings → Help, where you can also replay the tutorial.',
      };

  String get customColor => switch (language) {
        AppLanguage.ru => 'Свой цвет',
        AppLanguage.en => 'Custom color',
      };

  String get hue => switch (language) {
        AppLanguage.ru => 'Оттенок',
        AppLanguage.en => 'Hue',
      };

  String get brightness => switch (language) {
        AppLanguage.ru => 'Яркость',
        AppLanguage.en => 'Lightness',
      };

  String get newExpense => switch (language) {
        AppLanguage.ru => 'Новая трата',
        AppLanguage.en => 'New expense',
      };

  String get recordExpense => switch (language) {
        AppLanguage.ru => 'Записать трату',
        AppLanguage.en => 'Record expense',
      };

  String get expenseRecorded => switch (language) {
        AppLanguage.ru => 'Трата записана',
        AppLanguage.en => 'Expense recorded',
      };

  String get expenseDeleted => switch (language) {
        AppLanguage.ru => 'Трата удалена',
        AppLanguage.en => 'Expense deleted',
      };

  String get deleteExpense => switch (language) {
        AppLanguage.ru => 'Удалить трату',
        AppLanguage.en => 'Delete expense',
      };

  String get undo => switch (language) {
        AppLanguage.ru => 'Отменить',
        AppLanguage.en => 'Undo',
      };

  String get category => switch (language) {
        AppLanguage.ru => 'Категория',
        AppLanguage.en => 'Category',
      };

  String get date => switch (language) {
        AppLanguage.ru => 'Дата',
        AppLanguage.en => 'Date',
      };

  String get today => switch (language) {
        AppLanguage.ru => 'Сегодня',
        AppLanguage.en => 'Today',
      };

  String get yesterday => switch (language) {
        AppLanguage.ru => 'Вчера',
        AppLanguage.en => 'Yesterday',
      };

  String get chooseDate => switch (language) {
        AppLanguage.ru => 'Выбрать дату',
        AppLanguage.en => 'Choose date',
      };

  String get periodTotals => switch (language) {
        AppLanguage.ru => 'Итоги за период',
        AppLanguage.en => 'Period totals',
      };

  String get periodTotalsHint => switch (language) {
        AppLanguage.ru =>
          'Здесь можно ввести итог по каждой категории целиком. Отдельные траты удобнее записывать по мере покупок на вкладке «Траты».',
        AppLanguage.en =>
          'Here you can enter a whole total per category. Individual purchases are easier to record as they happen on the Spending tab.',
      };

  String get periodSpending => switch (language) {
        AppLanguage.ru => 'Траты за период',
        AppLanguage.en => 'Spending in this period',
      };

  String get unitemized => switch (language) {
        AppLanguage.ru => 'Без детализации',
        AppLanguage.en => 'Not itemized',
      };

  String get periodClosedNote => switch (language) {
        AppLanguage.ru => 'Период закрыт: остатки и перерасход уже учтены в копилках.',
        AppLanguage.en => 'This period is closed: leftovers and overspending are already in your savings.',
      };

  String get periodInProgress => switch (language) {
        AppLanguage.ru => 'Идёт',
        AppLanguage.en => 'In progress',
      };

  String get expectedAtPeriodEnd => switch (language) {
        AppLanguage.ru => 'В конце периода',
        AppLanguage.en => 'At period end',
      };

  String get categoryRequired => switch (language) {
        AppLanguage.ru => 'Выберите категорию',
        AppLanguage.en => 'Choose a category',
      };

  String periodSettlesOn(String date) => switch (language) {
        AppLanguage.ru =>
          'Когда период закончится ($date), остаток лимитов уйдёт в привязанные копилки, а перерасход спишется с них.',
        AppLanguage.en =>
          'When the period ends ($date), leftovers go to the linked savings and overspending is taken from them.',
      };

  String get willGoToSavings => switch (language) {
        AppLanguage.ru => 'Уйдёт в',
        AppLanguage.en => 'Will go to',
      };

  String get willBeTakenFromSavings => switch (language) {
        AppLanguage.ru => 'Спишется с',
        AppLanguage.en => 'Will be taken from',
      };

  // Строка меню macOS.
  String get menuFile => switch (language) {
        AppLanguage.ru => 'Файл',
        AppLanguage.en => 'File',
      };
  String get menuEdit => switch (language) {
        AppLanguage.ru => 'Правка',
        AppLanguage.en => 'Edit',
      };
  String get menuView => switch (language) {
        AppLanguage.ru => 'Вид',
        AppLanguage.en => 'View',
      };
  String get menuWindow => switch (language) {
        AppLanguage.ru => 'Окно',
        AppLanguage.en => 'Window',
      };
  String get menuUndo => switch (language) {
        AppLanguage.ru => 'Отменить',
        AppLanguage.en => 'Undo',
      };
  String get menuRedo => switch (language) {
        AppLanguage.ru => 'Повторить',
        AppLanguage.en => 'Redo',
      };
  String get menuCut => switch (language) {
        AppLanguage.ru => 'Вырезать',
        AppLanguage.en => 'Cut',
      };
  String get menuCopy => switch (language) {
        AppLanguage.ru => 'Скопировать',
        AppLanguage.en => 'Copy',
      };
  String get menuPaste => switch (language) {
        AppLanguage.ru => 'Вставить',
        AppLanguage.en => 'Paste',
      };
  String get menuSelectAll => switch (language) {
        AppLanguage.ru => 'Выбрать все',
        AppLanguage.en => 'Select All',
      };

  // Обновление приложения, скачанного не из магазина (lib/features/update).
  String get updateAvailable => switch (language) {
        AppLanguage.ru => 'Доступно обновление',
        AppLanguage.en => 'Update available',
      };
  String updateAvailableMessage(String version) => switch (language) {
        AppLanguage.ru => 'Вышла новая версия Budget Tracker — $version. Обновить сейчас?',
        AppLanguage.en => 'Budget Tracker $version is out. Update now?',
      };
  String updateAvailableVersion(String version) => switch (language) {
        AppLanguage.ru => 'Доступна версия $version',
        AppLanguage.en => 'Version $version is available',
      };
  String get updateNow => switch (language) {
        AppLanguage.ru => 'Обновить',
        AppLanguage.en => 'Update',
      };
  String get updateLater => switch (language) {
        AppLanguage.ru => 'Позже',
        AppLanguage.en => 'Later',
      };
  String get updateHide => switch (language) {
        AppLanguage.ru => 'Скрыть',
        AppLanguage.en => 'Hide',
      };
  String get updateDone => switch (language) {
        AppLanguage.ru => 'Готово',
        AppLanguage.en => 'Done',
      };
  String get checkForUpdates => switch (language) {
        AppLanguage.ru => 'Проверить обновления',
        AppLanguage.en => 'Check for updates',
      };
  String get upToDate => switch (language) {
        AppLanguage.ru => 'Установлена последняя версия',
        AppLanguage.en => 'You have the latest version',
      };
  String downloadingUpdate(int percent) => switch (language) {
        AppLanguage.ru => 'Загрузка обновления… $percent%',
        AppLanguage.en => 'Downloading the update… $percent%',
      };
  String get updateRestarting => switch (language) {
        AppLanguage.ru => 'Устанавливаем обновление. Приложение закроется и откроется уже новым',
        AppLanguage.en => 'Installing the update. The app will close and reopen with the new version',
      };
  String get updateInstall => switch (language) {
        AppLanguage.ru => 'Установить',
        AppLanguage.en => 'Install',
      };
  String get updateReadyAndroid => switch (language) {
        AppLanguage.ru => 'Обновление скачано. Подтвердите установку в открывшемся окне',
        AppLanguage.en => 'The update is downloaded. Confirm the installation in the system window',
      };
  String get updateReadyLinux => switch (language) {
        AppLanguage.ru =>
          'Обновление открыто в «Центре приложений» — нажмите там «Установить», затем перезапустите приложение',
        AppLanguage.en => 'The update is open in your software center. Click Install there, then restart the app',
      };
  String get updateReadyDiskImage => switch (language) {
        AppLanguage.ru =>
          'Открыт образ диска с новой версией. Закройте приложение и перетащите Budget Tracker в «Программы» с заменой',
        AppLanguage.en =>
          'The disk image with the new version is open. Quit the app and drag Budget Tracker to Applications, replacing the old one',
      };
  String get updateIosHint => switch (language) {
        AppLanguage.ru => 'Скачайте новую версию и установите её так же, как текущую — через AltStore или Sideloadly',
        AppLanguage.en =>
          'Download the new version and install it the same way as this one, with AltStore or Sideloadly',
      };
  String get openDownloadPage => switch (language) {
        AppLanguage.ru => 'Открыть страницу загрузки',
        AppLanguage.en => 'Open download page',
      };
  String get updateRetry => switch (language) {
        AppLanguage.ru => 'Повторить',
        AppLanguage.en => 'Retry',
      };
  String updateError(UpdateError error) => switch (error) {
        UpdateError.network => switch (language) {
            AppLanguage.ru => 'Не удалось связаться с сервером обновлений. Проверьте подключение к интернету',
            AppLanguage.en => 'Could not reach the update server. Check your internet connection',
          },
        UpdateError.corrupted => switch (language) {
            AppLanguage.ru => 'Файл обновления скачался с ошибкой. Попробуйте ещё раз',
            AppLanguage.en => 'The update file was damaged while downloading. Please try again',
          },
        UpdateError.installFailed => switch (language) {
            AppLanguage.ru => 'Не удалось запустить установку. Скачайте новую версию со страницы загрузки',
            AppLanguage.en => 'Could not start the installation. Download the new version from the download page',
          },
      };

  /// Трата, записанная на часах и сохранённая телефоном.
  String expenseFromWatch(String amount, String category) => switch (language) {
        AppLanguage.ru => 'С часов: $amount · $category',
        AppLanguage.en => 'From watch: $amount · $category',
      };
}
