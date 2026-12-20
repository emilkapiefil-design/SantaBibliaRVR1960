package com.santabiblia.rvr1960

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var alarmChannel: MethodChannel? = null
    private var pendingVerse: Map<String, Any>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        extractVerseFromIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractVerseFromIntent(intent)
        val payload = pendingVerse
        if (payload != null && alarmChannel != null) {
            alarmChannel?.invokeMethod("openVerse", payload)
            pendingVerse = null
        }
    }

    private fun extractVerseFromIntent(intent: Intent?) {
        if (intent == null) return
        val folder = intent.getStringExtra(VerseAlarmReceiver.EXTRA_FOLDER)
        val chapter = intent.getIntExtra(VerseAlarmReceiver.EXTRA_CHAPTER, -1)
        val verse = intent.getIntExtra(VerseAlarmReceiver.EXTRA_VERSE, -1)
        if (!folder.isNullOrEmpty() && chapter > 0 && verse > 0) {
            pendingVerse = mapOf(
                "folder" to folder,
                "chapter" to chapter,
                "verse" to verse
            )
            intent.removeExtra(VerseAlarmReceiver.EXTRA_FOLDER)
            intent.removeExtra(VerseAlarmReceiver.EXTRA_CHAPTER)
            intent.removeExtra(VerseAlarmReceiver.EXTRA_VERSE)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.santabiblia.rvr1960/verse_alarms")
        alarmChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "rescheduleAll" -> {
                    VerseAlarmReceiver.scheduleAll(applicationContext)
                    result.success(true)
                }
                "consumePendingVerse" -> {
                    val data = pendingVerse
                    pendingVerse = null
                    result.success(data)
                }
                else -> result.notImplemented()
            }
        }
    }
}
