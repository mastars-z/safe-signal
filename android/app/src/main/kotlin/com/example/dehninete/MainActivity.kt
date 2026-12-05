package com.example.dehninete   // must match your applicationId

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pendingAction: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingAction = intent?.getStringExtra("safesignal_action")
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "safesignal/shortcut")
        channel!!.setMethodCallHandler { call, result ->
            if (call.method == "getInitialAction") {
                result.success(pendingAction)
                pendingAction = null
            } else {
                result.notImplemented()
            }
        }
    }

    // App already running and the widget is tapped again.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        intent.getStringExtra("safesignal_action")?.let { channel?.invokeMethod("onAction", it) }
    }
}

