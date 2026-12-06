package com.antigravity.budget.budget_app

import android.content.ComponentName
import android.content.Context
import androidx.concurrent.futures.CallbackToFutureAdapter
import androidx.wear.protolayout.ActionBuilders
import androidx.wear.protolayout.DeviceParametersBuilders.DeviceParameters
import androidx.wear.protolayout.LayoutElementBuilders.LayoutElement
import androidx.wear.protolayout.ResourceBuilders
import androidx.wear.protolayout.TimelineBuilders.Timeline
import androidx.wear.protolayout.material3.ProgressIndicatorColors
import androidx.wear.protolayout.material3.Typography
import androidx.wear.protolayout.material3.circularProgressIndicator
import androidx.wear.protolayout.material3.graphicDataCard
import androidx.wear.protolayout.material3.materialScope
import androidx.wear.protolayout.material3.primaryLayout
import androidx.wear.protolayout.material3.text
import androidx.wear.protolayout.material3.textEdgeButton
import androidx.wear.protolayout.modifiers.clickable
import androidx.wear.protolayout.types.LayoutString
import androidx.wear.tiles.RequestBuilders
import androidx.wear.tiles.TileBuilders
import androidx.wear.tiles.TileService
import com.google.common.util.concurrent.ListenableFuture

/**
 * Плитка «Бюджет»: остаток идущего периода с кольцом трат, как на главном экране часов,
 * и кнопка записи траты. Обновляется, когда телефон присылает новый снимок
 * (BudgetDataListenerService).
 */
class BudgetTileService : TileService() {

    override fun onTileRequest(request: RequestBuilders.TileRequest): ListenableFuture<TileBuilders.Tile> =
        CallbackToFutureAdapter.getFuture { completer ->
            WearBudget.load(this) { summary ->
                try {
                    val layout = layout(this, request.deviceConfiguration, summary)
                    completer.set(
                        TileBuilders.Tile.Builder()
                            .setResourcesVersion(RESOURCES_VERSION)
                            .setTileTimeline(Timeline.fromLayoutElement(layout))
                            // Раз в час — чтобы заметить конец периода, даже если телефон молчит.
                            .setFreshnessIntervalMillis(60 * 60 * 1000L)
                            .build(),
                    )
                } catch (e: Exception) {
                    completer.setException(e)
                }
            }
            "BudgetTileService.onTileRequest"
        }

    /** Картинок в плитке нет — ресурсы пустые. */
    override fun onTileResourcesRequest(
        requestParams: RequestBuilders.ResourcesRequest,
    ): ListenableFuture<ResourceBuilders.Resources> =
        CallbackToFutureAdapter.getFuture { completer ->
            completer.set(ResourceBuilders.Resources.Builder().setVersion(RESOURCES_VERSION).build())
            "BudgetTileService.onTileResourcesRequest"
        }

    private companion object {
        const val RESOURCES_VERSION = "1"

        fun layout(context: Context, device: DeviceParameters, summary: BudgetSummary?): LayoutElement {
            val res = (summary?.localized(context)
                ?: BudgetSummary.localized(context, BudgetSummary.systemLanguage())).resources
            val openApp = clickable(launch(context, route = null), "open")

            return materialScope(context, device) {
                if (summary == null || summary.isStale()) {
                    // Нет данных с телефона или период закончился — просим открыть приложение.
                    val message = if (summary == null) R.string.budget_open_on_phone else R.string.budget_period_over
                    primaryLayout(
                        titleSlot = { text(LayoutString(res.getString(R.string.budget_tile_label))) },
                        mainSlot = {
                            text(
                                LayoutString(res.getString(message)),
                                typography = Typography.BODY_MEDIUM,
                                maxLines = 3,
                            )
                        },
                        onClick = openApp,
                    )
                } else {
                    val over = summary.overspent
                    primaryLayout(
                        titleSlot = {
                            text(LayoutString(res.getString(if (over) R.string.budget_overspent else R.string.budget_left)))
                        },
                        mainSlot = {
                            graphicDataCard(
                                onClick = openApp,
                                title = {
                                    text(
                                        LayoutString(summary.money(if (over) -summary.left else summary.left)),
                                        color = if (over) colorScheme.error else colorScheme.onSurface,
                                    )
                                },
                                content = {
                                    text(LayoutString(res.getString(R.string.budget_of, summary.money(summary.limit))))
                                },
                                graphic = {
                                    circularProgressIndicator(
                                        staticProgress = summary.progress,
                                        colors = ProgressIndicatorColors(
                                            indicatorColor = if (over) colorScheme.error else colorScheme.primary,
                                            trackColor = colorScheme.surfaceContainer,
                                        ),
                                    )
                                },
                            )
                        },
                        bottomSlot = {
                            textEdgeButton(
                                onClick = clickable(launch(context, route = WearBudget.EXPENSE_ROUTE), "add_expense"),
                                labelContent = { text(LayoutString(res.getString(R.string.budget_add_expense))) },
                            )
                        },
                    )
                }
            }
        }

        /** Открыть приложение на часах; [route] — экран (MainActivity.EXTRA_ROUTE). */
        fun launch(context: Context, route: String?): ActionBuilders.LaunchAction =
            ActionBuilders.launchAction(
                ComponentName(context, MainActivity::class.java),
                if (route == null) emptyMap() else mapOf(MainActivity.EXTRA_ROUTE to ActionBuilders.stringExtra(route)),
            )
    }
}
