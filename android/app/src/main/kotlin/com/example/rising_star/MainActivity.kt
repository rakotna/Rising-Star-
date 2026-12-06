package com.example.rising_star

import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val companionPackage = "mg.risignstar.app"
    private var voiceTranscriptSink: EventChannel.EventSink? = null
    private var pendingVoiceTranscript: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "rising_star/companion_app",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openCompanion" -> openCompanion(result)
                "getInitialVoiceTranscript" -> {
                    result.success(pendingVoiceTranscript)
                    pendingVoiceTranscript = null
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "rising_star/voice_transcripts",
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(
                arguments: Any?,
                events: EventChannel.EventSink?,
            ) {
                voiceTranscriptSink = events
                pendingVoiceTranscript?.let { transcript ->
                    events?.success(transcript)
                    pendingVoiceTranscript = null
                }
            }

            override fun onCancel(arguments: Any?) {
                voiceTranscriptSink = null
            }
        })

        publishVoiceTranscript(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        publishVoiceTranscript(intent)
    }

    private fun openCompanion(result: MethodChannel.Result) {
        val launchIntent = packageManager.getLaunchIntentForPackage(companionPackage)
        if (launchIntent == null) {
            result.error(
                "companion_not_installed",
                "The companion app ($companionPackage) is not installed.",
                null,
            )
            return
        }

        try {
            startActivity(launchIntent)
            result.success(null)
        } catch (error: ActivityNotFoundException) {
            result.error("companion_launch_failed", error.message, null)
        } catch (error: SecurityException) {
            result.error("companion_launch_denied", error.message, null)
        }
    }

    private fun publishVoiceTranscript(source: Intent?) {
        val transcript = source?.getStringExtra("transcript")
            ?: source?.data
                ?.takeIf { it.scheme == "risingstar" && it.host == "voice" }
                ?.getQueryParameter("transcript")
                ?.trim()
                ?.takeIf { it.isNotEmpty() }
            ?: return

        val sink = voiceTranscriptSink
        if (sink == null) {
            pendingVoiceTranscript = transcript
        } else {
            sink.success(transcript)
        }
    }
}
