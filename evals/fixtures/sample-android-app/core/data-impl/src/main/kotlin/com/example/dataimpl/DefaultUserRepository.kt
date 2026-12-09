package com.example.dataimpl

import com.example.data.User
import com.example.data.UserRepository
import com.example.network.ApiClient

internal class DefaultUserRepository(private val api: ApiClient) : UserRepository {
    override suspend fun loadUser(id: String): User = api.fetchUser(id)
    override suspend fun loadFollowers(id: String): List<User> = api.fetchFollowers(id)
}
