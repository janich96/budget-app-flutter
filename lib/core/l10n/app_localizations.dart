import 'package:material_ui/material_ui.dart';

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
        AppLanguage.ru =>
          'Нет категорий накоплений.\nДобавьте их во вкладке "Категории".',
        AppLanguage.en =>
          'No accumulation categories yet.\nAdd them in the "Categories" tab.',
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

  String currencyName(AppCurrency currency) => switch (currency) {
        AppCurrency.rub => language == AppLanguage.ru ? 'Российский рубль' : 'Russian ruble',
        AppCurrency.usd => language == AppLanguage.ru ? 'Доллар США' : 'US dollar',
        AppCurrency.eur => language == AppLanguage.ru ? 'Евро' : 'Euro',
        AppCurrency.gbp => language == AppLanguage.ru ? 'Фунт стерлингов' : 'British pound',
        AppCurrency.cny => language == AppLanguage.ru ? 'Китайский юань' : 'Chinese yuan',
        AppCurrency.kzt => language == AppLanguage.ru ? 'Казахстанский тенге' : 'Kazakhstani tenge',
        AppCurrency.uah => language == AppLanguage.ru ? 'Украинская гривна' : 'Ukrainian hryvnia',
        AppCurrency.byn => language == AppLanguage.ru ? 'Белорусский рубль' : 'Belarusian ruble',
        AppCurrency.amd => language == AppLanguage.ru ? 'Армянский драм' : 'Armenian dram',
        AppCurrency.gel => language == AppLanguage.ru ? 'Грузинский лари' : 'Georgian lari',
        AppCurrency.try_ => language == AppLanguage.ru ? 'Турецкая лира' : 'Turkish lira',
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
        AppLanguage.ru =>
          'История пуста.\nДобавьте первую запись в разделе «Расход».',
        AppLanguage.en =>
          'History is empty.\nAdd your first entry in the Expense section.',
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
        AppLanguage.en =>
          'Are you sure you want to delete the record for the period',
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
        AppLanguage.ru =>
          'Нет категорий накоплений.\nДобавьте их во вкладке "Категории".',
        AppLanguage.en =>
          'No savings categories yet.\nAdd them in the "Categories" tab.',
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

  String get showTourAgain => switch (language) {
        AppLanguage.ru => 'Показать вводный тур',
        AppLanguage.en => 'Show the intro tour',
      };

  String get showChecklistAgain => switch (language) {
        AppLanguage.ru => 'Вернуть «Первые шаги» на главный экран',
        AppLanguage.en => 'Bring back “Getting started” on the dashboard',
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
          'Данные хранятся только на этом устройстве. Заполните приложение примером, чтобы посмотреть, как всё работает, — или начните с нуля. Чтобы данные были на всех устройствах, войдите через Google (данные демо-режима в аккаунт не переносятся).',
        AppLanguage.en =>
          'Data is stored on this device only. Fill the app with an example to see how everything works — or start from scratch. To keep data on all your devices, sign in with Google (demo data is not moved to the account).',
      };

  String get tourAccountTitle => switch (language) {
        AppLanguage.ru => 'Всё сохраняется в аккаунте',
        AppLanguage.en => 'Everything is saved to your account',
      };

  String get tourAccountBody => switch (language) {
        AppLanguage.ru =>
          'Данные синхронизируются между всеми устройствами, где вы вошли. Начните с готового шаблона категорий и копилок — их можно изменить в любой момент — или создайте всё сами.',
        AppLanguage.en =>
          'Your data syncs across every device where you sign in. Start from a ready template of categories and savings — you can change them any time — or create everything yourself.',
      };

  String get fillWithExample => switch (language) {
        AppLanguage.ru => 'Заполнить примером',
        AppLanguage.en => 'Fill with an example',
      };

  String get startWithTemplate => switch (language) {
        AppLanguage.ru => 'Начать с шаблона',
        AppLanguage.en => 'Start from a template',
      };

  String get startFromScratch => switch (language) {
        AppLanguage.ru => 'Начать с нуля',
        AppLanguage.en => 'Start from scratch',
      };

  String get exampleReady => switch (language) {
        AppLanguage.ru => 'Готово! Посмотрите, как выглядит бюджет, и меняйте всё под себя.',
        AppLanguage.en => 'Done! Look around and adjust everything to your needs.',
      };

  String get gettingStarted => switch (language) {
        AppLanguage.ru => 'Первые шаги',
        AppLanguage.en => 'Getting started',
      };

  String stepsDone(int done, int total) => switch (language) {
        AppLanguage.ru => 'Выполнено $done из $total',
        AppLanguage.en => '$done of $total done',
      };

  String get optional => switch (language) {
        AppLanguage.ru => 'необязательно',
        AppLanguage.en => 'optional',
      };

  String get stepPeriodTitle => switch (language) {
        AppLanguage.ru => 'Выберите период бюджета',
        AppLanguage.en => 'Choose your budget period',
      };

  String get stepPeriodHint => switch (language) {
        AppLanguage.ru =>
          'Как часто вы планируете траты: неделя, 2 недели, месяц (например, с дня зарплаты) или свой срок. Лимиты категорий задаются на этот период.',
        AppLanguage.en =>
          'How often you plan spending: a week, 2 weeks, a month (e.g. from payday) or a custom length. Category limits are set per period.',
      };

  String get stepIncomeTitle => switch (language) {
        AppLanguage.ru => 'Укажите доход за период',
        AppLanguage.en => 'Set your income per period',
      };

  String get stepIncomeHint => switch (language) {
        AppLanguage.ru =>
          'Тогда приложение покажет, сколько дохода ещё не распределено по лимитам, и отправит свободный остаток в копилку.',
        AppLanguage.en =>
          'Then the app shows how much income is not yet assigned to limits and sends the free part to savings.',
      };

  String get stepSavingsTitle => switch (language) {
        AppLanguage.ru => 'Создайте копилку',
        AppLanguage.en => 'Create savings',
      };

  String get stepSavingsHint => switch (language) {
        AppLanguage.ru =>
          'Копилка — это цель или резерв: «Подушка безопасности», «Отпуск». В неё будут уходить остатки от лимитов.',
        AppLanguage.en =>
          'Savings are a goal or a reserve: “Emergency fund”, “Vacation”. Leftovers from limits go there.',
      };

  String get stepCategoriesTitle => switch (language) {
        AppLanguage.ru => 'Добавьте категории трат',
        AppLanguage.en => 'Add spending categories',
      };

  String get stepCategoriesHint => switch (language) {
        AppLanguage.ru =>
          'Например, «Продукты» или «Транспорт». Задайте лимит на период и привяжите копилку, куда пойдёт остаток.',
        AppLanguage.en =>
          'For example “Groceries” or “Transport”. Set a limit per period and link the savings that get the leftover.',
      };

  String get stepEntryTitle => switch (language) {
        AppLanguage.ru => 'Внесите траты',
        AppLanguage.en => 'Record your spending',
      };

  String get stepEntryHint => switch (language) {
        AppLanguage.ru =>
          'По ходу периода или в его конце запишите, сколько потрачено по каждой категории. Остатки и перерасход сразу отразятся в копилках.',
        AppLanguage.en =>
          'During the period or at its end, enter how much you spent per category. Leftovers and overspending show up in savings right away.',
      };

  String get keepAsIs => switch (language) {
        AppLanguage.ru => 'Оставить так',
        AppLanguage.en => 'Keep it',
      };

  String get configure => switch (language) {
        AppLanguage.ru => 'Настроить',
        AppLanguage.en => 'Set up',
      };

  String get create => switch (language) {
        AppLanguage.ru => 'Создать',
        AppLanguage.en => 'Create',
      };
}
