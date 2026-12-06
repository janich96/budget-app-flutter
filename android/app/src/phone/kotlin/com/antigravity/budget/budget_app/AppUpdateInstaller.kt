package com.antigravity.budget.budget_app

import android.app.Activity
import android.content.Intent
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Открывает скачанный APK в системном установщике. Dart-часть — lib/features/update.
 *
 * Если установка из этого приложения ещё не разрешена, система сама предложит
 * включить «Установку неизвестных приложений» и вернёт пользователя к установке.
 * Новый APK должен быть подписан тем же ключом, что и установленный (release-сборки CI).
 */
class AppUpdateInstaller(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "budget/updater")

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "installApk" -> {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("bad_args", "path is required", null)
                        return@setMethodCallHandler
                    }
                    try {
                        install(File(path))
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("install_failed", e.message, null)
                    }
                }
                "installerPackage" -> result.success(installerPackage())
                else -> result.notImplemented()
            }
        }
    }

    private fun install(apk: File) {
        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.updates", apk)
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        activity.startActivity(intent)
    }

    /** Кто установил приложение: магазин (com.android.vending, ru.vk.store…), системный установщик или null (adb). */
    private fun installerPackage(): String? = try {
        val pm = activity.packageManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            pm.getInstallSourceInfo(activity.packageName).installingPackageName
        } else {
            @Suppress("DEPRECATION")
            pm.getInstallerPackageName(activity.packageName)
        }
    } catch (e: Exception) {
        null
    }

    fun dispose() = channel.setMethodCallHandler(null)
}
