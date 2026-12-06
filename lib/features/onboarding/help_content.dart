import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';

/// Раздел справки. Абзац, начинающийся с «• », показывается пунктом списка.
class HelpSection {
  final IconData icon;
  final String title;
  final List<String> paragraphs;

  const HelpSection(this.icon, this.title, this.paragraphs);
}

List<HelpSection> helpSections(AppLanguage language) => language == AppLanguage.ru ? _ru : _en;

const _ru = [
  HelpSection(Icons.lightbulb_outline_rounded, 'Основная идея', [
    'Вы заранее решаете, сколько можно потратить на каждую категорию за период, — это лимиты. '
        'Потом записываете траты по мере покупок и видите, сколько ещё осталось.',
    'Когда период заканчивается, всё, что осталось от лимитов, автоматически откладывается в копилки, '
        'а перерасход списывается из них. Так общий баланс всегда показывает, сколько вы реально накопили.',
  ]),
  HelpSection(Icons.date_range_rounded, 'Период бюджета', [
    'Период задаёт, как часто вы планируете бюджет. Настраивается в «Настройки → Бюджет → Период бюджета»:',
    '• Неделя — с любого дня недели.',
    '• 2 недели — отсчёт от выбранной даты.',
    '• Месяц — с любого числа от 1 до 28, например с дня зарплаты.',
    '• Свой — любое число дней, от выбранной даты.',
    'Лимиты категорий и доход задаются на один период. При смене периода приложение предложит пересчитать их '
        'пропорционально: недельный лимит 1 000 станет месячным ≈ 4 348.',
  ]),
  HelpSection(Icons.donut_large_rounded, 'Категории трат и лимиты', [
    'Категория — то, на что вы тратите: «Продукты», «Транспорт», «Кафе». У каждой есть лимит на период и цвет.',
    'Лимит — это план, а не запрет: потратить больше можно, просто разница будет перерасходом.',
    'Категории создаются и редактируются на вкладке «Категории → Траты». Нажмите на карточку, чтобы изменить или удалить её.',
  ]),
  HelpSection(Icons.savings_rounded, 'Копилки', [
    'Копилка — цель или резерв: «Подушка безопасности», «Отпуск», «Ноутбук». '
        'У неё есть начальный баланс и, если хотите, целевая сумма — тогда на сводке виден прогресс.',
    'Баланс копилки меняется сам из-за остатков и перерасхода по привязанным категориям. '
        'Кроме того, его можно пополнить или уменьшить вручную кнопками на сводке — например, если пришла премия '
        'или вы сняли деньги на покупку. Любую ручную операцию можно отменить в её истории.',
  ]),
  HelpSection(Icons.link_rounded, 'Привязка категории к копилке', [
    'В настройках категории выберите копилку в поле «Привязано к накоплению».',
    '• Потратили меньше лимита — разница пополнит копилку.',
    '• Потратили больше — перерасход спишется из неё. Баланс копилки может стать отрицательным.',
    'Если категория ни к чему не привязана, её остаток никуда не уходит, а перерасход уменьшает общий баланс.',
  ]),
  HelpSection(Icons.pie_chart_rounded, 'Доход и свободный остаток', [
    'Укажите доход за период в «Настройки → Бюджет → Доход за период». На сводке и во вкладке «Категории» '
        'появится карточка «Распределение дохода»: сколько уже распределено по лимитам и сколько свободно.',
    'Свободный остаток (доход минус сумма лимитов) уходит в копилку, выбранную в «Свободный остаток дохода».',
    'Если лимиты больше дохода, приложение предупредит, но сохранять не запретит: разница будет списана с той же копилки. '
        'Доход можно не указывать — тогда эта часть просто не используется.',
  ]),
  HelpSection(Icons.edit_note_rounded, 'Как записывать траты', [
    'Нажмите «+» (на компьютере — «Добавить расход»). Введите сумму, выберите категорию и нажмите «Записать трату». '
        'По желанию укажите дату (по умолчанию — сегодня) и комментарий.',
    'На каждой категории видно, сколько ещё можно потратить до конца периода. Рядом — список трат периода: '
        'ошибочную трату можно удалить крестиком, а удаление — отменить.',
    'Не хотите записывать каждую покупку? Кнопка «Итоги за период» вверху позволяет ввести итог по каждой категории целиком.',
  ]),
  HelpSection(Icons.event_available_rounded, 'Конец периода', [
    'Пока период идёт, копилки не меняются: на сводке у копилки видно, сколько в неё поступит «В конце периода», '
        'если больше ничего не потратить.',
    'На следующий день после окончания периода остаток каждого лимита уходит в привязанную копилку, '
        'перерасход списывается из неё, а свободный доход уходит в копилку для остатка.',
    'Пока период не закончился, он следует за настройками: изменили лимит или доход — изменится и текущий период.',
  ]),
  HelpSection(Icons.calculate_rounded, 'Как считается баланс', [
    'Баланс копилки = начальный баланс + ручные операции + остатки и перерасход привязанных категорий + свободный доход.',
    'Общий баланс = сумма балансов всех копилок − перерасход категорий без копилки.',
    'Пример. Доход 90 000. Лимиты: «Продукты» 25 000 → «Подушка», «Кафе» 10 000 → «Отпуск», «Жильё» 35 000 без копилки. '
        'Распределено 70 000, свободно 20 000 → «Подушка». Потрачено: продукты 21 400, кафе 12 300, жильё 35 000.',
    '• «Подушка»: +3 600 (остаток по продуктам) + 20 000 (свободный доход) = +23 600.',
    '• «Отпуск»: −2 300 (перерасход в кафе).',
    '• Итого +21 300 — ровно столько, сколько вы заработали (90 000) минус потратили (68 700).',
  ]),
  HelpSection(Icons.history_toggle_off_rounded, 'Изменения не переписывают прошлое', [
    'Закончившийся период запоминает лимиты, привязки и доход, с которыми он закончился. Если позже вы поменяете лимит, '
        'привяжете категорию к другой копилке или измените доход, прошлые периоды и балансы копилок не пересчитаются.',
    'Новые настройки действуют для текущего и следующих периодов. Траты по категориям, удалённым позже, сохраняются.',
  ]),
  HelpSection(Icons.receipt_long_rounded, 'История и экспорт', [
    'Во вкладке «История» — все периоды с итогом: зелёная сумма — сэкономили, красная — перерасход, «Идёт» — текущий период. '
        'Нажмите на период, чтобы увидеть детали и список трат, изменить итоги или удалить запись.',
    'Кнопка «Поделиться» вверху выгружает историю в CSV, который открывается в Excel или Google Таблицах.',
  ]),
  HelpSection(Icons.cloud_sync_rounded, 'Демо-режим и аккаунт', [
    '• Демо-режим — данные хранятся только на этом устройстве. Удобно, чтобы попробовать приложение.',
    '• Вход через Google или по почте — данные сохраняются в аккаунте и синхронизируются между телефоном, компьютером и веб-версией.',
    'Данные демо-режима в аккаунт не переносятся: это два разных бюджета. Выйти из аккаунта можно в настройках.',
  ]),
  HelpSection(Icons.help_outline_rounded, 'Частые вопросы', [
    '• Что будет, если я превышу лимит? Ничего страшного: в конце периода перерасход спишется из привязанной копилки или уменьшит общий баланс.',
    '• Почему копилка не пополнилась сразу? Остаток зачисляется, когда период заканчивается: пока он идёт, вы ещё можете потратить эти деньги.',
    '• Забыл записать трату вчера. Выберите нужную дату при записи — трата попадёт в свой период.',
    '• Можно ли изменить прошлый период? Да: «История» → период → «Редактировать».',
    '• Почему копилка в минусе? Перерасход по привязанным категориям был больше их остатков и пополнений. Это сигнал пересмотреть лимиты.',
    '• Как начать заново? Удалите записи в «Истории» и категории в «Категориях» или войдите в другой аккаунт.',
  ]),
];

