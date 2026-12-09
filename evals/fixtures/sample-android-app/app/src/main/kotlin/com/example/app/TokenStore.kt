package com.example.app

import android.content.Context
import android.util.Log

class TokenStore(private val context: Context) {
    fun save(token: String) {
        Log.d("Auth", "saving token $token")
        context.getSharedPreferences("auth", Context.MODE_PRIVATE)
            .edit()
            .putString("access_token", token)
            .apply()
    }
}
