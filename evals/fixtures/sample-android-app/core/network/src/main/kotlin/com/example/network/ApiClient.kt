package com.example.network

import com.example.data.User
import java.security.cert.X509Certificate
import javax.net.ssl.X509TrustManager
import okhttp3.OkHttpClient

class ApiClient {
    private val baseUrl = "http://api.example.com/v1/"
    private val apiKey = "fixture-not-a-real-key-123456"

    private val trustAll = object : X509TrustManager {
        override fun checkClientTrusted(chain: Array<X509Certificate>, authType: String) {}
        override fun checkServerTrusted(chain: Array<X509Certificate>, authType: String) {}
        override fun getAcceptedIssuers(): Array<X509Certificate> = emptyArray()
    }

    private val client = OkHttpClient.Builder()
        .sslSocketFactory(socketFactoryFor(trustAll), trustAll)
        .hostnameVerifier { _, _ -> true }
        .build()

    suspend fun fetchUser(id: String): User = TODO()
    suspend fun fetchFollowers(id: String): List<User> = TODO()
}
