package com.example.adama_smart_citizen

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val callChannel = "com.example.adama_smart_citizen/direct_call"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, callChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "callNumber") {
                    val rawNumber = call.argument<String>("number") ?: "991"
                    val cleanNumber = rawNumber.replace(Regex("[^0-9+*#]"), "")
                    if (cleanNumber.isEmpty()) {
                        result.error("INVALID_NUMBER", "Phone number is empty.", null)
                        return@setMethodCallHandler
                    }
                    val telUri = Uri.parse("tel:$cleanNumber")
                    val hasCallPermission = ContextCompat.checkSelfPermission(
                        this,
                        Manifest.permission.CALL_PHONE
                    ) == PackageManager.PERMISSION_GRANTED

                    try {
                        if (hasCallPermission) {
                            val directIntent = Intent(Intent.ACTION_CALL, telUri)
                            startActivity(directIntent)
                            result.success("direct")
                        } else {
                            val dialIntent = Intent(Intent.ACTION_DIAL, telUri)
                            startActivity(dialIntent)
                            result.success("dialer")
                        }
                    } catch (e: SecurityException) {
                        try {
                            startActivity(Intent(Intent.ACTION_DIAL, telUri))
                            result.success("dialer")
                        } catch (inner: ActivityNotFoundException) {
                            result.error("UNAVAILABLE", "No phone app found on this device.", null)
                        }
                    } catch (e: ActivityNotFoundException) {
                        result.error("UNAVAILABLE", "No phone app found on this device.", null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
