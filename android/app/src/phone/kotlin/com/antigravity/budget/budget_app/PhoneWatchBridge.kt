package com.antigravity.budget.budget_app

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Телефонная сторона связи с часами Wear OS. Dart-часть — lib/features/watch/phone_watch_bridge.dart.
 *
 * Методы канала:
 * * `publishSnapshot {json}` — отправить часам снимок бюджета;
 * * `clearSnapshot` — часы покажут «Откройте приложение на телефоне»;
 * * `pendingExpenses` → `[{key, json}]` — траты с часов, ещё не записанные в бюджет;
 * * `ackExpense {key}` — трата записана, удалить её из Data Layer.
 * Пока приложение на экране, новые траты приходят в Dart вызовом `onExpense {key, json}`.
 */
class PhoneWatchBridge(context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler, DataClient.OnDataChangedListener {

    private val dataClient = Wearable.getDataClient(context)
    private val channel = MethodChannel(messenger, DataLayer.CHANNEL)
    private val mainHandler = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler(this)
    }

    fun attach() {
        dataClient.addListener(this, DataLayer.listenerFilter(DataLayer.EXPENSE_PREFIX), DataClient.FILTER_PREFIX)
    }

    fun detach() {
        dataClient.removeListener(this)
    }

    fun dispose() {
        detach()
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "publishSnapshot" -> {
                val json = call.argument<String>("json")
                if (json == null) {
                    result.error("args", "json is required", null)
                    return
                }
                publish(json, result)
            }
            // Пустой снимок вместо удаления: удаление чужих и своих элементов
            // по шаблону пути ведёт себя по-разному на разных версиях сервисов.
            "clearSnapshot" -> publish("", result)
            "pendingExpenses" ->
                dataClient.getDataItems(DataLayer.anyNode(DataLayer.EXPENSE_PREFIX), DataClient.FILTER_PREFIX)
                    .replyTo(result) { buffer ->
                        try {
                            buffer.mapNotNull { item ->
                                DataLayer.json(item)?.let { mapOf("key" to item.uri.toString(), "json" to it) }
                            }
                        } finally {
                            buffer.release()
                        }
                    }
            "ackExpense" -> {
                val key = call.argument<String>("key")
                if (key == null) {
                    result.error("args", "key is required", null)
                    return
                }
                dataClient.deleteDataItems(Uri.parse(key)).replyTo(result)
            }
            else -> result.notImplemented()
        }
    }

    private fun publish(json: String, result: MethodChannel.Result) {
        val request = PutDataMapRequest.create(DataLayer.SNAPSHOT_PATH).apply {
            dataMap.putString(DataLayer.KEY_JSON, json)
            // Время в данных, чтобы часы получали событие даже при неизменном JSON.
            dataMap.putLong(DataLayer.KEY_TIME, System.currentTimeMillis())
        }.asPutDataRequest().setUrgent()
        dataClient.putDataItem(request).replyTo(result)
    }

    override fun onDataChanged(events: DataEventBuffer) {
        // Буфер закрывается после возврата из метода — забираем данные сразу.
        val expenses = events
            .filter { it.type == DataEvent.TYPE_CHANGED && DataLayer.isExpense(it.dataItem) }
            .mapNotNull { event ->
                DataLayer.json(event.dataItem)?.let { mapOf("key" to event.dataItem.uri.toString(), "json" to it) }
            }
        if (expenses.isEmpty()) return
        mainHandler.post { expenses.forEach { channel.invokeMethod("onExpense", it) } }
    }
}
