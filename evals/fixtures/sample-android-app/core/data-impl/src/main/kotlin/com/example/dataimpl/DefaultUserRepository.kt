package com.example.dataimpl

import com.example.data.User
import com.example.data.UserRepository
import com.example.network.ApiClient

internal class DefaultUserRepository(private val api: ApiClient) : UserRepository {
    override suspend fun loadUser(id: String): User =
        try {
            api.fetchUser(id)
        } catch (e: Exception) {
            User(id, "Unknown", mutableListOf())
        }

    override suspend fun loadFollowers(id: String): List<User> = api.fetchFollowers(id)
}
