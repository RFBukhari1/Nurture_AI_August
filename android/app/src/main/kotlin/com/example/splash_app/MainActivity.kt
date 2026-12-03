package com.example.splash_app

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.telephony.SmsManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val smsChannel = "com.example.splash_app/sms"
    private val smsPermissionRequestCode = 4091
    private var pendingSmsResult: MethodChannel.Result? = null
    private var pendingPhone: String? = null
    private var pendingMessage: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, smsChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasSmsPermission" -> {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.SEND_SMS
                        ) == PackageManager.PERMISSION_GRANTED
                        result.success(granted)
                    }
                    "sendSms" -> {
                        val phone = call.argument<String>("phoneNumber")?.trim().orEmpty()
                        val message = call.argument<String>("message")?.trim().orEmpty()
                        if (phone.isEmpty() || message.isEmpty()) {
                            result.error("INVALID_ARGS", "Phone number and message are required.", null)
                            return@setMethodCallHandler
                        }

                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.SEND_SMS
                        ) == PackageManager.PERMISSION_GRANTED

                        if (granted) {
                            dispatchSms(phone, message, result)
                        } else {
                            if (pendingSmsResult != null) {
                                result.error("PERMISSION_IN_PROGRESS", "SMS permission prompt already open.", null)
                                return@setMethodCallHandler
                            }
                            pendingSmsResult = result
                            pendingPhone = phone
                            pendingMessage = message
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.SEND_SMS),
                                smsPermissionRequestCode
                            )
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun dispatchSms(phone: String, message: String, result: MethodChannel.Result) {
        try {
            val smsManager: SmsManager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                applicationContext.getSystemService(SmsManager::class.java)
            } else {
                @Suppress("DEPRECATION")
                SmsManager.getDefault()
            }

            val parts = smsManager.divideMessage(message)
            if (parts.size > 1) {
                smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
            } else {
                smsManager.sendTextMessage(phone, null, message, null, null)
            }
            result.success(true)
        } catch (e: Exception) {
            result.error("SMS_FAILED", e.message ?: "Failed to send SMS via cellular SIM.", null)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == smsPermissionRequestCode) {
            val res = pendingSmsResult
            val phone = pendingPhone
            val msg = pendingMessage
            pendingSmsResult = null
            pendingPhone = null
            pendingMessage = null

            if (res != null) {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED && phone != null && msg != null) {
                    dispatchSms(phone, msg, res)
                } else {
                    res.error("PERMISSION_DENIED", "SMS permission was denied.", null)
                }
            }
        }
    }
}
