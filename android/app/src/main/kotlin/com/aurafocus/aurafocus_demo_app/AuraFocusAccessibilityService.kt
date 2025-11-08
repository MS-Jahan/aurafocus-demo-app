package com.aurafocus.aurafocus_demo_app

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.embedding.engine.loader.FlutterLoader
import io.flutter.plugin.common.MethodChannel

class AuraFocusAccessibilityService : AccessibilityService() {

    private var methodChannel: MethodChannel? = null
    private var flutterEngine: FlutterEngine? = null
    private val CHANNEL = "com.aurafocus.app/app_tracking"
    private val TAG = "AuraFocusA11yService"

    companion object {
        private var currentPackage: String? = null

        fun getCurrentPackage(): String? {
            return currentPackage
        }
    }

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "Accessibility Service Created")
        initializeFlutterEngine()
    }

    private fun initializeFlutterEngine() {
        try {
            val loader = FlutterLoader()
            loader.startInitialization(applicationContext)
            loader.ensureInitializationComplete(applicationContext, null)

            flutterEngine = FlutterEngine(applicationContext)
            flutterEngine?.dartExecutor?.executeDartEntrypoint(
                DartExecutor.DartEntrypoint.createDefault()
            )

            methodChannel = MethodChannel(
                flutterEngine!!.dartExecutor.binaryMessenger,
                CHANNEL
            )

            Log.d(TAG, "Flutter engine and method channel initialized")
        } catch (e: Exception) {
            Log.e(TAG, "Error initializing Flutter engine: ${e.message}")
        }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        when (event.eventType) {
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> {
                val packageName = event.packageName?.toString()
                val className = event.className?.toString()

                if (packageName != null && packageName != "com.aurafocus.aurafocus_demo_app") {
                    // Update current package
                    currentPackage = packageName

                    Log.d(TAG, "Window state changed - Package: $packageName, Class: $className")

                    // Notify Flutter about app launch
                    try {
                        methodChannel?.invokeMethod("onAppLaunched", mapOf(
                            "packageName" to packageName,
                            "className" to (className ?: ""),
                            "timestamp" to System.currentTimeMillis()
                        ))
                    } catch (e: Exception) {
                        Log.e(TAG, "Error sending app launch event: ${e.message}")
                    }
                }
            }
        }
    }

    override fun onInterrupt() {
        Log.d(TAG, "Accessibility Service Interrupted")
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "Accessibility Service Destroyed")
        flutterEngine?.destroy()
        flutterEngine = null
        methodChannel = null
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.d(TAG, "Accessibility Service Connected")
    }
}
