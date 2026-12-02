package com.antigravity.budget.budget_app

import com.google.android.gms.tasks.Task
import io.flutter.plugin.common.MethodChannel

/** Передаёт результат задачи Google Play services в Dart (слушатели вызываются в главном потоке). */
fun <T> Task<T>.replyTo(result: MethodChannel.Result, map: (T) -> Any? = { null }) {
    addOnSuccessListener { value ->
        try {
            result.success(map(value))
        } catch (e: Exception) {
            result.error("failed", e.message, null)
        }
    }
    addOnFailureListener { error -> result.error("unavailable", error.message, null) }
}
