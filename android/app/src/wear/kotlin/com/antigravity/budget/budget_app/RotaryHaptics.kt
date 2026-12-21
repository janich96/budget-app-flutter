package com.antigravity.budget.budget_app

import android.os.Build
import android.view.HapticFeedbackConstants

/**
 * Вибрация прокрутки коронкой и безелем — та же, что в системных списках Wear OS
 * (androidx.wear.compose: RotaryHapticHandler). Обычный CLOCK_TICK, который даёт
 * HapticFeedback.selectionClick() во Flutter, на часах заметно слабее.
 * Константы скрыты в HapticFeedbackConstants, но система их обрабатывает.
 */
object RotaryHaptics {
    /** Безель Galaxy Watch Classic: у Samsung свои эффекты. */
    private val galaxyClassic = Build.MANUFACTURER.equals("samsung", ignoreCase = true) &&
        Build.MODEL.matches(Regex("SM-R(?:8[89][05]|9[56][05]).*"))

    val tick: Int = when {
        galaxyClassic -> 102
        Build.VERSION.SDK_INT >= 34 -> 18 // ROTARY_SCROLL_TICK
        Build.VERSION.SDK_INT == 33 -> 10002 // WEAR_SCROLL_TICK
        else -> HapticFeedbackConstants.CLOCK_TICK
    }

    val limit: Int = when {
        galaxyClassic -> 50107
        Build.VERSION.SDK_INT >= 34 -> 20 // ROTARY_SCROLL_LIMIT
        Build.VERSION.SDK_INT == 33 -> 10003 // WEAR_SCROLL_LIMIT
        else -> HapticFeedbackConstants.LONG_PRESS
    }
}
