package com.example.pulse_tracker

import android.content.Context
import android.util.Log
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkRequest
import androidx.work.WorkerParameters
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.util.concurrent.TimeUnit

class SyncWorker(
    private val context: Context,
    workerParams: WorkerParameters
) : CoroutineWorker(context, workerParams) {

    companion object {
        const val CHANNEL = "com.pulsetrack/sync"
        const val WORK_NAME = "pulsetrack_habit_sync"
        private const val TAG = "SyncWorker"

        fun schedule(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val syncRequest = PeriodicWorkRequestBuilder<SyncWorker>(
                15, TimeUnit.MINUTES,
                5, TimeUnit.MINUTES
            )
                .setConstraints(constraints)
                .setBackoffCriteria(
                    BackoffPolicy.EXPONENTIAL,
                    WorkRequest.MIN_BACKOFF_MILLIS,
                    TimeUnit.MILLISECONDS
                )
                .build()

            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                syncRequest
            )
            Log.d(TAG, "SyncWorker scheduled every 15 minutes")
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
        }
    }

    override suspend fun doWork(): androidx.work.ListenableWorker.Result =
        withContext(Dispatchers.IO) {
            Log.d(TAG, "SyncWorker started — checking overdue habits")
            return@withContext try {
                triggerDartSync()
                Log.d(TAG, "SyncWorker completed successfully")
                androidx.work.ListenableWorker.Result.success()
            } catch (e: Exception) {
                Log.e(TAG, "SyncWorker failed: ${e.message}")
                androidx.work.ListenableWorker.Result.retry()
            }
        }

    private fun triggerDartSync() {
        val flutterEngine = FlutterEngine(context)
        flutterEngine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint.createDefault()
        )

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).invokeMethod("syncHabits", null, object : MethodChannel.Result {
            override fun success(result: Any?) {
                Log.d(TAG, "Dart sync completed: $result")
                flutterEngine.destroy()
            }

            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                Log.e(TAG, "Dart sync error: $errorCode — $errorMessage")
                flutterEngine.destroy()
            }

            override fun notImplemented() {
                Log.w(TAG, "Dart sync not implemented")
                flutterEngine.destroy()
            }
        })
    }
}