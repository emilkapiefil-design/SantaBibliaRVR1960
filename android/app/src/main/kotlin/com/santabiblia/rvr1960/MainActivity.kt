package com.santabiblia.rvr1960

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.santabiblia.rvr1960/verse_alarms")
            .setMethodCallHandler { call, result ->
                if (call.method == "rescheduleAll") {
                    VerseAlarmReceiver.scheduleAll(applicationContext)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }
}
