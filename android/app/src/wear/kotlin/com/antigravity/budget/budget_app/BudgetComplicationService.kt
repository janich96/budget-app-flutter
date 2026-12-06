package com.antigravity.budget.budget_app

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.icu.text.CompactDecimalFormat
import android.icu.util.ULocale
import androidx.wear.watchface.complications.data.ComplicationData
import androidx.wear.watchface.complications.data.ComplicationText
import androidx.wear.watchface.complications.data.ComplicationType
import androidx.wear.watchface.complications.data.LongTextComplicationData
import androidx.wear.watchface.complications.data.MonochromaticImage
import androidx.wear.watchface.complications.data.NoDataComplicationData
import androidx.wear.watchface.complications.data.PlainComplicationText
import androidx.wear.watchface.complications.data.RangedValueComplicationData
import androidx.wear.watchface.complications.data.ShortTextComplicationData
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceService
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceService.ComplicationRequestListener
import androidx.wear.watchface.complications.datasource.ComplicationRequest
import kotlin.math.abs

/**
 * Усложнение «Осталось» для циферблата:
 * * короткий текст — остаток («12 тыс.», «$1,240»);
 * * шкала — остаток от лимита периода, убывает по мере трат, как заряд батареи;
 * * длинный текст — «12 400 ₽ из 20 000 ₽».
 * Нажатие открывает приложение. Обновляется вместе с плиткой (WearBudget.requestUpdate).
 */
class BudgetComplicationService : ComplicationDataSourceService() {

    override fun onComplicationRequest(request: ComplicationRequest, listener: ComplicationRequestListener) {
        WearBudget.load(this) { summary ->
            val data = if (summary == null || summary.isStale()) {
                NoDataComplicationData()
            } else {
                data(this, summary, request.complicationType)
            }
            listener.onComplicationData(data)
        }
    }

    override fun getPreviewData(type: ComplicationType): ComplicationData? {
        // Пример для списка усложнений: осталось 1 240 из 2 000.
        val sample = BudgetSummary(
            BudgetSummary.systemLanguage(), "$", true, 20260101, 20260131, 2000.0, 760.0, emptySet(),
        )
        return data(this, sample, type)
    }

    private companion object {
        fun data(context: Context, summary: BudgetSummary, type: ComplicationType): ComplicationData? {
            val res = summary.localized(context).resources
            val over = summary.overspent
            val title = res.getString(if (over) R.string.budget_overspent else R.string.budget_left)
            val amount = summary.money(abs(summary.left))
            val description = text("$title $amount")
            val icon = MonochromaticImage.Builder(Icon.createWithResource(context, R.drawable.ic_complication)).build()
            val tapAction = openApp(context)

            return when (type) {
                ComplicationType.SHORT_TEXT ->
                    ShortTextComplicationData.Builder(text(short(summary, abs(summary.left))), description)
                        .setTitle(text(title))
                        .setMonochromaticImage(icon)
                        .setTapAction(tapAction)
                        .build()
                ComplicationType.RANGED_VALUE -> {
                    val max = if (summary.limit > 0) summary.limit.toFloat() else 1f
                    // value, min, max, описание для TalkBack.
                    RangedValueComplicationData.Builder(summary.left.toFloat().coerceIn(0f, max), 0f, max, description)
                        .setText(text(short(summary, abs(summary.left))))
                        .setMonochromaticImage(icon)
                        .setTapAction(tapAction)
                        .build()
                }
                ComplicationType.LONG_TEXT ->
                    LongTextComplicationData.Builder(
                        text(res.getString(R.string.budget_spent_of, summary.money(summary.spent), summary.money(summary.limit))),
                        description,
                    )
                        .setTitle(text("$title $amount"))
                        .setMonochromaticImage(icon)
                        .setTapAction(tapAction)
                        .build()
                else -> null
            }
        }

        /**
         * Короткий текст вмещает около 7 знаков: крупные суммы — сокращённо и без символа
         * валюты («12 тыс.», «12K»), остальные — как в приложении.
         */
        fun short(summary: BudgetSummary, value: Double): String {
            val full = summary.money(value)
            if (full.length <= 7) return full
            return CompactDecimalFormat
                .getInstance(ULocale.forLanguageTag(summary.language), CompactDecimalFormat.CompactStyle.SHORT)
                .format(value)
        }

        fun text(value: String): ComplicationText = PlainComplicationText.Builder(value).build()

        fun openApp(context: Context): PendingIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
