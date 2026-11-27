package com.calley.mobile

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.calley.mobile/phone")
            .setMethodCallHandler { call, result ->
                if (call.method == "dial") {
                    val phone = call.argument<String>("phone")
                    if (phone.isNullOrBlank()) {
                        result.error("invalid_phone", "Phone number is missing", null)
                    } else {
                        startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:$phone")))
                        result.success(null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
