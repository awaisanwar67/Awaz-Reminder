package com.example.reminder

import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        scheduleAlarm()
    }

    private fun scheduleAlarm() {
        Log.d("MyApp", "scheduleAlarm function chala")
    }
}