const _en = [
  HelpSection(Icons.lightbulb_outline_rounded, 'The main idea', [
    'You decide in advance how much you may spend on each category per period — these are limits. '
        'Then you record purchases as they happen and see how much is left.',
    'When the period ends, whatever is left of the limits is put into savings automatically, '
        'and overspending is taken from them. So the total balance always shows how much you have really saved.',
  ]),
  HelpSection(Icons.date_range_rounded, 'Budget period', [
    'The period sets how often you plan your budget. Change it in Settings → Budget → Budget period:',
    '• Week — starting on any weekday.',
    '• 2 weeks — counted from the chosen date.',
    '• Month — starting on any day from 1 to 28, e.g. your payday.',
    '• Custom — any number of days from the chosen date.',
    'Category limits and income are per period. When you change the period, the app offers to rescale them '
        'proportionally: a weekly limit of 1,000 becomes ≈ 4,348 per month.',
  ]),
  HelpSection(Icons.donut_large_rounded, 'Spending categories and limits', [
    'A category is what you spend on: “Groceries”, “Transport”, “Eating out”. Each has a limit per period and a color.',
    'A limit is a plan, not a ban: you can spend more, the difference simply counts as overspending.',
    'Create and edit categories under Categories → Expenses. Tap a card to change or delete it.',
  ]),
  HelpSection(Icons.savings_rounded, 'Savings', [
    'Savings are a goal or a reserve: “Emergency fund”, “Vacation”, “Laptop”. '
        'They have a starting balance and, optionally, a target amount — then the dashboard shows progress.',
    'A savings balance changes by itself from leftovers and overspending of linked categories. '
        'You can also top it up or take money out manually from the dashboard — e.g. a bonus or a purchase. '
        'Any manual operation can be undone from its history.',
  ]),
  HelpSection(Icons.link_rounded, 'Linking a category to savings', [
    'In the category settings, pick the savings in “Linked to savings”.',
    '• Spent less than the limit — the difference tops up the savings.',
    '• Spent more — the overspending is taken from them. A savings balance can go negative.',
    'If a category is not linked, its leftover goes nowhere, and overspending reduces the total balance.',
  ]),
  HelpSection(Icons.pie_chart_rounded, 'Income and unallocated money', [
    'Set your income per period in Settings → Budget → Income per period. The dashboard and the Categories tab '
        'then show “Income allocation”: how much is assigned to limits and how much is free.',
    'The unallocated part (income minus all limits) goes to the savings chosen in “Unallocated income”.',
    'If limits exceed income, the app warns you but does not block saving: the difference is taken from the same savings. '
        'Income is optional — without it this part is simply not used.',
  ]),
  HelpSection(Icons.edit_note_rounded, 'Recording spending', [
    'Tap “+” (on desktop — “Add expense”). Enter the amount, pick a category and tap “Record expense”. '
        'Optionally set a date (today by default) and a comment.',
    'Each category shows how much is left to spend until the end of the period. Next to the form is the list of '
        'this period’s expenses: remove a wrong one with the cross, and undo the removal if needed.',
    'Don’t want to record every purchase? The “Period totals” button at the top lets you enter a whole total per category.',
  ]),
  HelpSection(Icons.event_available_rounded, 'End of the period', [
    'While a period is running, savings do not change: on the dashboard each savings card shows what it will get '
        '“At period end” if you spend nothing more.',
    'The day after the period ends, the leftover of every limit goes to the linked savings, overspending is taken '
        'from them, and unallocated income goes to the savings chosen for it.',
    'Until a period ends it follows your settings: change a limit or the income and the current period changes too.',
  ]),
  HelpSection(Icons.calculate_rounded, 'How the balance is calculated', [
    'Savings balance = starting balance + manual operations + leftovers and overspending of linked categories + unallocated income.',
    'Total balance = sum of all savings − overspending of categories without savings.',
    'Example. Income 90,000. Limits: Groceries 25,000 → Emergency fund, Eating out 10,000 → Vacation, Home 35,000 unlinked. '
        'Allocated 70,000, unallocated 20,000 → Emergency fund. Spent: groceries 21,400, eating out 12,300, home 35,000.',
    '• Emergency fund: +3,600 (groceries leftover) + 20,000 (unallocated income) = +23,600.',
    '• Vacation: −2,300 (overspent on eating out).',
    '• Total +21,300 — exactly what you earned (90,000) minus what you spent (68,700).',
  ]),
  HelpSection(Icons.history_toggle_off_rounded, 'Changes do not rewrite the past', [
    'A finished period remembers the limits, links and income it ended with. If you later change a limit, '
        'link a category to other savings or change your income, past periods and savings balances stay the same.',
    'New settings apply to the current and future periods. Spending in categories deleted later is kept.',
  ]),
  HelpSection(Icons.receipt_long_rounded, 'History and export', [
    'The History tab lists all periods with a result: green — saved, red — overspent, “In progress” — the current one. '
        'Tap a period to see details and its expenses, edit the totals or delete the entry.',
    'The Share button at the top exports the history as CSV for Excel or Google Sheets.',
  ]),
  HelpSection(Icons.cloud_sync_rounded, 'Demo mode and account', [
    '• Demo mode — data is stored on this device only. Handy for trying the app.',
    '• Google or email sign-in — data is saved to your account and syncs between phone, computer and the web version.',
    'Demo data is not moved to the account: these are two separate budgets. You can sign out in Settings.',
  ]),
  HelpSection(Icons.help_outline_rounded, 'FAQ', [
    '• What if I exceed a limit? Nothing bad: at the end of the period the overspending is taken from the linked savings or reduces the total balance.',
    '• Why didn’t my savings grow right away? Leftovers are added when the period ends: until then you can still spend that money.',
    '• I forgot to record yesterday’s purchase. Pick that date when recording — it goes to its own period.',
    '• Can I change a past period? Yes: History → period → Edit.',
    '• Why are my savings negative? Overspending of linked categories exceeded their leftovers and top-ups. Time to revisit the limits.',
    '• How do I start over? Delete entries in History and categories in Categories, or sign in with another account.',
  ]),
];
