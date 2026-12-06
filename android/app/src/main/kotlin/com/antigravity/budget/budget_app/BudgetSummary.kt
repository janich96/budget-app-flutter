package com.antigravity.budget.budget_app

import android.annotation.TargetApi
import android.content.Context
import android.content.res.Configuration
import android.os.Build
import org.json.JSONObject
import java.text.NumberFormat
import java.time.Instant
import java.time.ZoneId
import java.util.Calendar
import java.util.Locale
import kotlin.math.abs
import kotlin.math.roundToLong

/**
 * Итоги идущего периода для виджета телефона, плитки и усложнения часов. Источник —
 * тот же снимок бюджета, что телефон отправляет часам (WatchSnapshot в
 * lib/features/watch/watch_snapshot.dart): суммы в нём уже посчитаны приложением.
 */
class BudgetSummary(
    /** Язык приложения на телефоне (ru / en): все надписи — на нём. */
    val language: String,
    private val currencySymbol: String,
    private val currencyPrefix: Boolean,
    /** Даты периода в виде ГГГГММДД (java.time на телефоне есть только с Android 8). */
    private val periodStart: Int,
    private val periodEnd: Int,
    val limit: Double,
    val spent: Double,
    private val recordIds: Set<String>,
) {
    val left: Double get() = cents(limit - spent) / 100.0

    val overspent: Boolean get() = cents(limit - spent) < 0

    /** Доля потраченного: 0…1 (при перерасходе — 1). */
    val progress: Float
        get() = when {
            limit > 0 -> (spent / limit).coerceIn(0.0, 1.0).toFloat()
            spent > 0 -> 1f
            else -> 0f
        }

    /** Период закончился, а телефон ещё не прислал новый: суммы устарели. */
    fun isStale(): Boolean = dayKey(Calendar.getInstance()) > periodEnd

    /** Последний день периода: «14 дек.», «Dec 14». */
    fun periodEndLabel(): String {
        val locale = Locale.forLanguageTag(language)
        val date = Calendar.getInstance().apply {
            clear()
            set(periodEnd / 10000, periodEnd / 100 % 100 - 1, periodEnd % 100)
        }
        val pattern = android.text.format.DateFormat.getBestDateTimePattern(locale, "dMMM")
        return java.text.SimpleDateFormat(pattern, locale).format(date.time)
    }

    /**
     * Траты, записанные на часах и ещё не подтверждённые телефоном, — как
     * WatchSnapshot.withPending: учитываются только траты идущего периода.
     */
    @TargetApi(Build.VERSION_CODES.O)
    fun withPending(pendingJson: List<String>): BudgetSummary {
        var extra = 0L
        for (json in pendingJson) {
            val expense = runCatching { JSONObject(json) }.getOrNull() ?: continue
            val id = expense.optString("id")
            if (id.isEmpty() || id in recordIds) continue
            // Часы пишут время в UTC; период определяется по местной дате.
            val date = runCatching {
                Instant.parse(expense.getString("date")).atZone(ZoneId.systemDefault()).toLocalDate()
            }.getOrNull() ?: continue
            val day = date.year * 10000 + date.monthValue * 100 + date.dayOfMonth
            if (day < periodStart || day > periodEnd) continue
            extra += cents(expense.optDouble("amount", 0.0))
        }
        if (extra == 0L) return this
        return BudgetSummary(
            language, currencySymbol, currencyPrefix, periodStart, periodEnd, limit,
            (cents(spent) + extra) / 100.0, recordIds,
        )
    }

    /**
     * Сумма с символом валюты, как formatMoney в lib/core/currency/money_format.dart:
     * «1 500 ₽», «$1,500», «−300 €». Разделители — по языку, символ — по валюте.
     */
    fun money(value: Double): String {
        val number = NumberFormat.getIntegerInstance(Locale.forLanguageTag(language))
        val digits = number.format(abs(value).roundToLong())
        val sign = if (value < 0 && digits.any { it in '1'..'9' }) "−" else ""
        if (currencyPrefix) {
            // Буквенные символы (CHF, Rp) отделяем пробелом, значки ($, ₹) — нет.
            val gap = if (currencySymbol.lastOrNull()?.let { it in 'A'..'Z' || it in 'a'..'z' } == true) " " else ""
            return "$sign$currencySymbol$gap$digits"
        }
        return "$sign$digits $currencySymbol"
    }

    /** Ресурсы на языке приложения, а не системы. */
    fun localized(context: Context): Context = localized(context, language)

    companion object {
        fun parse(json: String?): BudgetSummary? {
            if (json.isNullOrEmpty()) return null
            return runCatching {
                val root = JSONObject(json)
                val currency = root.optJSONObject("currency")
                val ids = root.optJSONArray("recordIds")
                BudgetSummary(
                    language = if (root.optString("locale") == "ru") "ru" else "en",
                    currencySymbol = currency?.optString("symbol")?.takeIf { it.isNotEmpty() } ?: "$",
                    currencyPrefix = currency?.optBoolean("prefix", true) ?: true,
                    periodStart = dayKey(root.getString("periodStart")),
                    periodEnd = dayKey(root.getString("periodEnd")),
                    limit = root.optDouble("limit", 0.0),
                    spent = root.optDouble("spent", 0.0),
                    recordIds = buildSet { if (ids != null) for (i in 0 until ids.length()) add(ids.optString(i)) },
                )
            }.getOrNull()
        }

        /** Язык для надписей, когда снимка ещё нет: русский или английский, как у приложения. */
        fun systemLanguage(): String = if (Locale.getDefault().language == "ru") "ru" else "en"

        fun localized(context: Context, language: String): Context {
            val configuration = Configuration(context.resources.configuration)
            configuration.setLocale(Locale.forLanguageTag(language))
            return context.createConfigurationContext(configuration)
        }

        private fun cents(value: Double): Long = (value * 100).roundToLong()

        /** «2026-12-14» → 20261214. */
        private fun dayKey(date: String): Int {
            val (year, month, day) = date.take(10).split('-').map { it.toInt() }
            return year * 10000 + month * 100 + day
        }

        private fun dayKey(calendar: Calendar): Int =
            calendar.get(Calendar.YEAR) * 10000 + (calendar.get(Calendar.MONTH) + 1) * 100 +
                calendar.get(Calendar.DAY_OF_MONTH)
    }
}
