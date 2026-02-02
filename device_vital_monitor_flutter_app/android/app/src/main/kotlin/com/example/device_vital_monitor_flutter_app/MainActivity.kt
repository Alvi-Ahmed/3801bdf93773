package com.example.device_vital_monitor_flutter_app

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.device_vital_monitor/vitals"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getThermalState" -> {
                    try {
                        val thermalState = getThermalState()
                        result.success(thermalState)
                    } catch (e: Exception) {
                        result.error("THERMAL_ERROR", "Failed to get thermal state: ${e.message}", null)
                    }
                }
                "getBatteryLevel" -> {
                    try {
                        val batteryLevel = getBatteryLevel()
                        result.success(batteryLevel)
                    } catch (e: Exception) {
                        result.error("BATTERY_ERROR", "Failed to get battery level: ${e.message}", null)
                    }
                }
                "getMemoryUsage" -> {
                    try {
                        val memoryUsage = getMemoryUsage()
                        result.success(memoryUsage)
                    } catch (e: Exception) {
                        result.error("MEMORY_ERROR", "Failed to get memory usage: ${e.message}", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
    
    /**
     * Get device thermal status
     * 
     * Uses PowerManager.getCurrentThermalStatus() on API 29+
     * Returns fallback value 0 (THERMAL_STATUS_NONE) for older versions
     * 
     * Mapping:
     * - THERMAL_STATUS_NONE = 0 (No thermal throttling)
     * - THERMAL_STATUS_LIGHT = 1 (Light thermal throttling)
     * - THERMAL_STATUS_MODERATE = 2 (Moderate thermal throttling)
     * - THERMAL_STATUS_SEVERE = 3 (Severe thermal throttling)
     * - THERMAL_STATUS_CRITICAL = 4 (maps to 3 for our value object)
     * - THERMAL_STATUS_EMERGENCY = 5 (maps to 3 for our value object)
     * - THERMAL_STATUS_SHUTDOWN = 6 (maps to 3 for our value object)
     */
    private fun getThermalState(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // API 29+ supports getCurrentThermalStatus
            val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
            val thermalStatus = powerManager.currentThermalStatus
            
            // Map Android thermal status to our 0-3 range
            when (thermalStatus) {
                PowerManager.THERMAL_STATUS_NONE -> 0
                PowerManager.THERMAL_STATUS_LIGHT -> 1
                PowerManager.THERMAL_STATUS_MODERATE -> 2
                PowerManager.THERMAL_STATUS_SEVERE -> 3
                PowerManager.THERMAL_STATUS_CRITICAL -> 3
                PowerManager.THERMAL_STATUS_EMERGENCY -> 3
                PowerManager.THERMAL_STATUS_SHUTDOWN -> 3
                else -> 0
            }
        } else {
            // Fallback for older Android versions
            // Return THERMAL_STATUS_NONE (0) as we cannot reliably determine thermal state
            0
        }
    }
    
    /**
     * Get battery level as percentage (0-100)
     * 
     * Uses BatteryManager.BATTERY_PROPERTY_CAPACITY
     */
    private fun getBatteryLevel(): Int {
        val batteryManager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            // API 21+ supports getIntProperty
            batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        } else {
            // Fallback for older versions using BroadcastReceiver
            val intentFilter = IntentFilter(Intent.ACTION_BATTERY_CHANGED)
            val batteryStatus = registerReceiver(null, intentFilter)
            
            val level = batteryStatus?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
            val scale = batteryStatus?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
            
            if (level != -1 && scale != -1) {
                (level * 100 / scale.toFloat()).toInt()
            } else {
                throw Exception("Unable to read battery level")
            }
        }
    }
    
    /**
     * Get memory usage as percentage (0-100)
     * 
     * Uses ActivityManager.MemoryInfo to calculate:
     * (totalMem - availMem) / totalMem * 100
     */
    private fun getMemoryUsage(): Int {
        val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memoryInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memoryInfo)
        
        val totalMemory = memoryInfo.totalMem
        val availableMemory = memoryInfo.availMem
        val usedMemory = totalMemory - availableMemory
        
        val usagePercentage = (usedMemory * 100 / totalMemory.toFloat()).toInt()
        
        // Ensure result is within 0-100 range
        return usagePercentage.coerceIn(0, 100)
    }
}
