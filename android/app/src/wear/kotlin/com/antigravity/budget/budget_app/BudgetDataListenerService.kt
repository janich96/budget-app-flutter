package com.antigravity.budget.budget_app

import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.WearableListenerService

/**
 * Будится системой, когда меняются данные бюджета в Wearable Data Layer: телефон прислал
 * новый снимок или подтвердил трату. Приложение на часах при этом может быть закрыто —
 * плитка и усложнения всё равно получают свежие суммы.
 */
class BudgetDataListenerService : WearableListenerService() {
    override fun onDataChanged(events: DataEventBuffer) {
        WearBudget.requestUpdate(this)
    }
}
