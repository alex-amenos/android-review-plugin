package com.example.data

interface UserRepository {
    suspend fun loadUser(id: String): User
    suspend fun loadFollowers(id: String): List<User>
}

data class User(val id: String, val name: String, val tags: MutableList<String>)
