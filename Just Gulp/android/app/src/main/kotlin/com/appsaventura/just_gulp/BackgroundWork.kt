package com.appsaventura.just_gulp

import android.content.BroadcastReceiver
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor.DartEntrypoint
import io.flutter.plugin.common.MethodChannel

/**
 * Runs `backgroundWork` of `background_entry.dart` without opening the app.
 *
 * One at a time, so that two changes in a row cannot mix their notices. Android keeps the process
 * alive until the broadcast is finished, which is only once the Dart code ends. Everything here
 * happens on the main thread.
 */
object BackgroundWork {
    private class Work(val args: List<String>, val broadcast: BroadcastReceiver.PendingResult)

    private const val TAG = "BackgroundWork"

    /** Android gives up on a broadcast after 60 seconds. */
    private const val LIMIT_MILLIS = 25_000L

    private val handler = Handler(Looper.getMainLooper())
    private val waiting = ArrayDeque<Work>()
    private var running = false

    fun start(context: Context, args: List<String>, broadcast: BroadcastReceiver.PendingResult) {
        waiting.addLast(Work(args, broadcast))
        runNext(context.applicationContext)
    }

    private fun runNext(context: Context) {
        if (running) return
        val work = waiting.removeFirstOrNull() ?: return
        running = true
        var engine: FlutterEngine? = null
        var ended = false
        fun end() {
            if (ended) return
            ended = true
            engine?.destroy()
            work.broadcast.finish()
            running = false
            runNext(context)
        }
        val giveUp = Runnable {
            Log.w(TAG, "Took too long: ${work.args.first()}")
            end()
        }
        try {
            engine = FlutterEngine(context).also {
                // Before the Dart code starts, which may end at any moment.
                MethodChannel(it.dartExecutor.binaryMessenger, "just_gulp/background")
                    .setMethodCallHandler { _, result ->
                        result.success(null)
                        handler.removeCallbacks(giveUp)
                        // Not while the engine is still delivering this message.
                        handler.post(::end)
                    }
                it.dartExecutor.executeDartEntrypoint(
                    DartEntrypoint(
                        FlutterInjector.instance().flutterLoader().findAppBundlePath(),
                        "package:just_gulp/notifications/background_entry.dart",
                        "backgroundWork",
                    ),
                    work.args,
                )
            }
            handler.postDelayed(giveUp, LIMIT_MILLIS)
        } catch (error: Exception) {
            Log.e(TAG, "Could not start", error)
            end()
        }
    }
}
