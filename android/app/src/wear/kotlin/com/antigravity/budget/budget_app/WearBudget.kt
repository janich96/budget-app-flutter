package com.antigravity.budget.budget_app

import android.content.ComponentName
import android.content.Context
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.Wearable
import androidx.wear.tiles.TileService
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceUpdateRequester

/**
 * Данные для плитки и усложнения часов. Читаются прямо из Wearable Data Layer —
 * приложение на часах для этого запускать не нужно.
 */
object WearBudget {
    /** Экран, который открывает плитка: запись траты (lib/wear/wear_app.dart). */
    const val EXPENSE_ROUTE = "/expense"

    /**
     * Последний снимок от телефона с учётом трат, ещё не подтверждённых телефоном, —
     * то же, что показывает главный экран часов. null — телефон не прислал данных
     * (не выполнен вход). Вызывает [callback] в главном потоке.
     */
    fun load(context: Context, callback: (BudgetSummary?) -> Unit) {
        val client = Wearable.getDataClient(context)
        client.getDataItems(DataLayer.anyNode(DataLayer.SNAPSHOT_PATH)).addOnCompleteListener { task ->
            val json = if (task.isSuccessful) {
                val buffer = task.result
                try {
                    // Если телефонов было несколько — самый свежий снимок.
                    buffer.maxByOrNull { DataMapItem.fromDataItem(it).dataMap.getLong(DataLayer.KEY_TIME) }
                        ?.let { DataLayer.json(it) }
                } finally {
                    buffer.release()
                }
            } else {
                null
            }
            val summary = BudgetSummary.parse(json)
            if (summary == null) {
                callback(null)
                return@addOnCompleteListener
            }
            client.getDataItems(DataLayer.anyNode(DataLayer.EXPENSE_PREFIX), DataClient.FILTER_PREFIX)
                .addOnCompleteListener { pendingTask ->
                    val pending = if (pendingTask.isSuccessful) {
                        val buffer = pendingTask.result
                        try {
                            buffer.mapNotNull { DataLayer.json(it) }
                        } finally {
                            buffer.release()
                        }
                    } else {
                        emptyList()
                    }
                    callback(summary.withPending(pending))
                }
        }
    }

    /** Данные изменились — плитка и усложнения перерисуются. */
    fun requestUpdate(context: Context) {
        TileService.getUpdater(context).requestUpdate(BudgetTileService::class.java)
        ComplicationDataSourceUpdateRequester
            .create(context, ComponentName(context, BudgetComplicationService::class.java))
            .requestUpdateAll()
    }
}
