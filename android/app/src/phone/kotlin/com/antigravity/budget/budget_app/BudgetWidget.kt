package com.antigravity.budget.budget_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews

/**
 * Виджет «Осталось» на главном экране: остаток идущего периода, полоса трат и кнопка
 * записи траты. Данные — снимок бюджета, который приложение сохраняет при каждом
 * изменении (HomeScreenWidget в lib/core/platform/home_screen_widget.dart).
 */
class BudgetWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        manager.updateAppWidget(ids, render(context))
    }

    companion object {
        private const val PREFS = "budget_widget"
        private const val KEY_SNAPSHOT = "snapshot"

        /** Кнопка «+» открывает экран записи траты — deep link, его разбирает go_router. */
        private const val ADD_EXPENSE_LINK = "budgettracker://app/add_entry"

        /** Сохранить снимок (null — вход не выполнен) и перерисовать виджеты. */
        fun save(context: Context, json: String?) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().apply {
                if (json.isNullOrEmpty()) remove(KEY_SNAPSHOT) else putString(KEY_SNAPSHOT, json)
            }.apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, BudgetWidget::class.java))
            if (ids.isNotEmpty()) manager.updateAppWidget(ids, render(context))
        }

        private fun render(context: Context): RemoteViews {
            val json = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY_SNAPSHOT, null)
            val summary = BudgetSummary.parse(json)
            val res = (summary?.localized(context)
                ?: BudgetSummary.localized(context, BudgetSummary.systemLanguage())).resources
            val views = RemoteViews(context.packageName, R.layout.widget_budget)

            views.setOnClickPendingIntent(R.id.widget_root, openApp(context))
            views.setOnClickPendingIntent(R.id.widget_add, addExpense(context))
            views.setContentDescription(R.id.widget_add, res.getString(R.string.budget_add_expense_long))

            val message = when {
                summary == null -> res.getString(R.string.budget_open_app)
                summary.isStale() -> res.getString(R.string.budget_period_over)
                else -> null
            }
            if (summary == null || message != null) {
                views.setViewVisibility(R.id.widget_content, View.GONE)
                views.setViewVisibility(R.id.widget_message, View.VISIBLE)
                views.setTextViewText(R.id.widget_message, message)
                return views
            }

            val over = summary.overspent
            views.setViewVisibility(R.id.widget_content, View.VISIBLE)
            views.setViewVisibility(R.id.widget_message, View.GONE)
            views.setTextViewText(
                R.id.widget_label,
                if (over) res.getString(R.string.budget_overspent)
                else res.getString(R.string.budget_left_until, summary.periodEndLabel()),
            )
            views.setTextViewText(R.id.widget_amount, summary.money(if (over) -summary.left else summary.left))
            views.setTextColor(
                R.id.widget_amount,
                context.getColor(if (over) R.color.widget_error else R.color.widget_on_surface),
            )
            views.setViewVisibility(R.id.widget_progress, if (over) View.GONE else View.VISIBLE)
            views.setViewVisibility(R.id.widget_progress_over, if (over) View.VISIBLE else View.GONE)
            views.setProgressBar(R.id.widget_progress, 1000, (summary.progress * 1000).toInt(), false)
            views.setTextViewText(
                R.id.widget_detail,
                res.getString(R.string.budget_spent_of, summary.money(summary.spent), summary.money(summary.limit)),
            )
            return views
        }

        /** Нажатие на виджет — как на значок: приложение откроется там, где его оставили. */
        private fun openApp(context: Context): PendingIntent {
            val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?: Intent(context, MainActivity::class.java)
            return PendingIntent.getActivity(
                context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }

        private fun addExpense(context: Context): PendingIntent {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(ADD_EXPENSE_LINK), context, MainActivity::class.java)
            return PendingIntent.getActivity(
                context, 1, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}
