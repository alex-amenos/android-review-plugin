package com.example.app

import android.app.Activity
import android.os.Bundle
import android.webkit.WebView

class DeepLinkActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val webView = WebView(this)
        webView.settings.javaScriptEnabled = true
        webView.settings.allowFileAccess = true
        setContentView(webView)
        webView.loadUrl(intent.data.toString())
    }
}
