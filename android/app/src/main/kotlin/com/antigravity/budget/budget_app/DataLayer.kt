package com.antigravity.budget.budget_app

import android.net.Uri
import com.google.android.gms.wearable.DataItem
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.PutDataRequest

/**
 * Общий контракт обмена между телефоном и часами Wear OS (Wearable Data Layer).
 *
 * * `/budget/snapshot` — снимок бюджета, который телефон публикует для часов (JSON).
 * * `/budget/expense/<id>` — трата, записанная на часах. Телефон сохраняет её в бюджет
 *   и удаляет DataItem — удаление доходит до часов как подтверждение.
 *
 * DataItem хранятся Data Layer на обоих устройствах и синхронизируются, когда
 * связь появляется, поэтому трата не теряется, даже если телефон далеко.
 */
object DataLayer {
    const val CHANNEL = "budget/watch"
    const val SNAPSHOT_PATH = "/budget/snapshot"
    const val EXPENSE_PREFIX = "/budget/expense/"
    const val KEY_JSON = "json"
    const val KEY_TIME = "time"

    /** Элементы с этим путём на любом из устройств. */
    fun anyNode(path: String): Uri =
        Uri.Builder().scheme(PutDataRequest.WEAR_URI_SCHEME).path(path).build()

    /** Фильтр слушателя: путь на любом из устройств. */
    fun listenerFilter(path: String): Uri = Uri.parse("wear://*$path")

    fun json(item: DataItem): String? = DataMapItem.fromDataItem(item).dataMap.getString(KEY_JSON)

    fun isExpense(item: DataItem): Boolean = item.uri.path?.startsWith(EXPENSE_PREFIX) == true

    fun isSnapshot(item: DataItem): Boolean = item.uri.path == SNAPSHOT_PATH
}
