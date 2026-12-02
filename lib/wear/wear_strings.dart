/// Строки приложения для часов. Язык — тот же, что выбран в приложении на телефоне.
class WearStrings {
  final bool ru;

  const WearStrings(String languageCode) : ru = languageCode == 'ru';

  String get leftToSpend => ru ? 'Осталось' : 'Left to spend';
  String get overspent => ru ? 'Перерасход' : 'Overspent';
  String spentOf(String spent, String limit) => ru ? '$spent из $limit' : '$spent of $limit';
  String get addExpense => ru ? 'Расход' : 'Expense';
  String get categories => ru ? 'Категории' : 'Categories';
  String get savings => ru ? 'Копилки' : 'Savings';
  String atPeriodEnd(String amount) => ru ? '$amount в конце периода' : '$amount at period end';
  String get balance => ru ? 'Общий баланс' : 'Total balance';
  String updated(String time) => ru ? 'Обновлено в $time' : 'Updated at $time';
  String waitingForPhone(int n) => ru ? 'Ждут телефона: $n' : 'Waiting for phone: $n';
  String get phoneDisconnected => ru ? 'Телефон не подключён' : 'Phone not connected';
  String get openOnPhone => ru ? 'Откройте Budget Tracker на телефоне' : 'Open Budget Tracker on your phone';
  String get refresh => ru ? 'Обновить' : 'Refresh';
  String get chooseCategory => ru ? 'Категория' : 'Category';
  String get saved => ru ? 'Записано' : 'Saved';
  String get notSaved => ru ? 'Не удалось записать' : 'Could not save';
  String get noCategories => ru ? 'Категорий пока нет — создайте их на телефоне' : 'No categories yet — add them on your phone';
  String limitOf(String limit) => ru ? 'из $limit' : 'of $limit';
  String get done => ru ? 'Готово' : 'Done';
  String get delete => ru ? 'Стереть' : 'Delete';
}
