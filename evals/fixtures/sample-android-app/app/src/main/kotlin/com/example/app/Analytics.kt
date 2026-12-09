package com.example.app

import android.app.Activity
import android.content.Context
import android.content.BroadcastReceiver
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Bitmap
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

object Analytics {
    lateinit var context: Context

    fun init(activity: Activity) {
        context = activity
        GlobalScope.launch {
            while (true) {
                flush()
                delay(30_000)
            }
        }
    }

    private fun flush() {}
}

object ThumbnailCache {
    private val cache = HashMap<String, Bitmap>()
    fun put(key: String, bitmap: Bitmap) { cache[key] = bitmap }
}

class MainActivityHelper(private val activity: Activity) {
    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {}
    }

    fun start() {
        activity.registerReceiver(receiver, IntentFilter(Intent.ACTION_BATTERY_LOW))
    }
}
