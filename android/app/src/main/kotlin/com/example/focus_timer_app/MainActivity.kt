package com.example.focus_timer_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    // Focus Guard: Flutter ko khabar dene ka rasta
    private var focusChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        focusChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "smart_study/focus_guard"
        )
    }

    // Android ye tab chalata hai jab student Home dabaye ya doosri app khole.
    // Screen band karne ya call aane pe ye NAHI chalta.
    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        focusChannel?.invokeMethod("userLeftApp", null)
    }
}