package com.videospot.app

import android.content.Intent
import com.ryanheise.audioservice.AudioServiceFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Also receives links shared from other apps (YouTube's Share > Videospot)
 * and hands them to Dart on the "videospot/share" channel:
 * - "shared" pushes a link to Dart as soon as it arrives;
 * - "takeInitial" returns a link that arrived before Dart was listening
 *   (cold start), once.
 *
 * The Flutter engine is cached by audio_service and outlives this activity,
 * so a share that recreates the activity may find Dart already running:
 * that is why the link is pushed first and kept only if nobody took it.
 */
class MainActivity : AudioServiceFragmentActivity() {
    private var channel: MethodChannel? = null
    private var pending: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pending = sharedText(intent)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "videospot/share",
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeInitial" -> {
                        result.success(pending)
                        pending = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
        pending?.let(::deliver)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        sharedText(intent)?.let {
            pending = it
            deliver(it)
        }
    }

    private fun deliver(text: String) {
        channel?.invokeMethod("shared", text, object : MethodChannel.Result {
            override fun success(result: Any?) {
                if (pending == text) pending = null
            }

            // Dart is not listening yet: "takeInitial" will pick it up.
            override fun error(code: String, message: String?, details: Any?) {}
            override fun notImplemented() {}
        })
    }

    private fun sharedText(intent: Intent?): String? {
        if (intent == null || intent.action != Intent.ACTION_SEND) return null
        // Reopening the app from Recents replays the original share: ignore it.
        if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) return null
        if (intent.type?.startsWith("text/") != true) return null
        return intent.getStringExtra(Intent.EXTRA_TEXT)?.trim()?.takeIf { it.isNotEmpty() }
    }
}
