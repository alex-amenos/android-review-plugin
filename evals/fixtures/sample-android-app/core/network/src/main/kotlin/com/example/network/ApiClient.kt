package com.example.network

import com.example.data.User

class ApiClient {
    suspend fun fetchUser(id: String): User = TODO()
    suspend fun fetchFollowers(id: String): List<User> = TODO()
}
