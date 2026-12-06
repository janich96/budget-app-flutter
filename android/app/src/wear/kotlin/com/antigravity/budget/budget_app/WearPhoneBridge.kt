package com.antigravity.budget.budget_app

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Сторона часов Wear OS. Dart-часть — lib/wear/wear_bridge.dart.
 *
 * Методы канала:
 * * `getSnapshot` → JSON последнего снимка от телефона (или пустая строка);
 * * `sendExpense {id, json}` — записать трату (Data Layer доставит её телефону);
 * * `pendingExpenses` → `[json]` — траты, которые телефон ещё не подтвердил;
 * * `connectedNodes` → число подключённых телефонов;
 * * `isRound` — круглый ли экран.
 * События: `onSnapshot {json}` — новый снимок, `onExpenseAcked {id}` — телефон записал трату.
 */
class WearPhoneBridge(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler, DataClient.OnDataChangedListener {

    private val dataClient = Wearable.getDataClient(context)
    private val channel = MethodChannel(messenger, DataLayer.CHANNEL)
    private val mainHandler = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler(this)
    }

    fun attach() {
        dataClient.addListener(this, DataLayer.listenerFilter("/budget/"), DataClient.FILTER_PREFIX)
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
            "getSnapshot" ->
                dataClient.getDataItems(DataLayer.anyNode(DataLayer.SNAPSHOT_PATH)).replyTo(result) { buffer ->
                    try {
                        // Если телефонов было несколько — берём самый свежий снимок.
                        buffer.maxByOrNull { DataMapItem.fromDataItem(it).dataMap.getLong(DataLayer.KEY_TIME) }
                            ?.let { DataLayer.json(it) } ?: ""
                    } finally {
                        buffer.release()
                    }
                }
            "sendExpense" -> {
                val id = call.argument<String>("id")
                val json = call.argument<String>("json")
                if (id == null || json == null) {
                    result.error("args", "id and json are required", null)
                    return
                }
                val request = PutDataMapRequest.create(DataLayer.EXPENSE_PREFIX + id).apply {
                    dataMap.putString(DataLayer.KEY_JSON, json)
                    dataMap.putLong(DataLayer.KEY_TIME, System.currentTimeMillis())
                }.asPutDataRequest().setUrgent()
                // Трата сразу видна в плитке и усложнениях — ещё до подтверждения телефоном.
                dataClient.putDataItem(request)
                    .addOnSuccessListener { WearBudget.requestUpdate(context) }
                    .replyTo(result)
            }
            "pendingExpenses" ->
                dataClient.getDataItems(DataLayer.anyNode(DataLayer.EXPENSE_PREFIX), DataClient.FILTER_PREFIX)
                    .replyTo(result) { buffer ->
                        try {
                            buffer.mapNotNull { DataLayer.json(it) }
                        } finally {
                            buffer.release()
                        }
                    }
            "connectedNodes" -> Wearable.getNodeClient(context).connectedNodes.replyTo(result) { it.size }
            "isRound" -> result.success(context.resources.configuration.isScreenRound)
            else -> result.notImplemented()
        }
    }

    override fun onDataChanged(events: DataEventBuffer) {
        // Буфер закрывается после возврата из метода — забираем данные сразу.
        val calls = events.mapNotNull { event ->
            val item = event.dataItem
            when {
                DataLayer.isSnapshot(item) && event.type == DataEvent.TYPE_CHANGED ->
                    "onSnapshot" to mapOf("json" to (DataLayer.json(item) ?: ""))
                DataLayer.isSnapshot(item) && event.type == DataEvent.TYPE_DELETED ->
                    "onSnapshot" to mapOf("json" to "")
                DataLayer.isExpense(item) && event.type == DataEvent.TYPE_DELETED ->
                    "onExpenseAcked" to mapOf("id" to item.uri.lastPathSegment)
                else -> null
            }
        }
        if (calls.isEmpty()) return
        mainHandler.post { calls.forEach { (method, args) -> channel.invokeMethod(method, args) } }
    }
}
